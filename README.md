# RollMRC Binary Distribution

**RollMRC** is a high-performance curvilinear Mask Rule Checking (MRC) engine based on rolling-ball collision detection with spatial R-tree acceleration and OpenMP multithreading.

This repository provides a **binary-only distribution** containing:
1. **Prebuilt CLI Executables** for both **Linux x86_64** and **Windows x64** (ready to run out of the box with no build toolchain required).
2. **Native KLayout GUI Plugin Installers** for **Windows x64** and **Linux x86_64** (direct in-memory `kdb::Region` bridge to the native C++17 engine—no intermediate `.poly` export required).
3. **22 Benchmark Mask Layouts** in both **`.poly`** (`data/`, for CLI) and **GDSII `.gds`** (`gds/`, for KLayout) formats.

---

## Repository Structure

```text
RollMRC/
├── README.md
├── LICENSE
├── THIRD_PARTY_NOTICES.md
├── run.sh                                     # Linux CLI shortcut (-> cli/linux/run.sh)
├── run.bat                                    # Windows CLI shortcut (-> cli/windows/run.bat)
├── cli/
│   ├── linux/
│   │   ├── rollmrc                            # Prebuilt Linux x86_64 CLI executable
│   │   ├── run.sh                             # Launcher setting LD_LIBRARY_PATH=./lib
│   │   └── lib/                               # Bundled OpenCV 4.14 & runtime shared libraries
│   ├── windows/
│   │   ├── rollmrc.exe                        # Static single-file Windows x64 CLI executable
│   │   └── run.bat                            # Windows CLI launcher
│   └── jobs/
│       └── example.mrc                        # Example batch checking job (ALU M1, all 4 rules)
├── klayout/
│   ├── windows/
│   │   └── RollMRC-KLayout-Setup-win64.exe    # Windows x64 KLayout Salt plugin installer
│   └── linux/
│       └── RollMRC-KLayout-Setup-linux-x86_64.run  # Linux x86_64 KLayout Salt plugin installer
├── data/                                      # 22 curvilinear vector mask layouts (.poly, for CLI)
│   ├── CurvILT_mask1..10.poly
│   ├── post_opc_arbiter_M1..4.poly
│   ├── post_opc_alu_M1..4.poly
│   └── post_opc_gcd_M1..4.poly
└── gds/                                       # 22 matching GDSII mask layouts (.gds, for KLayout)
    ├── CurvILT_mask1..10.gds
    ├── arbiter_opc_arbiter_L{237,247,257,267}_D0.gds
    ├── alu_opc_alu_L{237,247,257,267}_D0.gds
    └── gcd_opc_gcd_L{237,247,257,267}_D0.gds
```

---

## 1. CLI Quick Start

### Linux (`x86_64`)

No external OpenCV or Boost installation is needed; `run.sh` loads the bundled shared libraries in `cli/linux/lib/` automatically.

```bash
chmod +x run.sh cli/linux/run.sh cli/linux/rollmrc
./run.sh cli/jobs/example.mrc
```

Specify thread count or explicit `-s` flag:

```bash
./run.sh -s cli/jobs/example.mrc
./run.sh -t 8 cli/jobs/example.mrc
```

### Windows (`x64`)

`cli/windows/rollmrc.exe` is a statically linked, single-file executable with zero external DLL dependencies.

```powershell
.\run.bat cli\jobs\example.mrc
.\run.bat -t 8 cli\jobs\example.mrc
```

Running `./run.sh` (Linux) or `.\run.bat` (Windows) without arguments starts the interactive command shell.

### Supported Input Formats

| Platform | Vector `.poly` | Raster `.png` | External Dependencies |
| --- | :---: | :---: | --- |
| **Linux x86_64** (`cli/linux/rollmrc`) | Yes | Yes | None (bundled in `cli/linux/lib/`) |
| **Windows x64** (`cli/windows/rollmrc.exe`) | Yes | — | None (fully static executable) |

### CLI Job Commands

```text
load <layout_path>               # Add a mask layout to the checking queue
clear                            # Clear queued layouts
set space <nm>                   # Minimum spacing threshold (nm)
set width <nm>                   # Minimum width threshold (nm)
set bend <nm>                    # Minimum bend radius threshold (nm)
set min_area <nm^2>              # Minimum polygon area threshold (nm^2)
set sample_step <nm>             # Uniform boundary densification step (nm, > 0)
set threads <n>                  # Default OpenMP thread count
show                             # Print current parameters and loaded layouts
check [space|width|bend|minarea|all] [threads]
report [output_dir]              # Export violation reports to directory
help / exit / quit
```

> **Geometry Note:** Input contours are checked as supplied without Douglas–Peucker simplification. `sample_step` controls only uniform contour densification prior to rolling-ball collision queries. Legacy job files containing `set simplify ...` or `set simplify_eps ...` remain accepted and ignored.

Example job file ([`cli/jobs/example.mrc`](cli/jobs/example.mrc)):

```text
set sample_step 16
load data/post_opc_alu_M1.poly
set space 50
set width 50
set bend 20
set min_area 10000
check all
```

---

## 2. KLayout Plugin Installer

