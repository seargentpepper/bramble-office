# Registro de Código Inseguro (`unsafe`)

Todo bloque `unsafe { ... }` introducido en `keynote-linux/` debe registrarse aquí **en la misma tarea** que lo introduce, con su invariante (`// SAFETY:`) y un test que lo cubra (SDD §6.3).

| ID | Archivo:Línea | Motivo | Invariante (`// SAFETY:`) | Test asociado | Fecha |
|---|---|---|---|---|---|
| `UNSAFE-001` | `keynote-linux/crates/kn-ui/src/media.rs` (`set_process_suspended`) | Pausar/reanudar procesos `ffmpeg`/`ffplay` en Windows vía ToolHelp32 (`SuspendThread`/`ResumeThread`) | `CreateToolhelp32Snapshot` validado contra `INVALID_HANDLE_VALUE`, `THREADENTRY32.dwSize` inicializado, todos los `HANDLE` cerrados con `CloseHandle` antes de retornar. | `kn_ui::media::tests::windows_process_suspend_resume` | 2026-12-12 |
