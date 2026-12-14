# Testes e validação

## O que foi verificado (ambiente Linux, 14/12/2026)
O desenvolvimento desta etapa aconteceu num contêiner Linux, sem Xcode. **O app não foi compilado com o SDK da Apple, nem aberto, nem capturado em tela.** O que deu para verificar:

| Verificação | Ferramenta | Resultado |
|---|---|---|
| Sintaxe de todos os arquivos Swift alterados ou novos | `swiftc -parse` (Swift 6.1, Linux) | ✅ sem erros |
| Tipos dos arquivos só-Foundation do Jarvis (`Brand`, `JarvisFeatures`, `JarvisNotificationCore`…) | `swiftc -typecheck` | ✅ |
| Testes do Coucou que compilam em Linux | `scripts/test-*.sh` | ✅ 52 passaram, os mesmos da linha de base antes das mudanças |
| Testes novos do Jarvis | `test-jarvis-island-hover.sh` (7 casos), `test-jarvis-wake.sh` (10), `test-jarvis-notifications.sh` (6), `test-claude-hooks.sh` (11, adaptado) | ✅ |
| Catálogo pt-BR (2.216 chaves, sem marcas do Coucou, argumentos de formatação, chaves usadas no código) | `scripts/test-jarvis-l10n.py` | ✅ |
| SF Symbols × macOS 15 (48 símbolos) | `scripts/test-jarvis-symbols.py` | ✅ (tabela de versões mantida à mão) |
| Catálogo do Coucou (zh-Hant, plurais, argumentos; chaves `jarvis.*` ficam com o teste do Jarvis) | `scripts/test-localization.py` | ✅ |
| Sintaxe de todo o código Swift do projeto (369 arquivos) | `swiftc -parse` | ✅ |
| Geração do projeto Xcode do Jarvis | XcodeGen 2.44.1 compilado em Linux | ✅ alvo `Jarvis`, bundle id, assinatura, `JARVIS`, recursos próprios |
| Perfis por monitor (limites, centralização, ultrawide, segunda tela, geometria) | `test-jarvis-displays.sh` (9 casos) | ✅ |
| Remoção dos hooks do Jarvis sem tocar nos do Coucou | `fork/remove-jarvis-hooks.py` em arquivo de exemplo | ✅ |

**Não rodam em Linux** (dependem de AppKit, CryptoKit, CoreGraphics ou `URLRequest`, ou falham porque o contêiner roda como root). Falham igualmente antes e depois das mudanças:
`test-android-link`, `test-chat-parsing`, `test-claude-host`, `test-codex-auto-review`, `test-desktop-mochi`, `test-memory-settings`, `test-shortcuts`, `test-wardrobe`, `test-whats-new-mac`.

## O que validar no Mac mini (primeira execução)
Marque cada item e guarde uma captura (⌘⇧4) em `docs/jarvis/capturas/`.

### Build
- [ ] `./scripts/jarvis/build.sh` compila sem erros (registre aqui os erros, se houver)
- [ ] `./scripts/jarvis/test.sh` passa inteiro
- [ ] `fork/check-bundle.py` passa (roda no build)

### Ilha
- [ ] Compacta: ícones dos agentes ativos, +N com 4 ou mais, ponto de atividade
- [ ] Compacta: música (barras verdes), sino com não lidas, escudo laranja com aprovação pendente
- [ ] Hover: abre em ~120 ms, passagem rápida não abre, fecha ~400 ms depois de sair, volta a tempo e não fecha
- [ ] Fixar (botão e ⌘P) mantém aberta; desafixar com o ponteiro fora fecha
- [ ] Esc fecha; menu ou popover aberto não fecha a ilha; o app em uso não perde o foco
- [ ] Notificação de conclusão abre e recolhe sozinha
- [ ] Expandida: Visão geral, Música, Agentes, Notificações (capturas de cada uma)
- [ ] Monitor sem notch, ultrawide, duas telas, "Seguir o ponteiro", conectar e desconectar o monitor

### Mission Control e mesas
- [ ] Mission Control pelo teclado (F3 ou ⌃↑): a ilha some, não aparece entre as miniaturas e volta ao fechar
- [ ] Mission Control pelo gesto do trackpad (quatro dedos para cima): idem, sem cintilar
- [ ] Com o Mission Control aberto, passar o ponteiro no alto da tela não abre a ilha; um pedido de permissão que chega nesse momento aparece depois de fechar
- [ ] Trocar de mesa (⌃← / ⌃→) e app em tela cheia: a ilha continua em todas as mesas
- [ ] Opção desligada: comportamento antigo (a ilha fica visível no Mission Control)
- [ ] Ajustes → Monitores: largura, altura, escala, posição e "Mostrar a ilha nesta tela" no ultrawide; suspensão, retorno e desconexão do monitor

### Agentes
- [ ] Claude Code no terminal: ícone do Claude Code (não do VS Code) com o selo do terminal, projeto, status e tempo
- [ ] Codex: sessão e permissão (Permitir e Negar)
- [ ] Claude Code: Permitir, Negar, Sempre permitir; plano (ExitPlanMode); pergunta (AskUserQuestion)
- [ ] ChatGPT aberto sem sessão aparece como "Aberto", nunca como "Executando"
- [ ] Limites do plano aparecem só com dados reais

### Música
- [ ] Spotify: capa, título, artista, tempos, arrastar o progresso, controles, volume
- [ ] Música (Apple Music): título, artista e controles
- [ ] Automação negada: instruções em pt-BR e botão para os Ajustes

### Sem Mochi
- [ ] Nenhuma tela mostra o personagem: ilha, modo canto, janela, onboarding, resumo semanal; ⌃⌥D e ⌃⌥G não fazem nada

### Identidade e segurança
- [ ] Coucou e Jarvis instalados juntos: cada um em sua pasta, hooks distintos
- [ ] Instalar hooks: diff mostrado, backup `settings.json.bak-…` criado, nada gravado sem confirmar
- [ ] Nenhuma conexão com domínios do autor do Coucou (Little Snitch ou `nettop`)
- [ ] Interface inteira em pt-BR, inclusive com o Mac em inglês

### Desempenho (Instruments / Monitor de Atividade)
- [ ] CPU com a ilha compacta e nada tocando: < 0,5 %
- [ ] Memória em repouso (sem o modelo do Parakeet carregado): anotar
- [ ] Abrir com o Mac (`SMAppService`) depois de reiniciar

## Uso da assinatura do Claude (verificado no código)
- O app do Mac não roda `brain ingest` nem `claude -p` sozinho. O commit do Coucou incluído na base (#1358) já impede que o resumo da memória em segundo plano gaste o limite sem pedir.
- O `CLIRelay` só usa a CLI do Claude quando você conversa no chat com a opção "usar minha assinatura" ligada (desligada por padrão).
- O `InstructionRunner` pertence ao link com iPhone, que não é compilado no Jarvis.
- Os assistentes agendados só rodam se você os ativar no `coucou-brain`.
