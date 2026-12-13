# Desglose de Tareas — Keydeck Desktop (Iteración 1)

Cada tarea es una unidad de verificación independiente (`RED → GREEN → REFACTOR`) con anclas obligatorias a `docs/spec.md`.

---

### `T-001` — Refactorizar CI e instaladores solo para Keydeck Desktop (Plan A)
- **Requirement anchors:** `REQ-001`, `REQ-013`, `REQ-014`
- **Slice type:** `vertical` (entrega pipeline CI operativo para Keydeck-only y artefacto Windows descargable)
- **Independently verifiable:** `sí` — `Select-String -Path .github\workflows\build.yml,install.ps1,install.sh -Pattern "numbers-linux|pages-linux|notes-linux|values\.exe|letters\.exe"` devuelve 0 coincidencias; sintaxis YAML válida.
- **Dependencies:** Ninguna
- **Acceptance criteria:**
  - "Ausencia total de carpetas y descriptores de otras aplicaciones de la suite en la raíz y en empaquetado."
  - "Flujo de construcción en verde y artefacto ejecutable funcional."
  - "Cero regresiones de compilación o ejecución en plataformas no modificadas."
- **Files affected:** `.github/workflows/build.yml`, `install.ps1`, `install.sh`

---

### `T-002` — Resolución determinista de FFmpeg y script `scripts/setup-dev.ps1`
- **Requirement anchors:** `REQ-009`
- **Slice type:** `vertical` (descubrimiento de binarios + script reproducible de entorno)
- **Independently verifiable:** `sí` — `cargo test -p kn-ui resolve_tool` en verde.
- **Dependencies:** Ninguna
- **Acceptance criteria:**
  - "Resolución consistente en entorno local y empaquetado portable."
- **Files affected:** `keynote-linux/crates/kn-ui/src/media.rs`, `scripts/setup-dev.ps1`

---

### `T-003` — Sonda cacheada de capacidades HW FFmpeg + etiquetas `[UNVERIFIED-HW]`
- **Requirement anchors:** `REQ-005`, `REQ-014`
- **Slice type:** `horizontal` (capa de diagnóstico de medios consumida por Settings y Export)
- **Independently verifiable:** `sí` — `cargo test -p kn-ui parse_hw_caps` en verde.
- **Dependencies:** `T-002`
- **Acceptance criteria:**
  - "Los datos mostrados coinciden con el hardware y herramientas reales del sistema en menos de 1 segundo sin bloquear la interfaz."
  - "En diagnóstico se muestra una etiqueta de hardware no verificado para rutas de fabricantes distintos al probado localmente."
- **Files affected:** `keynote-linux/crates/kn-ui/src/media.rs`

---

### `T-004` — Persistencia y valores por defecto `Auto` en `Settings`
- **Requirement anchors:** `REQ-002`, `REQ-003`, `REQ-006`
- **Slice type:** `horizontal` (modelo y persistencia de configuración)
- **Independently verifiable:** `sí` — `cargo test -p kn-app settings_gpu_roundtrip` en verde.
- **Dependencies:** Ninguna
- **Acceptance criteria:**
  - "La pestaña es accesible, persiste los cambios entre sesiones y no altera el funcionamiento de las pestañas existentes."
  - "0 cierres inesperados ante ausencia de GPU dedicada o de codificadores por hardware."
  - "La preferencia se guarda en disco y se aplica en el arranque siguiente."
- **Files affected:** `keynote-linux/crates/kn-app/src/settings.rs`

---

### `T-005` — Configuración `wgpu_options` y captura de diagnóstico GPU en arranque
- **Requirement anchors:** `REQ-005`, `REQ-006`, `REQ-014`
- **Slice type:** `vertical` (selección real de adaptador/backend `wgpu` al iniciar)
- **Independently verifiable:** `sí` — `cargo test -p kn-ui wgpu_options_mapping` y `cargo check -p kn-app` en verde.
- **Dependencies:** `T-004`
- **Acceptance criteria:**
  - "La preferencia se guarda en disco y se aplica en el arranque siguiente."
  - "Los datos mostrados coinciden con el hardware y herramientas reales del sistema en menos de 1 segundo sin bloquear la interfaz."
  - "Cero regresiones de compilación o ejecución en plataformas no modificadas."
