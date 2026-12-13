# Contrato de Rendimiento y Éxito (`docs/contracts/perf.md`)

Umbrales cuantitativos obligatorios para cerrar la Iteración 1.

## 1. Paridad Visual GPU vs CPU (`MotionBg`)
- `[contrato: §1.1]` Para cada una de las 7 familias (`Linear`, `Terrain`, `Flyover`, `Diffusion`, `Waves`, `WavesSym`, `Spheres`) evaluadas en `wgpu` headless offscreen frente a `kn_render::motion::render` en `t = 0.0` y `t = 2.5` (con `grain = 0.0`):
  - Error medio absoluto por canal (MAE): **≤ 2.0 / 255**.
  - Percentil 99 de diferencia por canal: **≤ 5 / 255**.

## 2. Alivio Térmico y Cero Renderizado CPU en Fondos Animados
- `[contrato: §2.1]` Con fondos dinámicos por GPU activos en editor o presentación:
  - **0 llamadas/segundo** a `kn_render::motion::render` en CPU.
  - **0 subidas por frame** de texturas RGBA desde RAM hacia GPU.
- `[contrato: §2.2]` Prueba en vivo en Windows 11 + RTX 5050: con un fondo animado a 60 FPS, el uso de CPU del proceso en estado estacionario se mantiene **≤ 5%** (sin disparo de ventiladores por carga de CPU).
- `[contrato: §2.3]` Tiempo de pase de shader WGSL en RTX 5050 a 1080p/1440p: **< 2.0 ms** por frame.

## 3. Video HW, AV1 y Pausa Windows
- `[contrato: §3.1]` Reproducción de video AV1/H.264 en Windows usa `-hwaccel` cuando está disponible y degrada a CPU si falla, manteniendo sincronía audio/video al pausar y reanudar.
- `[contrato: §3.2]` Exportación con `av1_nvenc` / `h264_nvenc` genera archivo MP4 reproducible cuando hay GPU NVIDIA compatible, con fallback automático a `libx264` si no hay soporte.

## 4. Compilación en la Nube (Plan A)
- `[contrato: §4.1]` El workflow `.github/workflows/build.yml` compila en la nube y publica un *artifact* `keydeck.exe` funcional para validación en Windows 11 + RTX 5050.
