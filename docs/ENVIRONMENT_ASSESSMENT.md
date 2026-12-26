# Repository and environment assessment

Inspected 2026-12-23, before any code was written.

## Repository

The folder held one file, `Trapora.md` (the master specification). There was no Git repository, Godot project,
code or artwork, so there was nothing to preserve or migrate.

## Machine

| Item | Found | Consequence |
|---|---|---|
| OS | Windows 11 Pro | Development host only. The product targets Android. |
| CPU / RAM | Core 7 240H, 10 cores / 15.7 GB | Enough for the editor, tests and Gradle builds. |
| GPU | Intel integrated and RTX 5060 Laptop | Far faster than a phone. Frame rates measured here say nothing about Android. |
| Disk | C: 314 GB free, D: 225 GB free | Enough. |
| Git | 2.56 | Ready. |
| Godot | Missing | 4.8-stable downloaded to `.toolchain/`, SHA-512 checked. |
| GUT | Missing | 9.7.1 vendored in `addons/gut` (MIT). |
| JDK | Missing | Temurin 17.0.21.1 downloaded to `.toolchain/`, SHA-256 checked. |
| Android SDK | Missing | **Not installed.** It requires accepting Google's licence terms, which is the project owner's decision. |
| Android device | None seen (no `adb` yet) | Touch feel, haptics and performance cannot be verified yet. |
| Blender, Krita, Aseprite | Missing | Matters from Phase 2. |

`.toolchain/` is ignored by Git and by Godot. Godot runs there in self-contained mode, so its
editor settings, JDK and Android SDK stay in that folder and deleting it removes the toolchain. Test logs and saves
still go to `%APPDATA%/Godot/app_userdata/TRAPORA`.
