# Plan Técnico — Keydeck Desktop (Iteración 1: Rendimiento GPU, Video HW/AV1 y Enfoque Keydeck)

## 0. Restricciones Globales
- **Workspace Rust:** `keynote-linux/` con `wgpu 30.0.1`, `egui-wgpu 0.37.0`, `bytemuck 1.25.2`, `windows-sys 0.61.2` ya presentes `[repo: keynote-linux/Cargo.lock:305-4521]`.
- **Plan A (Cloud-first):** Prohibido ejecutar `cargo build --release` en local; GitHub Actions compila `--release` y publica `keydeck.exe` descargable `[contrato: docs/constitution.md §6]`.
- **No regresión multiplataforma:** El comportamiento de macOS y Linux se preserva intacto; el código exclusivo de Windows se aísla bajo `#[cfg(target_os = "windows")]`; rutas de otros fabricantes (AMD AMF, Intel QSV) se marcan `[UNVERIFIED-HW]` `[contrato: docs/constitution.md §1]`.
- **Umbrales de paridad y rendimiento:** MAE ≤ 2.0/255 y p99 ≤ 5/255 en las 7 familias `MotionBg`; 0 llamadas/s a `kn_render::motion::render` en CPU cuando GPU está activo; CPU ≤ 5% a 60 FPS en RTX 5050 `[contrato: docs/contracts/perf.md §1-§2]`.

---

## 1. Contexto y Anclaje (*Technical Discovery*)
- Arranque y `eframe::NativeOptions`: `[repo: keynote-linux/crates/kn-app/src/lib.rs:137-155]`
- Reintento de backend gráfico (`WGPU_BACKEND`): `[repo: keynote-linux/crates/kn-ui/src/gpu.rs:1-26]`
- Detección de adaptador software (`is_software`, `detect`): `[repo: keynote-linux/crates/kn-ui/src/lite.rs:45-68]` y llamada en `[repo: keynote-linux/crates/kn-app/src/app.rs:2557]`
- Fondos dinámicos en CPU (`MotionBg`, 7 familias + `post`): `[repo: keynote-linux/crates/kn-render/src/motion.rs:1-522]`, worker `[repo: keynote-linux/crates/kn-app/src/textures.rs:590-740]`, editor `[repo: keynote-linux/crates/kn-app/src/canvas.rs:529-538]`, presentación `[repo: keynote-linux/crates/kn-app/src/play.rs:1260-1273]`
- Ajustes (`Settings`, persistencia `settings.txt` y pestañas): `[repo: keynote-linux/crates/kn-app/src/settings.rs:9-271]`, `[repo: keynote-linux/crates/kn-app/src/settings.rs:297-470]`
- Estado sin guardar y modal de confirmación: `App::any_dirty()` `[repo: keynote-linux/crates/kn-app/src/app.rs:698-700]`, modal/save `[repo: keynote-linux/crates/kn-app/src/app.rs:1176-1208]`, `App::save()` `[repo: keynote-linux/crates/kn-app/src/app.rs:1332]`
- Reproducción y pausa de video: `[repo: keynote-linux/crates/kn-ui/src/media.rs:158-164]`, `[repo: keynote-linux/crates/kn-ui/src/media.rs:392-403]`
- Exportación de video: `[repo: keynote-linux/crates/kn-app/src/export.rs:14-80]`, `[repo: keynote-linux/crates/kn-app/src/export.rs:184-227]`, `[repo: keynote-linux/crates/kn-app/src/export.rs:559-634]`
- Workflow CI: `[repo: .github/workflows/build.yml:1-289]`

---

## 2. Arquitectura y Componentes

1. **Selección GPU y Diagnóstico (`kn-ui::gpu` extendido):**
   - Extiende `[repo: keynote-linux/crates/kn-ui/src/gpu.rs:1-26]` con `GpuPowerPref`, `GpuBackendPref`, `GpuRuntimeInfo` (capturado junto a `lite::detect` en `app.rs:2557`) y `build_wgpu_options(power, backend) -> eframe::egui_wgpu::WgpuConfiguration`.
   - `[spec: REQ-005]`, `[spec: REQ-006]`, `[contrato: docs/contracts/gpu.md §2]`.

