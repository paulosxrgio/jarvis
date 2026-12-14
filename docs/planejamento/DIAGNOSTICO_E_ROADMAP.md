# Diagnóstico técnico e roadmap — fork pessoal do Coucou

> Documento de planejamento (fase 0). Nenhum código foi modificado.
> Data da auditoria: 14/12/2026 · Coucou auditado no commit `da154ac` (13/12/2026, versão 0.10.0).

---

## 1. Resumo executivo

- **O Coucou é uma base excelente e madura**: ~90 mil linhas de Swift 6 (SwiftUI + AppKit), sem dependências de terceiros além do FluidAudio, privacidade por padrão (Keychain, sem telemetria), backup antes de mexer no `~/.claude/settings.json` e aprovação sempre manual. **Todas as 14 funcionalidades da sua lista já existem no Coucou** (detalhes na seção 4).
- **A tradução para pt-BR já está ~97% pronta no catálogo**: 2.039 de 2.110 chaves. O trabalho real é outro: ~250 textos citam "Coucou"/"Mochi"/"Botan", prompts de IA que **forçam respostas em inglês**, um parser de voz que entende só francês/inglês e alguns textos fixos em francês.
- **Os maiores riscos são de convivência e licença, não de funcionalidade:**
  1. Dois apps instalados lado a lado **entrariam em conflito**: o socket, o script de hook e a detecção de hooks usam caminhos e textos fixos (`NotchBuddy`, `coucou`).
  2. O **atualizador automático** baixaria releases do Coucou original por cima do fork.
  3. O nome, o personagem Mochi, o ícone e os sons **não podem ser reutilizados** (licença de assets).
  4. Atoll, code-island e vorssaint-utils são **GPLv3**: copiar código deles tornaria o projeto inteiro GPLv3.
- **O upstream é muito ativo**: 348 commits nos últimos 30 dias (~12 por dia). A estratégia de fork precisa ser **"fino"** (poucas alterações nos arquivos originais) ou a sincronização vira um pesadelo.
- **Bloqueio prático:** compilar, rodar e validar exige um Mac com Xcode. Esta sessão roda num contêiner Linux. Da fase 2 em diante, o trabalho precisa acontecer no seu Mac mini (com o Claude Code local ou com o Mac conectado a esta sessão).

---

## 2. Auditoria de licenças

| Repositório | Licença do código | Assets / marca | O que podemos fazer |
|---|---|---|---|
| **Coucou** (base) | MIT © Louis Raillé | **Todos os direitos reservados**: nomes "Coucou" e "Mochi", o personagem Mochi (design, expressões, animações), ícone do app e da barra de menus, os 28 sons, mídias em `docs/media` e `design/`, assets do "Room" | Reusar e modificar todo o código, mantendo o aviso MIT. **Trocar nome, ícone, personagem e sons** (exigência explícita do `LICENSE-ASSETS.md`). |
| **NotchNotify** | MIT | Logo próprio | Código reaproveitável com atribuição (útil para capturar notificações do sistema). |
| **Atoll** | GPLv3 (derivado do boring.notch) | Marca registrada; animação Lottie com licença própria | **Só como referência** de design e comportamento. Não copiar código. |
| **code-island** | GPLv3 | Mascotes pixel-art | **Só como referência** (multi-perfil `CLAUDE_CONFIG_DIR`, revisão de plano em markdown, bridge compilado). |
| **vorssaint-utils** | GPLv3 ou posterior | Marca, ícone e identidade protegidos | **Só como referência** (hub de módulos instaláveis, monitor de sistema). |

**Recomendação:** manter o projeto **compatível com MIT** usando reimplementação limpa (*clean-room*): ler os projetos GPL para entender a ideia e escrever código próprio, sem copiar trechos. Para uso estritamente pessoal, a GPL não impõe obrigações práticas. Mesmo assim, ficar em MIT mantém a porta aberta para publicar ou devolver melhorias ao Coucou. Fatos técnicos (APIs do sistema, valores de animação, chaves do IOKit) não são protegidos.

Dependência herdada: **FluidAudio** (Apache-2.0), que deve constar no registro de atribuições.

---

## 3. Anatomia do Coucou

