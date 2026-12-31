# Label glossary — ES (canonical) → EN

Used with [`report-template.md`](report-template.md). The template exists **once**, in
Spanish; this table is how it becomes any other language without a second copy.

For a `LANG` other than EN, translate the Spanish column directly — do not translate the
English column (a relay through a third language drifts).

Anything not listed here is prose: translate it naturally. Code, identifiers, paths,
go-bricks type names and status glyphs are never translated. The `**En español:**` line stays in Spanish.

| Español (canónico) | English | Dónde |
|---|---|---|
| Revisión PR #{number} — {title} | PR Review #{number} — {title} | heading |
| Resultado | Result | heading |
| ✅ Aprobado / ⛔ No aprobado / 💬 Comment | ✅ Approved / ⛔ Not approved / 💬 Comment | valor |
| En GitHub | On GitHub | etiqueta |
| Por cambiar | To change | etiqueta |
| Falta verificar | Pending verification | etiqueta |
| Nits (no bloquean) | Nits (not blocking) | etiqueta |
| Alta / Media / Baja | High / Medium / Low | etiqueta |
| @{autor}, ya lo revisé y está aprobado. Gracias por el trabajo. | @{author}, I have reviewed it and it is approved. Thank you for the work. | texto |
| @{autor}, leí tu explicación y estoy de acuerdo. Está aprobado, gracias. | @{author}, I read your explanation and I agree. It is approved, thank you. | texto |
| @{autor}, ya revisé los ajustes y está aprobado. Gracias por atenderlos. | @{author}, I have reviewed the changes and it is approved. Thank you for addressing them. | texto |
| @{autor}, gracias por el trabajo. Para aprobarlo necesito estos {n} cambios; cuando estén, avísame y lo reviso de nuevo. | @{author}, thank you for the work. To approve it I need these {n} changes; let me know when they are ready and I will review it again. | texto |
| Actualiza de v{actual} a v{última} en un PR aparte. | Upgrade from v{current} to v{latest} in a separate PR. | texto |
| Detalle técnico PR #{number} — {title} | Technical detail PR #{number} — {title} | heading |
| ⛔ Bloquean el merge | ⛔ Block the merge | columna |
| 🔧 Piden cambios | 🔧 Request changes | columna |
| Nits cosméticos | Cosmetic nits | columna |
| ⛔ Bloquea el merge | ⛔ Blocks the merge | heading |
| 🔧 Pide cambios | 🔧 Requests changes | heading |
| 💬 Comment — nits necesarios | 💬 Comment — necessary nits | heading |
| Cosméticos (no van en el informe) | Cosmetic (not in the report) | texto |
| Checklist de la revisión | Review checklist | heading |
| Por qué bloquea | Why it blocks | etiqueta |
| Nada bloquea el merge ✅ | Nothing blocks the merge ✅ | texto |
| Nada que corregir ✅ | Nothing to fix ✅ | texto |
| 🔒 Auditoría rawQuery / SQL | 🔒 rawQuery / SQL audit | heading |
| 📌 Para el próximo commit | 📌 For the next commit | heading |
| Verificación | Check | fila |
| **Base de evidencia (Phase 0)** | **Evidence base (Phase 0)** | fila |
| Modernización (`go fix -diff`) | Modernization (`go fix -diff`) | fila |
| Vulnerabilidades alcanzables (`govulncheck`) | Reachable vulnerabilities (`govulncheck`) | fila |
| Impacto en llamadores y validaciones borradas | Impact on callers and removed guards | fila |
| Pruebas puestas a prueba (Step 0.3c) | Tests put to the test (Step 0.3c) | fila |
| Documentos del repo contra el cambio (check 23) | Repo documents against the change (check 23) | fila |
| Hallazgos puestos a prueba (check 18a) | Findings put to the test (check 18a) | fila |
| CI en el último commit, Sonar incluido (Step 0.5c) | CI on the latest commit, Sonar included (Step 0.5c) | fila |
| Comentarios abiertos de CodeRabbit, Sonar y personas (Step 0.5c) | Open comments from CodeRabbit, Sonar and people (Step 0.5c) | fila |
| Sin tipos reinventados | No reinvented types | fila |
| `// SECURITY: Manual SQL review completed` en cada door raw-SQL | `// SECURITY: Manual SQL review completed` on every raw-SQL door | fila |
| Logs PCI (PAN/CVV/exp/token, `Principal`, panic por `%T`) | PCI-safe logs (PAN/CVV/exp/token, `Principal`, panic by `%T`) | fila |
| Compensación/reverso con `context.WithoutCancel(ctx)` | Compensation/reversal on `context.WithoutCancel(ctx)` | fila |
| Sin llamados a stored procedures | No stored procedure calls | fila |
| Límites de capa correctos | Layer boundaries | fila |
| Cableado de módulo | Module wiring | fila |
| Patrones de BD | DB patterns | fila |
| Construcción queries (builder+Entity vs const) | Query construction (builder+Entity vs const) | fila |
| Sin andamiaje muerto (Entity[T] usado) | No dead scaffolding (Entity[T] used) | fila |
| Ubicación archivos/structs | File/struct placement | fila |
| Cohesión y minimalismo de archivos | File cohesion & minimalism | fila |
| Contenido de cada archivo = su responsabilidad | File content matches its responsibility | fila |
| Patrones handler | Handler patterns | fila |
| Llamadas externas httpclient | External calls httpclient | fila |
| Integración bus (nombres, AutoAck, DLQ, idempotencia) | Bus integration (names, AutoAck, DLQ, idempotency) | fila |
| Patrones de test | Test patterns | fila |
| Sin código duplicado | No duplicate code | fila |
| Nombres y convenciones | Naming & conventions | fila |
| Diseño de firmas (ctx/error/params) | Signature design (ctx/error/params) | fila |
| Límite de parámetros, números sin nombre, código comentado o sin uso | Parameter limit, unnamed numbers, commented-out or unused code | fila |
| Config completa | Config complete | fila |
| Version bump en config.yml (+1 patch) | Version bump in config.yml (+1 patch) | fila |
| Manejo de errores | Error handling | fila |
| Sin bugs de concurrencia | No concurrency bugs | fila |
| Sin resource leaks | No resource leaks | fila |
| Fail-closed en fallos | Fail-closed on errors | fila |
| Calidad de tests | Test quality | fila |
| **Diseño y duplicación (Fase 3b)** | **Design & duplication (Phase 3b)** | fila |
| Sin fugas de decisión (una autoridad por decisión) | No leaked decisions (one authority per decision) | fila |
| Sin interfaces shallow ni params pass-through | No shallow interfaces or pass-through params | fila |
| Sin concerns fusionados (telemetría independiente) | No fused concerns (telemetry independent) | fila |
| DRY — cada hecho con una sola fuente de verdad | DRY — every fact has one source of truth | fila |
| Guard de sobre-aplicación DRY evaluado | DRY over-application guard applied | fila |
| Idioms de Go (Uber) | Go idioms (Uber) | fila |
| Stdlib moderna para la versión del `go.mod` | Modern stdlib for the `go.mod` version | fila |
| Versión go-bricks | go-bricks version | fila |
| Oportunidades go-bricks | go-bricks opportunities | fila |
| Scope contenido | Scope contained | fila |
| Justificaciones del autor honradas | Author's prior justifications honored | fila |
