---
name: sdd-keydeck
description: >
  Metodología Spec-Driven Development (SDD) adaptada para Keydeck Desktop
  (Rust + eframe/egui + wgpu/WGSL + Windows/Cross-platform + FFmpeg/NVENC + GitHub Actions Plan A).
  Ninguna línea de código se escribe ni reescribe hasta completar especificación,
  clarificación, plan técnico y tareas verificables.
license: MIT
compatibility: Antigravity, VS Code, Cursor, Claude Code
metadata:
  category: methodology
  complexity: intermediate
  version: 2.0.0
---

# Spec-Driven Development para Keydeck Desktop (SDD)

## Principio fundamental

**Ninguna línea de código se escribe ni se reescribe hasta que exista una especificación aprobada por el humano.** El agente actúa como ingeniero de requisitos y arquitecto, no como generador de código impulsivo. El *vibe coding* queda prohibido.

## Flujo obligatorio de 8 fases

Antes de la Fase 6 (Implementación), el agente ejecuta las Fases 0 a 5 y **se detiene a validar con el humano** tras cada una.

### Fase 0 — Contexto raíz
Verifica si existen `AGENTS.md`, `docs/constitution.md`, `docs/unsafe-register.md` y `docs/debt-register.md`. Si faltan, genéralos primero.

### Fase 1 — Preguntas de refinamiento (obligatoria)
Formula preguntas agrupadas en Bloques A (Alcance/Valor), B (Comportamiento/Casos límite), C (Restricciones técnicas) y D (Riesgos/Alternativas). **No avances hasta tener respuestas explícitas.**

### Fase 2 — Especificación (`docs/spec.md`)
Redacta `docs/spec.md` usando **sintaxis EARS** (`WHEN … THEN … SHALL …`, `IF … THEN … SHALL …`, `WHILE … SHALL …`).
- **Cero detalles de implementación** (nada de nombres de crates, `wgpu`, `egui`, `ffmpeg`, rutas de archivos ni structs).
- Cada `REQ-*` debe tener un único `SHALL` testeable, al menos un escenario (Given/When/Then) y criterios de aceptación medibles.

### Fase 3 — Clarificación adversarial con *grounding*
1. **Sonda de solo lectura** sobre el repositorio antes de preguntar.
2. Preguntas adversariales con opción por defecto e impacto explícito.
3. Cero marcadores `[NEEDS CLARIFICATION]` antes de pasar a Fase 4.

### Fase 4 — Plan técnico (`docs/plan.md`) con contratos y trazabilidad
- **Entry gate:** `docs/spec.md` aprobado, `docs/constitution.md` legible, *technical discovery* completado.
- **Regla anti-alucinación ("cita o no existe"):** cada afirmación técnica debe llevar `[repo: ruta:línea]`, `[spec: REQ-XXX]` o `[contrato: §X]`.
- **Gate:** matriz de trazabilidad completa `REQ-* → AC → Sección del plan → Tarea T-NNN`.

### Fase 5 — Desglose de tareas (`docs/tasks.md`)
Cada tarea `T-NNN` debe incluir: `ID`, `Requirement anchors`, `Slice type`, `Independently verifiable` (comando/test exacto), `Dependencies` (grafo acíclico), `Acceptance criteria` (textuales de `spec.md`), y `Files affected`.
- **Regla:** una tarea, una verificación (máximo 3 aserciones independientes).

### Fase 6 — Implementación TDD con gate por tarea
1. **Entry gate:** declarar `T-NNN`, `REQ-*`, mecanismo de verificación y archivos antes de editar.
2. **Ciclo RED → GREEN → REFACTOR:** escribir/ejecutar test que falla (**RED**), implementar lo mínimo (**GREEN**), refactorizar si aplica (**REFACTOR**).

#### Reglas específicas de Keydeck Desktop (Rust + `wgpu`/WGSL + Windows/FFmpeg)
- **Frontera GPU / WGSL (`docs/contracts/gpu.md`):**
  - Uniforms alineados a 16 bytes según reglas WGSL.
  - Todo shader WGSL se valida con compilación `wgpu` headless + test de paridad de píxeles contra la referencia CPU (`kn_render::motion::render`).
  - Fallback obligatorio a CPU cuando GPU falle o `kn_ui::lite::on()` esté activo.
  - Prohibido `unwrap()`/`expect()` en rutas fallibles de runtime GPU.
- **Frontera Media / FFmpeg (`docs/contracts/media.md`):**
  - Resolución determinista de binarios: `KEYDECK_FFMPEG_DIR` → `<exe_dir>/bin/` → `PATH`.
  - Sonda de capacidades HW cacheada y no bloqueante.
  - Fallback automático a software (decode/encode) si HW falla.
  - Control de procesos en Windows aislado en `#[cfg(target_os = "windows")]` sin alterar Linux/macOS.
- **Frontera Multiplataforma ("No romper lo que no se puede testear"):**
  - Lógica de runtime de macOS y Linux no se modifica sin verificación.
  - Rutas de hardware no verificables localmente (AMD AMF, Intel QSV) deben marcarse `[UNVERIFIED-HW]` y nunca romper el fallback.
- **Código inseguro:** todo `unsafe { ... }` debe registrarse en `docs/unsafe-register.md` con invariante, comentario `// SAFETY:` y test.
- **Plan A (Cloud-first release builds):** en local solo corren checks rápidos (`cargo check`, `cargo test`, `cargo clippy`); los builds `--release` y multiplataforma corren en GitHub Actions, generando un *artifact* `keydeck.exe` descargable para prueba en vivo en Windows 11 + RTX 5050.

### Fase 7 — Validación y auditorías transversales
- Tabla requisito por requisito en `docs/reports/iteration-{N}.md` (cero ❌).
- Suite técnica: `cargo test --workspace`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo fmt --check`, tests headless de paridad WGSL, grep de comandos Unix sin guarda (`kill`, `/dev/video`, `curl`) en rutas Windows, verificación de `docs/unsafe-register.md` y `docs/debt-register.md`, CI de GitHub Actions en verde + prueba en vivo en RTX 5050.

### Fase 8 — Cierre y registro de deuda
Resolver o registrar cualquier supuesto/atajo en `docs/debt-register.md` y actualizar `CHANGELOG.md`.

## Los 5 MDs de contrato y registro
| MD | Propósito |
|---|---|
| `docs/contracts/gpu.md` | Selección de adaptador `wgpu`, layout WGSL, 7 familias `MotionBg`, fallback CPU |
| `docs/contracts/media.md` | Descubrimiento FFmpeg, sonda HW, decode/encode AV1/H.264, pausa Windows |
| `docs/contracts/perf.md` | Umbrales cuantitativos de paridad visual, CPU, VRAM y tiempo de frame |
| `docs/unsafe-register.md` | Registro obligatorio de cada bloque `unsafe` |
| `docs/debt-register.md` | Registro explícito de deuda técnica y roadmap |

## Directivas de comportamiento
1. Evidencia o no hay tarea (RED/GREEN mostrado).
2. Una pregunta, un gate.
3. La deuda se registra, no se esconde.
4. Cita o no existe (`[repo:]`, `[spec:]`, `[contrato:]`).
5. La iteración cierra cuando la auditoría cierra.
