# Roadmap do Jarvis

O diagnóstico inicial e o plano completo estão em [`docs/planejamento/DIAGNOSTICO_E_ROADMAP.md`](docs/planejamento/DIAGNOSTICO_E_ROADMAP.md). Este arquivo acompanha o estado.

Legenda: ✅ feito e verificado no que dá para verificar em Linux · 🟡 implementado, falta validar no Mac · ⏳ pendente

| Fase | Estado | Observação |
|---|---|---|
| 1. Auditoria de repositórios e licenças | ✅ | `docs/planejamento/` |
| 2. Clonagem, compilação e validação da base | 🟡 | Importada com histórico e testes de lógica rodados em Linux; **compilar no Mac** e preencher `docs/jarvis/TESTES.md` |
| 3. Identidade e configuração independente | 🟡 | Bundle id, dados, hooks, Keychain, atualizador e serviços do autor; ícone e sons próprios |
| 4. Tradução para pt-BR | 🟡 | Catálogo 100 % pt-BR, prompts, voz e erros; revisar na interface real |
| 5. Refinamento visual e design system | 🟡 | `DESIGN_SYSTEM.md`, `BrandIcon`, ilha e Ajustes; ajustes finos depois das capturas |
| 6. Dynamic Island e monitores externos | 🟡 | Hover 120/400 ms, compacta e expandida, página Monitores |
| 7. Integrações e notificações | 🟡 | Spotify refinado, registro de notificações |
| 8. Funcionalidades adicionais | ⏳ | Ver abaixo |
| 9. Desempenho e segurança | ⏳ | Medir com o Instruments no Mac |
| 10. Testes finais, empacotamento e instalação | 🟡 | Scripts prontos; falta o primeiro build real |

## Próximos passos (em ordem)
1. **Primeiro build no Mac mini.** Rodar `./scripts/jarvis/build.sh`, corrigir eventuais erros de compilação (o código não passou pelo compilador da Apple) e rodar `./scripts/jarvis/test.sh`.
2. **Validação funcional** pela lista de `docs/jarvis/TESTES.md`, com capturas da ilha compacta e expandida em cada seção.
3. **Ajuste visual** a partir das capturas: espaçamentos, tamanho da barra sem notch, legibilidade no ultrawide.
4. **Hook sem Python:** trocar o `nb-hook.py` por um binário Swift (o macOS não traz `python3` sem as Command Line Tools).
5. ✅ (código) Mochi removido da build, inclusive no modo canto. Telas que eram desenhadas em volta dele (onboarding, quarto) ficaram com espaços vazios: redesenhar.
6. ✅ (código) Ocultar no Mission Control, com opção nos Ajustes. Validar no Mac: teclado, gesto do trackpad, troca de mesas e tela cheia.
7. ✅ (código) Perfis por monitor: visibilidade, posição, largura, altura e escala. Validar no ultrawide.
8. **Voz em pt-BR offline:** o analisador local de intenções (`IntentParser`, `VoiceQuery`) entende só francês e inglês. Com a chave da Anthropic, o Claude já responde em português.

## Funcionalidades adicionais (fase 8)
| Item | Estado | Plano |
|---|---|---|
| Gerenciamento individual de widgets | 🟡 | Elementos da ilha compacta e pílulas por categoria; falta um hub de módulos que não carrega o que está desligado |
| Controle de quais notificações aparecem | 🟡 | Indicador e lista; falta filtro por tipo e por agente |
| Central de notificações e histórico pesquisável | 🟡 | Histórico local agrupado por projeto; falta busca. Notificações de outros apps: módulo opcional via Acessibilidade (base: NotchNotify, MIT) |
| Painel centralizado dos agentes | 🟡 | Seção Agentes; ampliar na janela |
| Atalhos personalizáveis | ✅ (Coucou) | Estender aos novos painéis |
| Modos Trabalho / Foco / Descanso | ⏳ | Evoluir o Pomodoro com perfis e filtro de Foco do macOS |
| CPU, GPU, RAM e armazenamento | ⏳ | IOKit público, coleta só com o painel visível |
| Obsidian | ⏳ | Apontar a memória (`coucou-brain`) e as notas de reunião para o cofre |
