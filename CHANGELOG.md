# Changelog — Keydeck Desktop

## [Iteración 1] — 2026-12-12
### Añadido
- **Fondos dinámicos acelerados por GPU (`wgpu` + WGSL):** Shader fragment [motion_bg.wgsl](keynote-linux/crates/kn-app/src/shaders/motion_bg.wgsl) para las 7 familias (`Linear`, `Terrain`, `Flyover`, `Diffusion`, `Waves`, `WavesSym`, `Spheres`) vía `egui_wgpu::CallbackTrait`, con fallback automático a CPU.
- **Pestaña *Performance & GPU* en Settings:** Diagnóstico en vivo de adaptador gráfico, motor (`DirectX 12`/`Vulkan`/`OpenGL`), perfil de capacidades de video, selector de preferencia de GPU, códec de exportación por defecto (`H.264`, `H.265 / HEVC`, `AV1`), motor de exportación (`Auto`, `NVENC`, `QSV`, `AMF`, `Software`) y modal de **Guardar y reiniciar**.
- **Video HW y AV1/H.265:** Descubrimiento determinista de `ffmpeg`/`ffprobe`/`ffplay`, script `scripts/setup-dev.ps1`, sonda cacheada de capacidades HW, decodificación `-hwaccel d3d11va`/`cuda` con fallback software, y exportación `av1_nvenc`/`hevc_nvenc`/`h264_nvenc` con fallback a `libx264`.
- **Pausa nativa de video/audio en Windows:** Suspensión/reanudación sincronizada de procesos hijos mediante Win32 ToolHelp32 (`#[cfg(target_os = "windows")]`).
- **CI Cloud-first (Plan A):** `.github/workflows/build.yml`, `install.ps1` e `install.sh` enfocados exclusivamente en Keydeck Desktop.
