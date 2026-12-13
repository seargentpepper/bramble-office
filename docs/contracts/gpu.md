# Contrato GPU / WGSL (`docs/contracts/gpu.md`)

## 1. Línea base actual (verificada en el repositorio)
- Inicialización `eframe::NativeOptions::default()` sin `wgpu_options` explícito `[repo: keynote-linux/crates/kn-app/src/lib.rs:137-150]`.
- Fallback de backend mediante `WGPU_BACKEND` (`vulkan` → `gl`) `[repo: keynote-linux/crates/kn-ui/src/gpu.rs:1-26]`.
- Detección de adaptador software (`llvmpipe`, `Microsoft Basic Render Driver`, `Cpu`) `[repo: keynote-linux/crates/kn-ui/src/lite.rs:45-68]`.
- Fondos dinámicos (`MotionBg`, 7 familias) calculados 100% en CPU (`available_parallelism().min(16)`) `[repo: keynote-linux/crates/kn-render/src/motion.rs:1-522]`, con `MotionWorker` a 60 FPS subiendo RGBA por frame `[repo: keynote-linux/crates/kn-app/src/textures.rs:590-740]` desde `[repo: keynote-linux/crates/kn-app/src/canvas.rs:529-538]` y `[repo: keynote-linux/crates/kn-app/src/play.rs:1260-1273]`.

## 2. Selección de adaptador y backend (`wgpu`)
- `[contrato: §2.1]` Preferencia de GPU configurable en `Settings`: `Auto` (por defecto, mapea a `PowerPreference::HighPerformance` en desktop), `HighPerformance`, `LowPower`.
- `[contrato: §2.2]` Selector de backend gráfico en Windows (`Auto` / `DX12` / `Vulkan` / `OpenGL`), aplicado al inicio mediante `wgpu_options`; Linux y macOS conservan su comportamiento actual sin cambios.
- `[contrato: §2.3]` Cambiar preferencia de GPU o backend gráfico requiere reinicio de la app; la UI debe advertir guardar el trabajo antes de reiniciar.

## 3. Shader WGSL de Fondos Dinámicos (`MotionBg`)
- `[contrato: §3.1]` Las 7 familias (`Linear`, `Terrain`, `Flyover`, `Diffusion`, `Waves`, `WavesSym`, `Spheres`) más el post-procesado (`post()`: saturación, contraste, brillo, gamma, grano) se ejecutan en GPU mediante shader WGSL invocado vía `egui_wgpu::CallbackTrait`.
- `[contrato: §3.2]` Todos los uniforms WGSL respetan alineación estricta de 16 bytes (`#[repr(C)]` + `bytemuck`). Los stops de paleta se pasan en buffer/uniform de tamaño fijo acotado.
- `[contrato: §3.3]` Cuando el renderizado GPU de fondos dinámicos está activo, `kn_render::motion::render` en CPU no se invoca por frame en editor ni en presentación.

## 4. Política de Fallback
- `[contrato: §4.1]` Si el usuario desactiva fondos por GPU, si `kn_ui::lite::on()` está activo (adaptador software), o si falla la compilación/creación del pipeline WGSL, el sistema hace fallback automático y silencioso a `kn_render::motion::render` (CPU) sin `panic!` ni `unwrap()`.

## 5. Matriz de Verificación por Hardware
| Plataforma / GPU | Estado | Política |
|---|---|---|
| Windows 11 + NVIDIA GeForce RTX 5050 (DX12/Vulkan) | Objetivo verificado | Validación completa en vivo + tests headless |
| Windows + AMD Radeon / Intel Arc | `[UNVERIFIED-HW]` | Mismo estándar WGSL; fallback seguro a CPU |
| Linux (Vulkan/GL) y macOS (Metal) | Preservado | Sin cambios de comportamiento específico |

> **Claridad de perfiles en Windows (`Settings`):** La UI de diagnóstico y selección de perfil distingue explícitamente el adaptador activo y sus capacidades: NVIDIA RTX con AV1 (ej. RTX 40/50), NVIDIA RTX sin AV1, Intel integrada/Arc, AMD Radeon `[UNVERIFIED-HW]` y fallback Software CPU.
