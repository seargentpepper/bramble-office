# Registro de Deuda Técnica y Roadmap

Toda deuda, atajo, `TODO` o limitación conocida se registra aquí explícitamente (SDD §7.4 / §8).

| ID | Causa | Riesgo | Esfuerzo | Iteración objetivo | Estado |
|---|---|---|---|---|---|
| `DEBT-001` | Live Video (webcam) en Windows 11 implementado vía DirectShow (`-f dshow`) en Iteración 1.1; optimización futura opcional con Windows Media Foundation + shader WGSL `NV12→RGBA`. | Bajo (funcional con cámaras físicas y virtuales). | Medio. | Iteración 2 (opcional) | Mitigado |
| `DEBT-002` | Validación física en hardware AMD Radeon (`av1_amf`/`h264_amf`, DX12/Vulkan AMD) e Intel Arc (`av1_qsv`) en Windows (el entorno local dispone de NVIDIA RTX 5050 + Intel i5 13ª gen iGPU). | Bajo (shaders WGSL y `d3d11va` son multi-fabricante y los encoders HW hacen fallback automático a `libx264`/CPU). | Bajo (pruebas en hardware comunitario). | Futura / Validación comunitaria | Abierto (`[UNVERIFIED-HW]`) |