- **Files affected:** `keynote-linux/crates/kn-ui/src/gpu.rs`, `keynote-linux/crates/kn-app/src/lib.rs`, `keynote-linux/crates/kn-app/src/app.rs`

---

### `T-006` — Pipeline WGSL de fondos dinámicos (`Linear`, `Diffusion`, `Spheres`, `post()`) + paridad headless
- **Requirement anchors:** `REQ-007`, `REQ-008`
- **Slice type:** `vertical` (shader WGSL + test headless offscreen contra CPU)
- **Independently verifiable:** `sí` — `cargo test -p kn-app motion_gpu_parity_basic` en verde (`MAE <= 2.0/255`, `p99 <= 5/255`).
- **Dependencies:** Ninguna
- **Acceptance criteria:**
  - "Error medio absoluto por canal ≤ 2.0/255 y percentil 99 ≤ 5/255 frente a la referencia en las 7 familias."
- **Files affected:** `keynote-linux/crates/kn-app/src/shaders/motion_bg.wgsl`, `keynote-linux/crates/kn-app/src/motion_gpu.rs`, `keynote-linux/crates/kn-app/src/lib.rs`

---

### `T-007` — Familias WGSL de columnas (`Terrain`, `Flyover`, `Waves`, `WavesSym`) + paridad headless
- **Requirement anchors:** `REQ-007`, `REQ-008`
- **Slice type:** `vertical` (completa las 7 familias en WGSL con verificación de píxeles)
- **Independently verifiable:** `sí` — `cargo test -p kn-app motion_gpu_parity_columns` en verde (`MAE <= 2.0/255`, `p99 <= 5/255`).
- **Dependencies:** `T-006`
- **Acceptance criteria:**
  - "Error medio absoluto por canal ≤ 2.0/255 y percentil 99 ≤ 5/255 frente a la referencia en las 7 familias."
- **Files affected:** `keynote-linux/crates/kn-app/src/shaders/motion_bg.wgsl`, `keynote-linux/crates/kn-app/src/motion_gpu.rs`

---

### `T-008` — Integración de `motion_gpu` en Editor (`canvas.rs`) y Presentación (`play.rs`) con fallback CPU
- **Requirement anchors:** `REQ-003`, `REQ-007`, `REQ-008`
- **Slice type:** `vertical` (conecta el render GPU en vivo y elimina llamadas CPU por frame)
- **Independently verifiable:** `sí` — `cargo test -p kn-app motion_gpu_fallback` y `cargo check -p kn-app` en verde.
- **Dependencies:** `T-004`, `T-007`
- **Acceptance criteria:**
  - "0 llamadas por segundo al renderizador de fondos en procesador y uso estacionario de CPU ≤ 5% a 60 cuadros por segundo."
  - "0 cierres inesperados ante ausencia de GPU dedicada o de codificadores por hardware."
- **Files affected:** `keynote-linux/crates/kn-app/src/canvas.rs`, `keynote-linux/crates/kn-app/src/play.rs`, `keynote-linux/crates/kn-app/src/motion_gpu.rs`

---

### `T-009` — Reproducción de video con decodificación HW (`d3d11va`/`cuda`, AV1) y fallback software
- **Requirement anchors:** `REQ-003`, `REQ-010`, `REQ-014`
- **Slice type:** `vertical` (decodificación HW con reintento automático a CPU)
- **Independently verifiable:** `sí` — `cargo test -p kn-ui video_decode_args_and_fallback` en verde.
- **Dependencies:** `T-003`
- **Acceptance criteria:**
  - "Reproducción fluida sin errores visibles ante fallo de hardware."
  - "0 cierres inesperados ante ausencia de GPU dedicada o de codificadores por hardware."
  - "Cero regresiones de compilación o ejecución en plataformas no modificadas."
- **Files affected:** `keynote-linux/crates/kn-ui/src/media.rs`, `keynote-linux/crates/kn-app/src/play.rs`

---

