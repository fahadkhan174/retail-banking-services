# AGENTS.md
- Run tasks only through `./dev.ps1 <task>`. New automation = `scripts/<task>.ps1` (PowerShell 7 only).
- Contract first: never edit generated code; change `/specs` and regenerate.
- Migrations are immutable once merged; add a new version.
- Tests first. Definition of Done: tests pass, `./dev.ps1 verify` green, specs and docs updated.
- Full rules: prompt.md §9. Course: lessons/README.md.
- Format code with `./dev.ps1 format` (Spotless fails the build on unformatted code).
- Never delete `.gitattributes`: it keeps line endings the same on every machine.
