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

### 1. KLayout Plugin Installation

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

Pass `--uninstall` to remove the plugin, `--salt-dir <path>` to override the Salt directory, or `--help` for all options. Close KLayout before installing, upgrading, or uninstalling.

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

## KLayout Plugin Walkthrough

After installing the plugin and restarting KLayout, run curvilinear MRC interactively in three steps:

### Step 1. Open a Layout and Launch RollMRC

Open any curvilinear `.gds` layout (for example `gds/CurvILT_mask1.gds`) in KLayout, then click the **RollMRC** button on the toolbar (or go to `Tools -> RollMRC Mask Rule Checker...`).

![Step 1: Open layout and launch RollMRC from KLayout toolbar](assets/plugin_step1_launch.png)

### Step 2. Configure Rules and Run Check

RollMRC reads the active cell, source layer, database unit, polygon/hole counts, boundary vertices, and net mask area directly from KLayout memory. Enable the desired checks, configure thresholds and mutually exclusive display layers (`901/0`–`904/0`), set `Sample Step` / `CPU Threads` / `Marker Size`, and click **Check**.

- Per-rule violation counts update immediately next to each rule (`573` Spacing, `7,079` Width, `8,122` Bend, and `16` Min. Area on `CurvILT_mask1.gds`).
- Click any row in **Interactive Violation Locations** to zoom KLayout directly to that coordinate, or click **Open Marker Browser** to browse worst violations in KLayout's Marker Database Browser.
- Click **Save** to export `.lyrdb` marker databases and text/JSON reports (closing with unsaved results prompts before exit).

![Step 2: Configure rules, run check, and inspect violation locations](assets/plugin_step2_gui.png)

### Step 3. Inspect Violation Overlays in KLayout

Detected violations are drawn onto their dedicated display layers (`MRC_SPACING`, `MRC_WIDTH`, `MRC_BEND` as violation points, and `MRC_MINAREA` as full-polygon highlights), which can be toggled independently in the **Layers** panel.

![Step 3: Inspect violation overlays on dedicated KLayout display layers](assets/plugin_step3_overlay.png)

## Benchmarks

All results are measured on **22 curvilinear masks** (`L_max = 16 nm`, Linux server with dual AMD EPYC 9554 @ 3.75 GHz, single-threaded unless noted). Both `data/` (`.poly`) and `gds/` (`.gds`) contain the same 22 layouts, and all tools evaluate identical geometry converted from the same GDSII inputs.

### 1. Benchmark Layouts

| Source | Suite | Count | Grid | Contour Edges | Description |
| :--- | :--- | :---: | :---: | ---: | :--- |
| **ICCAD 2013 / LithoBench** | `CurvILT_mask1..10` | 10 | `1.0 nm` | 5,957–9,950 | Post-ILT curvilinear masks from the ICCAD 2013 CAD Contest in LithoBench |
| **PDB / Calibre pxOPC** | `arbiter` (`M1`–`M4`) | 4 | `0.1 nm` | 1,395–59,114 | Calibre pxOPC 45 nm Arbiter masks from Physical Design Database (`237/0`–`267/0`) |
| **PDB / Calibre pxOPC** | `alu` (`M1`–`M4`) | 4 | `0.1 nm` | 58,022–1,157,633 | Calibre pxOPC 45 nm ALU masks from Physical Design Database (`237/0`–`267/0`) |
| **PDB / Calibre pxOPC** | `gcd` (`M1`–`M4`) | 4 | `0.1 nm` | 175,576–1,763,035 | Calibre pxOPC 45 nm GCD masks from Physical Design Database (`237/0`–`267/0`) |

### 2. Single-Thread Geometric-Mean Speedup (ICCAD 2013 & PDB)