```
coucou/
├── NotchBuddy/                 ← app macOS (o que nos interessa)
│   ├── project.yml             ← XcodeGen (nunca editar o .xcodeproj)
│   ├── Sources/App/            ← 166 arquivos na raiz + Voice/ PhoneLink/ AndroidLink/ BotanLink/ (~87 mil linhas)
│   ├── Sources/CoucouKit/      ← código compartilhado com o iPhone (motor do personagem, pílulas, diff)
│   ├── Sources/Phone, Widgets, Notification*  ← app de iPhone
│   ├── Resources/              ← Localizable.xcstrings (16 idiomas), whats-new.json, 28 sons
│   └── Tests/ + ../tests/      ← ~70 testes (scripts swiftc + Python)
├── brain/                      ← "coucou-brain": memória + agentes (Node/TypeScript, ~16 mil linhas, npm)
├── cloud/  relay/              ← serviços do autor (Cloudflare Workers): Coucou Cloud pago, relay de push do iPhone
├── windows/  linux/  android/  ← outras plataformas (fora do escopo)
└── scripts/                    ← build, release, dev-install, ~75 scripts de teste
```

**Peças centrais:**

| Componente | Arquivo(s) | Papel |
|---|---|---|
| Servidor de hooks | `HookServer.swift` (4.778 linhas) | Socket Unix `~/Library/Application Support/NotchBuddy/nb.sock`; instala hooks no Claude Code, Codex, Gemini e outros; segura a conexão aberta enquanto o usuário decide uma permissão. Contém o relay `nb-hook.py` **embutido como string**. |
| Ilha / Dynamic Island | `IslandWindowController.swift` (2.267), `IslandViewContent.swift` (5.487), `IslandRootView.swift`, `CornerIsland.swift` | Janela, estados, hover, multi-monitor, modo canto. |
| Geometria de tela | `CoucouKit/IslandScreenGeometry.swift` | Usa o notch físico quando existe; sem notch, mostra uma barra de 80×24 pt. |
| Estado global | `AppState.swift` (1.013) | `ObservableObject` central. |
| Janela principal ("Hub") | `FlowHub*.swift` (~12 arquivos) | Ditado, Memória, Mochis, Notas, Configurações. |
| Voz | `Voice/` (27 arquivos) | Palavra de ativação, VAD, intents, Claude como cérebro, ElevenLabs como TTS opcional. |
| Ditado | `FlowDictation.swift`, `MacDictation.swift`, FluidAudio/Parakeet | Segurar tecla → falar → colar. Offline com Parakeet. |
| Reuniões | `NoteTaker.swift`, `NoteModels.swift` | Grava microfone e áudio do sistema; transcrição, resumo, tarefas. |
| Integrações | `*Poller.swift`, `*Controller.swift` | GitHub, Vercel, Stripe, n8n, Notion, Resend, Cal.com, Mail, Telegram, WhatsApp, cripto, Spotify, Apple Music, Yandex. |
| Catálogo de pílulas | `CoucouKit/PillCatalog.swift` | Fonte única de IDs (contrato estável com Keychain e UserDefaults). |

---

## 4. Funcionalidades exigidas × o que existe

Legenda: ✅ existe no código · ⚠️ existe, mas depende de algo externo ou precisa de ajuste · ❌ não existe.
**Nada aqui foi validado em execução.** A validação real é a fase 2.

