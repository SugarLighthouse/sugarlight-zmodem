# Validation — 0.1.0

Local verification completed on 2026-11-30.

| Check | aarch64 | x86_64 |
| --- | --- | --- |
| Alpine 3.22 / musl static build | Pass | Pass |
| ELF has no dynamic interpreter | Pass | Pass |
| Packaged payload transfer tests | Pass | Pass |
| Rocky Linux 8 RPM install + rpm -V | Pass | Pass |
| lrzsz conflict rejected | Pass | Pass |
| No external RPM runtime requirements | Pass | Pass |
| Seven installed-command/interop cases | Pass | Pass |
| RPM uninstall removes all four command paths | Pass | Pass |

The Docker host is ARM64; x86_64 verification used Docker's CPU emulation.
This is not evidence of native AMD64 hardware or all Linux/kernel versions.
GitHub workflow files are included, but hosted CI has not run yet.

Each full suite covers brand and compatibility names, mixed invocation, a
batch containing empty/text/2 MiB binary/Unicode/space filenames, byte hashes,
existing-file preservation and explicit overwrite, plus both directions with
Rocky Linux's lrzsz 0.12.20-46.el8_10. Tests use two independent raw PTYs and
a relay; the deadline allows upstream's bounded farewell retries.

No GUI client drag-and-drop tests have been performed. See COMPATIBILITY.md.
Artifacts are unsigned development builds. Source archive metadata is normalized;
RPM/toolchain builds are not claimed to be bit reproducible.
