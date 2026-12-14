<div align="center">

<img src="NotchBuddy/JarvisResources/Assets.xcassets/AppIcon.appiconset/icon_128x128@2x.png" width="96" alt="Ícone do Jarvis">

# Jarvis

**Uma Dynamic Island para o Mac que acompanha seus agentes de IA, sua música e o que precisa da sua atenção.**
Em português do Brasil, feita para o Mac mini M4 com monitores externos.

</div>

---

O Jarvis é um app nativo para macOS (SwiftUI + AppKit), de uso pessoal, construído como um **fork fino do [Coucou](https://github.com/Louis-CFM/coucou)** (MIT). Ele preserva tudo o que o Coucou faz de útil e muda a identidade, o idioma, o visual e o comportamento da ilha.

> **Estado:** a primeira versão está implementada, mas **ainda não foi compilada nem testada visualmente num Mac**: o desenvolvimento até aqui aconteceu num ambiente Linux. O que foi verificado e o que falta estão em [`docs/jarvis/TESTES.md`](docs/jarvis/TESTES.md) e no [`ROADMAP.md`](ROADMAP.md).

## O que ele faz
- **Agentes de IA:** Claude Code, Codex, Gemini CLI, Cursor, Copilot CLI, OpenCode, Claude Desktop e outros, cada um com o **ícone oficial**. Mostra projeto, status real (executando, aguardando aprovação, concluído, erro, inativo), tempo de execução, sessões e limites do plano.
- **Aprovações:** quem pede, o projeto, a ferramenta e o comando, com **Permitir**, **Negar** e **Sempre permitir**. Nada é aprovado sem clique.
- **Música:** Spotify (capa, progresso arrastável, tempos, controles, volume) e o app Música.
- **Notificações:** histórico local de conclusões, erros, perguntas e pedidos de permissão, agrupado por projeto.
- **Herdado do Coucou:**
  - ditado offline (Parakeet) e gravação e transcrição de reuniões;
  - assistente por voz ("Ei, Jarvis") e memória e assistentes (`coucou-brain`);
  - integrações (GitHub, Vercel, Stripe, Notion, n8n, Cal.com, Resend, Mail, Telegram, WhatsApp);
  - Android via Wi-Fi, atalhos e resumo semanal.

## A ilha
- **Compacta:** agentes ativos agrupados (+N), atividade, música, notificações e aprovação pendente. Em repouso, nada se move.
- **Expandida:** Visão geral · Música · Agentes · Notificações.
- **Hover:** abre 120 ms depois que o ponteiro para sobre ela e fecha 400 ms depois que ele sai (configurável). Fixe com o alfinete ou ⌘P; Esc fecha.
- **Monitores:** funciona em monitores sem notch, ultrawide e com várias telas. Você escolhe a tela, e ela pode seguir o ponteiro.

## Compilar e instalar no Mac
Requisitos: macOS 15 ou mais recente em Apple Silicon, Xcode 26 ou mais recente, [XcodeGen](https://github.com/yonaskolb/XcodeGen) e as Command Line Tools.

```bash
brew install xcodegen
git clone --recurse-submodules https://github.com/paulosxrgio/jarvis.git && cd jarvis
./scripts/jarvis/install.sh
```

Guia completo, com assinatura e permissões: [`docs/jarvis/INSTALACAO.md`](docs/jarvis/INSTALACAO.md).

## Projeto
| Documento | Conteúdo |
|---|---|
| [`CLAUDE.md`](CLAUDE.md) / [`AGENTS.md`](AGENTS.md) | regras para agentes de IA |
| [`ROADMAP.md`](ROADMAP.md) | fases, estado e próximos passos |
| [`CHANGELOG.md`](CHANGELOG.md) | mudanças do Jarvis |
| [`DESIGN_SYSTEM.md`](DESIGN_SYSTEM.md) | tokens, componentes e ícones |
| [`docs/jarvis/ARQUITETURA.md`](docs/jarvis/ARQUITETURA.md) | como o fork se organiza |
| [`docs/jarvis/UPSTREAM.md`](docs/jarvis/UPSTREAM.md) | como trazer melhorias do Coucou |
| [`docs/jarvis/LICENCAS.md`](docs/jarvis/LICENCAS.md) | licenças e atribuições |
| [`fork/PATCHES.md`](fork/PATCHES.md) | arquivos do Coucou alterados |
| [`docs/upstream/`](docs/upstream/) | README, CLAUDE.md e CHANGELOG originais do Coucou |

## Licença
O código é MIT, como o do Coucou (veja [`LICENSE`](LICENSE)). O nome "Coucou", o personagem Mochi, o ícone e os sons do Coucou **não** fazem parte do Jarvis ([`LICENSE-ASSETS.md`](LICENSE-ASSETS.md)): o Jarvis tem ícone, sons e identidade próprios. As marcas de terceiros (Claude, Spotify, GitHub…) pertencem aos respectivos donos e aparecem só para identificar cada serviço. Detalhes em [`docs/jarvis/LICENCAS.md`](docs/jarvis/LICENCAS.md).