| Funcionalidade | Status | Onde / observações |
|---|---|---|
| Monitoramento do Claude Code e Codex | ✅ | `HookServer`; Codex via `~/.codex/hooks.json`. ⚠️ O hook depende de `python3`, que o macOS não traz de fábrica (só um stub que pede as Command Line Tools). Se ele faltar, o hook sai em silêncio e as sessões simplesmente não aparecem. |
| Múltiplos agentes | ✅ | 12+ agentes; `PillSessionRegistry`, fila de aprovações. ❌ Sem suporte a vários perfis do Claude (`~/.claude-*`, `CLAUDE_CONFIG_DIR`); o code-island tem. |
| Aprovação de permissões | ✅ | Permitir / Negar / Sempre; `AskUserQuestion`; `ExitPlanMode`; Codex Permitir / Negar. Nunca aprova sozinho. |
| Notificações de conclusão | ✅ | Pulo do personagem, sons, resposta do agente. |
| Tokens e limites | ✅ | `ClaudePlanGauge`, `CodexPlanGauge` (planos Pro e Max; build GitHub). |
| Assistente por voz | ⚠️ | "OK Coucou": parser de intents FR/EN e prompt "always answer in English". Requer chave da API da Anthropic. |
| Ditado offline | ✅ | Parakeet via FluidAudio (~650 MB, Apple Silicon, aceita português). |
| Memória de IA | ⚠️ | `brain` (pacote npm `coucou-brain`): grava em `~/CoucouBrain`, LaunchAgent `fr.louisraille.brain-ingest`. Requer Node 20+. |
| Histórico de sessões | ✅ | Memória (busca, galáxia), Resumo semanal (`RecapStore`). |
| Automações e agentes personalizados | ⚠️ | "Mochis" locais via `brain` ✅. **Coucou Cloud** é serviço pago do autor e deve ser desativado no fork. |
| Spotify e Apple Music | ✅ | `SpotifyController`, `MusicController` (AppleScript/ScriptingBridge). |
| Integrações externas | ✅ | GitHub, Vercel, Stripe, n8n, Notion, Resend, Cal.com, Mail, Telegram, WhatsApp, cripto. |
| Gravação e transcrição de reuniões | ✅ | `NoteTaker` (Claude ou Apple Intelligence para o resumo). |
| Dispositivos móveis | ⚠️ | **Android:** via Wi-Fi local, sem custo ✅. **iPhone:** exige Apple Developer Program pago (US$ 99/ano), container CloudKit próprio e um relay APNs próprio (o relay atual é do autor). |

---

## 5. Problemas, bugs e limitações encontrados

### 5.1 Críticos para o fork (bloqueiam a "configuração independente")

| # | Problema | Evidência | Correção proposta |
|---|---|---|---|
| C1 | **Conflito de socket e diretório**: os dois apps usariam o mesmo `Application Support/NotchBuddy/nb.sock` e o mesmo script `nb-hook`. | `HookServer.swift:14-30` | Diretório e socket com o nome novo, numa constante central. |
| C2 | **Detecção de hooks por substring**: `command.contains("NotchBuddy") \|\| command.contains("coucou")`. Um app trataria os hooks do outro como seus (e poderia removê-los na desinstalação). | `ClaudeHookDetection.swift:14` | Marcador único do fork; o nome novo não pode conter "coucou" nem "NotchBuddy". |
| C3 | **Atualizador automático aponta para o upstream** (`Louis-CFM/coucou`): instalaria o Coucou original por cima do fork. | `MacUpdate.swift:9` | Desativar, ou apontar para releases do seu repositório. |
| C4 | **~21 referências fixas ao bundle id** `fr.louisraille.*` (filas de dispatch, subsistemas de log, identificadores de AppleScript). | grep | Centralizar numa constante `Brand`. |
| C5 | **Serviços que pertencem ao autor**: Coucou Cloud (pago), relay de push, Botan, catálogo de Mochis da comunidade (`raw.githubusercontent.com/Louis-CFM/...`), lista de contribuidores, página de planos e doação. | `FlowHubMochiCloud`, `LiveActivityRelay`, `FlowHubMochiShare`, `FlowHubCrew` | Desativar ou esconder por *feature flag*. Nada é apagado, para não gerar conflito nas sincronizações. |
| C6 | **Marca protegida espalhada pelo app**: ~127 textos pt-BR citam "Coucou", ~119 "Mochi", 7 "Botan"; palavra de ativação "OK Coucou"; nomes como "Coucoudoro"; ícone, sons e assets do "Room". | catálogo | Script de *rebranding* determinístico (seção 7) e assets novos. |
| C7 | **O desenho do Mochi é protegido**, mesmo sendo feito em código (MIT): o código pode ser reutilizado, mas o personagem resultante não. | `LICENSE-ASSETS.md` | Novo personagem: silhueta, olhos e paleta próprios, reaproveitando o motor de animação (`BotEngine`). |

### 5.2 Idioma