2. **Renderizador WGSL de Fondos Dinámicos (`kn-app::motion_gpu`, módulo nuevo):**
   - *Justificación:* No existe ningún shader WGSL ni `egui_wgpu::CallbackTrait` en el repositorio.
   - Implementa `MotionBgCallback` (`egui_wgpu::CallbackTrait`) + `MotionGpuPipeline` cacheado en `egui_wgpu::CallbackResources`.
   - Shader fragment puro `keynote-linux/crates/kn-app/src/shaders/motion_bg.wgsl` (compatible con DX12, Vulkan, OpenGL y Metal) con las 7 familias (`Linear`, `Terrain` broad/ridges, `Flyover`, `Diffusion`, `Waves`, `WavesSym`, `Spheres`) y `post()`. Las familias basadas en columnas evalúan altura de cresta e iluminación por diferencias finitas directamente en fragmento.
   - Fallback automático a `MotionTex` CPU si `gpu_motion_bg == false`, `kn_ui::lite::on()`, o falla el pipeline.
   - `[spec: REQ-007]`, `[spec: REQ-008]`, `[contrato: docs/contracts/gpu.md §3-§4]`.

3. **Resolución FFmpeg, Sonda HW y Pausa Nativa Windows (`kn-ui::media` extendido):**
   - `resolve_tool(name)` con orden `KEYDECK_FFMPEG_DIR` → `<exe_dir>/bin/` → `PATH`.
   - `HwMediaCaps` y sonda asíncrona `probe_hw_caps()` (parsea `ffmpeg -hwaccels` y `ffmpeg -encoders`; etiqueta AMD AMF / Intel QSV como `[UNVERIFIED-HW]`).
   - `VideoHwMode` (`Auto`, `D3d11va`, `Cuda`, `Software`) en `worker()` con reintento automático en software si `ffmpeg` falla antes de entregar el primer frame.
   - Pausa/reanudación nativa en `#[cfg(target_os = "windows")]` mediante Win32 ToolHelp32 (`CreateToolhelp32Snapshot`, `Thread32First`/`Next`, `OpenThread`, `SuspendThread`/`ResumeThread` vía `windows-sys`) registrada en `docs/unsafe-register.md`, manteniendo `kill -STOP`/`-CONT` intacto bajo `#[cfg(unix)]`.
   - Script reproducible `scripts/setup-dev.ps1` para desarrolladores Windows.
   - `[spec: REQ-009]`, `[spec: REQ-010]`, `[spec: REQ-012]`, `[spec: REQ-014]`, `[contrato: docs/contracts/media.md §2-§5]`.

4. **Exportación AV1 / HW (`kn-app::export` extendido):**
   - `ExportCodec` (`H264`, `Av1`) y `ExportEncoderPref` (`Auto`, `Nvenc`, `Amf`, `Qsv`, `Software`), resueltos contra `HwMediaCaps` con fallback (`av1_nvenc` → `libsvtav1` → `libx264`; `h264_nvenc` → `libx264`) y notificación al usuario.
   - Selector de códec en `export::dialog` inicializado desde `Settings::export_codec`.
   - `[spec: REQ-011]`, `[contrato: docs/contracts/media.md §4.2]`.

5. **Pestaña *Performance & GPU* y Reinicio Seguro (`kn-app::settings` + `kn-app::app`):**
   - Nuevos campos en `Settings` (`settings.txt`): `gpu_power`, `gpu_backend`, `gpu_motion_bg` (default `true`), `video_hw_accel`, `export_codec`.
   - Nueva pestaña `"Performance & GPU"` en `settings_window`, con tarjeta de diagnóstico en vivo y banner de reinicio cuando `gpu_power` o `gpu_backend` difieren del arranque.
   - Botón **"Restart Keydeck"** verifica `App::any_dirty()`: si hay cambios sin guardar, abre modal (`Save & Restart` / `Restart Without Saving` / `Cancel`); si está limpio, guarda ajustes y relanza `current_exe()`.
   - `[spec: REQ-002]`, `[spec: REQ-003]`, `[spec: REQ-004]`, `[spec: REQ-005]`.