<table>
  <thead>
    <tr>
      <th rowspan="2" align="left">Benchmark Suite</th>
      <th rowspan="2" align="left">Rule</th>
      <th rowspan="2" align="center">Threshold</th>
      <th colspan="3" align="center">Geomean Speedup vs. Baselines</th>
      <th rowspan="2" align="right">Hit Rate<br/>(10 nm)</th>
      <th rowspan="2" align="center">Miss / False</th>
    </tr>
    <tr>
      <th align="right">KLayout</th>
      <th align="right">Calibre</th>
      <th align="right">EasyMRC-R</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td rowspan="4"><b>ICCAD 2013</b><br/><sub>10 masks (LithoBench)</sub></td>
      <td><b>Spacing</b></td>
      <td align="center">50 nm</td>
      <td align="right"><b>688.1&times;</b></td>
      <td align="right">6.7&times;</td>
      <td align="right">34.1&times;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Width</b></td>
      <td align="center">50 nm</td>
      <td align="right"><b>67.6&times;</b></td>
      <td align="right">4.0&times;</td>
      <td align="right">5.2&times;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Bend*</b></td>
      <td align="center">5 nm</td>
      <td align="right"><b>19.45&times;</b></td>
      <td align="right">&mdash;</td>
      <td align="right">&mdash;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Min. Area</b></td>
      <td align="center">0.01 &micro;m&sup2;</td>
      <td align="right"><b>30.4&times;</b></td>
      <td align="right">683.6&times;<sup>&dagger;</sup></td>
      <td align="right">&mdash;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td rowspan="4"><b>PDB</b><br/><sub>12 masks (pxOPC)</sub></td>
      <td><b>Spacing</b></td>
      <td align="center">50 nm</td>
      <td align="right"><b>190.0&times;</b></td>
      <td align="right">4.6&times;</td>
      <td align="right">217.6&times;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Width</b></td>
      <td align="center">50 nm</td>
      <td align="right"><b>16.7&times;</b></td>
      <td align="right">2.6&times;</td>
      <td align="right">3.9&times;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Bend*</b></td>
      <td align="center">20 nm</td>
      <td align="right"><b>79.71&times;</b></td>
      <td align="right">&mdash;</td>
      <td align="right">&mdash;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Min. Area</b></td>
      <td align="center">0.01 &micro;m&sup2;</td>
      <td align="right"><b>35.1&times;</b></td>
      <td align="right">1,153.9&times;<sup>&dagger;</sup></td>
      <td align="right">&mdash;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td rowspan="4"><b>Overall</b><br/><sub>All 22 masks</sub></td>
      <td><b>Spacing</b></td>
      <td align="center">50 nm</td>
      <td align="right"><b>341.1&times;</b></td>
      <td align="right"><b>5.4&times;</b></td>
      <td align="right">93.7&times;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Width</b></td>
      <td align="center">50 nm</td>
      <td align="right"><b>31.5&times;</b></td>
      <td align="right"><b>3.2&times;</b></td>
      <td align="right">4.4&times;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Bend*</b></td>
      <td align="center">5 / 20 nm</td>
      <td align="right"><b>41.98&times;</b></td>
      <td align="right">&mdash;</td>
      <td align="right">&mdash;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Min. Area</b></td>
      <td align="center">0.01 &micro;m&sup2;</td>
      <td align="right"><b>31.4&times;</b></td>
      <td align="right">923.3&times;<sup>&dagger;</sup></td>
      <td align="right">&mdash;</td>
      <td align="right">100.00%</td>
      <td align="center">0 / 0</td>
    </tr>
  </tbody>
</table>

<sub>* Bend uses the identical three-point circumradius rule implemented via KLayout geometry APIs. &dagger; Calibre per-check time is estimated by differencing 5- and 10-repetition decks to remove license/startup overhead; its minimum-area entry is not directly comparable. EasyMRC-R is a reimplementation of the EasyMRC representative edge-sampling method. Per-suite Min. Area ratios are computed from rounded millisecond timings (overall reflects full precision).</sub>

### 3. Multi-Thread Scalability (Geomean Speedup vs. 1 Thread, 22 Masks)

| Rule | 1 Thread | 2 Threads | 4 Threads | 8 Threads | 16 Threads |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Spacing** | 1.00× | 1.56× | 2.26× | 2.88× | **2.98×** |
| **Width** | 1.00× | 1.65× | 2.24× | 2.77× | **2.79×** |
| **Bend** | 1.00× | 1.19× | 1.28× | **1.52×** | 1.40× |

![RollMRC vs. KLayout Performance](assets/klayout_benchmark.png)

## Requirements

- **Linux:** `x86_64` (`x86-64-v2`), `glibc 2.27+` (Ubuntu 18.10+, Debian 10+, RHEL/CentOS 8+).
- **Windows:** Windows 10 / 11 (64-bit).
- **macOS:** macOS 12.0+ (Apple Silicon `arm64` or Intel `x86_64`).
- **KLayout Plugin:** KLayout `0.28`–`0.30+` with Python support.

## License

Precompiled binaries are provided under [`LICENSE`](LICENSE). Third-party runtime libraries remain under their respective licenses; see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
