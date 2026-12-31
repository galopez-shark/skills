# Subcommand: `/go-dev-technical queue [repo|all]` (alias `pendientes`)

> Loaded on demand from `SKILL.md`. Everything here is binding exactly as if it were inline.

Finds the PRs that are waiting for **my** review, tells **new** reviews from **re-reviews**,
reviews **every one at `full` level**, and works through the **whole queue in a rolling window of 3**:
it launches the first 3 reviews, and each time one finishes it immediately starts the next one, until the
queue is empty. One confirmation up front. It never posts to GitHub: the review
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
   For a PR whose current head I already reviewed, also read whether the author replied after that review:
   ```bash
   gh api "repos/<repo>/pulls/<N>/comments?per_page=100"  --jq '.[]|select(.user.login=="<author>")|[.created_at,.path,.body]|@tsv'
   gh api "repos/<repo>/issues/<N>/comments?per_page=100" --jq '.[]|select(.user.login=="<author>")|[.created_at,.body]|@tsv'
   ```
4. **Classify** — with the evidence, never by feel:
   | Situation | Type |
   |---|---|
   | `isDraft: true` | skip (`borrador`) |
   | author is `ME` | skip (`es mío`; offer `/go-dev-technical pr-fix <PR>` instead) |
   | I have **no** review on it | **Nuevo** |
   | My last review's commit (`reviews[].commit.oid`) differs from `headRefOid` — the author pushed after my review | **Re-review** |
   | Same commit, but I am in `reviewRequests` again (re-requested) | **Re-review** |
   | Same commit, my last review is **not** `APPROVED`, and the author replied after it (they may have justified a point) | **Re-review** |
   | My last review is `APPROVED` and the head did not change | skip (`ya aprobado`) |
   | My last review is `CHANGES_REQUESTED` on the current head, with no reply and no re-request | skip (`esperando al autor`) — nothing changed, so a second review would repeat the same findings |
   | My last review is on the current head and I was not re-requested | skip (`sin novedades`) |

   Evaluate the rows top to bottom and stop at the first match. The signal to review again is a new
   head commit, a re-request or a reply from the author. Threads marked resolved or comments from others, with none
   of those, are not.
   A PR whose data cannot be read is listed as `n/d` with the reason, never classified by guess.
5. **Decide the level** for each PR (printed with its reason; the user may override):
   - **Re-review → `full`, always.** Closing the loop needs check 18c (did the fix really address each
     comment) and only a full review can `APPROVE`.
   - **Nuevo → `full` too**, whatever its size or files. A documentation PR is compared with the code and the rest of
     the documents.
   - `quick` only when the user asks for it for a given PR. Say then: "no puede aprobar; para aprobar hay que correrlo
     en `full`". The review itself still elevates it to `full` when its own triage finds risk.
6. **Order the whole queue.** All **Re-review** first (oldest `updatedAt` first — an author is waiting), then
   **Nuevo** (oldest first). Every candidate that is not skipped gets a position (`1`, `2`, …); nothing is
   left out of the run.
7. **Show the queue and ask once** (Markdown table, not in a code fence):

   | Pos | Repo | PR | Autor | Tipo | Nivel | Razón | Tamaño | Estado |
   |---|---|---|---|---|---|---|---|---|

   `Estado` starts as `⏳ en cola` for all. Then `Omitidos:` (PR, reason). If there is nothing to review, say
   so and stop. Ask once: "¿Proceso los N en ventana de 3, empezando por los primeros 3? (puedes quitar
   alguno o cambiar el nivel de alguno)". Wait. This is the only question of the run.
