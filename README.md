# BloodToys

BloodToys is a native Windows power-tools app written in [Blood](https://github.com/anomalyco/blood): an instant Alt+Space launcher and keyboard remapping in one portable `BloodToys.exe`. It replaces PowerToys Run / Command Palette and Keyboard Manager with no .NET, WebView2, Electron or JS runtime.

**Status: pre-alpha.** The repository is at the foundation stage; features land task by task. The task queue and spec live locally in [plan/PLAN.md](plan/PLAN.md) (gitignored, never pushed).

## Repository layout

- `src/` — Blood source: `main.blood` entry, `cli.blood`, `version.blood`, and their tests; later `core/`, `platform/`, `providers/`, `ui/`
- `plan/` — local-only spec, plan and task files (gitignored)
- `package.blood`, `package.lock` — package manifest and dependency lock (Blood toolchain 0.0.25)
- `.github/workflows/ci.yml` — macOS gates and Windows build + selftest CI

## Build and test

Install Blood 0.0.25 from the [official release](https://github.com/anomalyco/blood/releases/tag/v0.0.25) (or run `blood toolchain use 0.0.25`).

On macOS or Linux:

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check --frozen
blood lint
blood test
```

On Windows x64 (Clang 16+ and `lld-link.exe` on PATH; a `.exe` can only be linked on Windows):

```powershell
blood check --frozen
blood lint
blood test
blood build bloodtoys.main -o BloodToys.exe
.\BloodToys.exe --selftest --report selftest.txt
```

GitHub Actions runs the same gates on macOS and Windows. The Windows job builds `BloodToys.exe`, runs `--selftest`, and uploads the exe as the `bloodtoys-windows-x64` artifact.

## CLI

- `BloodToys.exe` — starts the app (prints `BloodToys 0.1.0` until the UI lands)
- `--version` — prints `BloodToys 0.1.0`
- `--selftest` — runs headless checks and exits 0 on success, 1 on failure
- `--report FILE` — also writes the output to `FILE`

## License

MIT — see [LICENSE](LICENSE).
