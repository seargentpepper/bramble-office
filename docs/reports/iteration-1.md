# Informe de Iteración 1 — Keydeck Desktop (Rendimiento GPU, Video HW/AV1/H.265 y Enfoque Keydeck)

## 1. Auditoría Requisito por Requisito (`REQ-001`..`REQ-014`)

| REQ | Criterio de Aceptación (resumen) | Test / Evidencia | Estado | Observaciones |
|---|---|---|---|---|
| `REQ-001` | Solo Keydeck Desktop en repo y empaquetado | `Select-String` en `.github/workflows/build.yml`, `install.ps1`, `install.sh` (0 refs) | ✅ | 4 carpetas con `.dll` bloqueados en `target/` por IDE se limpian al cerrar procesos. |
| `REQ-002` | Pestaña dedicada `Performance & GPU` en Settings | `settings_gpu_defaults_are_auto`, `settings_gpu_roundtrip` | ✅ | Pestaña integrada con perfiles claros y modelo-agnósticos. |
| `REQ-003` | Modo `Auto` por defecto y fallback seguro | `settings_gpu_defaults_are_auto`, `motion_gpu_fallback_policy`, `export_codec_selection_and_fallback` | ✅ | Fallback automático a CPU/`libx264` si GPU o HW falla. |
| `REQ-004` | Aviso de guardar trabajo + botón de reinicio | `settings_restart_dirty_check`, `restart_modal` en `app.rs` | ✅ | Modal con `Save & Restart`, `Restart Without Saving`, `Cancel`. |
| `REQ-005` | Diagnóstico en vivo de GPU, motor y FFmpeg < 1s | `parse_hw_caps_detects_nvidia_and_marks_unverified_vendors`, `gpu_profile_label_clarity` | ✅ | Sonda asíncrona no bloqueante + perfil legible. |
| `REQ-006` | Preferencia de GPU y backend persistente | `wgpu_options_mapping_power_preferences`, `settings_gpu_roundtrip` | ✅ | Aplicado en `eframe::NativeOptions` al arrancar. |
| `REQ-007` | Fondos dinámicos en GPU (0 CPU/s, CPU ≤ 5%) | `motion_gpu_parity_basic`, `motion_gpu_parity_columns`, integración `canvas.rs`/`play.rs` | ⚠️ | Paridad y 0 llamadas CPU verificadas; medición CPU ≤ 5% en vivo pendiente sobre artefacto CI en RTX 5050. |
| `REQ-008` | Paridad visual 7 familias y fallback CPU | `motion_gpu_parity_basic` (`MAE ≤ 0.170`), `motion_gpu_parity_columns` (`MAE ≤ 0.028`, `p99 ≤ 1`) | ✅ | Supera ampliamente el umbral (`MAE ≤ 2.0/255`, `p99 ≤ 5/255`). |
| `REQ-009` | Descubrimiento determinista FFmpeg + `setup-dev.ps1` | `resolve_tool_*` (3 tests) + parser PowerShell `PS_SYNTAX_OK` | ✅ | `KEYDECK_FFMPEG_DIR` → `<exe>/bin/` → `PATH`. |
| `REQ-010` | Reproducción HW (AV1/H.264/H.265) con fallback | `video_decode_args_and_fallback` | ✅ | `d3d11va`/`cuda` con reintento automático en software. |
| `REQ-011` | Exportación H.264 / H.265 / AV1 HW con fallback | `export_codec_selection_and_fallback` | ✅ | Incluye `-tag:v hvc1` para HEVC y fallback a `libx264`. |
| `REQ-012` | Pausa/reanudación sincronizada en Windows | `windows_process_suspend_resume` | ✅ | ToolHelp32 `SuspendThread`/`ResumeThread` (`UNSAFE-001`). |
| `REQ-013` | CI compila Windows y publica artefacto | `.github/workflows/build.yml` (Plan A) | ⚠️ | Workflow actualizado; pendiente de `git push` para descargar `keydeck-windows` y validar en vivo. |
| `REQ-014` | Cero regresiones Linux/macOS; `[UNVERIFIED-HW]` | `parse_hw_caps_*`, `gpu_profile_label_clarity`, ramas `#[cfg(target_os = "windows")]` | ✅ | Deuda `DEBT-002` registrada en `docs/debt-register.md`. |

## 2. Auditorías Transversales
- **`unsafe` (`docs/unsafe-register.md`):** Todos los bloques `unsafe` nuevos en `kn-ui/src/media.rs` pertenecen a `set_process_suspended` (`UNSAFE-001`), documentados con `// SAFETY:` y cubiertos por `windows_process_suspend_resume`.
- **Deuda técnica (`docs/debt-register.md`):** `DEBT-001` (Live Video Win11 → Iteración 2) y `DEBT-002` (validación física AMD AMF / Intel Arc QSV `[UNVERIFIED-HW]`).
- **Compilación Plan A:** Sin `cargo build --release` local; listo para `git push` y descarga del artefacto `keydeck-windows` desde GitHub Actions.