| # | Problema | Evidência |
|---|---|---|
| I1 | Prompts de IA forçam inglês: *"always answer in English"*, *"Reply in English"*. | `VoiceBrain.swift:125`, `ClaudeService.swift:623`, `ClaudeVoiceBrain.swift:122`, `MochiTalk.swift:58`, `AndroidLinkAppChat.swift:13` |
| I2 | Parser de intents de voz e `MochiPhrases` entendem apenas FR/EN (`"passe a"`, `"every day at"`…). | `Voice/IntentParser.swift`, `CoucouKit/MochiPhrases.swift` |
| I3 | Textos fixos em francês (ex.: notificação "Mémoire Coucou… Export tes conversations"). | `FlowHubMemory.swift:1957` |
| I4 | 71 chaves do catálogo sem pt-BR e 2 chaves fora do catálogo. | análise do `Localizable.xcstrings` |
| I5 | `whats-new.json`, textos do `brain` (CLI e prompts de digestão) e nomes dos Mochis prontos estão em inglês ou francês. | `Resources/whats-new.json`, `brain/src` |
| I6 | O seletor de idioma permite trocar o idioma. Você quer pt-BR exclusivo. | `SettingsView.swift:510` |

### 5.3 Arquitetura e qualidade

| # | Observação | Impacto |
|---|---|---|
| A1 | "God files": `IslandViewContent` (5,5 mil linhas), `HookServer` (4,8 mil, com ~1,5 mil linhas de Python dentro de strings Swift), `SettingsView` (2,8 mil). | Conflitos de merge e dificuldade de teste. **Não refatorar no fork**: aumentaria a divergência do upstream. |
| A2 | `Sources/App/` tem 166 arquivos sem subpastas por domínio. | Navegação difícil. Organizar só o código **novo** em módulos próprios. |
| A3 | Testes são scripts `swiftc` isolados (sem XCTest, sem testes de UI ou snapshot); cobrem lógica, não telas. | Validação de UI será manual, com checklist. |
| A4 | Dependência de `python3` para o hook (ver seção 4). | Falha silenciosa no Mac mini novo. Substituir por um binário Swift pequeno (ideia do code-island, implementação própria). |
| A5 | Rastreamento do mouse por *polling* a 8 Hz mesmo com a ilha escondida (60 Hz perto dela). | Consumo baixo, mas não é 0%. Otimizável com tracking areas e eventos. |
| A6 | Upstream com ~12 commits por dia, concentrados em Hub, Mochis e Onboarding. | Exige fork fino e sincronização frequente. |
| A7 | Duas variantes de build (`APPSTORE` e GitHub) via `#if`. | Usaremos **sempre a build GitHub**, que é a completa. |

### 5.4 Monitores externos (seu caso: Mac mini M4, sem notch)

- Sem notch, a ilha vira uma barra de 80×24 pt no topo. Já existem: escolha de tela, "seguir o mouse" e o modo canto (`CornerIsland`).
- Lacunas: tamanho fixo independente da largura e da escala do monitor; ultrawide sem ajuste próprio; nenhuma configuração por monitor; a reação a troca de monitor (`didChangeScreenParameters`) existe, mas não há testes para hot-plug, espelhamento ou escala 1x/2x mistas.

---

## 6. O que aproveitar de cada referência

| Referência | Ideia a reaproveitar | Forma |
|---|---|---|
| **Atoll** | Formas do notch com cantos animáveis; animações `.smooth(0.2–0.35)` e springs (response ≈0,3–0,35, damping 0,8–0,9); monitor de CPU/GPU/RAM/disco com histórico; **coleta só com o painel aberto**; HUDs de sistema; abas da ilha. | Referência visual e comportamental (GPL → implementação própria). |
| **NotchNotify** | Captura de banners de notificação via API de Acessibilidade, fila com até 3 cards, pausa no hover, posicionamento por monitor, respeito ao *Reduzir movimento*, privacidade (texto só em memória). | **Código reaproveitável** (MIT, com atribuição). |
| **code-island** | Suporte a vários perfis do Claude (`~/.claude-*`); revisão do plano em markdown; bridge compilado no lugar de script; detecção de terminais. | Referência (GPL). |
| **vorssaint-utils** | **Hub de módulos**: módulo desativado não carrega nem aparece; exportar e importar configurações; monitor de sistema com pressão de memória. | Referência (GPL). |

---

## 7. Arquitetura proposta para o fork

### 7.1 Princípio: fork fino + camada própria

