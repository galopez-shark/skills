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

What is translated: headings, row labels, descriptions, fix explanations, the verdict line and the text to send.
What is **not**: code snippets, Go identifiers, file paths, go-bricks type names, and the
emoji/status glyphs (✅ ❌ ⚠️ ⛔ 🔧 💬 🔴 🟡 🟢 🔒 📌 📁 📋 🧱 📊 📝) — those are stable across languages.


## Two files: the report and the technical evidence

| File | For whom | Content |
|---|---|---|
| `pr-{N}-review.md` — **the report** | the person who requested the review | the state and one text to send. Nothing else |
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

One shape for the three states. The block to copy is always a single `text` block.

````markdown
## Revisión PR #{number} — {title}

### Resultado: {✅ Aprobado | ⛔ No aprobado | 💬 Comment} · En GitHub: {Approve | Request changes | Comment}

```text
@{autor}, {saludo del estado}

**Por cambiar**
1. CI en rojo, `{check}`: {por qué falla y qué hacer}.
2. `path/to/file.go:42`: {qué hacer}. {qué pasa si se queda así}

**Falta verificar**
- {qué falta y quién lo puede cerrar}

**Nits (no bloquean)**
- Alta · `path/to/file.go:60`: {qué hacer}, antes del próximo pase. {qué pasa si se queda así}
- Media · `path/to/file.go:24`: {qué hacer}. {qué pasa si se queda así}
- Baja · `path/to/file.go:12`: {qué hacer}.

**go-bricks**
- `path/to/file.go:45`: usa `{función o tipo}` de `{paquete}` en lugar de {lo hecho a mano}.
- Actualiza de v{actual} a v{última} en un PR aparte.
```
````

- Leave out every section with no points, `go-bricks` included: if it is used well and on the latest version, it is not mentioned.
- ✅ Aprobado is only the greeting, plus `go-bricks` when there is something to change or upgrade.
- Greetings, order, urgency and what goes in each section: `SKILL.md`, Step 0.5c.
- When `LANG` is not Spanish, add below the block, outside it: `**En español:** {los mismos puntos, en palabras sencillas}`.

## 2. The technical evidence — `pr-{N}-review-tecnico.md`

```markdown
## Detalle técnico PR #{number} — {title}

**Resultado**: {✅ Aprobado | ⛔ No aprobado | 💬 Comment} — {una frase con la razón}

| ⛔ Bloquean el merge | 🔧 Piden cambios | 💬 Comment (🔴/🟡/🟢) | Nits cosméticos |
|:--:|:--:|:--:|:--:|
| {n} | {n} | {n}/{n}/{n} | {n} |

**Modo**: {Migración | Build | Estándar} — {una línea con por qué} · **Nivel**: {completo | rápido} — {si se elevó por riesgo, la razón; si es rápido, qué checks NO se corrieron} · **Principios del repo**: {archivos leídos de la rama base | ninguno}

📋 **{count} archivos** | **+{prodLOC} prod / +{testLOC} test líneas** (gate ≤400 sobre prod) | **Riesgo**: {ALTO/MEDIO/BAJO} | **go-bricks**: v{version}

{Si el Step 0.5c encontró conflictos, CI en rojo, hilos sin resolver o CHANGES_REQUESTED, aquí va PRIMERO el bloque
⛔ **BLOQUEANTE — el PR no puede mergearse todavía** exactamente como lo define el Step 0.5c; si no hay
nada abierto, una línea `✅ Sin conflictos, CI en verde y sin hilos abiertos`; si no se pudo leer, `⚠️ NO VERIFICADO`.}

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
> `Cosméticos (no van en el informe)`, y no cambian el estado. Los `[go-bricks]` van en el informe en la sección
> `go-bricks`, sin urgencia, y tampoco cambian el estado.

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
- [ ] **`path/to/file.go:45`** — `[go-bricks]` {lo que el PR hace manualmente} → usar `{go-bricks type/function}` ({beneficio concreto}) *(nit)*

---

### 🐞 Búsqueda de errores reales (check 27)

> Una fila por función nueva o cambiada, también cuando no hay error. El caso es concreto, nunca "casos borde".

| `file:line` | Filas aplicadas | Caso más peligroso que probé | Qué pasa | Evidencia |
|---|---|---|---|---|
| `refund.go:75` | a, b, d | el cliente se desconecta después de devolver el dinero | ❌ no se guarda y el reintento devuelve dos veces | test temporal / `refund.go:75` → `store.go:40` |

### 🔌 Contratos externos (check 28)

| Llamada | Punto | Código (`file:line`) | Fuente oficial (cita y versión) | Resultado |
|---|---|---|---|---|
| `POST /refunds` | códigos de éxito | `refund.go:41` solo 200 | guía v3 §4.2: "201 Created" | ❌ |
| `POST /refunds` | estados | `status.go:12` | no la encontré | ⚠️ NO VERIFICADO |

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
| Búsqueda de errores reales (check 27) | ✅/❌/⚠️ | {N} funciones revisadas, {K} errores, {J} sin confirmar; tabla propia |
| Contratos externos contra su fuente oficial (check 28) | ✅/❌/⚠️/N/A | {N} comparados, {M} diferencias, {K} sin fuente; tabla propia |
| Pruebas puestas a prueba (Step 0.3c) | ✅/❌/⚠️/N/A | {N} cambios a propósito, {M} detectados, {K} sin detectar; lista con `file:line` debajo de la tabla |
| `golangci-lint run ./...` | ✅/❌/⚠️ | comparado contra `origin/main` |
| `go test -race` | ✅/N/A | sólo si el diff toca concurrencia |
| Modernización (`go fix -diff`) | ✅/❌/N/A | |
| Vulnerabilidades alcanzables (`govulncheck`) | ✅/❌/⚠️ | {N} del PR / {M} ya en la base |
| Versión de Go con los últimos parches de seguridad (Step 0.2b) | ✅/❌/⚠️ | go{actual} / go{último}; nota, no cambia el resultado |
| Impacto en llamadores y validaciones borradas | ✅/❌/⚠️/N/A | |
| CI en el último commit, Sonar incluido (Step 0.5c) | ✅/❌/⚠️/N/A | check en rojo y su causa |
| Comentarios abiertos de CodeRabbit, Sonar y personas (Step 0.5c) | ✅/❌/⚠️ | {n} reales / {n} no aplican, con la razón de cada uno |
| Mergeable contra la base (atraso / conflictos, Step 0.5b) | ✅/❌/⚠️ | commits de atraso; archivos en conflicto |
| **go-bricks** | | |
| Sin tipos reinventados | ✅/❌/⚠️ | |
| rawQuery / SQL safety | ✅/❌/⚠️ | |
| `// SECURITY: Manual SQL review completed` en cada door raw-SQL | ✅/❌/N/A | {N} hits en el diff / {M} sin anotar |
| Logs PCI (PAN/CVV/exp/token, `Principal`, panic por `%T`) | ✅/❌/⚠️ | |
| Secretos comparados en tiempo constante | ✅/❌/N/A | |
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
| Documentos del repo contra el cambio (check 23) | ✅/❌/⚠️ | {N} documentos comparados, {M} contradicciones |
| Hallazgos puestos a prueba (check 18a) | ✅/⚠️ | {N} descartados; cada uno con su razón y su evidencia debajo de la tabla |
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

{Fast-path 1-10 y checks 1-28: ejecutado con su evidencia, N/A con razón, o `❌ NO EJECUTADO`; más las filas de Step 0.5c, Step 0.5d,
archivos sobrescritos y `code` lanzado}
```
