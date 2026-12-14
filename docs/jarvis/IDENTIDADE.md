# Identidade do Jarvis e convivência com o Coucou

| Item | Coucou | Jarvis |
|---|---|---|
| Bundle id | `fr.louisraille.NotchBuddy` | `io.github.paulosxrgio.Jarvis` |
| Pasta de dados | `~/Library/Application Support/NotchBuddy` (e `…/Coucou`) | `~/Library/Application Support/Jarvis` |
| Socket | `…/NotchBuddy/nb.sock` | `…/Jarvis/nb.sock` (variável `JARVIS_SOCKET`) |
| Hook nos agentes | `…/NotchBuddy/nb-hook` | `…/Jarvis/jarvis-hook` |
| Reconhece como seu | comandos com `nb-hook`, `coucou`, `NotchBuddy` | só comandos com `jarvis-hook` |
| Plugins | `opencode/plugins/coucou.js`, `amp/plugins/coucou.ts`, `hermes/plugins/coucou`, `copilot/hooks/coucou.json` | os mesmos caminhos com `jarvis` |
| Keychain | serviço `fr.louisraille.NotchBuddy` | serviço `io.github.paulosxrgio.Jarvis` |
| Esquema de URL | `coucou://` | `jarvis://` |
| Atualizações | GitHub do Coucou | nenhuma automática (desligada) |

Tudo vem de `NotchBuddy/Sources/Jarvis/Brand.swift`. Os dois apps podem ficar instalados e abertos ao mesmo tempo: cada um recebe só os próprios hooks. Desinstalar um não remove os hooks do outro (`tests/ClaudeHookDetectionTests.swift` e `fork/remove-jarvis-hooks.py`).

**Atenção:** se os dois estiverem com os hooks ativos, o Claude Code chama os dois a cada evento, e os pedidos de permissão chegam às duas ilhas. Como o Claude Code combina duas respostas a um mesmo pedido não foi verificado. No uso diário, deixe os hooks ativos só no Jarvis.

## Desligado no Jarvis (`JarvisFeatures`)
- Atualizador do Coucou (`MacUpdater`): baixaria o Coucou por cima do Jarvis.
- Coucou Cloud, Planos, Botan, galeria de Mochis da comunidade, página de contribuidores.
- Link com iPhone: a build do Jarvis não compila `PHONE_LINK`. Ele depende do container iCloud e do relay de push do autor.
- Seletor de idioma: só pt-BR.