```
jarvis/                                  (este repositório = fork com histórico do Coucou)
├── NotchBuddy/ ...                      ← código upstream, alterado o MÍNIMO possível
│   └── Sources/Fork/                    ← TODO código novo vive aqui
│       ├── Brand/        Brand.swift    ← nome, bundle id, caminhos, marcador de hook, URLs
│       ├── Modules/      ModuleRegistry ← liga/desliga módulos (não carrega o que está off)
│       ├── Notifications/               ← central e histórico (SQLite/SwiftData)
│       ├── SystemMonitor/               ← CPU, GPU, RAM, disco
│       ├── Obsidian/                    ← exportação para o cofre
│       ├── Modes/                       ← Trabalho / Foco / Descanso
│       └── Displays/                    ← perfis por monitor, ultrawide
├── fork/
│   ├── branding/        ícone, personagem, sons próprios
│   ├── rebrand-strings.py               ← reescreve marcas nos valores pt-BR (idempotente)
│   ├── apply-overrides.sh               ← ajustes do project.yml (bundle id, nome, flags)
│   └── PATCHES.md                       ← lista de cada alteração em arquivo upstream
├── CLAUDE.md  AGENTS.md  README.md  ROADMAP.md  CHANGELOG.md  DESIGN_SYSTEM.md
└── docs/ (arquitetura, licenças e atribuições, guia de sincronização)
```

- Cada alteração em arquivo upstream fica marcada com `// FORK:` e listada em `fork/PATCHES.md`.
- Pastas fora do escopo (`windows/`, `android/`, `cloud/`, `relay/`) **ficam intactas e não são compiladas**: apagá-las geraria conflitos em toda sincronização.
- Identidade: bundle id próprio (sugestão: `io.github.paulosxrgio.Ilheu`), diretório de suporte, socket, script de hook, label do LaunchAgent, serviço do Keychain e esquema de URL, tudo vindo de `Brand.swift`.

### 7.2 Estratégia de sincronização com o upstream

1. Remoto `upstream` = `Louis-CFM/coucou`. Sincronização **semanal** numa branch `sync/AAAA-MM-DD`.
2. `git merge upstream/main` → `fork/rebrand-strings.py` → `fork/apply-overrides.sh` → testes → checklist de fumaça → merge.
3. Melhorias genéricas (pt-BR, bugs, constantes de marca configuráveis) podem virar **PRs para o upstream**, o que reduz a divergência. Um PR que torne bundle id e caminhos configuráveis seria o de maior impacto.
4. Novas versões do `brain` são acompanhadas pelo `package.json` do upstream.

### 7.3 Identidade (proposta provisória — decisão sua)

- **Nome:** **Ilhéu** (uma ilhota: conversa com "Dynamic Island" e "Atoll" e soa natural em português). Evitar "Jarvis" como nome do produto, por ser marca da Marvel/Disney. O repositório pode continuar se chamando `jarvis`.
- **Personagem:** **Lume**, uma pequena cápsula de luz no formato da própria ilha, com um "visor" de olhos expressivos. Silhueta, olhos e paleta diferentes do Mochi, desenhado em `Canvas` reaproveitando o `BotEngine`.
- **Palavra de ativação:** "Oi, Ilhéu" (o detector precisa ser retreinado ou ajustado: `SpotterGeneration`, `WakePhrase`).
- **Ícone:** squircle no padrão macOS 26, com o Lume em vidro sobre fundo grafite; variantes clara, escura e *tinted*.
- **Sons:** conjunto novo de 28 sons curtos (gerados ou de banco livre, com licença registrada).

---

## 8. Roadmap detalhado

Prioridade: **P0** imprescindível · **P1** importante · **P2** desejável. Estimativas em dias de trabalho focado, com o Mac disponível.

### Fase 1 — Auditoria de repositórios e licenças ✅ (este documento)
**Critério de aceitação:** diagnóstico aprovado por você e decisões da seção 9 tomadas.

### Fase 2 — Clonagem, compilação e validação da base (P0, 2–3 dias)
*Depende de:* Fase 1 e de acesso ao Mac (Xcode 26+, XcodeGen, Node 20+, Command Line Tools).
- Importar o histórico do Coucou neste repositório e configurar o remoto `upstream`.
- Compilar a build GitHub **sem nenhuma alteração** e rodar a suíte de testes existente (`scripts/test-*.sh`, `tests/`).
- Executar a **matriz de validação** (Apêndice A) em cada funcionalidade da seção 4, no Mac mini com monitor externo.

