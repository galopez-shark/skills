# Bug hunt — checks 27 and 28

> Loaded on demand from `SKILL.md` right after the blockers of the sweep. Everything here is binding exactly as if it were
> inline. It runs **before** breaking the code on purpose (Step 0.3c): first whether the code is wrong, then whether the
> tests would notice.

A green toolchain, good names and good tests say nothing about code that does the wrong thing. Here the reviewer reads
the production code to find the input, the order or the answer that makes it fail.

## Check 27 — Hunt real bugs (BLOCKER / SHOULD-FIX)

1. **List what to hunt.** Every production function the PR adds or changes, without exception: the ones that decide,
   calculate, write, call another system or answer a client, and also a small helper. Add every script or CI check that
   guards something. Read each one **whole, with its callers and what it calls**, not only the lines of the diff.
2. **Walk each one through the table.** For every row that can apply, write the concrete case (input, order or moment)
   and follow it line by line until you know what comes out. "Looks fine" is not a result.

| # | Look for | Ask |
|---|---|---|
| a | **Effect that cannot be undone, then a save** | The other system already did it (charge, delete, issue). If the save fails or the request is cancelled right then, who finds out, and what does the retry do? Is the save made with a `ctx` that dies with the request? |
| b | **Shared time** | Several calls under one deadline: if the first takes almost all of it, does the last one, or the save, still have time? Do retries fit? |
| c | **Calls to another system inside a transaction or a lock** | How long is the connection or the lock held if the other side is slow? With how many requests does the pool run out? |
| d | **Repeated, late or out of order** | The same message twice, an old one after a new one, a retry after a partial success. Can something already deleted, closed or paid come back? |
| e | **Two at the same time** | Two requests read the same row and both write. What stops the second one: a lock, a version, a unique index, or nothing? |
| f | **Empty, zero, null and limits** | `nil`, `""`, `0`, a zero date, an empty list, `null` inside a list, exactly the limit, limit + 1. "Length N" against "up to N". Bytes against characters |
| g | **No upper bound** | Size of the list, the page, the body or the batch that comes from outside. A loop inside a loop over it. Memory and time with the largest one the contract admits |
| h | **When it fails, it lets through** | On error, timeout, unknown value or missing configuration: does it deny, or does it approve, skip or show stale data? |
| i | **Unknown value** | A status, type or code the `switch` does not know, or one written another way (`DELETED` / `DEACTIVATED`). What does the default branch do with it? |
| j | **Two paths for one rule** | The same decision taken in another handler, job or consumer. Did the PR change only one? |
| k | **Partial success** | A list where some items fail: what is answered, what is saved, and does a retry repeat the ones that worked? |
| l | **Existing data** | Rows, messages and configuration written before this PR. Does the new code read them well? During the deployment, does the old version read what the new one writes? |
| m | **Wrong tenant, wrong owner, wrong field** | Does each read and write filter by tenant and owner? Does each value go in its own field and unit? |

3. **Confirm the suspect.** The best proof is a temporary test in the review worktree that reproduces it, which is then
   deleted (never pushed). If it cannot run, the path by `file:line` from the input to the wrong result.

| Outcome | What to do |
|---|---|
| Reproduced, or the path is complete | Finding with its real severity: BLOCKER if it loses or duplicates money, exposes data, lets through what it should deny, or corrupts data; otherwise SHOULD-FIX |
| Plausible, but something outside the diff decides it (other service, configuration, real data) | `NO VERIFICADO`: goes in `Falta verificar` as a concrete question. **Never dropped**, and the PR is not ✅ Aprobado |
| Refuted with `file:line` | Listed in the technical evidence with the reason (check 18a) |

4. **Zero findings needs the same proof as one.** In the technical evidence, one row per function:
   `file:line — filas aplicadas — caso más peligroso que probé — qué pasa — evidencia`. A function without its row, or
   a row whose case is generic ("casos borde"), is `❌ NO EJECUTADO`.

Example of a finding: `` `refund.go:75`: guarda el reverso con un contexto que no se cancele con la petición. Si el cliente se desconecta después de devolver el dinero, no queda registro y un reintento lo devuelve dos veces. ``

## Check 28 — Compare every external contract with its official source (BLOCKER / SHOULD-FIX)

Applies when the PR adds or changes a call to a system outside the repo, an answer it gives to one, or a message it
receives from one. **The tests cannot find these errors**: their fake server was written with the same assumption as the
code. Neither can the PR description, a code comment or another part of this repo: they repeat the assumption.

1. **Find the official source**, in this order: the provider's published reference or OpenAPI; the specification or
   knowledge base that the repo or the team keeps; a recorded real answer (sandbox, logs without sensitive data); the
   legacy client that works in production, which proves only what it uses. Look for it: the repo's documents, links in the
   code, web search. Quote the document, its section and its version.
2. **Compare one by one**, code (`file:line`) against source (quote):

| What | Typical error |
|---|---|
| Method, path, parameters, headers | another version of the path, a header that is required |
| **Success codes** | only `200` accepted when the provider answers `201` or `202` |
| Asynchronous answer | `202` treated as finished, or as an error |
| Name and **type** of each field, both ways | number read as text, one object where a **list** comes, a different name |
| Required, optional and conditional fields | not sent under the condition that requires it; missing one treated as an error |
| Length and format | exact length where the source says maximum; a format narrower than the real one |
| **Every value of an enumeration** | a documented status that the code does not know |
| Error codes and which can be retried | a definitive refusal retried, or a temporary one treated as definitive |
| Limits, idempotency, deadlines | a repeated call with a new key |

3. **Decide.**

| Outcome | What to do |
|---|---|
| Code and source differ | Finding: BLOCKER if the operation fails or is recorded wrong, otherwise SHOULD-FIX. Quote both sides |
| The source does not say it, or cannot be opened (restricted access) | `NO VERIFICADO`, one row per point: goes in `Falta verificar` naming the exact point and who can confirm it. **The PR is not ✅ Aprobado** |
| They match | Row with its quote |

"No limit is documented" or "the provider always answers 200" is also a claim: without a quote it is `NO VERIFICADO`.
A sibling call that was already corrected (another endpoint of the same provider that answers `201`) is a reason to
check this one, not proof.

Record `{N} contratos externos comparados, {M} diferencias, {K} sin fuente`, with the table. No table when the check
applies → `❌ NO EJECUTADO`. `N/A` only when the diff touches no external contract, and it says how that was checked.

Example for `Falta verificar`: `` - `refund.go:41`: confirma con la documentación del proveedor si esta llamada responde 200 o 201. Hoy solo se acepta 200, y con otro código el reembolso quedaría como fallido. ``
