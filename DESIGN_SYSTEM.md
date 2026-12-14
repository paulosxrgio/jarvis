# Design system do Jarvis

O objetivo é que o Jarvis pareça parte do macOS: tipografia do sistema, SF Symbols, cores semânticas, movimento contido. A inteligência vem do Coucou; o refinamento visual se inspira no Atoll (só como referência, sem código GPL).

Código: `NotchBuddy/Sources/Jarvis/Design/`. Nenhuma view do Jarvis usa valores soltos: tudo vem daqui.

## Princípios
1. **Discreto em repouso, rico ao abrir.** A ilha compacta mostra só o que importa, e nada se move enquanto você não interage.
2. **Estados reais.** Cores e rótulos refletem o que o agente informou. Sem porcentagem quando ela não existe.
3. **Aprovação em primeiro lugar.** Laranja do sistema, sempre visível na ilha compacta, nunca aprovada sem clique.
4. **Nativo.** SF Pro, SF Symbols, `Form` agrupado nos Ajustes, cor de destaque do sistema, modo claro e escuro, "Reduzir movimento" e "Reduzir transparência" respeitados.
5. **Marcas são das marcas.** Agentes, apps e serviços aparecem com o ícone oficial (`BrandIcon`), nunca com um símbolo genérico quando o oficial existe.

## Tokens (`JarvisTokens.swift`)

### Espaçamento, grade de 4 pt (`JarvisSpacing`)
| Token | pt | Uso |
|---|---|---|
| `xxs` | 2 | entre ícone e selo |
| `xs` | 4 | dentro de chips, entre linhas de texto |
| `s` | 8 | entre elementos de uma linha |
| `m` | 12 | margens internas de cartões, entre cartões |
| `l` | 16 | margens laterais de seções |
| `xl` | 24 | entre seções de página |
| `xxl` | 32 | respiros de página |

### Raios (`JarvisRadius`), sempre `.continuous`
| Token | pt | Uso |
|---|---|---|
| `control` | 8 | botões, linhas com hover, blocos de código |
| `card` | 12 | cartões dentro da ilha |
| `large` | 16 | grupos de Ajustes, popovers |
| `iconRatio` | 0,225 × lado | squircle de ícones (proporção do macOS) |
| Ilha | 14 compacta / 22 aberta | definido pelo Coucou (`IslandConst`) |

### Tipografia (`JarvisFont`), SF Pro via `.system`
| Token | Tamanho / peso | Uso |
|---|---|---|
| `title` | 13 semibold | título de seção, nome da música |
| `body` / `bodyEmphasized` | 12 regular / medium | linhas, botões |
| `caption` | 11 regular | projeto, artista, status |
| `micro` | 9 semibold | contadores, selos |
| `time` | 10 medium, dígitos tabulares | tempos e durações |
| `code` | 11 SF Mono | comandos em aprovações |
| `figure` | 20 semibold rounded | números grandes |

### Movimento (`JarvisMotion`)
| Token | Curva | Uso |
|---|---|---|
| `standard` | `.smooth(0,25 s)` | mudança de seção e de estado |
| `quick` | `.smooth(0,16 s)` | pressão de botão, barras |
| `spring` | resposta 0,32, amortecimento 0,86 | elementos que se deslocam |
| `hover` | ease-out 0,12 s | realces de hover |

Com "Reduzir movimento" ligado, `JarvisMotion.standard(reduceMotion:)` devolve `nil` e o equalizador fica parado. A ilha abre e fecha com as curvas do Coucou (mola 0,5 / 0,72 ao abrir, 0,34 s ao fechar).

### Cores
**Ilha** (sempre sobre preto, `JarvisIslandColor`):
| Token | Valor |
|---|---|
| `background` | preto |
| `surface` / `surfaceHover` / `surfaceSelected` | branco a 6 %, 10 % e 14 % |
| `separator` / `hairline` | branco a 8 % e 12 % |
| `textPrimary` / `textSecondary` / `textTertiary` | branco a 95 %, 62 % e 38 % |

**Status** (`JarvisStatusColor`, paleta do sistema no modo escuro):
| Estado | Cor |
|---|---|
| Executando | azul `#0A84FF` |
| Pensando | roxo `#BF5AF2` |
| Aguardando aprovação ou resposta, limite atingido | laranja `#FF9F0A` |
| Concluído, música | verde `#30D158` |
| Erro | vermelho `#FF453A` |
| Inativo, aberto | cinza `#8E8E93` |

