# AGENTS.md — Keydeck Desktop (Windows / Cross-Platform Fork)

## Propósito del proyecto
Fork enfocado exclusivamente en **Keydeck Desktop** (`keynote-linux/`), optimizado para **Windows 11 + GPU dedicada (NVIDIA RTX / DX12 / Vulkan)** con aceleración por hardware para fondos dinámicos (WGSL) y video (NVDEC/D3D11VA/NVENC/AV1), manteniendo compatibilidad segura con **Linux** y **macOS**.

## Estructura del repositorio
- `keynote-linux/` — Workspace Rust principal de Keydeck Desktop (`kn-app`, `kn-ui`, `kn-render`, `kn-model`, `kn-format`, `kn-sync`).
- `docs/` — Documentación SDD: `constitution.md`, `spec.md`, `contracts/` (`gpu.md`, `media.md`, `perf.md`), `unsafe-register.md`, `debt-register.md`.
- `.agents/skills/sdd-keydeck/SKILL.md` — Metodología SDD obligatoria.
- `.github/workflows/build.yml` — Compilación en la nube (Plan A).
- `flatpak/` — Descriptores de Keydeck para Linux.

## Entorno local verificado
- **OS:** Windows 11
- **Rust:** `rustc 1.100.1` / `cargo 1.100.1`
- **GPU:** `NVIDIA GeForce RTX 5050 Laptop GPU` (driver `621.47`)
- **FFmpeg:** Resuelto en orden determinista: `KEYDECK_FFMPEG_DIR` → `<exe_dir>/bin/` → `PATH` (ver `scripts/setup-dev.ps1`).

## Comandos (PowerShell, ejecutar dentro de `keynote-linux\`)
- Verificación rápida de tipos: `cargo check -p kn-app`
- Tests del workspace: `cargo test --workspace`
- Linter estricto: `cargo clippy --workspace --all-targets -- -D warnings`
- Formato: `cargo fmt --check`

> **Política Plan A (Cloud-first):** NO ejecutar `cargo build --release` en este PC. Los binarios `--release` y multiplataforma se compilan en **GitHub Actions**, generando un *artifact* `keydeck.exe` descargable para pruebas en vivo.

## Flujo SDD obligatorio
Antes de modificar código Rust:
1. Leer `.agents/skills/sdd-keydeck/SKILL.md` y `docs/constitution.md`.
2. Verificar `docs/spec.md`, `docs/plan.md` y `docs/tasks.md` aprobados.
3. Registrar cualquier `unsafe` en `docs/unsafe-register.md` y cualquier deuda/atajo en `docs/debt-register.md`.