The KLayout plugin integrates RollMRC directly into KLayout as a **Salt package**. Mask polygons are transferred directly from KLayout's in-memory `kdb::Region` to the native C++17 engine (`rollmrc_kdb.dll` / `librollmrc_kdb.so`) without exporting temporary `.poly` files.

### Install on Windows (`x64`)

Double-click `klayout\windows\RollMRC-KLayout-Setup-win64.exe`, or run from PowerShell / Command Prompt:

```powershell
.\klayout\windows\RollMRC-KLayout-Setup-win64.exe --install
```

Uninstall:

```powershell
.\klayout\windows\RollMRC-KLayout-Setup-win64.exe --uninstall
```

### Install on Linux (`x86_64`)

```bash
chmod +x klayout/linux/RollMRC-KLayout-Setup-linux-x86_64.run
./klayout/linux/RollMRC-KLayout-Setup-linux-x86_64.run --install
```

Uninstall:

```bash
./klayout/linux/RollMRC-KLayout-Setup-linux-x86_64.run --uninstall
```

### Installer CLI Options (Both Platforms)

| Flag | Description |
| --- | --- |
| `--install` | Install or upgrade the plugin into KLayout's Salt directory (default) |
| `--uninstall` | Remove `rollmrc_plugin` from KLayout's Salt directory |
| `--salt-dir <path>` | Override target KLayout Salt directory (defaults to `$KLAYOUT_HOME/salt`, `%USERPROFILE%\KLayout\salt` on Windows, or `~/.klayout/salt` on Linux) |
| `--quiet` / `-q` | Non-interactive mode (no exit pause on Windows) |
| `--version` / `--help` | Display version or usage information |

> **Tip:** Close running KLayout instances before upgrading or uninstalling so the native engine library is not locked.

### Using RollMRC Inside KLayout

1. Restart KLayout after installation and open any GDSII / OASIS mask layout (for example, `gds/CurvILT_mask1.gds` or `gds/alu_opc_alu_L267_D0.gds`).
2. Launch via the toolbar button **`RollMRC`** or menu **`Tools -> RollMRC Mask Rule Checker...`**.
3. Select the target cell and source layer to inspect layout metadata (DBU, bounding box, raw shapes, merged polygons/holes, boundary vertices, net mask area).
4. Enable any combination of the four rules (**Minimum Spacing**, **Minimum Width**, **Minimum Bend Radius**, **Minimum Area**), set thresholds, and assign **mutually exclusive display layers** (default `901/0`–`904/0`, or any custom `Layer/Datatype`).
5. Click **`Check`** to run non-blocking multithreaded checking:
   - **Spacing / Width / Bend**: rendered as point markers at exact violation locations.
   - **Minimum Area**: highlights the entire violating polygon (preserving holes).
   - Click any row in the violation table to zoom directly to the violation site.
6. Click **`Save`** to export both `<name>.lyrdb` (KLayout Marker Database) and `<name>_report.txt` (simulation configuration, layout summary, violation summary, and violation point coordinates). Clicking **`Close`** with unsaved results prompts before exit.

---

## 3. Benchmark Layouts (`data/` & `gds/`)

Both `data/` (`.poly` vector format for CLI) and `gds/` (GDSII `.gds` format for KLayout) contain the same 22 curvilinear mask layouts used in RollMRC evaluation:

| Suite | CLI `.poly` (`data/`) | KLayout `.gds` (`gds/`) | Grid Precision | Description |
| --- | --- | --- | --- | --- |
| **CurvILT** | `CurvILT_mask1..10.poly` (10) | `CurvILT_mask1..10.gds` (10) | `1 nm` | Post-ILT curvilinear masks from ICCAD 2013 benchmarks |
| **Arbiter** | `post_opc_arbiter_M1..4.poly` (4) | `arbiter_opc_arbiter_L{237,247,257,267}_D0.gds` (4) | `0.1 nm` | Calibre pxOPC 45 nm Arbiter metal layers M1–M4 |
| **ALU** | `post_opc_alu_M1..4.poly` (4) | `alu_opc_alu_L{237,247,257,267}_D0.gds` (4) | `0.1 nm` | Calibre pxOPC 45 nm ALU metal layers M1–M4 |
| **GCD** | `post_opc_gcd_M1..4.poly` (4) | `gcd_opc_gcd_L{237,247,257,267}_D0.gds` (4) | `0.1 nm` | Calibre pxOPC 45 nm GCD metal layers M1–M4 |

---

## 4. System Requirements

- **CPU Architecture:** x86-64 with `x86-64-v2` baseline (SSE4.2 / POPCNT; supported by virtually all Intel/AMD CPUs from 2010 onward).
- **Linux:** x86_64 distribution with `glibc 2.27+` (Ubuntu 18.10+, Debian 10+, RHEL/CentOS 8+).
- **Windows:** Windows 10 / 11 (64-bit).
- **KLayout (for GUI plugin):** KLayout 0.28–0.30+ with Python/PyQt5 support enabled (standard official installer).

---

## 5. License & Third-Party Notices

- This repository distributes **compiled binaries only**; see [`LICENSE`](LICENSE) for binary usage and evaluation terms.
- Bundled and statically linked open-source runtime components remain under their respective upstream licenses; see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
