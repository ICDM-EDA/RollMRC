<div align="center">

<img src="assets/logo.png" alt="RollMRC Logo" width="112" />

# RollMRC

### Efficient Curvilinear Mask Rule Checking via Rolling-Ball Collision Detection

<p>
  <a href="https://icdm-eda.github.io/RollMRC/">
    <img src="https://img.shields.io/badge/%F0%9F%8C%90%20Project%20Homepage-icdm--eda.github.io%2FRollMRC-0284C7?style=for-the-badge" alt="Official Website" />
  </a>
</p>

<p>
  <b>🌐 Live Interactive Website &amp; Rolling-Ball Demo: <a href="https://icdm-eda.github.io/RollMRC/">https://icdm-eda.github.io/RollMRC/</a></b>
</p>

<p>
  <img src="https://img.shields.io/badge/Platform-Linux%20x86__64%20%7C%20Windows%20x64%20%7C%20macOS%20Universal-0F172A?style=flat-square" alt="Platform" />
  <img src="https://img.shields.io/badge/KLayout%20Plugin-0.28%E2%80%930.30%2B%20Ready-0284C7?style=flat-square" alt="KLayout Plugin" />
  <img src="https://img.shields.io/badge/vs.%20KLayout%20(Spacing)-341.1%C3%97%20Faster-F59E0B?style=flat-square" alt="341.1x Faster Spacing" />
  <img src="https://img.shields.io/badge/vs.%20KLayout%20(Bend%20%2F%20Width)-42.0%C3%97%20%2F%2031.5%C3%97%20Faster-2563EB?style=flat-square" alt="Bend and Width Speedup" />
  <img src="https://img.shields.io/badge/Accuracy-100%25%20Hit%20Rate%20(0%20Miss%20%C2%B7%200%20False)-059669?style=flat-square" alt="100% Accuracy" />
</p>

<p>
  <b><a href="#highlights">Key Highlights</a></b> &nbsp;&bull;&nbsp;
  <b><a href="#benchmarks">Performance vs. KLayout</a></b> &nbsp;&bull;&nbsp;
  <b><a href="#klayout-plugin">KLayout Plugin</a></b> &nbsp;&bull;&nbsp;
  <b><a href="#cli">Standalone CLI</a></b> &nbsp;&bull;&nbsp;
  <b><a href="#datasets">22 Benchmark Masks</a></b>
</p>

</div>

---

<a id="highlights"></a>

## ✨ Key Highlights

**RollMRC** reformulates curvilinear Mask Rule Checking (CL-MRC) as a **tangential rolling-ball collision detection** problem, eliminating the exhaustive pairwise edge matching bottleneck of conventional polygon DRC engines on dense Inverse Lithography Technology (ILT) and post-OPC masks.