**Critérios de aceitação:** build limpa; testes atuais passando (ou falhas documentadas); matriz preenchida com ✅/❌ e evidência (captura ou log) por item; lista de bugs reais com reprodução.

### Fase 3 — Identidade e configuração independente (P0, 3–4 dias)
*Depende de:* Fase 2.
- `Brand.swift` + overrides no `project.yml`; corrigir C1–C5; desativar atualizador, Cloud, Botan, relay e conteúdo remoto do autor.
- Substituir hook Python por um binário Swift (`ilheu-hook`) que **nunca bloqueia** o agente (sai com 0 se o app não responder), com fallback.
- Ícone, personagem Lume v1 e sons provisórios.
- Assinatura estável (certificado "Apple Development" gratuito ou autoassinado local) para as permissões do macOS persistirem entre builds; adaptar `dev-install.sh`.

**Critérios de aceitação:** Coucou original e fork **instalados e rodando ao mesmo tempo** sem interferência (cada um vê as próprias sessões; desinstalar um não remove os hooks do outro); nenhuma requisição de rede para domínios do autor (verificado com Little Snitch ou `nettop`); `settings.json` do Claude e `hooks.json` do Codex com backup datado e diff exibido antes de qualquer escrita; nenhum asset protegido no bundle (verificação por script).

### Fase 4 — Tradução integral para pt-BR (P0, 3–4 dias)
*Depende de:* Fase 3 (o rebranding altera as mesmas strings).
- Completar as 73 chaves que faltam; revisar todo o pt-BR (tom natural e profissional, termos consistentes, como a tradução de "pill", definidos no glossário).
- Forçar pt-BR (`CFBundleDevelopmentRegion`, remover o seletor de idioma).
- Prompts da IA, voz, Mochis prontos e `whats-new` em pt-BR; parser de intents e `MochiPhrases` com padrões em português ("toque Daft Punk", "todo dia às 7h30", "pausa até segunda").
- Glossário em `docs/GLOSSARIO.md`. Teste automatizado: nenhuma string visível sem pt-BR; nenhuma marca protegida; argumentos de formatação consistentes (estender `test-localization.py`).

**Critérios de aceitação:** 100% das chaves com pt-BR; varredura de UI sem textos em inglês ou francês (exceto nomes de serviços); assistente de voz responde em português; ditado e transcrição de reunião em pt-BR verificados com áudio real.

### Fase 5 — Refinamento visual e design system (P1, 4–5 dias)
*Depende de:* Fase 3.
- `DESIGN_SYSTEM.md`: tokens de espaçamento (grade de 4 pt), raios, tipografia SF Pro (estilos dinâmicos), cores semânticas (claro e escuro), curvas de animação padronizadas (inspiradas nas faixas do Atoll), sombras e materiais.
- Liquid Glass (`glassEffect`) em macOS 26+, com fallback para `Material` no macOS 15; respeitar *Reduzir transparência* e *Reduzir movimento*.
- Evolução pontual, sem redesign: consistência de espaçamentos, hierarquia, ícones SF Symbols, estados vazios.

**Critérios de aceitação:** capturas antes/depois de todas as telas principais, nos modos claro e escuro; nenhum valor "mágico" novo fora dos tokens; acessibilidade (VoiceOver nos controles principais, contraste AA).

### Fase 6 — Dynamic Island e monitores externos (P0 para o seu caso, 3–4 dias)
*Depende de:* Fases 3 e 5.
- Ilha "virtual" proporcional à largura e à escala do monitor (barra mais elegante em 4K e ultrawide, sem parecer um notch falso).
- Perfil por monitor (identificado pelo UUID): posição (centro ou canto), tamanho, visível ou oculto.
- Hot-plug, suspensão e retorno, mudança de resolução e espaços em tela cheia testados; troca suave entre monitores ao seguir o mouse.
- Reduzir o *polling* com a ilha oculta.

**Critérios de aceitação:** funciona em 1, 2 e 3 monitores, com escalas 1x e 2x e com ultrawide 21:9 e 32:9; sobrevive a 20 ciclos de conectar e desconectar sem perder a posição; CPU média < 0,5% com a ilha oculta em 10 min (Instruments / `top`).