6. **CI Cloud-First Keydeck-Only (`.github/workflows/build.yml`, `install.ps1`, `install.sh`):**
   - Elimina referencias a `numbers-linux`, `pages-linux`, `notes-linux`, `*_mobile` y `web`.
   - Dispara build Windows + *artifact* `keydeck.exe` en `workflow_dispatch`, `pull_request` y `push` a `main`/tags, conservando jobs `linux` y `macos` solo para Keydeck.
   - `[spec: REQ-001]`, `[spec: REQ-013]`, `[spec: REQ-014]`.

---

## 3. Interfaces y Contratos
- `[contrato: §3.1]` `kn_ui::gpu`:
  - `pub enum GpuPowerPref { Auto, HighPerformance, LowPower }`
  - `pub enum GpuBackendPref { Auto, Dx12, Vulkan, Gl }`
  - `pub struct GpuRuntimeInfo { pub adapter_name: String, pub backend: String, pub device_type: String, pub is_software: bool }`
  - `pub fn build_wgpu_options(power: GpuPowerPref, backend: GpuBackendPref) -> eframe::egui_wgpu::WgpuConfiguration`
- `[contrato: §3.2]` `kn_app::motion_gpu`:
  - `#[repr(C)] #[derive(Clone, Copy, bytemuck::Pod, bytemuck::Zeroable)] pub struct MotionUniforms` (alineado a 16 bytes: `params0..params7: [f32; 4]`, `stops: [[f32; 4]; 16]`).
  - `pub fn paint(painter: &egui::Painter, rect: egui::Rect, bg: &MotionBg, t: f32, t_real: f32) -> bool` (devuelve `false` si debe usar fallback CPU).
- `[contrato: §3.3]` `kn_ui::media`:
  - `pub enum VideoHwMode { Auto, D3d11va, Cuda, Software }`
  - `pub struct HwMediaCaps { pub ffmpeg_path: Option<PathBuf>, pub hwaccels: Vec<String>, pub encoders: Vec<String> }`
  - `pub fn resolve_tool(name: &str) -> PathBuf`
  - `pub fn probe_hw_caps_async() -> &'static Mutex<Option<HwMediaCaps>>`
- `[contrato: §3.4]` `kn_app::export`:
  - `pub enum ExportCodec { H264, Av1 }`
  - `pub enum ExportEncoderPref { Auto, Nvenc, Amf, Qsv, Software }`

---

## 4. Modelo de Datos y Flujo
- **Persistencia (`settings.txt`):** claves `gpu_power=auto|high|low`, `gpu_backend=auto|dx12|vulkan|gl`, `gpu_motion_bg=true|false`, `video_hw_accel=auto|d3d11va|cuda|software`, `export_codec=h264|av1`.
- **Ciclo de arranque:** `Settings::load()` → `build_wgpu_options()` → `eframe::run_native()` → primer frame `lite::detect()` + `gpu::capture_runtime_info()` + `media::probe_hw_caps_async()`.
- **Flujo de renderizado de fondo:** `canvas.rs` / `play.rs` → si `settings.gpu_motion_bg && !lite::on() && motion_gpu::paint(...)` → GPU directo; en caso contrario → `app.motion_tex.get(...)` (CPU).

---

## 5. Estrategia de Pruebas (TDD RED → GREEN)
- **Paridad WGSL (`T-006`, `T-007`):** Tests headless `wgpu` offscreen que compilan `motion_bg.wgsl`, renderizan cada una de las 7 familias en `t = 0.0` y `t = 2.5` (`grain = 0.0`), leen el framebuffer RGBA y validan `MAE <= 2.0` y `p99 <= 5` frente a `kn_render::motion::render`.
- **Settings y Restart (`T-004`, `T-012`):** Tests unitarios de serialización/deserialización `Auto` y detección de cambio pendiente de reinicio.
- **Media & Export (`T-002`, `T-003`, `T-009`, `T-010`, `T-011`):** Tests de precedencia `resolve_tool`, parser de `hwaccels`/`encoders`, selección de argumentos `ffmpeg` con fallback, y test de suspensión/reanudación de proceso hijo en Windows.

