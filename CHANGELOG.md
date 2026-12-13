# Changelog — Keydeck Desktop

## [Iteración 1.2] — 2026-12-13
### Corregido y Añadido
- **Captura Live Video blindada en Windows (`image2pipe` BMP):** Sustituido el pipe `rawvideo` sin framing en Windows por `ffmpeg -f image2pipe -vcodec bmp -pix_fmt bgr24 -` con `read_bmp_frame` auto-resincronizable y `Alpha = 255` fijo, eliminando el desfase de canales (colores morados, transparencia y corte vertical). Linux V4L2 permanece intacto.
- **Liberación segura de cámara:** Liberación automática de `app.live_cam` cuando no hay objetos Live Video en la diapositiva activa (`lives.is_empty()`), al entrar en modo Presentación (`start_play`), al cerrar/cambiar pestañas y al salir de la app; más indicador de estado y botón **Disconnect Camera / Connect** en el inspector.
- **Controles estilo Keynote en GPU (externos al `.key`):** Espejo horizontal (`Mirror`), `Zoom` (`1.0x`–`3.0x`) y máscara (`Rectangle`, `Rounded Rectangle` con radio ajustable y `Circle`) dibujados mediante malla texturizada en GPU tanto en Editor como en Play/Presenter.
- **Persistencia en Windows (`settings.txt`):** Corregido `settings::path()` en Windows para usar `%APPDATA%\keydeck\settings.txt` (con fallback a `%USERPROFILE%\.config\keydeck\settings.txt`), compatible con modo portátil y `Program Files`.

## [Iteración 1] — 2026-12-12
### Añadido
- **Fondos dinámicos acelerados por GPU (`wgpu` + WGSL):** Shader fragment [motion_bg.wgsl](keynote-linux/crates/kn-app/src/shaders/motion_bg.wgsl) para las 7 familias (`Linear`, `Terrain`, `Flyover`, `Diffusion`, `Waves`, `WavesSym`, `Spheres`) vía `egui_wgpu::CallbackTrait`, con fallback automático a CPU.
- **Pestaña *Performance & GPU* en Settings:** Diagnóstico en vivo de adaptador gráfico, motor (`DirectX 12`/`Vulkan`/`OpenGL`), perfil de capacidades de video, selector de preferencia de GPU, códec de exportación por defecto (`H.264`, `H.265 / HEVC`, `AV1`), motor de exportación (`Auto`, `NVENC`, `QSV`, `AMF`, `Software`) y modal de **Guardar y reiniciar**.
- **Video HW y AV1/H.265:** Descubrimiento determinista de `ffmpeg`/`ffprobe`/`ffplay`, script `scripts/setup-dev.ps1`, sonda cacheada de capacidades HW, decodificación `-hwaccel d3d11va`/`cuda` con fallback software, y exportación `av1_nvenc`/`hevc_nvenc`/`h264_nvenc` con fallback a `libx264`.
- **Pausa nativa de video/audio en Windows:** Suspensión/reanudación sincronizada de procesos hijos mediante Win32 ToolHelp32 (`#[cfg(target_os = "windows")]`).
- **CI Cloud-first (Plan A):** `.github/workflows/build.yml`, `install.ps1` e `install.sh` enfocados exclusivamente en Keydeck Desktop.