### Fase 7 — Integrações e notificações (P1, 3–4 dias)
*Depende de:* Fase 2 (bugs encontrados).
- Corrigir os bugs da matriz de validação.
- Suporte a vários perfis do Claude (`~/.claude-*`, `CLAUDE_CONFIG_DIR`).
- Plano do `ExitPlanMode` renderizado em markdown; revisão do fluxo de permissões do Codex.
- Credenciais auditadas: tudo no Keychain, com serviço próprio do fork.

**Critérios de aceitação:** cada integração ligada testada com conta real (ou marcada como "não usada" e desligada); aprovações exigem clique em 100% dos casos (teste automatizado do relay).

### Fase 8 — Funcionalidades adicionais (P1/P2, 8–12 dias, por módulo)
*Depende de:* Fases 3 e 5. Cada item é um módulo do `ModuleRegistry`: desligado = não carrega.

| Item | Viabilidade | Abordagem | Prio |
|---|---|---|---|
| **Gerenciamento individual de widgets** | Alta | Generalizar "Pílulas ativas" (hoje limitado a 4 extras) num hub de módulos (ideia do vorssaint). | P1 |
| **Controle de quais notificações aparecem** | Alta | Regras por fonte, tipo e projeto, com silenciar por período. | P1 |
| **Central de notificações + histórico pesquisável + agrupamento por app/projeto** | Alta para eventos do próprio app (agentes e integrações); **média/baixa** para notificações de outros apps | Banco local (SQLite/SwiftData) com busca textual e retenção configurável. Notificações do sistema: **módulo experimental opcional** via Acessibilidade (código do NotchNotify, MIT). É frágil entre versões do macOS e não vê o que o Foco suprimiu. | P1 (interno) / P2 (sistema) |
| **Painel centralizado dos agentes** | Alta | Página do Hub reunindo sessões, fila de aprovações, consumo e Mochis (já existem `SessionBoard` e Room). | P1 |
| **Atalhos de teclado personalizáveis** | Alta (já existe) | Estender `ShortcutsSettingsView` para os novos módulos; detectar conflitos. | P1 |
| **Modos Trabalho / Foco / Descanso** | Alta | Evoluir o "Coucoudoro" para perfis que mudam módulos visíveis e regras de notificação; integrar com o Foco do macOS via `SetFocusFilterIntent` (API pública). | P1 |
| **Monitoramento de CPU, GPU, RAM e armazenamento** | Alta | `host_processor_info`, `host_statistics64` (pressão de memória), `volumeAvailableCapacityForImportantUsage`, GPU via `IOAccelerator` "PerformanceStatistics" (IOKit público; funciona no M4). Coleta **só com o painel visível**. Temperatura exige API privada: fica de fora ou como opcional. | P2 |
| **Integração com Obsidian** | Alta | O `brain` já gera Markdown com `[[wikilinks]]`: apontar a raiz para uma pasta do seu cofre (ou criar um link simbólico). Exportar notas de reunião, resumo semanal e histórico de notificações como Markdown com frontmatter YAML. Abrir notas via `obsidian://`. | P1 |

**Critérios de aceitação (por módulo):** desligado → zero timers ou observadores ativos (verificado em teste); ligado → impacto medido (< 1% de CPU médio; < 20 MB adicionais); testes unitários da lógica; página de configuração em pt-BR.

### Fase 9 — Desempenho e segurança (P0, 2–3 dias)
- Perfil com Instruments (Time Profiler, Allocations, Energy): metas de **< 120 MB de RAM** com ilha ociosa (sem Parakeet carregado) e **~0% de CPU** com ela oculta.
- Revisão de segurança: permissões do socket (0700/0600), validação de payload (já limitado a 1 MB), Keychain, ausência de telemetria, nenhuma aprovação automática, backups e diff antes de toda escrita externa, sanitização de links (`SafeWebURL`).
- Recuperação de falhas: reconexão do socket, watchdog do hook, estado consistente após travamento.

**Critérios de aceitação:** relatório de desempenho com números antes e depois; checklist de segurança assinado; 24 h em segundo plano sem crescimento de memória.