---

## 6. Secuenciación y Dependencias (DAG Acíclico)
- `T-001` (CI/Instaladores) — independiente.
- `T-002` (Resolución FFmpeg + `setup-dev.ps1`) → `T-003` (Sonda HW) → `T-009` (Decode HW/AV1) & `T-011` (Export AV1/HW).
- `T-004` (Settings) → `T-005` (`wgpu_options` + diagnóstico) → `T-012` (Pestaña Settings + Restart).
- `T-006` (Pipeline WGSL + 3 familias) → `T-007` (4 familias columnas) → `T-008` (Integración `canvas.rs`/`play.rs` + fallback) → `T-012`.
- `T-010` (Pausa Windows) — independiente tras `T-002`.
- `T-013` (Auditoría Fase 7 + CI + Prueba RTX 5050) depende de `T-001`..`T-012`.

---

## 7. Riesgos y Decisiones Abiertas
- **R1 (CI Windows sin GPU discreta):** Los runners `windows-latest` usan adaptador software; los tests headless `wgpu` deben solicitar adaptador con fallback a software si no hay GPU discreta, y validarse en RTX 5050 en vivo.
- **R2 (`unsafe` Win32 ToolHelp32):** Aislado en `kn-ui/src/media.rs` bajo `#[cfg(target_os = "windows")]`, documentado en `docs/unsafe-register.md`.
- **R3 (Carpetas bloqueadas residuales):** `calculator/`, `numbers-linux/`, `pages-linux/`, `notes-linux/` tienen `.dll` bloqueados en `target/`; verificar eliminación antes de `T-013`.

---

## 8. Matriz de Trazabilidad Completa

| REQ | Criterio de Aceptación (resumen) | Sección Plan | Tareas |
|---|---|---|---|
| `REQ-001` | Solo Keydeck Desktop en repo y empaquetado | §2.6 | `T-001`, `T-013` |
| `REQ-002` | Pestaña dedicada en Settings con toggles claros | §2.5, §4 | `T-004`, `T-012` |
| `REQ-003` | Modo `Auto` por defecto y fallback seguro sin cierres | §2.2, §2.3, §2.4, §2.5 | `T-004`, `T-008`, `T-009`, `T-011` |
| `REQ-004` | Aviso de guardar trabajo + botón de reinicio | §2.5 | `T-012` |
| `REQ-005` | Diagnóstico en vivo de GPU, motor y FFmpeg < 1s | §2.1, §2.3, §2.5 | `T-003`, `T-005`, `T-012` |
| `REQ-006` | Preferencia de GPU y backend persistente al reiniciar | §2.1, §3.1, §4 | `T-004`, `T-005` |
| `REQ-007` | 0 llamadas/s CPU `motion::render`; CPU ≤ 5% a 60 FPS | §2.2, §4, §5 | `T-006`, `T-007`, `T-008`, `T-013` |
| `REQ-008` | Fallback CPU y paridad MAE ≤ 2.0/255, p99 ≤ 5/255 | §2.2, §5 | `T-006`, `T-007`, `T-008` |
| `REQ-009` | Descubrimiento determinista FFmpeg + `setup-dev.ps1` | §2.3 | `T-002` |
| `REQ-010` | Reproducción HW (incl. AV1) con fallback software | §2.3, §3.3 | `T-009` |
| `REQ-011` | Exportación AV1/H.264 HW con fallback y aviso | §2.4, §3.4 | `T-011` |
| `REQ-012` | Pausa/reanudación sincronizada video/audio en Windows | §2.3 | `T-010` |
| `REQ-013` | CI compila Windows y publica artefacto descargable | §2.6 | `T-001`, `T-013` |
| `REQ-014` | Cero regresiones Linux/macOS; etiqueta `[UNVERIFIED-HW]` | §0, §2.1, §2.3 | `T-001`, `T-003`, `T-005`, `T-009`, `T-010`, `T-011`, `T-012`, `T-013` |
