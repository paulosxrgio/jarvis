# Licenças e atribuições

## Código do Jarvis
MIT, como o do Coucou ([`LICENSE`](../../LICENSE)). Copyright do código original: © 2026 Louis Raillé. As alterações e o código novo em `NotchBuddy/Sources/Jarvis`, `fork/` e `scripts/jarvis/` seguem a mesma licença.

## O que vem do Coucou
| Parte | Licença | Uso no Jarvis |
|---|---|---|
| Código Swift, scripts, testes | MIT | Reaproveitado e modificado (aviso MIT mantido) |
| Nome "Coucou", "Mochi", personagem, ícone, sons, mídias, assets do "Room" | Reservados ([`LICENSE-ASSETS.md`](../../LICENSE-ASSETS.md)) | **Não usados.** O Jarvis tem nome, ícone, sons e ícone de menu próprios. `fork/check-bundle.py` impede que entrem no app. O mascote opcional ainda desenha o Mochi pelo código (MIT), está desligado por padrão e tem troca prevista no `ROADMAP.md` |
| `coucou-brain` (npm) | MIT | Usado como está, instalado à parte |
| Android (`android/`) | MIT © Rhytam Biswas | Não compilado no Jarvis; o link Android do Mac continua no app |

## Dependências
| Projeto | Licença | Uso |
|---|---|---|
| [FluidAudio](https://github.com/FluidInference/FluidAudio) | Apache-2.0 | Ditado e transcrição offline (Parakeet). Os modelos são baixados só quando você pede |
| [simple-icons](https://simpleicons.org) 16.41.0 | CC0-1.0 ([licença](../../fork/branding/SIMPLE-ICONS-LICENSE.md)) | SVG das marcas em `JarvisResources/Assets.xcassets/Brand` e cores em `BrandColors.generated.swift` |
| [XcodeGen](https://github.com/yonaskolb/XcodeGen) | MIT | Gera o projeto Xcode (ferramenta de build, não vai no app) |

## Marcas de terceiros
Claude, Claude Code, Anthropic, ChatGPT, Codex, OpenAI, Gemini, Cursor, GitHub, Copilot, Spotify, Apple Music, Obsidian, Vercel, Notion, Stripe, n8n, Cal.com, Resend, Telegram, WhatsApp e as demais são marcas dos respectivos donos. O Jarvis mostra cada uma só para identificar o serviço correspondente, num app de uso pessoal, sem sugerir afiliação. Quando o app está instalado, o ícone vem do próprio app (`NSWorkspace`). A OpenAI (ChatGPT, Codex) não está no simple-icons: sem o app instalado, o Jarvis usa um SF Symbol ou o arquivo que você colocar em `~/Library/Application Support/Jarvis/Icons/`.

## Repositórios de referência (`referencias/`, submódulos)
| Projeto | Licença | Como foi usado |
|---|---|---|
| [Atoll](https://github.com/Ebullioscopic/Atoll) | GPLv3 | Só inspiração visual e de comportamento: faixas de animação (≈0,2–0,35 s), coleta de dados só com o painel aberto. **Nenhum código copiado** |
| [code-island](https://github.com/rifqiakrm/code-island) | GPLv3 | Ideias consideradas: perfis do Claude, plano em markdown, hook compilado. **Nenhum código copiado** |
| [vorssaint-utils](https://github.com/vorssaint/vorssaint-utils) | GPLv3+ | Ideia de hub de módulos que não carrega o que está desligado. **Nenhum código copiado** |
| [NotchNotify](https://github.com/jakobkollerup/NotchNotify) | MIT © jakobkollerup, chessper53 | Referência para um futuro módulo de notificações do sistema. Se o código for usado, o aviso MIT entra aqui |

## Assets criados para o Jarvis
- Ícone do app e ícone de menu: `fork/branding/make-icons.py` (desenho original).
- 29 sons de interface: `fork/branding/make-sounds.py` (síntese original, sem amostras de terceiros).
