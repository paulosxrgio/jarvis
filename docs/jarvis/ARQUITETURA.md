# Arquitetura do Jarvis

## Fork fino
O Jarvis é o Coucou com uma camada própria. O código do Coucou fica onde está, e o Jarvis se pluga em poucos pontos marcados com `FORK` (lista em `fork/PATCHES.md`). Assim, as melhorias do upstream continuam entrando por merge (veja `UPSTREAM.md`).

```
NotchBuddy/
├── project.yml                 ← do Coucou, nunca editado
├── Sources/App, CoucouKit      ← do Coucou; pontos de integração com FORK / #if JARVIS
├── Sources/Jarvis/             ← código do Jarvis
│   ├── Brand.swift             identidade (bundle id, pastas, hook, Keychain)
│   ├── JarvisFeatures.swift    o que o fork desliga (atualizador, serviços do autor, mascote)
│   ├── JarvisPrompts.swift     idioma e nome nos prompts de IA
│   ├── JarvisIslandBehavior.swift  tempos de hover e menus/popovers que seguram a ilha
│   ├── Design/                 tokens, componentes, BrandIcon, cores das marcas (gerado)
│   ├── Island/                 modelo da ilha, registro de notificações, views
│   └── Settings/               páginas de Ajustes do Jarvis
└── JarvisResources/            ícone, marcas, sons; Info.plist e catálogo gerados
fork/                           geradores e verificações do fork
scripts/jarvis/                 build, instalação, desinstalação, testes
```

## Build
1. `xcodegen dump` transforma o `project.yml` do Coucou em JSON.
2. `fork/make-jarvis-catalog.py` gera o catálogo só em pt-BR (`JarvisResources/Localizable.xcstrings`).
3. `fork/make-jarvis-spec.py` gera `jarvis.json`, mantendo só o alvo do Mac:
   - nome e bundle id do Jarvis, só pt-BR;
   - assets, sons e catálogo do Jarvis;
   - sem iCloud nem perfis do autor, com a condição `JARVIS`;
   - uma fase que remove as outras línguas do app.
4. `xcodegen generate` + `xcodebuild` (arm64).
5. `fork/check-bundle.py` falha se algum som ou imagem do Coucou estiver no app, ou se o bundle id estiver errado.

As mudanças do upstream no `project.yml` (arquivos novos, pacotes) entram sozinhas.

## A ilha
```
Hooks dos agentes ──► HookServer (Coucou) ──► AppState.tasks / pendingApproval / pendingQuestion
                                                     │ (Combine, sem polling)
                                    ┌────────────────┼──────────────────┐
                              JarvisIslandModel  JarvisNotificationLog  SpotifyController / MusicController
                                    │                │                  (notificações distribuídas)
                                    └──────► views do Jarvis (JarvisCompactStrip, JarvisOverviewPanel…)
```
- **Máquina de estados:** a `IslandStateMachine` do Coucou, estendida com atraso de abertura, fechamento ao sair e `holdChanged()`. Um único conjunto de `DispatchWorkItem`, sem timers paralelos. O controlador lê os tempos de `JarvisIslandBehavior` e considera retida a ilha fixada ou com menu ou popover aberto.
- **Pontos de integração:**
  - `IslandRootView`: cabeçalho, faixa compacta e ícone no lugar do mascote;
  - `IslandViewContent`: `.overview` e `.approval`;
  - `IslandWindowController`: hover e fixar;
  - `AppDelegate`: saudação só com o mascote.
- **Estados reais:** `JarvisAgentStatus` vem do `BotState` que o hook informou. Apps abertos sem sessão (ChatGPT, Claude, Codex) aparecem como "Aberto", detectados por notificações do `NSWorkspace`.
- **Agente × editor × provedor:** `JarvisBrand.forPill` mapeia as pílulas do Coucou (por exemplo, `integration_claude` → Claude Code), e `JarvisBrand.host` dá o terminal ou editor como selo.

## Janela e Ajustes
Os grupos de `HubSettingsGroup` seguem as 12 categorias na build `JARVIS`. As páginas do Coucou foram mantidas e distribuídas entre elas, e as páginas novas são `Form` agrupados nativos. `HubTheme.accent` usa a cor de destaque do sistema.

## Dados no Mac
| O quê | Onde |
|---|---|
| Socket, hook, capturas, cópias, notificações, ícones seus | `~/Library/Application Support/Jarvis/` |
| Segredos | Keychain, serviço `io.github.paulosxrgio.Jarvis` |
| Preferências | `defaults read io.github.paulosxrgio.Jarvis` |
| Memória e assistentes (compartilhados com o `coucou-brain`) | `~/CoucouBrain`, `~/Library/Application Support/Coucou/Mochis` |

O `coucou-brain` é um pacote npm separado e continua com os caminhos dele. Se o Coucou e o Jarvis estiverem instalados juntos, os dois leem a mesma memória (só leitura do lado do app).
