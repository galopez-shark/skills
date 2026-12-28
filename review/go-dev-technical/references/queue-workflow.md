# Subcommand: `/go-dev-technical queue [repo|all]` (alias `pendientes`)

> Loaded on demand from `SKILL.md`. Everything here is binding exactly as if it were inline.

Finds the PRs that are waiting for **my** review, tells **new** reviews from **re-reviews**, picks at
most **2**, decides **`quick` or `full`** for each from the PR itself, and launches
`/go-dev-technical review` on them after one confirmation. It never posts to GitHub: the review
reports stay local and the user submits any review.

Scope: the current repo by default; `all` = every repo where the user is asked to review;
`<org>/<repo>` = that repo. Read-only until the user confirms the launch.

## Workflow

1. **Who am I.** `gh api user --jq .login` → `ME`. If `gh` cannot authenticate, say so (a bad
   `GITHUB_TOKEN` needs `env -u GITHUB_TOKEN gh …`) and stop; never guess.
2. **Candidates.** Open PRs where review is requested from me or where I already left a review:
   ```bash
   gh pr list --repo <repo> --state open --search "review-requested:@me" --json number,url
   gh pr list --repo <repo> --state open --search "reviewed-by:@me"      --json number,url
   ```
   (`all` → `gh search prs --state open --review-requested=@me` and `--reviewed-by=@me`.) Merge the two
   lists without duplicates.
3. **Read each candidate once** (one call per PR, read-only):
   ```bash
   gh pr view <N> --repo <repo> --json number,title,url,isDraft,author,headRefOid,updatedAt,additions,deletions,files,reviewRequests,reviews,reviewDecision
   ```
4. **Classify** — with the evidence, never by feel:
   | Situation | Type |
   |---|---|
   | `isDraft: true` | skip (`borrador`) |
   | author is `ME` | skip (`es mío`; offer `/go-dev-technical pr-fix <PR>` instead) |
   | I have **no** review on it | **Nuevo** |
   | My last review's commit (`reviews[].commit.oid`) differs from `headRefOid` — the author pushed after my review | **Re-review** |
   | Same commit, but I am in `reviewRequests` again (re-requested) | **Re-review** |
   | My last review is `APPROVED` and the head did not change | skip (`ya aprobado`) |
   | My last review is on the current head and I was not re-requested | skip (`sin novedades`) |
   A PR whose data cannot be read is listed as `n/d` with the reason, never classified by guess.
5. **Decide the level** for each PR (printed with its reason; the user may override):
   - **Re-review → `full`, always.** Closing the loop needs check 18c (did the fix really address each
     comment) and only a full review can `APPROVE`.
   - **Nuevo → `quick` only when every changed file is documentation** (`*.md`, `docs/**`) **and**
     additions + deletions ≤ 400. Anything else (any `.go`, `.sql`, `go.mod`, `*.yml`/config, scripts, CI)
     → `full`.
   - Say for every `quick` PR: "no puede aprobar; si quieres aprobar, lo corro en `full`".
   - The review itself still elevates a `quick` to `full` when its own triage finds risk (money path, `Raw`
     SQL, PCI, bus, >400 lines); that is not decided here.
6. **Pick at most 2.** Order: all **Re-review** first (oldest `updatedAt` first — an author is waiting),
   then **Nuevo** (oldest first). Take the first 2; list the rest as `en cola` with their position.
7. **Show the plan and ask once** (Markdown table, not in a code fence):

   | # | Repo | PR | Autor | Tipo | Nivel | Razón | Tamaño |
   |---|---|---|---|---|---|---|---|

   then `En cola:` (PR, type, why it did not fit) and `Omitidos:` (PR, reason). If there is nothing to
   review, say so and stop. Ask: "¿Lanzo estas N? (puedes cambiar el nivel de alguna)". Wait.
8. **Launch** one sub-agent per PR (2 at most, concurrently, fresh context each). Brief:
   - "Run `/go-dev-technical review <URL> <quick|full>` following the skill literally, including its
     checklist. Do NOT post, comment, approve, request changes or push anything on GitHub; the report stays in
     the local file."
   - "Return only: PR, level used (and whether it was elevated), mode, verdict, recommended `Acción en
     GitHub`, number of ⛔/blockers, SHOULD-FIX and NITs, and the report file path. Under 120 words."
   A sub-agent that fails → that PR is `n/d` with the reason; do not retry silently.
9. **Summary** — a Markdown table with those fields plus the `code "<path>"` command of each report, and
   what remains `en cola`. The user decides what to submit on GitHub; offer nothing automatic.

## Rules

- **Maximum 2 PRs per run**, always. The rest wait for the next `queue`.
- **Read-only discovery.** Nothing is written anywhere until the user confirms step 7, and even then the
  only effects are local files; no review, comment, approval or push on GitHub.
- A PR is never reviewed twice in the same run, and a PR already `sin novedades` is never re-launched.
- Never reuse a classification from an earlier session: re-read the PR state every run.

## Completion checklist (print with evidence)

| Step | Evidence |
|---|---|
| Identity resolved | `ME` |
| Candidates read | the two lists and the count after merging |
| Each PR classified from its data | type + the field that decided it (`n/d` if unreadable) |
| Level decided with a reason | level + reason per PR |
| Capped at 2, order applied | the 2 picked and the `en cola` list |
| Plan confirmed by the user | the user's answer |
| Reviews run, nothing posted to GitHub | the report paths; no `gh` write call |

A step with no evidence is `❌ NO EJECUTADO`; never omitted, never `✅`.
