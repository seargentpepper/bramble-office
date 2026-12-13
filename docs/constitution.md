# Constitución Técnica — Keydeck Desktop

Principios técnicos innegociables para todas las iteraciones.

## §1. Integridad Multiplataforma ("No romper lo que no se puede testear")
- El código de runtime específico de **macOS** y **Linux** no se modifica sin verificación en esas plataformas.
- Todo comportamiento específico de Windows (p. ej. control de procesos de pausa de video) debe aislarse estrictamente bajo `#[cfg(target_os = "windows")]`.
- Las rutas de hardware no verificables localmente (p. ej. AMD AMF, Intel QSV) deben ser extensibles, quedar marcadas como `[UNVERIFIED-HW]` en contratos/diagnóstico y nunca romper el fallback automático.

## §2. UX Aditiva, Reversible y Segura
- Todas las opciones de rendimiento, GPU y códecs se exponen en una pestaña dedicada en `Settings` con toggles claros.
- El modo por defecto es `Auto` (usa GPU/HW cuando está disponible y hace fallback seguro a CPU/software si falla).
- Cambiar de adaptador o backend gráfico debe ofrecer un botón de reinicio con advertencia explícita para que el usuario guarde su trabajo antes de reiniciar.

## §3. Cero "En mi laptop sí funciona"
- El descubrimiento de `ffmpeg`/`ffprobe`/`ffplay` es determinista (`KEYDECK_FFMPEG_DIR` → `<exe_dir>/bin/` → `PATH`).
- El repositorio provee un script reproducible de entorno (`scripts/setup-dev.ps1`).
- La pestaña de `Settings` muestra diagnóstico en vivo (adaptador GPU activo, backend `wgpu`, ruta de `ffmpeg` y capacidades HW detectadas).

## §4. SDD Estricto y Evidencia TDD
- Prohibido escribir código de implementación sin `docs/spec.md`, `docs/plan.md` y `docs/tasks.md` aprobados.
- Cada tarea sigue el ciclo `RED → GREEN → REFACTOR` con evidencia verificable.
- Los shaders WGSL deben cumplir los umbrales cuantitativos de paridad visual y rendimiento definidos en `docs/contracts/perf.md`.

## §5. Seguridad de Memoria y Errores
- Cero `unsafe` sin entrada en `docs/unsafe-register.md`, comentario `// SAFETY:` y test asociado.
- Prohibido `unwrap()` / `expect()` en rutas fallibles de runtime GPU o Media.
- Toda deuda, atajo o `TODO` se registra en `docs/debt-register.md`.

## §6. Compilación en la Nube (Plan A)
- Las compilaciones `--release` y multiplataforma se ejecutan en GitHub Actions (`.github/workflows/build.yml`), produciendo un *artifact* `keydeck.exe` para validación en vivo en Windows 11 + RTX 5050.
