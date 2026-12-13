# Registro de Deuda Técnica y Roadmap

Toda deuda, atajo, `TODO` o limitación conocida se registra aquí explícitamente (SDD §7.4 / §8).

| ID | Causa | Riesgo | Esfuerzo | Iteración objetivo | Estado |
|---|---|---|---|---|---|
| `DEBT-001` | Live Video (webcam) en Windows 11 no implementado aún (`media.rs` usa `/sys/class/video4linux` de Linux; en Windows degrada a placeholder seguro). | Bajo (UI muestra "No Camera" sin crashear). | Medio (Windows Media Foundation + shader WGSL `NV12→RGBA`). | Iteración 2 | Planificado |
| `DEBT-002` | Validación física en hardware AMD Radeon (`av1_amf`/`h264_amf`, DX12/Vulkan AMD) e Intel Arc (`av1_qsv`) en Windows (el entorno local dispone de NVIDIA RTX 5050 + Intel i5 13ª gen iGPU). | Bajo (shaders WGSL y `d3d11va` son multi-fabricante y los encoders HW hacen fallback automático a `libx264`/CPU). | Bajo (pruebas en hardware comunitario). | Futura / Validación comunitaria | Abierto (`[UNVERIFIED-HW]`) |
