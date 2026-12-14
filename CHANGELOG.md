# Changelog do Jarvis

As mudanças do Coucou (upstream) estão em [`docs/upstream/CHANGELOG.md`](docs/upstream/CHANGELOG.md).

## 0.1.0 — não lançada

### Estabilização (segunda etapa, ainda sem compilar no Mac)
- **Mission Control:** os painéis flutuantes usam `.transient` em vez de `.stationary`, então o sistema os esconde, eles não aparecem entre as miniaturas e não recebem cliques. Enquanto a ilha está oculta (estado de oclusão da janela, por evento), o hover é ignorado. Opção "Ocultar durante o Mission Control", ligada por padrão.
- **Sem Mochi:** o personagem foi removido da build, inclusive do modo canto, do onboarding, da janela e dos atalhos (`MochiRenderGate`). A opção de mascote deixou de existir.
- **Por monitor:** visível, posição horizontal e centralizar, largura, altura e escala nas telas sem notch. Aprovações aparecem mesmo numa tela oculta.
- Logos oficiais dos agentes na barra lateral dos Ajustes; o Claude Code nunca usa o símbolo de terminal.
- Verificado no código: nada usa a assinatura do Claude em segundo plano sem pedido explícito (veja `docs/jarvis/TESTES.md`).

Primeira versão do Jarvis, sobre o Coucou 0.10.0 (commit `da154ac`). **Ainda não compilada num Mac** (veja `docs/jarvis/TESTES.md`).

### Identidade e independência
- Bundle id `io.github.paulosxrgio.Jarvis`, dados em `~/Library/Application Support/Jarvis`, hook `jarvis-hook`, serviço de Keychain próprio, filas e logs com o prefixo do Jarvis (`Brand.swift`).
- O Jarvis reconhece só os próprios hooks: nunca adota nem remove os do Coucou. Os plugins do OpenCode, Amp, Hermes e Copilot têm arquivos próprios (`jarvis.*`).
- Desligados: o atualizador do Coucou, o Coucou Cloud, Planos, Botan, a galeria da comunidade, a página de contribuidores e o link com iPhone (CloudKit e relay do autor).
- Ícone, ícone de menu e 29 sons originais, gerados por script. `check-bundle.py` impede que um asset protegido do Coucou entre no app.
- Build próprio (`scripts/jarvis/`) gerado a partir do `project.yml` do Coucou, sem editá-lo.

### Português do Brasil
- O catálogo do Jarvis é gerado no build, só em pt-BR: as traduções que faltavam, os textos reescritos e as regras de marca (Coucou → Jarvis, Mochis → assistentes, notch → ilha, Flow → Ditado). As outras línguas saem do app.
- Prompts de IA respondem em português como Jarvis. A voz responde em pt-BR e acorda com "Ei, Jarvis".
- Mensagens de erro do instalador de hooks em pt-BR. Removidos os textos fixos em francês e inglês.

### Design
- Design system (`DESIGN_SYSTEM.md`): tokens, componentes, cores semânticas, SF Pro e SF Symbols.
- `BrandIcon`: ícones oficiais pelo `NSWorkspace`, pelas marcas do simple-icons (CC0) ou por arquivos seus. Separa agente, editor e provedor (o Claude Code não aparece mais como VS Code).
- Cor de destaque do sistema na janela. Mascote opcional, desligado por padrão.

### Dynamic Island
- Hover: abre em 120 ms e fecha 400 ms depois que o ponteiro sai, sem abrir em passagens rápidas. Fixar com botão ou ⌘P. Menus e popovers mantêm a ilha aberta. Tudo na máquina de estados existente, sem timers concorrentes.
- Compacta: agentes agrupados (+N), atividade, música, notificações e aprovação sempre visível.
- Expandida: Visão geral, Música, Agentes e Notificações. O cartão de aprovação mostra logo, projeto, ferramenta e comando.
- Spotify: capa, progresso arrastável, tempos, controles e volume; instruções quando a automação está negada.
- Registro local de notificações (200 itens), com não lidas e agrupado por projeto.

### Ajustes
- Doze categorias: Geral, Aparência, Dynamic Island, Monitores, Agentes de IA, Música, Notificações, Voz, Memória, Integrações, Atalhos e Privacidade.
- Páginas nativas novas: mascote, tempos de hover, elementos da ilha compacta, tela e posição (com a lista de monitores, escala, notch e ultrawide), players e notificações.

### Testes
- Novos: identidade dos hooks, comportamento do hover, palavra de ativação, regras de notificação, catálogo pt-BR e SF Symbols. Os testes do Coucou continuam passando no que dá para rodar em Linux.
