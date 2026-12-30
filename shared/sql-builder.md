**Derive the surface from the version the project uses, never from memory.** The builder grows
with every release:

```bash
# Dir of the version in go.mod (honors `replace`), not the newest one in the module cache
BRICKS=$(go list -m -f '{{.Dir}}' github.com/gaborage/go-bricks)
grep -hE '^\s+[A-Z][A-Za-z0-9]*\(' "$BRICKS"/database/types/*.go | sed 's/^\s*//' | sort -u
```

Inventory as of **go-bricks v0.77.0**. A construct in this table never justifies raw SQL; `≥` marks
the version that introduced it, so check `go.mod` before asking for it:

| Construct | Builder API |
|---|---|
| Any join | `InnerJoinOn` · `LeftJoinOn` · `RightJoinOn` · `CrossJoinOn` · `JoinOn` + `JoinFilter` (`EqColumn`, `GtColumn`, `NotEqColumn`, …) |
| Subqueries | `Exists` · `NotExists` · `InSubquery` · `SubqueryColumn(sub, alias)` |
| Aggregation | `GroupBy` · `Having` (≥ v0.74 it accepts only a string, a `RawExpression` or a `Filter`; prefer `Having(f.Gt(…))`) |
| Paging, `ROWNUM` tricks | `Limit` · `Offset` · `Paginate(limit, offset)` — limit and offset, not page and size |
| Row locking | `ForUpdate` · `ForUpdateNoWait` · `ForUpdateSkipLocked` (≥ v0.74). On Oracle a lock with `Limit`/`Offset` fails `ToSQL()` (`ErrRowLockWithPagination`) |
| Conditions | `Eq` `NotEq` `Gt` `Gte` `Lt` `Lte` `Between` `In` `NotIn` `Like` `Null` `NotNull` `Regex` `RegexI` `NotRegex` `NotRegexI` `JSONContains` `And` `Or` `Not` `Raw`. ≥ v0.76 a nil filter fails `ToSQL()` (`ErrPredicateRequired`): call `Where` only when there is one. ≥ v0.77 a blank `Raw` or string `Having` fails too (`ErrEmptyExpressionSQL`); older versions could run the `UPDATE`/`DELETE` with one condition fewer, so there a condition text that can be empty is a BLOCKER |
| DB-side expression in `UPDATE SET` / `INSERT VALUES` / upsert (`SEQ.NEXTVAL`, `SYSDATE`, `NVL()`) | A `RawExpression` (`qb.Expr`/`MustExpr`) is **spliced inline**, no placeholder and no arg: `Set`, `SetMap`, `Values` (≥ v0.62), both `BuildUpsert` maps (≥ v0.72); `SetExpr(col, expr, args…)` (≥ v0.63) when the expression binds a value. Older versions bound it as a parameter |
| Vendor timestamp / UUID | `BuildCurrentTimestamp()` · `BuildUUIDGeneration()` — vendor-aware, no hardcoded `SYSDATE` |
| Upsert | `BuildUpsert(table, conflictCols, insertCols, updateCols)`; a partial unique index with `WithConflictPredicate(…)` (≥ v0.76) |
| `INSERT … SELECT` | `Insert(...).Select(selectBuilder)` |
| `WITH`, `RETURNING`, `ON CONFLICT` or a hint **on an INSERT** | `Prefix(sql, args…)` · `Suffix(sql, args…)` · `Options(…)` — INSERT only, and raw-SQL doors: they carry the annotation below |
| Struct-driven writes | `InsertStruct` · `InsertFields` · `SetStruct` · `SetMap` · `Columns(structPtr)` · `AllFields` · `Col` / `Cols` |

**The closed set of accepted reasons for raw SQL** (`database.Raw`), always parameterized:

- `UNION`
- `WITH` / CTE and vendor optimizer hints outside an INSERT
- `RETURNING` on an UPDATE or DELETE

Stored procedures are absent too, but review check 1d bans them outright: never a justification.

**Every raw-SQL door carries `// SECURITY: Manual SQL review completed - <what was verified>`** on
the line above: `f.Raw`, `jf.Raw`, `database.Raw`, `SetExpr`, a string `Having`, an INSERT's
`Prefix` / `Suffix` / `Options`, and every `RawExpression` body (`qb.Expr`, `qb.MustExpr`, a literal).