### `T-010` — Pausa y reanudación sincronizada de video/audio nativa en Windows
- **Requirement anchors:** `REQ-012`, `REQ-014`
- **Slice type:** `vertical` (aislada en `#[cfg(target_os = "windows")]`)
- **Independently verifiable:** `sí` — `cargo test -p kn-ui windows_process_suspend_resume` en verde.
- **Dependencies:** `T-002`
- **Acceptance criteria:**
  - "El audio no continúa sonando en segundo plano mientras el video está pausado."
  - "Cero regresiones de compilación o ejecución en plataformas no modificadas."
- **Files affected:** `keynote-linux/crates/kn-ui/src/media.rs`, `docs/unsafe-register.md`

---

### `T-011` — Exportación de video AV1/H.264 con encoders HW y fallback automático
- **Requirement anchors:** `REQ-003`, `REQ-011`, `REQ-014`
- **Slice type:** `vertical` (selector de códec en diálogo Exportar + pipeline `ffmpeg` con fallback)
- **Independently verifiable:** `sí` — `cargo test -p kn-app export_codec_selection_and_fallback` en verde.
- **Dependencies:** `T-003`, `T-004`
- **Acceptance criteria:**
  - "Exportación exitosa en hardware compatible y fallback limpio en equipos sin soporte."
  - "0 cierres inesperados ante ausencia de GPU dedicada o de codificadores por hardware."
  - "Cero regresiones de compilación o ejecución en plataformas no modificadas."
- **Files affected:** `keynote-linux/crates/kn-app/src/export.rs`

---

### `T-012` — Pestaña *Performance & GPU* en `Settings` con diagnóstico y reinicio seguro
- **Requirement anchors:** `REQ-002`, `REQ-004`, `REQ-005`, `REQ-014`
- **Slice type:** `vertical` (UI completa de pestaña, diagnóstico y modal de guardar antes de reiniciar)
- **Independently verifiable:** `sí` — `cargo test -p kn-app settings_restart_dirty_check` y `cargo check -p kn-app` en verde.
- **Dependencies:** `T-003`, `T-004`, `T-005`, `T-008`
- **Acceptance criteria:**
  - "La pestaña es accesible, persiste los cambios entre sesiones y no altera el funcionamiento de las pestañas existentes."
  - "El aviso y el botón aparecen solo cuando hay un cambio pendiente que requiere reinicio; los cambios se guardan antes de relanzar."
  - "Los datos mostrados coinciden con el hardware y herramientas reales del sistema en menos de 1 segundo sin bloquear la interfaz."
- **Files affected:** `keynote-linux/crates/kn-app/src/settings.rs`, `keynote-linux/crates/kn-app/src/app.rs`

---

### `T-013` — Auditoría transversal Fase 7, CI en la nube, prueba RTX 5050 e informe final
- **Requirement anchors:** `REQ-001`, `REQ-002`, `REQ-003`, `REQ-004`, `REQ-005`, `REQ-006`, `REQ-007`, `REQ-008`, `REQ-009`, `REQ-010`, `REQ-011`, `REQ-012`, `REQ-013`, `REQ-014`
- **Slice type:** `vertical` (validación integral de cierre)
- **Independently verifiable:** `sí` — `cargo test --workspace`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo fmt --check`, CI verde y validación en vivo del artefacto `keydeck.exe` en RTX 5050.
- **Dependencies:** `T-001`..`T-012`
- **Acceptance criteria:**
  - Todos los criterios de `REQ-001`..`REQ-014` en estado ✅ en `docs/reports/iteration-1.md`.
- **Files affected:** `docs/reports/iteration-1.md`, `docs/debt-register.md`, `CHANGELOG.md`

---

## Checklist de Salida (Fase 5.3)
- [x] Cada `REQ-001`..`REQ-014` está cubierto por al menos una tarea.
- [x] Ninguna tarea carece de `Requirement anchors`.
- [x] Cada tarea tiene mecanismo de verificación independiente nombrado.
- [x] Las dependencias forman un grafo acíclico.
- [x] Todas las rutas existen en el repo o están declaradas en `docs/plan.md`.
- [x] Criterios de aceptación citados textualmente desde `docs/spec.md`.
