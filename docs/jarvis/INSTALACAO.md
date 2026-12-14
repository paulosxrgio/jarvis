# Compilar e instalar o Jarvis no Mac mini

## 1. Requisitos (uma vez)
- macOS 15 ou mais recente, Apple Silicon (o Jarvis é compilado só para arm64).
- **Xcode 26 ou mais recente** (o código usa Liquid Glass, `glassEffect`, com verificação de disponibilidade). Abra o Xcode uma vez para instalar os componentes.
- Command Line Tools: `xcode-select --install`. Elas também trazem o `python3`, que o hook dos agentes usa.
- XcodeGen:
  ```bash
  brew install xcodegen
  ```
- Opcional, para a memória e os assistentes: Node 20+ e `npm install -g coucou-brain`.

## 2. Baixar o código
```bash
git clone --recurse-submodules https://github.com/paulosxrgio/jarvis.git
cd jarvis
git checkout claude/vibrant-ramanujan-ow594z   # enquanto o trabalho estiver nesta branch
```

## 3. Assinatura (recomendado)
Para o macOS manter as permissões (Acessibilidade, Microfone, Automação) de um build para outro, assine com o seu time:

1. No Xcode → Settings → Accounts, entre com sua Apple Account (a gratuita basta) e anote o **Team ID**.
2. Crie `fork/local.env` (fica fora do git):
   ```bash
   echo 'JARVIS_TEAM_ID=SEU_TEAM_ID' > fork/local.env
   ```

Sem isso, o app é assinado ad hoc e funciona, mas o macOS pode pedir as permissões de novo a cada build.

## 4. Compilar e instalar
```bash
./scripts/jarvis/install.sh
```
O script:
- gera `NotchBuddy/jarvis.json` (especificação XcodeGen do Jarvis) e o catálogo pt-BR;
- compila em Release;
- confere que nenhum asset do Coucou entrou no pacote;
- instala em `/Applications/Jarvis.app` e abre o app.

O Coucou, se estiver instalado, **não é tocado**: outro bundle id, outros dados, outros hooks.

Só compilar, sem instalar:
```bash
./scripts/jarvis/build.sh
```

Para depurar, o projeto fica em `NotchBuddy/Jarvis.xcodeproj` depois do build. Abra no Xcode e use o esquema **Jarvis**.

## 5. Primeiro uso
1. **Agentes:** Ajustes → Agentes de IA → Claude Code (e Codex). O Jarvis mostra o diff do `~/.claude/settings.json`, faz um backup datado (`settings.json.bak-…`) e só grava depois que você confirma.
2. **Música:** Ajustes → Música → ative o Spotify e/ou o Música. Na primeira vez, o macOS pede permissão de Automação.
3. **Monitores:** Ajustes → Monitores → escolha a tela. "Tela principal" funciona bem no Mac mini com monitor externo.
4. **Abrir com o Mac:** Ajustes → Geral → "Abrir ao iniciar o Mac" (usa o `SMAppService`).
5. **Ícones:** para trocar o ícone de algum serviço, coloque um arquivo em `~/Library/Application Support/Jarvis/Icons/<id>.png` (ids em `NotchBuddy/Sources/Jarvis/Design/BrandIcon.swift`, por exemplo `codex.png`, `chatgpt.png`).

## 6. Testes
```bash
./scripts/jarvis/test.sh
```

## 7. Desinstalar
```bash
./scripts/jarvis/uninstall.sh            # remove o app
./scripts/jarvis/uninstall.sh --hooks    # também tira os hooks do Jarvis (com backup e confirmação)
```
Os dados ficam em `~/Library/Application Support/Jarvis` até você apagá-los.

## Problemas comuns
| Sintoma | Causa provável | Solução |
|---|---|---|
| Sessões do Claude Code não aparecem | Sem Command Line Tools: o hook usa `python3` | `xcode-select --install` |
| Spotify sem controles | Automação negada | Ajustes do Sistema → Privacidade e Segurança → Automação → Jarvis → Spotify |
| Permissões pedidas a cada build | Assinatura ad hoc | Configure `JARVIS_TEAM_ID` (passo 3) |
| `xcodegen: command not found` | XcodeGen ausente | `brew install xcodegen` |