- **Unified Four-Rule Curvilinear Engine** — Evaluates **Minimum Spacing**, **Minimum Width**, **Discrete Bend Radius** (local three-point Menger circumradius), and **Minimum Net Area** (exact outer-minus-hole Surveyor's formula) in a single shared contour-profiling pipeline without altering source geometry.
- **Orders-of-Magnitude Speedup over KLayout** — Achieves **`341.1×`** (Spacing), **`41.98×`** (Bend Radius), **`31.5×`** (Width), and **`31.4×`** (Minimum Area) single-thread geometric-mean speedups over KLayout across 22 industrial ILT and 45 nm post-OPC masks, with up to **`1,262×`** peak single-thread speedup and **`2.98×`** additional multi-thread scaling.
- **Audited Zero-Defect Precision** — Delivers a **`100.00%` reference hit rate** (under a strict `10 nm` Euclidean witness tolerance) with **`0` missed violations** and **`0` geometric false detections** across all 22 benchmark masks.
- **Turnkey Binary Package (KLayout GUI + Cross-Platform CLI)** — Ships precompiled **Linux `x86_64`**, **Windows `x64`**, and **macOS Universal2 (`arm64` + `x86_64`)** CLI engines alongside native one-click **KLayout Salt plugin installers** featuring direct in-memory `kdb` layout transfer (zero intermediate `.poly` file I/O).

---

<a id="benchmarks"></a>

## 🚀 Performance vs. KLayout

All benchmarks below are evaluated on **22 curvilinear mask layouts** (`10` ICCAD 2013 post-ILT masks + `12` Calibre pxOPC 45 nm metal masks for `Arbiter`, `ALU`, and `GCD`, ranging from `1,395` up to **`1,763,035` contour edges**) on an AMD EPYC 9554 (3.75 GHz) platform at sampling step `L_max = 16 nm`.

<p align="center">
  <img src="assets/klayout_benchmark.png" alt="RollMRC vs. KLayout Performance Comparison" width="100%" />
</p>

### 1. Per-Rule Speedup Summary over KLayout (Single-Thread, All 22 Masks)

| MRC Rule | Rule Threshold | KLayout Baseline | RollMRC Geomean Speedup | Peak Single-Mask Speedup | Reference Hit Rate (`10 nm`) | Missed / False |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Minimum Spacing** | `50 nm` | `1.0×` (Native DRC) | **`341.1×`** | **`1,262.4×`** (`Mask6`: `655.2 ms` &rarr; `0.519 ms`) | **`100.00%`** | `0` / `0` |
| **Minimum Width** | `50 nm` | `1.0×` (Native DRC) | **`31.5×`** | **`124.6×`** (`Mask8`: `1,642.4 ms` &rarr; `13.18 ms`) | **`100.00%`** | `0` / `0` |
| **Minimum Bend Radius** | `5 nm` / `20 nm` | `1.0×` (KLayout Geometry API*) | **`41.98×`** | **`194.8×`** (`Arbiter M3`: `117.4 ms` &rarr; `0.603 ms`) | **`100.00%`** | `0` / `0` |
| **Minimum Area** | `0.01 µm²` (`10,000 nm²`) | `1.0×` (Native DRC) | **`31.4×`** | **`132.9×`** (`ALU M2`: `52.88 ms` &rarr; `0.398 ms`) | **`100.00%`** | `0` / `0` |

> *Note: Because native KLayout DRC does not provide a built-in curvilinear bend-radius check, `KLayout*` implements the identical three-point discrete circumradius rule via KLayout's geometry API. Thresholds for Bend Radius are `5 nm` on `CurvILT Mask1–10` and `20 nm` on `Arbiter / ALU / GCD`.*

### 2. Representative Mask Runtime Breakdown (KLayout vs. RollMRC, Single-Thread)

From compact ILT tiles to million-edge post-OPC full-block masks, RollMRC reduces multi-second / nearly one-minute KLayout checks down to milliseconds:

| Design | Polygons (`N_poly`) | Contour Edges (`N_edge`) | Spacing (`50 nm`) KLayout | Spacing (`50 nm`) **RollMRC** | **Spacing Speedup** | Width (`50 nm`) KLayout | Width (`50 nm`) **RollMRC** | **Width Speedup** | Bend KLayout* | Bend **RollMRC** | **Bend Speedup** |
| :--- | ---: | ---: | ---: | ---: | :---: | ---: | ---: | :---: | ---: | ---: | :---: |
| **CurvILT Mask1** | 33 | 9,078 | 525.1 ms | **0.707 ms** | **`742.7×`** | 940.8 ms | **12.24 ms** | **`76.9×`** | 49.84 ms | **2.67 ms** | **`18.7×`** |
| **CurvILT Mask6** | 24 | 8,625 | 655.2 ms | **0.519 ms** | **`1,262.4×`** | 730.3 ms | **11.07 ms** | **`66.0×`** | 56.70 ms | **2.44 ms** | **`23.2×`** |
| **CurvILT Mask8** | 28 | 8,434 | 770.1 ms | **0.733 ms** | **`1,050.6×`** | 1,642.4 ms | **13.18 ms** | **`124.6×`** | 43.71 ms | **3.26 ms** | **`13.4×`** |
| **Arbiter M1** | 277 | 59,114 | 1,710.7 ms | **3.03 ms** | **`564.6×`** | 896.2 ms | **48.11 ms** | **`18.6×`** | 326.35 ms | **3.00 ms** | **`109.0×`** |
| **ALU M1** | 6,573 | 1,157,633 | 28,550.3 ms | **90.62 ms** | **`315.1×`** | 15,690.2 ms | **911.1 ms** | **`17.2×`** | 7,406.3 ms | **142.6 ms** | **`51.9×`** |
| **GCD M2** | 9,966 | 1,230,623 | 14,189.8 ms | **88.34 ms** | **`160.6×`** | 18,352.8 ms | **972.1 ms** | **`18.9×`** | 6,288.7 ms | **173.6 ms** | **`36.2×`** |
| **GCD M1** | 9,122 | 1,763,035 | 44,305.4 ms | **109.4 ms** | **`405.0×`** | 23,782.9 ms | **1,109.1 ms** | **`21.4×`** | 11,632.4 ms | **220.1 ms** | **`52.9×`** |

<details>
<summary><b>📊 Click to expand Full 22-Layout Benchmark Tables vs. KLayout (Spacing, Width, Bend, and Min. Area)</b></summary>

<br/>

#### Complete Single-Thread Comparison Across All 22 Masks (`L_max = 16 nm`)

| Benchmark | Design | `N_poly` | `N_edge` | Spacing KLayout (ms) | Spacing RollMRC (ms) | Spacing Speedup | Width KLayout (ms) | Width RollMRC (ms) | Width Speedup | Bend KLayout* (ms) | Bend RollMRC (ms) | MinArea KLayout (ms) | MinArea RollMRC (ms) |
| :--- | :--- | ---: | ---: | ---: | ---: | :---: | ---: | ---: | :---: | ---: | ---: | ---: | ---: |
| **ICCAD 2013** | `Mask1` | 33 | 9,078 | 525.1 | **0.707** | `742.7×` | 940.8 | **12.24** | `76.9×` | 49.84 | **2.67** | 0.054 | **0.003** |
| **ICCAD 2013** | `Mask2` | 22 | 8,119 | 441.0 | **0.861** | `512.2×` | 721.5 | **10.55** | `68.4×` | 52.51 | **2.46** | 0.086 | **<0.001** |
| **ICCAD 2013** | `Mask3` | 32 | 9,950 | 828.6 | **1.92** | `431.6×` | 769.0 | **13.24** | `58.1×` | 65.30 | **3.08** | 0.097 | **0.003** |
| **ICCAD 2013** | `Mask4` | 33 | 7,743 | 485.9 | **0.800** | `607.4×` | 716.8 | **10.64** | `67.4×` | 41.84 | **2.23** | 0.084 | **0.004** |
| **ICCAD 2013** | `Mask5` | 24 | 8,055 | 505.0 | **0.987** | `511.7×` | 508.6 | **10.70** | `47.5×` | 43.97 | **2.10** | 0.052 | **0.002** |
| **ICCAD 2013** | `Mask6` | 24 | 8,625 | 655.2 | **0.519** | `1,262.4×` | 730.3 | **11.07** | `66.0×` | 56.70 | **2.44** | 0.050 | **0.002** |
| **ICCAD 2013** | `Mask7` | 28 | 7,240 | 644.3 | **1.47** | `438.3×` | 802.6 | **9.91** | `81.0×` | 46.64 | **2.21** | 0.188 | **0.003** |
| **ICCAD 2013** | `Mask8` | 28 | 8,434 | 770.1 | **0.733** | `1,050.6×` | 1,642.4 | **13.18** | `124.6×` | 43.71 | **3.26** | 0.068 | **0.004** |
| **ICCAD 2013** | `Mask9` | 27 | 9,060 | 494.6 | **0.672** | `736.0×` | 631.7 | **11.66** | `54.2×` | 52.88 | **2.63** | 0.083 | **0.003** |
| **ICCAD 2013** | `Mask10` | 29 | 5,957 | 47.99 | **0.044** | `1,090.7×` | 442.3 | **7.83** | `56.5×` | 32.76 | **1.86** | 0.099 | **0.003** |
| **PDB 45 nm** | `Arbiter M1` | 277 | 59,114 | 1,710.7 | **3.03** | `564.6×` | 896.2 | **48.11** | `18.6×` | 326.35 | **3.00** | 0.379 | **0.010** |
| **PDB 45 nm** | `Arbiter M2` | 250 | 24,695 | 287.7 | **2.94** | `97.9×` | 338.9 | **18.77** | `18.1×` | 153.45 | **1.39** | 0.260 | **0.011** |
| **PDB 45 nm** | `Arbiter M3` | 91 | 18,466 | 147.8 | **0.554** | `266.8×` | 256.3 | **16.23** | `15.8×` | 117.40 | **0.603** | 0.092 | **0.003** |
| **PDB 45 nm** | `Arbiter M4` | 9 | 1,395 | 8.14 | **0.043** | `189.3×` | 21.20 | **1.20** | `17.7×` | 8.81 | **0.067** | 0.056 | **0.001** |
| **PDB 45 nm** | `ALU M1` | 6,573 | 1,157,633 | 28,550.3 | **90.62** | `315.1×` | 15,690.2 | **911.1** | `17.2×` | 7,406.3 | **142.6** | 24.25 | **0.682** |
| **PDB 45 nm** | `ALU M2` | 6,854 | 842,653 | 8,774.4 | **59.57** | `147.3×` | 10,929.2 | **647.7** | `16.9×` | 4,115.2 | **86.67** | 52.88 | **0.398** |
| **PDB 45 nm** | `ALU M3` | 3,001 | 528,202 | 4,633.5 | **34.15** | `135.7×` | 6,606.7 | **513.9** | `12.9×` | 2,919.4 | **44.27** | 6.61 | **0.331** |
| **PDB 45 nm** | `ALU M4` | 384 | 58,022 | 531.3 | **5.24** | `101.4×` | 1,048.3 | **88.20** | `11.9×` | 301.76 | **2.72** | 0.733 | **0.018** |
| **PDB 45 nm** | `GCD M1` | 9,122 | 1,763,035 | 44,305.4 | **109.4** | `405.0×` | 23,782.9 | **1,109.1** | `21.4×` | 11,632.4 | **220.1** | 21.98 | **0.490** |
| **PDB 45 nm** | `GCD M2` | 9,966 | 1,230,623 | 14,189.8 | **88.34** | `160.6×` | 18,352.8 | **972.1** | `18.9×` | 6,288.7 | **173.6** | 37.65 | **3.91** |
| **PDB 45 nm** | `GCD M3` | 4,864 | 829,813 | 8,628.2 | **45.77** | `188.5×` | 12,156.5 | **708.1** | `17.2×` | 3,991.2 | **52.19** | 11.33 | **0.214** |
| **PDB 45 nm** | `GCD M4` | 1,274 | 175,576 | 2,037.3 | **20.07** | `101.5×` | 3,205.7 | **197.1** | `16.3×` | 826.27 | **10.22** | 1.62 | **0.063** |

</details>

### 3. Multi-Thread Parallel Scalability

Dynamic ring-partitioned scheduling yields deterministic violation outputs identical to single-thread execution while further multiplying throughput across CPU cores:

| CPU Threads | **1 Thread** | **2 Threads** | **4 Threads** | **8 Threads** | **16 Threads** | Effective Geomean vs. 1T KLayout |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Minimum Spacing** | `1.00×` | `1.56×` | `2.26×` | `2.88×` | **`2.98×`** | **`~1,016×` faster** |
| **Minimum Width** | `1.00×` | `1.65×` | `2.24×` | `2.77×` | **`2.79×`** | **`~87.9×` faster** |
| **Minimum Bend Radius** | `1.00×` | `1.19×` | `1.28×` | **`1.52×`** | `1.40×` | **`~63.8×` faster** (at 8T) |

---

<a id="klayout-plugin"></a>

## 🧩 KLayout Plugin Installation & Usage

The RollMRC KLayout plugin registers as a native **Salt package** and transfers mask polygons directly from KLayout's in-memory `kdb::Region` to the native RollMRC engine—eliminating intermediate file conversion overhead.

### 1. One-Click / Command-Line Installation

#### Windows (`x64`)

Double-click `klayout\windows\RollMRC-KLayout-Setup-win64.exe` in File Explorer, or run in PowerShell / Command Prompt:

```powershell
# Install or upgrade RollMRC plugin
.\klayout\windows\RollMRC-KLayout-Setup-win64.exe --install

# Uninstall RollMRC plugin
.\klayout\windows\RollMRC-KLayout-Setup-win64.exe --uninstall
```

#### macOS (`Universal2`: Apple Silicon `arm64` & Intel `x86_64`)

```bash
# Clear browser quarantine attribute (if downloaded via web browser) and make executable
xattr -cr klayout/macos/RollMRC-KLayout-Setup-macos-universal.run 2>/dev/null || true
chmod +x klayout/macos/RollMRC-KLayout-Setup-macos-universal.run

# Install or upgrade RollMRC plugin (into ~/.klayout/salt/rollmrc_plugin)
./klayout/macos/RollMRC-KLayout-Setup-macos-universal.run --install

# Uninstall RollMRC plugin
./klayout/macos/RollMRC-KLayout-Setup-macos-universal.run --uninstall
```

#### Linux (`x86_64`)

```bash
chmod +x klayout/linux/RollMRC-KLayout-Setup-linux-x86_64.run

# Install or upgrade RollMRC plugin
./klayout/linux/RollMRC-KLayout-Setup-linux-x86_64.run --install

# Uninstall RollMRC plugin
./klayout/linux/RollMRC-KLayout-Setup-linux-x86_64.run --uninstall
```

#### Installer Options

| Option | Description |
| :--- | :--- |
| `--install` | Install or upgrade `rollmrc_plugin` in KLayout's Salt folder *(default)* |
| `--uninstall` | Cleanly remove `rollmrc_plugin` from KLayout's Salt folder |
| `--salt-dir <path>` | Override target Salt folder *(defaults to `$KLAYOUT_HOME/salt`, `%USERPROFILE%\KLayout\salt` on Windows, or `~/.klayout/salt` on macOS & Linux)* |
| `--quiet`, `-q` | Non-interactive execution (suppresses exit prompt when double-clicked on Windows) |
| `--version`, `--help` | Print installer version or command-line help |

> **Note:** Please close running KLayout windows prior to upgrading or uninstalling so the loaded native engine binary is not locked by the OS.

### 2. Interactive Workflow Inside KLayout

1. **Open a Mask Layout** — Launch KLayout and open any GDSII / OASIS layout (e.g., `gds/CurvILT_mask1.gds` or `gds/alu_opc_alu_L237_D0.gds`).
2. **Open RollMRC** — Click **`RollMRC`** on the KLayout toolbar (or **`Tools -> RollMRC Mask Rule Checker...`**).
3. **Inspect Layout Geometry** — Choose the target **Cell** and **Source Layer** to view live DBU, bounding box, raw shape count, merged polygons/holes, boundary vertex count, and exact net mask area.
4. **Configure Rules & Exclusive Display Layers** — Toggle any combination of **Minimum Spacing**, **Minimum Width**, **Minimum Bend Radius**, and **Minimum Area**, specify thresholds and CPU threads, and assign **mutually exclusive output layers** (`901/0`–`904/0` presets or any custom `Layer/Datatype`).
5. **Run & Inspect Violations** — Click **`Check`**:
   - **Spacing / Width / Bend**: rendered as crisp point markers at exact violation coordinates.
   - **Minimum Area**: highlights the entire violating polygon (preserving interior holes).
   - Click any row in the interactive violation table to zoom the KLayout canvas directly to that location.
6. **Export Reports** — Click **`Save`** to export both a KLayout Marker Database (`<name>.lyrdb`) and a structured plain-text engineering report (`<name>_report.txt`) containing design parameters, layout geometry stats, rule summaries, and 4-column violation point coordinates. Closing with unsaved results automatically prompts before exit.

---

<a id="cli"></a>

## 💻 CLI Installation & Usage

No compilation or external library installation is required on either operating system.

### Linux (`x86_64`) & macOS (`Universal2`: Apple Silicon & Intel)

`./run.sh` automatically detects **Linux** (`cli/linux/rollmrc` + bundled `lib/`) or **macOS** (`cli/macos/rollmrc` Universal2 binary with zero external dependencies):

```bash
chmod +x run.sh cli/linux/run.sh cli/linux/rollmrc cli/macos/run.sh cli/macos/rollmrc

# Run the example 4-rule batch job on ALU M1
./run.sh cli/jobs/example.mrc

# Run with 8 CPU threads
./run.sh -t 8 cli/jobs/example.mrc

# Launch interactive shell
./run.sh
```

### Windows (`x64`)

`cli/windows/rollmrc.exe` is a self-contained static executable with **zero external DLL dependencies**:

```powershell
# Run the example 4-rule batch job on ALU M1
.\run.bat cli\jobs\example.mrc

# Run with 8 CPU threads
.\run.bat -t 8 cli\jobs\example.mrc

# Launch interactive shell
.\run.bat
```

### CLI Scripting Reference

| Command | Description |
| :--- | :--- |
| `load <filepath>` | Queue a mask layout (`.poly` on Linux, Windows & macOS; `.png` also supported on Linux) |
| `clear` | Clear all queued layouts |
| `set space <nm>` | Set minimum spacing threshold in `nm` |
| `set width <nm>` | Set minimum width threshold in `nm` |
| `set bend <nm>` | Set minimum discrete bend radius threshold in `nm` |
| `set min_area <nm^2>` | Set minimum net polygon area threshold in `nm²` |
| `set sample_step <nm>` | Set uniform collinear boundary densification step `L_max` in `nm` (`> 0`) |
| `set threads <n>` | Set default CPU thread count |
| `show` | Display active thresholds and queued layouts |
| `check [space\|width\|bend\|minarea\|all] [threads]` | Execute selected rule(s) across queued layouts |
| `report [dir_path]` | Write violation reports to `dir_path` *(default: current directory)* |
| `help` / `exit` / `quit` | Print command help or exit interactive mode |

Example batch job ([`cli/jobs/example.mrc`](cli/jobs/example.mrc)):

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

<a id="datasets"></a>

## 📦 Repository Layout & Benchmark Datasets (`data/` & `gds/`)

```text
RollMRC/
├── assets/                                    # Brand logo & benchmark comparison figures
├── cli/
│   ├── linux/                                 # Prebuilt Linux x86_64 CLI + bundled runtime .so
│   ├── macos/                                 # Universal2 (arm64 + x86_64) macOS CLI (rollmrc)
│   ├── windows/                               # Static single-file Windows x64 CLI (rollmrc.exe)
│   └── jobs/example.mrc                       # Sample 4-rule batch job
├── klayout/
│   ├── windows/RollMRC-KLayout-Setup-win64.exe             # Native Windows x64 KLayout plugin installer
│   ├── macos/RollMRC-KLayout-Setup-macos-universal.run     # Native macOS Universal2 KLayout plugin installer
│   └── linux/RollMRC-KLayout-Setup-linux-x86_64.run        # Native Linux x86_64 KLayout plugin installer
├── data/                                      # 22 curvilinear vector mask layouts (.poly, for CLI)
├── gds/                                       # 22 matching GDSII mask layouts (.gds, for KLayout)
├── run.sh / run.bat                           # Root convenience CLI launchers
├── LICENSE                                    # Binary evaluation license
└── THIRD_PARTY_NOTICES.md                     # Open-source runtime attributions
```

Both `data/` (`.poly` vector contours) and `gds/` (GDSII layouts) ship the complete 22-mask benchmark suite:

| Suite | CLI `.poly` (`data/`) | KLayout `.gds` (`gds/`) | Grid | Source & Technology |
| :--- | :--- | :--- | :---: | :--- |
| **CurvILT** (10) | `CurvILT_mask1..10.poly` | `CurvILT_mask1..10.gds` | `1.0 nm` | Post-ILT curvilinear masks from ICCAD 2013 / LithoBench |
| **Arbiter** (4) | `post_opc_arbiter_M1..4.poly` | `arbiter_opc_arbiter_L{237,247,257,267}_D0.gds` | `0.1 nm` | Calibre pxOPC 45 nm Arbiter metal layers M1–M4 (`237/0`–`267/0`) |
| **ALU** (4) | `post_opc_alu_M1..4.poly` | `alu_opc_alu_L{237,247,257,267}_D0.gds` | `0.1 nm` | Calibre pxOPC 45 nm ALU metal layers M1–M4 (`237/0`–`267/0`) |
| **GCD** (4) | `post_opc_gcd_M1..4.poly` | `gcd_opc_gcd_L{237,247,257,267}_D0.gds` | `0.1 nm` | Calibre pxOPC 45 nm GCD metal layers M1–M4 (`237/0`–`267/0`) |

---

## 🖥️ System Requirements

- **Architecture:** `x86-64` (`x86-64-v2` baseline) and **Apple Silicon `arm64`** (`M1` / `M2` / `M3` / `M4`).
- **macOS:** macOS `12.0 Monterey` or newer (Universal2 native binary for both Apple Silicon and Intel Macs).
- **Linux:** Any `x86_64` distribution with `glibc 2.27+` (Ubuntu 18.10+, Debian 10+, RHEL / Rocky / AlmaLinux 8+).
- **Windows:** Windows 10 / Windows 11 (64-bit).
- **KLayout (for GUI Plugin):** KLayout `0.28` – `0.30+` (official binary distribution with Python support).

---

## 📄 License & Third-Party Notices

- This repository distributes **precompiled binaries only** under the evaluation terms in [`LICENSE`](LICENSE).
- Bundled and statically linked open-source runtime libraries remain under their respective upstream licenses; see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
