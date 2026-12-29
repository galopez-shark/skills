# Shared sources

One source for what several skills carry. Edit the file here, never the copy inside a skill, then run:

```bash
scripts/sync-shared.py           # write the copies
scripts/sync-shared.py --check   # fail if a copy differs from its source
```

Each skill keeps a full copy because it is installed as its own folder and must work alone: a guard or
a rule behind a missing path would be skipped without a warning.

| Source | Copied into |
|---|---|
| `pr-publish-guard.sh` | `hooks/` of every skill that has one |
| `question-protocol.md` | `/novo-legacy-migration-context`, `/migrate`, `/build` |
| `completion-checklist.md` | the same three |
| `go-bricks-latest.sh` | `go-dev-technical`, construction rules (`phase-planning.md`) |
| `sql-builder.md` | `go-dev-technical` (check 1b.1), construction rules (`data-access-patterns.md`) |
| `evidence-sweep.sh` | `go-dev-technical` (Step 0.7), construction rules (`phase-execution.md`) |

A copy sits between `shared:begin <file>` and `shared:end <file>` marker lines (an HTML comment in
Markdown, a `#` comment inside a shell block). To share something new, add the file here, put an
empty pair of markers where it belongs and run the script.

Rules that one skill can read from another at run time do not go here: they live in
`build/novo-go-construction-rules/references/`.
