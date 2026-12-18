# RollMRC

**RollMRC** is a curvilinear Mask Rule Checking (MRC) engine based on rolling-ball collision detection. It supports four core mask manufacturability rules—**minimum spacing**, **minimum width**, **discrete bend radius**, and **minimum area**—on curvilinear ILT and post-OPC mask layouts.

This repository distributes precompiled binaries for **Linux (`x86_64`)**, **Windows (`x64`)**, and **macOS (`arm64` / `x86_64` Universal2)**, including both standalone CLI executables and native **KLayout** plugin installers, together with 22 curvilinear benchmark layouts.

## Directory Structure

```text
RollMRC/
├── cli/
│   ├── linux/       # Linux x86_64 CLI and bundled shared libraries
│   ├── macos/       # macOS Universal2 CLI
│   ├── windows/     # Windows x64 static CLI (rollmrc.exe)
│   └── jobs/        # Example batch job script (example.mrc)
├── klayout/
│   ├── windows/     # RollMRC-KLayout-Setup-win64.exe
│   ├── macos/       # RollMRC-KLayout-Setup-macos-universal.run
│   └── linux/       # RollMRC-KLayout-Setup-linux-x86_64.run
├── data/            # 22 benchmark layouts in vector .poly format
├── gds/             # 22 matching benchmark layouts in GDSII .gds format
├── run.sh           # Root CLI launcher for Linux and macOS
└── run.bat          # Root CLI launcher for Windows
```

## Quick Start

### 1. KLayout Plugin

The plugin integrates into KLayout (`0.28`–`0.30+`) as a Salt package and reads mask polygons directly from `kdb::Region` in memory without intermediate `.poly` export.

**Windows (`x64`)** — double-click the installer or run:

```powershell
.\klayout\windows\RollMRC-KLayout-Setup-win64.exe --install
```

**macOS (`arm64` + `x86_64`)**:

```bash
xattr -cr klayout/macos/RollMRC-KLayout-Setup-macos-universal.run 2>/dev/null || true
chmod +x klayout/macos/RollMRC-KLayout-Setup-macos-universal.run
./klayout/macos/RollMRC-KLayout-Setup-macos-universal.run --install
```

**Linux (`x86_64`)**:

```bash
chmod +x klayout/linux/RollMRC-KLayout-Setup-linux-x86_64.run
./klayout/linux/RollMRC-KLayout-Setup-linux-x86_64.run --install
```

- Pass `--uninstall` to remove the plugin, `--salt-dir <path>` to override the Salt directory, or `--help` for all options. Close KLayout before upgrading or uninstalling.
- After restarting KLayout, open any `.gds` layout (e.g., `gds/CurvILT_mask1.gds`) and launch **RollMRC** from the toolbar or `Tools -> RollMRC Mask Rule Checker...`.

### 2. Command-Line Interface (CLI)

**Linux / macOS**:

```bash
chmod +x run.sh cli/linux/run.sh cli/linux/rollmrc cli/macos/run.sh cli/macos/rollmrc
./run.sh cli/jobs/example.mrc
./run.sh -t 8 cli/jobs/example.mrc
```

**Windows**:

```powershell
.\run.bat cli\jobs\example.mrc
.\run.bat -t 8 cli\jobs\example.mrc
```

Running `./run.sh` or `.\run.bat` without arguments opens the interactive shell.

**Script Commands** (`.poly` on all platforms; `.png` also supported on Linux):

```text
load <path>                                     # Queue a layout
set space|width|bend <nm>                       # Distance / bend-radius threshold (nm)
set min_area <nm^2>                             # Minimum net polygon area (nm^2)
set sample_step <nm>                            # Uniform collinear sampling step (> 0)
set threads <n>                                 # Default CPU thread count
check [space|width|bend|minarea|all] [threads]  # Run checking
report [output_dir]                             # Export violation reports
show | clear | help | exit
```

Example (`cli/jobs/example.mrc`):

```text
set sample_step 16
load data/post_opc_alu_M1.poly
set space 50
set width 50
set bend 20
set min_area 10000
check all
```

## Benchmark Performance (vs. KLayout)

Single-thread geometric-mean speedup over KLayout across all 22 curvilinear masks (`L_max = 16 nm`, AMD EPYC 9554 @ 3.75 GHz):

| Rule | Threshold | Geomean Speedup vs. KLayout | Peak Speedup | Hit Rate (`10 nm`) | Missed / False |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Minimum Spacing | `50 nm` | **341.1×** | 1,262.4× (`Mask6`) | 100.0% | 0 / 0 |
| Minimum Width | `50 nm` | **31.5×** | 124.6× (`Mask8`) | 100.0% | 0 / 0 |
| Discrete Bend Radius* | `5 / 20 nm` | **41.98×** | 194.8× (`Arbiter M3`) | 100.0% | 0 / 0 |
| Minimum Area | `0.01 µm²` | **31.4×** | 132.9× (`ALU M2`) | 100.0% | 0 / 0 |

\* *Compared against the identical three-point discrete circumradius rule implemented via the KLayout geometry API.*

Multithreading achieves additional geometric-mean speedups of **2.98×** (spacing, 16T), **2.79×** (width, 16T), and **1.52×** (bend, 8T) with deterministic outputs identical to single-thread runs.

![RollMRC vs. KLayout Performance](assets/klayout_benchmark.png)

## Benchmark Layouts

Both `data/` (`.poly`) and `gds/` (`.gds`) contain the same 22 curvilinear layouts:

| Suite | Count | Grid | Description |
| :--- | :---: | :---: | :--- |
| `CurvILT_mask1..10` | 10 | `1.0 nm` | Post-ILT curvilinear masks (ICCAD 2013 / LithoBench) |
| `arbiter` (M1–M4) | 4 | `0.1 nm` | Calibre pxOPC 45 nm Arbiter masks (`237/0`–`267/0`) |
| `alu` (M1–M4) | 4 | `0.1 nm` | Calibre pxOPC 45 nm ALU masks (`237/0`–`267/0`) |
| `gcd` (M1–M4) | 4 | `0.1 nm` | Calibre pxOPC 45 nm GCD masks (`237/0`–`267/0`) |

## Requirements

- **Linux:** `x86_64` (`x86-64-v2`), `glibc 2.27+` (Ubuntu 18.10+, Debian 10+, RHEL/CentOS 8+).
- **Windows:** Windows 10 / 11 (64-bit).
- **macOS:** macOS 12.0+ (Apple Silicon `arm64` or Intel `x86_64`).
- **KLayout Plugin:** KLayout `0.28`–`0.30+` with Python support.

## License

Precompiled binaries are provided under [`LICENSE`](LICENSE). Third-party runtime libraries remain under their respective licenses; see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
