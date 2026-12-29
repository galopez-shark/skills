# Report template — `go-dev-technical review`

Loaded on demand by the skill at report-writing time. **Read this file before writing the
report**, not earlier — nothing in the review depends on it until the findings exist.

## One template, any language

There is exactly one canonical template, written in Spanish (the skill's default). For any
other `LANG`, translate the **labels** with the glossary in
[`report-glossary.md`](report-glossary.md) and write all prose in the target language.

**Never keep a second copy of this template per language.** Two hand-synced templates are
this skill's own check 20b — and it already cost real drift: three separate edits in one
session had to be applied twice, once per copy.

What is translated: headings, row labels, descriptions, fix explanations, the verdict line and the literal texts.
What is **not**: code snippets, Go identifiers, file paths, go-bricks type names, and the
emoji/status glyphs (✅ ❌ ⚠️ ⛔ 🔧 💬 🔴 🟡 🟢 🔒 📌 📁 📋 🧱 📊 📝) — those are stable across languages.


## Two files: the report and the technical evidence

| File | For whom | Content |
|---|---|---|
| `pr-{N}-review.md` — **the report** | the person who requested the review | the state and the literal texts to send. Nothing else |
| `pr-{N}-review-tecnico.md` — **the technical evidence** | whoever wants to check the why | findings with code and fix, tables, checks run, completion checklist |

The report never explains how the review was done: no counts, no tables, no check numbers, no tool names, no
"how the result is decided". If a sentence is not the state or a text ready to send, it belongs in the
technical evidence. Rules for the states and their texts: `SKILL.md`, Step 0.5c.

Both files MUST render correctly in GitHub-Flavored Markdown (GFM):
- Use `##` for top sections, `###` for sub-findings
- Use `<details><summary>` to collapse verbose sections (validation table, names)
- Use task lists (`- [ ]` / `- [x]`) for actionable items
- Use fenced code blocks with language hint (\`\`\`go, \`\`\`bash)
- Tables must have a header separator row (`|---|---|`)
- No raw HTML except `<details>`, `<summary>`, `<br>`
- Emoji are OK for status: ✅ ❌ ⚠️ ⛔ 🔧 💬 🔴 🟡 🟢

## 1. The report — `pr-{N}-review.md`

Use the variant of the state, exactly this shape. The texts go in `text` blocks so they copy clean.

**State ✅ Aprobado** — one text, no lists

````markdown
## Revisión PR #{number} — {title}

### Resultado: ✅ Aprobado

**En GitHub**: Approve

**Texto para enviar**

```text
@{autor}, revisado y aprobado. Gracias por el trabajo. {si hay versión más nueva: Por favor, actualiza go-bricks de v{actual} a v{última} en un PR aparte.}
```
````

**State ⛔ No aprobado**

````markdown
## Revisión PR #{number} — {title}

### Resultado: ⛔ No aprobado

**En GitHub**: Request changes

**Texto para enviar**

```text
@{autor}, {mensaje general, ≤300 caracteres contando la etiqueta}
```

**Qué pedir**

**1. {título corto en lenguaje llano}** — `path/to/file.go:42`

```text
{texto literal para pedir este punto: qué se necesita y dónde, y en una frase sencilla qué pasa si se queda así}
```

**2. …**

**Además, sin condicionar la aprobación** {solo si hay nits necesarios o versión nueva de go-bricks; mismo formato que los puntos de Comment}
````

**State 💬 Comment**

````markdown
## Revisión PR #{number} — {title}

### Resultado: 💬 Comment

**En GitHub**: Comment

**Texto para enviar**

```text
@{autor}, {mensaje general, ≤300 caracteres contando la etiqueta}
```

**Qué pedir**

**1. 🔴 Urgencia alta — {título corto}** — `path/to/file.go:60`

```text
{texto literal para pedirlo, con el cuándo ("antes del próximo pase") y en una frase sencilla qué pasa si se queda así}
```

**2. 🟡 Urgencia media — …**

**3. 🟢 Urgencia baja — …**
````

`@{autor}` is the login of the PR author (rule: `SKILL.md`, Step 0.5c). When `LANG` is not Spanish, add below **every**
`text` block, outside it, its clarification:

````markdown
**En español:** {lo mismo que dice el texto, en palabras sencillas}
````

Order of `Qué pedir`: in No aprobado, conflicts, open threads, blockers, requested changes; in Comment, pending
verifications, then 🔴, 🟡, 🟢, and the go-bricks upgrade last. A one-line fix may add a ```` ```suggestion ````
block under its text; any longer code stays in the technical evidence.

## 2. The technical evidence — `pr-{N}-review-tecnico.md`

```markdown
## Detalle técnico PR #{number} — {title}

**Resultado**: {✅ Aprobado | ⛔ No aprobado | 💬 Comment} — {una frase con la razón}

| ⛔ Bloquean el merge | 🔧 Piden cambios | 💬 Comment (🔴/🟡/🟢) | Nits cosméticos |
|:--:|:--:|:--:|:--:|
| {n} | {n} | {n}/{n}/{n} | {n} |

**Modo**: {Migración | Build | Estándar} — {una línea con por qué} · **Nivel**: {completo | rápido} — {si se elevó por riesgo, la razón; si es rápido, qué checks NO se corrieron} · **Principios del repo**: {archivos leídos de la rama base | ninguno}

📋 **{count} archivos** | **+{prodLOC} prod / +{testLOC} test líneas** (gate ≤400 sobre prod) | **Riesgo**: {ALTO/MEDIO/BAJO} | **go-bricks**: v{version}

{Si el Step 0.5c encontró conflictos, hilos sin resolver o CHANGES_REQUESTED, aquí va PRIMERO el bloque
⛔ **BLOQUEANTE — el PR no puede mergearse todavía** exactamente como lo define el Step 0.5c; si no hay
nada abierto, una línea `✅ Sin conflictos ni hilos abiertos`; si no se pudo leer, `⚠️ NO VERIFICADO`.}

### ⛔ Bloquea el merge

> **El PR no se puede mergear hasta corregir esto.** Cada ítem dice por qué bloquea.
> Ninguno → escribir: `Nada bloquea el merge ✅`.

**1. `[tag]` {título corto}**
📁 `path/to/file.go:42`
```go
// código problemático (copiado del diff)
```
**Problema**: {explicación en lenguaje developer — qué pasa en runtime}
**Por qué bloquea**: {el impacto concreto: pérdida o duplicación de dinero, inyección SQL, dato de tarjeta en logs, el PR no compila o no puede mergearse, etc.}
**Fix**:
```go
// código corregido
```

---

### 🔧 Pide cambios

> **Hay que corregirlo, o justificarlo con evidencia, antes de aprobar.** No rompe el merge por sí solo, pero el resultado
> es *No aprobado* mientras haya uno sin atender. Ninguno → `Nada que corregir ✅`.

> **Regla dura de esta sección: todo ítem lleva su PROPUESTA CONCRETA, nunca solo el
> problema.** Según el tipo de hallazgo:
> - **Nombre de variable/función/tipo/constante** → dar el **nombre propuesto** + bloque
>   ```suggestion``` con la línea ya corregida (renombre de un solo sitio) o `gofmt -r`
>   (multi-sitio). Ver check 9.
> - **Código en el archivo/capa equivocada** → dar el **`git mv` al `.go` que le
>   corresponde** según la estructura de arquitectura (mappers → `mapper.go`, DTOs →
>   `dto.go`, errores → `errors.go`, queries → `queries.go`, interfaz de repo →
>   `repository.go`, config/wiring → `module.go`, handlers HTTP → `http.go`, etc. —
>   ver checks 8b/8c). Si es contenido mal ubicado *dentro* de un archivo, usar
>   ```suggestion```; si es el archivo entero, `git mv`.
> - **Bug/error de runtime** → dar el diff before→after concreto (ver Phase 3).
> - **Diseño (fuga de decisión / interfaz shallow / duplicación)** → dar el **conteo**
>   (N sitios · M autoridades, o la evidencia de costo en git) + el **dueño propuesto**
>   (paquete/archivo que debe poseer la decisión, o la fuente de verdad del hecho) +
>   la etiqueta de confianza. Ver checks 19/20. Los `speculative` NO van aquí, van a
>   "Para el próximo commit".
>
> Un ítem que dice "mejorar el nombre", "reubicar esto" o "revisar la estructura" **sin la
> propuesta concreta (nombre exacto / ruta destino / diff) NO está listo** — no se emite así.
> Lo mismo aplica a diseño: "considerar consolidar", "está muy duplicado" o "esta interfaz
> es rara" **sin conteo y sin dueño propuesto NO se emite**.

- [ ] **`path/to/file.go:42`** — `[tag]` {descripción developer-friendly: qué está mal, qué pasa en runtime, cómo corregir}
- [ ] **`path/to/file.go:80`** — `[tag]` {descripción}
- [ ] **`path/to/file.go:73`** — `[design]` la decisión "{pregunta}" se resuelve en **{N} sitios** con **{M} autoridades distintas** (`{autoridad A}`, `{autoridad B}`); cambiar la regla obliga a tocar los {N}. Proponer que la posea `{paquete/archivo destino}` y que el llamador quede en 1 línea. *(confianza: strong — no cambia ninguna regla de negocio)*
- [ ] **`path/to/file.go:29`** — `[design]` `{param}` es un seam hipotético: {X} menciones no-test, **{Y} implementación real**, `nil` en {Z} tests. Que el adaptador lo reciba en el constructor y la interfaz quede `(ctx, req)` — desaparecen {Z} argumentos `nil`. *(confianza: strong)*
- [ ] **`fileA.go:160` ↔ `fileB.go:915`** — `[dry]` mismo comportamiento, ~{N} líneas copiadas; el fix de `{regla}` ya tuvo que aterrizar 2 veces ({commits/tickets}). Un solo path parametrizado por `{descriptor existente}`; la interfaz no cambia. *(confianza: strong)*

---

### 💬 Comment — nits necesarios

> Detalle de cada nit necesario, con su urgencia (🔴 alta / 🟡 media / 🟢 baja). Los cosméticos van al final, bajo
> `Cosméticos (no van en el informe)`, y no cambian el estado.

- [ ] **go-bricks v{current} → v{latest}** — `[go-bricks]` **se reporta SIEMPRE que exista una versión más nueva que la del proyecto** (comparada contra `main`). Actualizar en un PR de upgrade aparte. *(nunca bloquea ni cambia el estado)*
- [ ] {🔴/🟡/🟢} **`path/to/file.go:24`** — `[naming]` sugerencia: renombrar `{actual}` → `{propuesto}` ({regla}). Seguir una nomenclatura más clara y diciente. *(sugerencia, no bloquea)*
  ```suggestion
  {la línea file.go:24 completa, ya con el nombre corregido}
  ```
  _(un bullet por cada fila real de la tabla de nombres; `suggestion` sólo para renombres de un solo sitio — multi-sitio va a la tabla con `gofmt -r`)_
- [ ] {🔴/🟡/🟢} **`path/to/file.go`** — `[layout]` mover `{Tipo/func}` a `{archivo destino}.go` para cumplir la estructura de la arquitectura ({razón: mappers en mapper.go / config en module.go / etc.}). Seguir una organización más cohesiva. *(sugerencia, no bloquea)*
  ```bash
  git mv internal/modules/<mod>/<capa>/<origen>.go internal/modules/<mod>/<capa>/<destino>.go
  ```
- [ ] {🔴/🟡/🟢} **`path/to/file.go:60`** — `[mutation]` `{func}` modifica `{campo}` del puntero `{param}` que recibe y {N} llamadores lo siguen usando (check 26). Devolver una copia/valor nuevo, o renombrar a `{applyX}` para que el nombre diga que muta. *(nit)*
- [ ] {🔴/🟡/🟢} **`path/to/file.go:45`** — `[go-bricks]` {lo que el PR hace manualmente} → usar `{go-bricks type/function}` ({beneficio concreto}) *(nit)*

---

### 🔒 Auditoría rawQuery / SQL

| # | Archivo | Tipo | Riesgo | Detalle |
|---|---------|------|--------|---------|
| 1 | `repo/queries.go:15` | `f.Raw()` | ✅ Safe | Args parametrizados |
| 2 | `repo/legacy.go:30` | `fmt.Sprintf+SQL` | ❌ BLOCKER | Inyección SQL |
| 3 | `repo/queries.go:45` | raw const | ⚠️ Migrable | Builder puede expresarlo |

---

### 🎯 Spec — ¿entrega lo que se pidió? (check 23)

Va **aparte** de los hallazgos de estándares; no se mezcla ni se reordena con ellos. Si no hay spec, escribir "sin spec disponible".

| Tipo | Spec (cita) | Hallazgo |
|------|-------------|----------|
| Falta / parcial | `EST-04 …` | sin test ni código |
| No pedido | — | endpoint extra en `module.go:30` |
| Implementado mal | `rc 12 …` | el mensaje difiere del Java |

---

### 🧩 Fugas de errores de negocio (check 25 — NIT)

> Incluye las decisiones tomadas por el **texto** del error (`err.Error() == "…"`): la propuesta es un sentinel + `errors.Is`, y `fmt.Errorf("%w: …", ErrX)` si el mensaje lleva datos dinámicos.

> Ninguna / o tabla (una fila por condición, con conteo de sitios):

| # | `file:line` | Condición de negocio | Hoy responde | Sitios | Propuesta (sentinel + rc + test) |
|---|---|---|---|---|---|
| 1 | `service/pin.go:88` | Tarjeta bloqueada | error genérico `-1` | 3 | `ErrCardBlocked` → rc `-2020` en la tabla de rc; `errors.Is` en el handler; test `TestService_SetPin_CardBlocked` |

### 📌 Para el próximo commit

- {item 1 — forward-looking, no bloquea este PR}
- {item 2}

<details>
<summary>📊 Resumen de validación (click para expandir)</summary>

| Verificación | Estado | Notas |
|:--|:--:|:--|
| **Base de evidencia (Phase 0)** | | |
| `go build ./...` | ✅/❌/⚠️ | |
| `go vet ./...` | ✅/❌/⚠️ | |
| `go test ./...` | ✅/❌/⚠️ | cobertura por paquete tocado |
| `golangci-lint run ./...` | ✅/❌/⚠️ | comparado contra `origin/main` |
| `go test -race` | ✅/N/A | sólo si el diff toca concurrencia |
| Modernización (`go fix -diff`) | ✅/❌/N/A | |
| Vulnerabilidades alcanzables (`govulncheck`) | ✅/❌/⚠️ | {N} del PR / {M} ya en la base |
| Impacto en llamadores y validaciones borradas | ✅/❌/N/A | |
| Mergeable contra la base (atraso / conflictos, Step 0.5b) | ✅/❌/⚠️ | commits de atraso; archivos en conflicto |
| **go-bricks** | | |
| Sin tipos reinventados | ✅/❌/⚠️ | |
| rawQuery / SQL safety | ✅/❌/⚠️ | |
| `// SECURITY: Manual SQL review completed` en cada door raw-SQL | ✅/❌/N/A | {N} hits en el diff / {M} sin anotar |
| Logs PCI (PAN/CVV/exp/token, `Principal`, panic por `%T`) | ✅/❌/⚠️ | |
| Sin llamados a stored procedures | ✅/❌ | BLOCKER si hay SP |
| Límites de capa correctos | ✅/❌/⚠️ | |
| Cableado de módulo | ✅/N/A | |
| Patrones de BD | ✅/N/A | |
| Entity/Row mapping | ✅/N/A | |
| Construcción queries (builder+Entity vs const) | ✅/❌/N/A | |
| Sin andamiaje muerto (Entity[T] usado) | ✅/❌/N/A | |
| Ubicación archivos/structs | ✅/N/A | |
| Cohesión y minimalismo de archivos | ✅/❌/N/A | |
| Contenido de cada archivo = su responsabilidad | ✅/❌/N/A | |
| Patrones handler | ✅/N/A | |
| Llamadas externas httpclient | ✅/N/A | |
| Integración bus (nombres, AutoAck, DLQ, idempotencia) | ✅/❌/⚠️/N/A | |
| Patrones de test | ✅/N/A | |
| Sin código duplicado | ✅/❌ | |
| Nombres y convenciones | ✅/❌ | |
| Diseño de firmas (ctx/error/params) | ✅/❌ | |
| Límite de parámetros, números sin nombre, código comentado o sin uso | ✅/❌/N/A | |
| Config completa | ✅/N/A | |
| Version bump en config.yml (+1 patch) | ✅/❌ | |
| **Bugs & code smells** | | |
| Manejo de errores | ✅/❌/⚠️ | |
| Sin bugs de concurrencia | ✅/N/A | |
| Compensación/reverso con `context.WithoutCancel(ctx)` | ✅/❌/N/A | |
| Sin resource leaks | ✅/❌/⚠️ | |
| Fail-closed en fallos | ✅/N/A | |
| Calidad de tests | ✅/❌/⚠️ | |
| **Diseño y duplicación (Fase 3b)** | | |
| Sin fugas de decisión (una autoridad por decisión) | ✅/❌/N/A | {N} sitios / {M} autoridades |
| Sin interfaces shallow ni params pass-through | ✅/❌/N/A | |
| Sin concerns fusionados (telemetría independiente) | ✅/❌/N/A | |
| DRY — cada hecho con una sola fuente de verdad | ✅/❌/N/A | |
| Guard de sobre-aplicación DRY evaluado | ✅/N/A | duplicación accidental tolerada a propósito |
| Idioms de Go (Uber) | ✅/❌/⚠️ | |
| Stdlib moderna para la versión del `go.mod` | ✅/❌/N/A | go {version} detectada |
| **go-bricks discovery** | | |
| Versión go-bricks | ⚠️/✅ | |
| Oportunidades go-bricks | ✅/❌ | {N} encontradas |
| **Scope** | | |
| Scope contenido | ✅/❌ | |
| Hallazgos puestos a prueba (check 18a) | ✅/⚠️ | {N} descartados: {qué — por qué} |
| Justificaciones del autor honradas | ✅/⚠️ | ⚠️ si no pude leer los comentarios del PR |

</details>

<details>
<summary>📝 Nombres — propuestas de renombrado</summary>

| # | Archivo | Actual | **Propuesto** | Razón |
|---|---------|--------|---------------|-------|
| 1 | `path/file.go:24` | `{nombre actual}` | `{nombre propuesto}` | {regla en una línea} |
| — | — | Todas las convenciones seguidas ✅ | — | — |

Verificado: receptores, `ctx` primero, `error` último, acrónimos (`ID`/`URL`/`HTTP`),
stuttering, alias de import, palabras ruido (`Data`/`Info`/`Manager`), verbos vacíos,
constantes autodescriptivas.

</details>

<details>
<summary>🧱 Diseño — profundidad de módulos y duplicación (checks 19-20)</summary>

| # | Decisión / interfaz | Sitios | Autoridades | Confianza | Tipo de seam | **Dueño propuesto** |
|---|---|---:|---:|---|---|---|
| 1 | `path/file.go:73` — "{la decisión, como pregunta}" | {N} | {M} | strong | in-process / ports & adapters / local-substitutable | `{paquete/archivo que debe poseerla}` |
| — | — | — | — | — | — | Sin fugas detectadas ✅ |

| # | Hecho duplicado | Sabor | Evidencia de costo | **Fuente de verdad propuesta** |
|---|---|---|---|---|
| 1 | `fileA.go:160` ↔ `fileB.go:915` | A · código | {commit/ticket donde el fix aterrizó 2 veces} | un solo path + descriptor de operación |
| 2 | `codes.go` ↔ `messages.go` | B · datos | {55 vs 44, nada lo valida} | tabla indexada por rc + 1 test de tabla |
| — | — | — | — | Sin duplicación de conocimiento ✅ |

Tolerado a propósito (duplicación accidental, no misma razón de cambio): {lista o "ninguno"}.

</details>

### Checklist de la revisión

{Fast-path 1-10 y checks 1-26: ejecutado con su evidencia, N/A con razón, o `❌ NO EJECUTADO`; más las filas de Step 0.5c, Step 0.5d,
archivos sobrescritos y `code` lanzado}
```
