# Implementation Rules

> Shared construction rules, loaded on demand by `novo-legacy-migration-endpoint` and `novo-go-build`.
> Binding exactly as if they were inline. Where the text says Java, parity or `EST-NN`, see "Reading these rules" in `SKILL.md`.

### go-bricks First (NON-NEGOTIABLE)

Before writing ANY code in any phase:
1. Check `gobricks_mapping` in `.migration-context.yaml`
2. Cross-reference [`novopayment/mdw-welcome-project-go`](https://github.com/novopayment/mdw-welcome-project-go)
   — the canonical reference for go-bricks usage and Go architecture; follow its module/layer/wiring patterns
3. Grep go-bricks source for the types you need
4. If go-bricks has it → use it directly
5. If go-bricks doesn't have it → implement it, but follow go-bricks + welcome-project patterns

**go-bricks provides:**
- HTTP server, routing, handler context → `server.*`
- DB access, transactions → `database.Interface`, `db.Begin`
- HTTP client for external calls → `httpclient.Client`
- JWE/JWS → the `jose:"…"` struct tag (`go-bricks/jose`); `cryptoutil.*` is a project helper, not
  go-bricks: use it only where the repo already has it
- Logging → `logger.Logger` (zerolog-based)
- Config injection → `deps.Config.InjectInto`. `deps` and `deps.Config` are read-only: from v0.77 a
  module that writes to them stops startup. To adjust a section, copy it and clone its maps, slices
  and pointed-to values
- WebSocket routes → `websocket.Handle` with a `Session` (≥ v0.77)
- Module system → `app.Module` interface
- Test helpers → `fixtures.NewMockRows`, `mocks.MockDatabase`, `mocks.MockTx`

### Parity (NON-NEGOTIABLE)

- **Java business rules ARE the spec — always respected.** Migrate the decision exactly: codes,
  messages, validation precedence, response shape. Default = replicate the Java behavior.
- Error codes and messages are **IMMUTABLE** — match source exactly
- Validation order / precedence must match source
- Response structure (field names, nesting, null behavior) must match
- **Critical bug** (data corruption, security, wrong outcome/amount, money loss) → the ONLY exception:
  **REPORT it** with `⚠️ Bug Java detectado:` (severity · impact · Java location · proposed Go
  mitigation) and **DECIDE WITH THE USER** whether to mitigate in Go or replicate as-is. Never
  silently fix, never silently replicate a critical bug. This is *parity, but for bugs*: report → decide → act.
- **Non-critical bug** → fix in Go, mention the deviation explicitly.

### Rule consolidation & performance parity (efficiency without breaking the decision)

Legacy code often **scatters and REPEATS** the same business rules across layers (resource + service
+ dao) and **re-fetches the same data multiple times** (e.g. cashin: `getUserData`, then
`isCardStatusValidation` and `isCardExpiryDateValidation` each re-query `getCardDetails` — 3 DB reads
of the same card). When migrating to Go:

- **Consolidate** repeated reads/validations into ONE efficient pass (single DB fetch, checks
  evaluated in order). Do NOT replicate the source's redundant re-queries / re-validations.
- **Preserve the business OUTCOME exactly**: the same code/message must win, in the same **order of
  precedence** (the check that fires first in the source must still fire first in Go). Parity is
  about the *decision*, not the number of round-trips.
- **Always flag the consolidation** in the STEP 0 analysis and the PR: list which source steps were
  merged and why it's outcome-equivalent (this is the "flow improvement — mention the deviation" rule).
- Net effect = **performance parity**: identical rules, fewer DB hits, no reprocessing.

In `verify-parity`, a Go consolidation of repeated source checks is **🟢 mejora intencional** (NOT a
divergence) — *as long as* the firing order and resulting code/message match. If the consolidation
changes WHICH error wins or its precedence, that IS a 🔴 divergence.

### Every created unit ships with its use-case test (NON-NEGOTIABLE)

Everything this skill creates or changes — handler, service method, repository method, mapper,
validator, helper with logic — **must have a unit test of its use case, in the same phase and the
same PR**. Never "tests in the next phase", never "covered indirectly by a bigger test".

- **Use-case test, not coverage padding.** Each test pins a business scenario and asserts the
  **observable outcome**: the rc/HTTP returned, the rows written or not, the external call made or
  not, the error that wins. A test that only executes lines fails review check 15.
- **Named after the scenario, traceable to the use-case list.** When `/migrate usecases` has
  produced the `EST-NN` list (or `plan-data.yaml` has the approved cases), name the test after it:
  `TestService_Foo_EST03_PanNotRegistered`. The case ids are the same ones QA certifies, so a test
  that matches no case is either a missing case in the list or noise.
- **Every branch that changes the response is a case:** each business error code, each validation
  precedence, success variants, the repository/DB error and the not-found path. Money-path
  decisions are tested branch by branch.
- **Written with the code, in the same phase.** Test-first is welcome. A phase with production code
  and no test for it has not ended.
- **Exempt (no logic to validate):** plain DTO/struct declarations, constants, generated code and
  module wiring (`module.go` route registration is covered by the handler test that hits the route).
  Anything with a branch, a computation or a side effect is NOT exempt.
- **Tests exercise the real unit with mocks at its boundary** (go-bricks `mocks.MockDatabase`,
  `fixtures.NewMockRows`, mocked repo/service), per "Testing Patterns" below.
- **Name the seams before writing the tests.** List, in the phase plan the user already approves,
  the public boundary each unit is tested at (handler HTTP, service method, repository method)
  and what is mocked there. A test at a seam that is not in the plan needs the user's OK first.
- **Expected values come from outside the code under test.** The oracle is the Java behavior, a
  literal from `RESPONSE_CODES`, or an approved `EST-NN` case — never a value computed with the
  same function, constant or query the unit uses (a tautological test passes whatever the code
  does). A hand-written literal beats `want := svc.Compute(in)`.
- **Mock only the boundary.** Mock the collaborator below the unit (DB through go-bricks mocks,
  external HTTP client, clock, randomness, the repo/service interface). Never mock the unit under
  test or its private helpers, and never assert only that a mock was called: assert the outcome.
- **Name tests by capability and scenario** (`TestService_Foo_EST03_PanNotRegistered`), not by
  internals (`TestService_Foo_CallsRepoTwice`), so a refactor does not rename them.

**Gate (checked at Phase END, step 3b):** build the use-case coverage matrix — one row per unit
created or changed in this phase, with its test(s) and `EST-NN`. A unit without a row, or a
`0.0%` function in a changed file, fails closed: write the test before the phase ends.

### Code Quality

| Rule | Details |
|------|---------|
| **No source-language refs in comments** | Never mention Java, Jackson, Spring, etc. Check: `grep -rn "Java\|Jackson\|parity\|Spring"` |
| **Max 7 params, aim for 4** (`ctx` not counted) | Group into struct |
| **Name the numbers that carry meaning** (rates, limits, codes) | Constant, or config if it changes per environment |
| **No commented-out or unused code** | Delete it; Git keeps the history |
| **Complexity ≤ 15** | Extract helpers |
| **Comments: short, clear, WHY not WHAT** | No lengthy comments — one or two concise lines explaining the *why*. **≤100 chars per line, no exceptions.** If it needs a paragraph, the code or the name is the problem: rename/extract instead. No narrating the code, no history, no ticket stories |
| **Extend before add** | Same table → extend existing method |
| **Constants stay local** | Unexported if single-package use |

### Architecture

| Rule | Details |
|------|---------|
| **getDB func pattern** | Never inject raw DB |
| **SQL in queries.go** | Never inline SQL |
| **Positional placeholders** | builder generates `:1..n` Oracle, `$N` PostgreSQL; `database.Raw(sql, args...)` takes positional args |
| **External clients in shared pkg** | Not in service/ |
| **Filtering in SQL** | Never in-memory |
| **Config in both files** | Env placeholders + local values |

### Security

| Rule | Details |
|------|---------|
| **New PAN/CVV/expiry/cardToken fields masked in logs** | Add the field names to `log.sensitivefields` (YAML, additive to the defaults — bare `pan`/`card` are not default needles) or implement `RedactedForLog() any` (`logger.Redactor`, ADR-110, value receiver) on the DTO |
| **Never log the decrypted request** | Do not pass the decrypted request/DTO to `logger.Interface`/`WithFields` unless it implements `logger.Redactor` |
| **`LoggerFilterConfig` in code** | `app.Options.LoggerFilterConfig` replaces the whole config — start from `logger.DefaultFilterConfig()` and append, never a bare struct literal |
| **Raw SQL annotation** | `// SECURITY: Manual SQL review completed - <what was verified>` above every raw/Expr site (see "When a query CANNOT use the builder") |

### Tenant Config Sections

Before adding a new `mapstructure:"<name>"` section to a module's own tenant-config struct
(`tenantCustom` or equivalent), check whether **another module already declares a top-level
section with that same name** (e.g. `params`, `processing`). If one does, the unexpanded-`${VAR}`
placeholder warning each module emits at startup can start reporting the OTHER module's own
switches as if they were yours.

Why: that warning filters by section NAME at the section's own nesting level, not by which module
owns a leaf underneath it. Two modules both declaring `params` means either one's warning walks
the WHOLE `params.*` subtree, sibling module's business switches included.

Fix: exclude the sibling's subtree explicitly (e.g. a shared `UnexpandedKeysExcept(custom,
skip...)` helper next to whatever draws `UnexpandedKeysFor`) BEFORE the new section ships — not
after a reviewer catches the noise in a real PR. Caught on an embossCard migration (CEB-5935,
2026-09-30): adding `params.emboss` to `cards`' own tenant config made its startup warning list
`accounts`' `params.card`/`params.account`/`params.customer` switches too, since both modules
declare `params`.

### Date Handling

| Pattern | Go |
|---------|-----|
| `MM/YYYY` | Normalize, `time.Parse("01/2006", s)` |
| `YYYY-MM-DD` | `time.Parse("2006-01-02", s[:10])`, only after checking `len(s) >= 10`: a shorter text panics |
| `dd/MM/yyyy` | `time.Parse("02/01/2006", s)` |
| Last day | `firstOfNext.AddDate(0, 0, -1)` |
| Query upper bound | `dateTo.AddDate(0, 0, 1)` |
| Echo trailing slash | Trim before parsing |
| Test assertions | `time.Date()` + `.Truncate(24h)` |

### JSON Parity

| Issue | Fix |
|-------|-----|
| `float64(0)` → `0` | Custom type with `MarshalJSON` |
| Java omits the null (`NON_NULL`) | Pointer + `omitempty`: nil is omitted, a real `0` or `""` is sent |
| Java sends `null` (Jackson default) | Pointer **without** `omitempty` |
| Java omits empty texts and lists too (`NON_EMPTY`) | `omitempty` on the string or slice |
| Amount, counter or flag that can be `0` or `false` | Never a plain field with `omitempty`: the value disappears from the response |
| Empty list `[]` | Start it with `make([]T, 0)`: a nil slice is sent as `null` |
| Date or nested object that can be missing | Pointer, tagged like the two null rows above. As a plain value, `omitempty` sends `"0001-01-01T00:00:00Z"`, and `omitzero` (Go 1.24) also drops an object that exists with all its fields in `0` |
| String or number field | Custom `UnmarshalJSON` |

### Same code, different result (Java → Go)

The line-by-line translation compiles and passes the easy cases. Write a test with the value in the
"Input" column whenever the source does one of these. In new work, the same table says which Go
call to avoid.

| Source does | Input | Java | Direct Go translation | Write instead |
|---|---|---|---|---|
| `BigDecimal.setScale(2, HALF_UP)` | `1.005` | `1.01` | `1.00` with `float64` and `%.2f` or `math.Round` | `r, ok := new(big.Rat).SetString(s)`, check `ok`, then `r.FloatString(2)` (rounds half away from zero, like `HALF_UP`). It returns text and leaves `r` unrounded: if the calculation goes on, load that text into a new `big.Rat`, or go on in integer cents. `big.Rat` has no scale: round again wherever Java does (`1.01` between 2 with `HALF_UP` is `0.51` in Java, `0.505` in `big.Rat`) |
| `HALF_EVEN`, or `DecimalFormat` without a rounding mode | `1.005` | `1.00` | `1.01` with `big.Rat` | Read the rounding mode in the source first, and replicate that one |
| `a.compareTo(b) == 0` on amounts | `10.0` and `10.00` | equal | different, if compared as text | `Rat.Cmp`. Integer cents only if the source guarantees two decimals at most: `1.001` and `1.002` are different. `BigDecimal.equals` does say different |
| `plusMonths(1)`, `Calendar.add(MONTH, 1)` | Jan 31 | Feb 28 | Mar 3 with `AddDate(0, 1, 0)` | First day of the target month, then the smaller of the day and that month's last day |
| `SimpleDateFormat.parse` (lenient) | `2026-02-30` | Mar 2 | error | Decide with the user: rejecting it is a deviation |
| `LocalDate.parse` with `ofPattern("dd/MM/yyyy")` | `30/02/2026` | Feb 28 | error | The same decision |
| `s.length()`, `s.substring(0, n)` | `Muñoz` | 5 characters | `len` is 6, and `s[:3]` cuts the `ñ` in half | `utf8.RuneCountInString(s)`, `string([]rune(s)[:n])` after checking the length. Java counts UTF-16 units, so an emoji or any character above `U+FFFF` is 2: if the field accepts them, count and cut over `utf16.Encode([]rune(s))` and return with `utf16.Decode`. If the cut splits one of them, Java keeps the loose half and Go puts `U+FFFD`: decide with the user |
| JSON read into a `Map` | a number of 16 digits or more: `9007199254740993` | `9007199254740993` | `9007199254740992` with `map[string]any`, which reads every number as `float64` | A struct with `int64` for whole numbers in its range, or `json.Number` (keeps the text, decimals included). A `string` field rejects a number without quotes. If the shape is unknown, `json.Decoder` with `UseNumber()`, or `json.RawMessage` to pass it on untouched |

**Money never goes through `float64`**, not even to round or compare it: `0.1 + 0.2` is not `0.3`.
Keep it as text, `big.Rat` or integer minor units from the request to the database.

### Compensation Pattern

When external call succeeds but DB write fails:
1. Best-effort compensation call to reverse — on `context.WithoutCancel(ctx)` (keeps trace/tenant
   values; the request ctx is already cancelled if the failure was a timeout), never
   `context.Background()`
2. Log attempt
3. Return original error
4. Test both: compensation succeeds + fails

If the side effect is **publishing an event** (not an HTTP call), don't compensate: write it with
the go-bricks outbox in the same DB transaction (`outbox.Publish(ctx, tx, …)` before `tx.Commit`).
