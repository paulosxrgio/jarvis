# Jarvis — guia para agentes de IA

O Jarvis é um app nativo para macOS, de uso pessoal, construído como **fork fino do Coucou** (`louis-cfm/coucou`, MIT). Ele vive no alto da tela como uma Dynamic Island. Lá ele acompanha agentes de IA (Claude Code, Codex, Gemini CLI e outros), mostra aprovações, música (Spotify e Música) e notificações. A interface é só em português do Brasil.

O guia original do Coucou está em `docs/upstream/CLAUDE.md`. Ele ainda vale para o código herdado, **exceto onde este arquivo diz o contrário**.

## Onde as coisas ficam
- `NotchBuddy/Sources/Jarvis/`: todo o código novo do Jarvis.
  - `Brand.swift`: identidade.
  - `JarvisFeatures.swift`: o que o fork desliga.
  - `JarvisPrompts.swift`: idioma e nome usados nos prompts de IA.
  - `JarvisIslandBehavior.swift`: tempos de hover.
  - `Design/`: tokens, componentes e `BrandIcon`.
  - `Island/`: views e modelo da ilha.
  - `Settings/`: páginas de Ajustes.
- `NotchBuddy/JarvisResources/`: ícone, ícone de menu, marcas oficiais (`Brand/`) e sons próprios. Os arquivos `Info.plist` e `Localizable.xcstrings` desta pasta são **gerados** pelo build.
- `NotchBuddy/Sources/App/`, `CoucouKit/`: código do Coucou. Só mude o necessário, com o marcador `FORK` (veja `fork/PATCHES.md`).
- `fork/`: geradores do fork.
  - `make-jarvis-spec.py`: projeto XcodeGen.
  - `make-jarvis-catalog.py` e `l10n/pt-BR.json`: textos.
  - `branding/`: ícones, sons e marcas.
  - `check-bundle.py`, `remove-jarvis-hooks.py`, `list-patches.sh`.
- `scripts/jarvis/`: `build.sh`, `install.sh`, `uninstall.sh` e `test.sh`.
- `referencias/`: submódulos de consulta (Atoll, code-island, NotchNotify, vorssaint-utils). Veja `referencias/LEIA-ME.md`.
- Documentação: `README.md`, `ROADMAP.md`, `CHANGELOG.md`, `DESIGN_SYSTEM.md` e `docs/jarvis/`.

## Build
```
./scripts/jarvis/build.sh      # gera jarvis.json + catálogo pt-BR e compila Jarvis.app (Release, arm64)
./scripts/jarvis/install.sh    # instala em /Applications/Jarvis.app
./scripts/jarvis/test.sh       # todos os testes
```
Nunca use `scripts/dev-install.sh` nem `scripts/release.sh` (são do Coucou e instalam o Coucou). Nunca edite `.xcodeproj` nem `jarvis.json` à mão.

## Regras
- **Swift 6, SwiftUI + AppKit, sem dependências novas.** A única dependência continua sendo o FluidAudio, que veio do Coucou.
- **Português do Brasil apenas.**
  - Todo texto novo usa `String(localized: "jarvis.…")`, com a tradução em `fork/l10n/pt-BR.json`.
  - Nunca edite `NotchBuddy/Resources/Localizable.xcstrings`: o catálogo do Jarvis é gerado a partir dele.
  - `python3 scripts/test-jarvis-l10n.py` precisa passar.
- **Identidade isolada.** Bundle id `io.github.paulosxrgio.Jarvis`, pasta `~/Library/Application Support/Jarvis`, hook `jarvis-hook`, serviço de Keychain próprio. Tudo vem de `Brand`; nunca escreva esses valores como literais. Nunca use "nb-hook", "coucou" ou "NotchBuddy" como marcador de algo do Jarvis.
- **Convivência com o Coucou.** O Jarvis nunca lê, adota, altera nem remove hooks, sockets, preferências ou arquivos do Coucou.
- **Configurações externas.** Nunca sobrescreva `~/.claude/settings.json`, `~/.codex/hooks.json` ou arquivos de outros agentes: backup datado, merge, mostrar o diff e gravar só depois de confirmação (o `ClaudeSettingsFile` já faz isso).
- **Aprovações.** Nunca aprove um comando de agente sem clique explícito. Nenhuma aprovação automática, nem em teste.
- **Privacidade.** Segredos só no Keychain. Sem telemetria. Rede só para serviços que o usuário configurou. Nada de serviços do autor do Coucou (atualizador, Cloud, Botan, relay, galeria): ficam desligados por `JarvisFeatures`.
- **Assets.** Não reutilize nada protegido do Coucou: nome, Mochi, ícone, sons, mídias (veja `LICENSE-ASSETS.md`). `fork/check-bundle.py` falha o build se um deles entrar no app.
- **Licenças.** Atoll, code-island e vorssaint-utils são GPLv3: use-os só como referência e não copie código. O NotchNotify é MIT: pode ser reaproveitado com atribuição em `docs/jarvis/LICENCAS.md`.
- **Fork fino.** Toda mudança em arquivo do Coucou leva o marcador `FORK`, é a menor possível e vem com `#if JARVIS` quando muda comportamento. Depois, rode `fork/list-patches.sh`.
- **Design.**
  - Use os tokens e componentes de `DESIGN_SYSTEM.md`: nada de cores, tamanhos ou animações soltas.
  - SF Symbols para ações (registre os novos em `scripts/test-jarvis-symbols.py`).
  - `BrandIcon` para agentes, apps e serviços.
  - Sem emojis, sem gradientes chamativos.
  - **Nunca o Mochi**, nem como opção: `MochiRenderGate` (CoucouKit/BotEngine.swift) bloqueia todo desenho dele na build `JARVIS`. Desenhos próprios do personagem fora do `BotEngine` (como o `MochiCrewIcon`) também precisam desse portão.
- **Janelas flutuantes.** Use `JarvisWindowBehavior.overlay(...)` para o `collectionBehavior`: `.transient`, para o Mission Control esconder a janela.
- **Desempenho.** Nada de polling nem de animação contínua com a ilha oculta ou em repouso. Trabalho orientado a eventos (Combine, notificações do NSWorkspace e distribuídas).
- **Estados reais.** Nunca invente status nem porcentagem: um app aberto sem sessão é "Aberto", não "Executando".
- **IDs de pílula** (`integration_claude`, `agent_codex`…) são contratos (hooks, Keychain, UserDefaults): nunca renomeie. Use `JarvisBrand.forPill` para separar agente, editor e provedor.
- **Commits.** Um por funcionalidade, mensagem em português. Atualize `CHANGELOG.md`.