### Fase 10 — Testes finais, empacotamento e instalação (P0, 2 dias)
- `scripts/build.sh`, `scripts/install.sh` (instala em `/Applications`, registra o item de login via `SMAppService`), `scripts/uninstall.sh` (remove os hooks do fork com backup e **não toca** nos do Coucou).
- CI no GitHub Actions (runner macOS): build + testes + verificação de localização, marca e licenças.
- Documentação completa (CLAUDE.md, AGENTS.md, README, ROADMAP, CHANGELOG, DESIGN_SYSTEM, arquitetura, licenças).

**Critérios de aceitação:** instalação do zero num usuário limpo do macOS em < 5 min; inicia com o sistema; 7 dias de uso real sem crash.

### Visão de dependências

```
F1 → F2 → F3 ─┬→ F4 ───────────────┐
              ├→ F5 → F6 ──────────┤
              ├→ F7 (também F2) ───┼→ F9 → F10
              └→ F5 → F8 ──────────┘
```

Total estimado: **~32–45 dias de trabalho**. As fases 2, 3, 4 e 6 formam o **MVP pessoal**: app próprio, em pt-BR, estável no seu monitor externo, em ~11–15 dias.

---

## 9. Decisões pendentes (preciso da sua resposta)

1. **Nome e personagem:** aprova "Ilhéu" e "Lume", ou prefere outro nome?
2. **Licença:** manter compatível com MIT (só referência dos projetos GPL, recomendado) ou aceitar GPLv3 para poder copiar código do Atoll e companhia?
3. **iPhone:** vale assinar o Apple Developer Program (US$ 99/ano) para o link com iPhone, ou ficamos com o Android via Wi-Fi e as notificações do Mac?
4. **Onde rodar a fase 2:** conectar seu Mac mini a esta sessão (Remote Control) ou usar o Claude Code direto no Mac?
5. **Recursos a desligar:** além de Cloud, Botan e relay, quer manter Portfólio cripto, Yandex Music, WhatsApp e Telegram?
6. **Versão mínima do macOS:** manter 15 (menos divergência do upstream) ou subir para a sua versão atual?

---

## Apêndice A — Matriz de validação (preenchida na fase 2)

| Funcionalidade | Como testar | Resultado | Evidência |
|---|---|---|---|
| Sessão do Claude Code aparece | Rodar `claude` num projeto; ver a ilha | | |
| Permissão: Permitir / Negar / Sempre | Pedir um `rm` num diretório temporário | | |
| `AskUserQuestion` | Prompt que force pergunta com opções | | |
| Plano (`ExitPlanMode`) | Modo plano no Claude Code | | |
| Codex: sessão + permissão | Rodar `codex` com hooks ativos | | |
| Vários agentes simultâneos | 3 sessões em paralelo | | |
| Conclusão + som | Finalizar tarefa | | |
| Limites Claude e Codex | Ligar os gauges | | |
| Voz | Palavra de ativação + 5 comandos | | |
| Ditado offline (Parakeet) | Baixar o modelo, ditar em pt-BR no Notes | | |
| Memória (`brain`) | `brain index`, buscar no Hub | | |
| Mochi local (brief matinal) | Criar e rodar | | |
| Histórico / resumo semanal | Abrir as páginas | | |
| Spotify / Apple Music | Tocar, pausar, avançar | | |
| GitHub / Vercel / Notion / n8n… | Uma chave real por integração usada | | |
| Notetaker | Gravar 5 min de chamada em pt-BR | | |
| Android | Parear via QR, aprovar uma permissão | | |
| Monitor externo / ultrawide | Posição, hover, troca de tela | | |
| Iniciar com o macOS | Reiniciar o Mac | | |
| Backup do `settings.json` | Instalar hooks; conferir o `.bak-…` | | |

## Apêndice B — Números da auditoria

| Repositório | Último commit | Arquivos Swift | Linhas Swift | Licença |
|---|---|---|---|---|
| Coucou | 13/12/2026 | 359 | 114.346 (todas as plataformas Apple) | MIT + assets reservados |
| Atoll | 14/12/2026 | 462 | 137.907 | GPLv3 |
| code-island | 06/12/2026 | 46 | 12.780 | GPLv3 |
| NotchNotify | 30/09/2026 | 50 | 8.760 | MIT |
| vorssaint-utils | 14/12/2026 | 1.061 | 525.443 | GPLv3+ |