8. **Process in a rolling window of 3.** Launch the first 3 sub-agents **in the background** at the same time
   (fresh context each, so each completion notifies you; never poll). **Every time one finishes, start the next
   PR of the queue right away** — do not wait for the other two — so there are always 3 running until the queue
   is empty, and fewer only while the last ones finish. Never more than 3 at once.
   Brief for each sub-agent:
   - "Run `/go-dev-technical review <URL> <quick|full>` following the skill literally, including its
     checklist. Do NOT post, comment, approve, request changes or push anything on GitHub; the report stays in
     the local file. Name the file `pr-<repo>-<N>-review.md` so reports of different repos never overwrite each
     other (its technical evidence is `pr-<repo>-<N>-review-tecnico.md`)."
   - "Give this PR the same depth as if it were the only one: read the changed files whole, not only the diff, and do
     not finish early because other PRs are waiting. The bug hunt (`references/bug-hunt.md`, checks 27 and 28) is the main
     part of the work: write its two tables in the technical evidence **before** deciding the result."
   - "These limits are for what you return, never for what you review. Return: PR, level used (and whether it was elevated), mode, the Step 0.3c counts (`{N} cambios a propósito,
     {M} detectados, {K} sin detectar`), the check 23 counts, the functions hunted and, for each of the
     3 most dangerous cases tried, one line with `file:line`, the case and what happens; the check 28 counts (`{N} contratos
     externos comparados, {M} diferencias, {K} sin fuente`), any `❌ NO EJECUTADO` row, result (✅ Aprobado / ⛔ No aprobado /
     💬 Comment), the `En GitHub` value, the report file path and, verbatim, the text to send, complete (its
     `go-bricks` section included when it has one, and its `En español` line when the language is another). No technical explanation."
   **A ✅ Aprobado without the evidence of rule 7 is not accepted.** Open its technical evidence file; if the check 27 table does
   not have one row per changed function with a concrete case, if check 28 applies and has no quoted source, if the Step 0.3c
   or check 23 row is missing or empty, if a row is `❌ NO EJECUTADO`, or if Step 0.3c counts fewer breaks than it asks
   for (5, or every candidate when there are fewer) and does not say why, ask that same sub-agent to complete it. If it
   still cannot, the result is 💬 Comment with what is missing under `Falta verificar`: ask it to rewrite the report
   file too (result, `En GitHub` and text to send), so step 10 never prints an approval text for that PR.
   A sub-agent that fails → that PR is `n/d` with the reason and **the window keeps moving** (start the next
   one); never retry silently and never let one failure stall the queue.
9. **Show progress at every completion**, one compact block (not the whole detail again):
   `✅ #393 terminado (3 de 8) · 🔄 en curso: #401, #402, #405 · ⏳ en cola: 3 (#407, #409, #410)`
   and refresh the `Estado` column (`⏳ en cola` → `🔄 en curso` → `✅ terminado` / `n/d`).
10. **Final summary** when the queue is empty: a Markdown table with PR, result, `En GitHub`, `Errores` (`{K} reales, {J} sin
    confirmar, en {N} funciones y {M} contratos`) and the
    `code "<path>"` command of each report; below it, per PR, its text to send exactly as the report has it.
    No technical explanation. The user decides what to submit on GitHub; offer nothing automatic.

## Rules

- **At most 3 reviews running at once**, always; the window refills as each one finishes and the run ends only
  when the whole queue is done (or the user stops it).
- **Read-only discovery.** Nothing is written anywhere until the user confirms step 7, and even then the
  only effects are local files; no review, comment, approval or push on GitHub.
- A PR is never reviewed twice in the same run, and a PR already `sin novedades` or `esperando al autor` is never re-launched.
- Never reuse a classification from an earlier session: re-read the PR state every run.

## Completion checklist (print with evidence)

| Step | Evidence |
|---|---|
| Identity resolved | `ME` |
| Candidates read | the two lists and the count after merging |
| Each PR classified from its data | type + the field that decided it (`n/d` if unreadable) |
| Level decided with a reason | level + reason per PR |
| Whole queue ordered, window of 3 respected | the ordered queue and, per completion, the progress block (never >3 running) |
| Queue confirmed by the user | the user's answer |
| Every ✅ Aprobado backed by its evidence | per PR, the check 27, 28, Step 0.3c and 23 counts |
| Reviews run, nothing posted to GitHub | the report paths; no `gh` write call |

A step with no evidence is `❌ NO EJECUTADO`; never omitted, never `✅`.
