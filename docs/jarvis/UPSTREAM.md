# Trazer melhorias do Coucou (upstream)

O Coucou muda muito: cerca de 12 commits por dia em dezembro de 2026. O Jarvis foi montado para que um merge semanal seja rotina.

## Como o fork reduz conflitos
- O código novo fica em pastas que o Coucou não tem (`Sources/Jarvis`, `JarvisResources`, `fork`, `scripts/jarvis`).
- Arquivos que o Coucou muda com frequência nunca são editados:
  - `project.yml`: a especificação do Jarvis é gerada a partir dele;
  - `Localizable.xcstrings`: o catálogo pt-BR é gerado a partir dele;
  - assets e sons: o Jarvis usa os próprios.
- As mudanças nos arquivos do Coucou são pequenas, marcadas com `FORK` e listadas em `fork/PATCHES.md`.
- Pastas fora do escopo (`windows/`, `android/`, `cloud/`, `relay/`, app de iPhone) ficam intactas. Apagá-las geraria conflito em todo merge.
- O README, o CLAUDE.md e o CHANGELOG da raiz são do Jarvis. O `.gitattributes` os marca com `merge=ours`, então o merge mantém a versão do Jarvis. As versões do Coucou ficam em `docs/upstream/` e são atualizadas por `fork/sync-upstream-docs.sh`.

## Rotina (semanal)
```bash
git config merge.ours.driver true      # uma vez por clone (README/CLAUDE/CHANGELOG da raiz são do Jarvis)
git fetch upstream
git switch -c sync/$(date +%Y-%m-%d)
git merge upstream/main
./fork/sync-upstream-docs.sh           # copia README/CLAUDE/CHANGELOG do Coucou para docs/upstream/
# resolva conflitos: em arquivos com FORK, mantenha o trecho do Jarvis e aceite o resto do upstream
./fork/list-patches.sh                 # atualiza a lista de arquivos alterados
python3 scripts/test-jarvis-l10n.py    # textos novos do Coucou já chegam em pt-BR? (regras de marca)
./scripts/jarvis/test.sh
./scripts/jarvis/build.sh
```

Depois:
- Se o Coucou criou textos novos sem pt-BR, o teste avisa (eles aparecem em inglês). Adicione as traduções em `fork/l10n/pt-BR.json`.
- Se um texto novo do Coucou citar "Coucou", "Mochi" ou "Botan" de um jeito que as regras não cubram, ajuste `fork/make-jarvis-catalog.py` ou sobrescreva o texto no `pt-BR.json`.
- Se o upstream mexeu em `HookServer`, `IslandRootView`, `IslandStateMachine`, `FlowHub` ou `SettingsView`, revise os trechos `FORK` desses arquivos.

Na primeira vez, o remoto precisa ser configurado:
```bash
git remote add upstream https://github.com/Louis-CFM/coucou.git
```

## Devolver ao Coucou
Melhorias genéricas podem virar pull requests para o Coucou e reduzir a divergência:
- traduções pt-BR que faltavam;
- constantes de identidade configuráveis, o que tornaria quase todo o `Brand.swift` desnecessário;
- atraso de abertura no hover.

Respeite a licença: o código é MIT, mas o nome e os assets do Coucou são do autor.