**Janela:** cores dinâmicas do sistema e `controlAccentColor` (a cor de destaque escolhida no macOS) no lugar do laranja do Coucou.

### Ícones (`JarvisIconSize`)
`compact` 14 · `row` 22 · `card` 32 · `standIn` 44. Tile de marca = 80,5 % do quadro (a área útil de um ícone de app no macOS), glifo = 56 % do tile, em branco.

## Componentes (`JarvisComponents.swift`, `BrandIcon.swift`)
| Componente | Para quê |
|---|---|
| `BrandIcon(brand:size:)` | ícone oficial: arquivo seu em `~/Library/Application Support/Jarvis/Icons/<id>.png\|pdf\|svg`, depois o app instalado (`NSWorkspace`), depois a marca embarcada e, por último, um SF Symbol |
| `AgentIcon(agent:host:size:)` | agente com o editor ou terminal como selo (Claude Code + VS Code) |
| `AgentIconStack(brands:size:maxVisible:)` | agentes sobrepostos com "+N" (ilha compacta) |
| `JarvisAgentStatus` | estado real do agente: rótulo, cor e símbolo |
| `JarvisStatusDot`, `JarvisStatusLabel` | ponto estático (sem pulsar) e ponto + rótulo |
| `JarvisIconButton` | botão SF Symbol, alvo de 26 pt, hover, tooltip e acessibilidade |
| `JarvisActionButton` | Permitir (primário) / Negar (destrutivo) / secundário |
| `JarvisCard`, `JarvisSectionLabel`, `JarvisEmptyState`, `JarvisBadge` | contêineres e rótulos |
| `JarvisScrubber` | barra de progresso arrastável (fina em repouso, mais grossa no hover) |
| `JarvisUsageBar` | limites de plano, só com dados reais |
| `JarvisAppMark` | ícone e nome do app na janela |
| `JarvisFormat` | relógio (3:07), tempo relativo em pt-BR, duração (4 min) |

## SF Symbols das ações
| Ação | Símbolo |
|---|---|
| Notificações | `bell` / `bell.fill` |
| Ajustes | `gearshape` |
| Permissões | `shield.lefthalf.filled` (família `shield`) |
| Microfone | `mic` |
| Reproduzir / Pausar | `play.fill` / `pause.fill` |
| Próxima / Anterior | `forward.fill` / `backward.fill` |
| Fixar | `pin` / `pin.fill` |
| Fechar | `xmark` |
| Seções | `square.grid.2x2`, `music.note`, `sparkles`, `bell` |

Todos existem no macOS 11–13, abaixo do mínimo do projeto (macOS 15). `scripts/test-jarvis-symbols.py` falha se aparecer um símbolo sem versão registrada.

## Ilha
- **Compacta:** à esquerda, até 3 agentes sobrepostos (+N) e um ponto de atividade; à direita, a música (barras paradas, verdes quando toca), as notificações não lidas (sino com ponto) e a aprovação pendente (escudo laranja com contagem, sempre visível). Em telas sem notch, o centro mostra uma linha curta (projeto ativo ou música). Cada elemento pode ser desligado em Ajustes → Dynamic Island.
- **Expandida:**
  - Cabeçalho: seções (Visão geral, Música, Agentes, Notificações) como cápsulas, com rótulo só na selecionada. Depois, chat e nova sessão. À direita: status, fixar, ajustes e fechar.
  - Conteúdo: 98 pt de altura, cartões de raio 12.
- **Comportamento:** abre 120 ms depois que o ponteiro para sobre a ilha e fecha 400 ms depois que ele sai (os dois tempos são configuráveis). Fixar com o botão ou ⌘P; Esc fecha. Menus e popovers mantêm a ilha aberta. Ela nunca rouba o foco.
- **Sem personagem:** o Mochi não existe no Jarvis. Nas telas herdadas, o ícone do agente em foco ocupa o lugar dele. No modo canto, o quadrado mostra os agentes, a aprovação pendente e as não lidas.
- **Mission Control:** a ilha e os painéis somem (`.transient`) e voltam ao fechar. Enquanto isso, nenhum hover é processado.
- **Por monitor:** visível, posição horizontal, largura, altura e escala (Ajustes → Monitores).

## Ícone do app
Squircle grafite (gradiente vertical muito leve), uma cápsula preta com contorno fino (a ilha) e um ponto verde de atividade. É gerado por `fork/branding/make-icons.py`. O ícone de menu é a mesma cápsula como imagem template.
