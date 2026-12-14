# Jarvis — instruções para agentes (Codex e outros)

As regras completas estão em [`CLAUDE.md`](CLAUDE.md) e valem para qualquer agente. O essencial:

1. **Fork fino do Coucou.** O código novo vai em `NotchBuddy/Sources/Jarvis/`. Nos arquivos do Coucou, só mudanças mínimas, marcadas com `FORK` e guardadas por `#if JARVIS` quando mudam comportamento. Rode `fork/list-patches.sh` depois.
2. **Português do Brasil.** Textos novos com `String(localized: "jarvis.…")` e tradução em `fork/l10n/pt-BR.json`. O catálogo do Coucou nunca é editado.
3. **Identidade.** Tudo vem de `Brand` (bundle id, pasta de dados, hook `jarvis-hook`, Keychain). Nunca toque em hooks, sockets ou preferências do Coucou.
4. **Segurança.** Nenhuma aprovação automática. Backup, diff e confirmação antes de alterar arquivos de outros agentes. Segredos só no Keychain. Sem telemetria.
5. **Assets e licenças.** Nada do Coucou protegido (nome, Mochi, ícone, sons). Nada de código copiado de projetos GPL (Atoll, code-island, vorssaint-utils).
6. **Design.** Tokens e componentes de `DESIGN_SYSTEM.md`, SF Symbols registrados em `scripts/test-jarvis-symbols.py` e `BrandIcon` para marcas.
7. **Antes de concluir:** rode `./scripts/jarvis/test.sh`. No Mac, compile também com `./scripts/jarvis/build.sh`.

Os scripts de build e release do Coucou (`scripts/dev-install.sh`, `scripts/release.sh`) não servem para o Jarvis.
