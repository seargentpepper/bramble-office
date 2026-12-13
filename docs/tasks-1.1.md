# Desglose de Tareas — Keydeck Desktop (Iteración 1.1)

---

### `T-101` — Empaquetar `bin/{ffmpeg,ffprobe,ffplay}.exe` en GitHub Actions
- **Requirement anchors:** `REQ-110`, `REQ-115`
- **Slice type:** `vertical` (empaquetado completo de herramientas de video en el artefacto Windows)
- **Independently verifiable:** `sí` — Step de verificación en `.github/workflows/build.yml` ejecutando `out/keydeck/bin/ffmpeg.exe -hide_banner -encoders`.
- **Dependencies:** Ninguna
- **Acceptance criteria:**
  - "Detección automática desde la subcarpeta local del ejecutable; cero escrituras en la carpeta de instalación; arranque fluido sin ventanas de consola."
- **Files affected:** `.github/workflows/build.yml`

---

### `T-102` — Limpiar diagnóstico, perfil sin FFmpeg y pestañas en `settings.rs`
- **Requirement anchors:** `REQ-111`
- **Slice type:** `vertical` (UI + test unitario de perfil sin FFmpeg)
- **Independently verifiable:** `sí` — `cargo test -p kn-app gpu_profile_label_clarity` en GitHub Actions.
- **Dependencies:** Ninguna
- **Acceptance criteria:**
  - "Ausencia de contador incremental en pantalla; mensaje `"FFmpeg not found"` sin afirmar ausencia de AV1 cuando no se ha sondeado; pestañas visibles sin recorte."
- **Files affected:** `keynote-linux/crates/kn-app/src/settings.rs`, `keynote-linux/crates/kn-app/src/motion_gpu.rs`

---

### `T-103` — Sincronizar códec, `pix_fmt` compatible y notificación sencilla en `export.rs`
- **Requirement anchors:** `REQ-112`, `REQ-114`
- **Slice type:** `vertical` (lógica de exportación + tests unitarios)
- **Independently verifiable:** `sí` — `cargo test -p kn-app export_codec_selection_and_fallback` en GitHub Actions.
- **Dependencies:** Ninguna
- **Acceptance criteria:**
  - "El códec inicial del diálogo coincide con la preferencia guardada en Ajustes."
  - "Exportación exitosa en hardware NVIDIA/Intel/AMD y en fallback CPU; mensaje comprensible para cualquier usuario."
- **Files affected:** `keynote-linux/crates/kn-app/src/export.rs`

---

### `T-104` — Reemplazar llamadas crudas a `ffmpeg` en `play.rs` y `mediabrowser.rs`
- **Requirement anchors:** `REQ-113`, `REQ-110`
- **Slice type:** `horizontal` (unificación de resolución de binarios)
- **Independently verifiable:** `sí` — `Select-String -Path keynote-linux\crates\*.rs -Pattern 'Command::new\("ff'` devuelve 0 coincidencias fuera de tests.
- **Dependencies:** Ninguna
- **Acceptance criteria:**
  - "Cero llamadas directas sin resolver al ejecutable del sistema y cero parpadeos de consola."
- **Files affected:** `keynote-linux/crates/kn-app/src/play.rs`, `keynote-linux/crates/kn-app/src/mediabrowser.rs`

---

### `T-105` — Live Video en Windows vía DirectShow (`-f dshow`) con caché asíncrona
- **Requirement anchors:** `REQ-116`, `REQ-113`, `REQ-115`
- **Slice type:** `vertical` (enumeración no bloqueante + captura DirectShow en Windows + botón Refresh)
- **Independently verifiable:** `sí` — `cargo test -p kn-ui parse_dshow_cameras` en GitHub Actions.
- **Dependencies:** `T-101`
- **Acceptance criteria:**
  - "Lista de cámaras detectadas disponible sin bloquear la UI; cambio de cámara reinicia la vista previa limpiamente; comportamiento de Linux preservado sin cambios."
- **Files affected:** `keynote-linux/crates/kn-ui/src/media.rs`, `keynote-linux/crates/kn-app/src/inspector.rs`, `keynote-linux/crates/kn-app/src/app.rs`, `docs/debt-register.md`

---

### `T-106` — Validación en GitHub Actions y prueba en vivo (Portable / `Program Files`)
- **Requirement anchors:** `REQ-110`, `REQ-111`, `REQ-112`, `REQ-113`, `REQ-114`, `REQ-115`, `REQ-116`
- **Slice type:** `vertical` (cierre de iteración en la nube + prueba en vivo)
- **Independently verifiable:** `sí` — Workflow `Build Keydeck Desktop` en verde + descarga y prueba de `Keydeck-windows-x86_64.zip`.
- **Dependencies:** `T-101`..`T-105`
- **Acceptance criteria:**
  - "Flujo de integración continua en verde y sin regresiones en plataformas no modificadas."
- **Files affected:** `.github/workflows/build.yml`
