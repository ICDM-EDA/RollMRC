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

## Benchmark Performance

All results are measured on **22 curvilinear masks** (`L_max = 16 nm`, Linux server with dual AMD EPYC 9554 @ 3.75 GHz, single-threaded unless noted). All tools evaluate identical geometry converted from the same GDSII layouts across two benchmark sources:

- **ICCAD 2013 / LithoBench (10 masks, `Mask1`–`Mask10`)**: Post-ILT curvilinear mask layouts from the ICCAD 2013 CAD Contest benchmarks in LithoBench (`1.0 nm` grid; 5,957–9,950 contour edges).
- **PDB / Calibre pxOPC (12 masks, `Arbiter`, `ALU`, `GCD` `M1`–`M4`)**: Calibre pxOPC-generated curvilinear masks for the 45 nm Arbiter, ALU, and GCD circuits from the Physical Design Database (PDB) (`0.1 nm` grid; 1,395–1,763,035 contour edges).

### 1. Single-Thread Geometric-Mean Speedup & Accuracy (22 Masks)

<table>
  <thead>
    <tr>
      <th rowspan="2" align="left">Rule</th>
      <th rowspan="2" align="center">Threshold</th>
      <th colspan="3" align="center">Geomean Speedup vs. Baselines</th>
      <th colspan="3" align="center">Verification Accuracy (10 nm)</th>
    </tr>
    <tr>
      <th align="right">KLayout</th>
      <th align="right">Calibre</th>
      <th align="right">EasyMRC-R</th>
      <th align="right">Hit Rate</th>
      <th align="right">Max Offset</th>
      <th align="center">Miss / False</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><b>Spacing</b></td>
      <td align="center">50 nm</td>
      <td align="right"><b>341.1&times;</b></td>
      <td align="right"><b>5.4&times;</b></td>
      <td align="right">93.7&times;</td>
      <td align="right">100.00%</td>
      <td align="right">2.236 nm</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Width</b></td>
      <td align="center">50 nm</td>
      <td align="right"><b>31.5&times;</b></td>
      <td align="right"><b>3.2&times;</b></td>
      <td align="right">4.4&times;</td>
      <td align="right">100.00%</td>
      <td align="right">9.914 nm</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Bend*</b></td>
      <td align="center">5 / 20 nm</td>
      <td align="right"><b>41.98&times;</b></td>
      <td align="right">&mdash;</td>
      <td align="right">&mdash;</td>
      <td align="right">100.00%</td>
      <td align="right">0.000 nm</td>
      <td align="center">0 / 0</td>
    </tr>
    <tr>
      <td><b>Min. Area</b></td>
      <td align="center">0.01 &micro;m&sup2;</td>
      <td align="right"><b>31.4&times;</b></td>
      <td align="right">923.3&times;<sup>&dagger;</sup></td>
      <td align="right">&mdash;</td>
      <td align="right">100.00%</td>
      <td align="right">Exact ID</td>
      <td align="center">0 / 0</td>
    </tr>
  </tbody>
</table>

<sub>* Bend uses the identical three-point circumradius rule implemented via KLayout geometry APIs (5 nm on ICCAD 2013 Mask1–10; 20 nm on PDB Arbiter/ALU/GCD). &dagger; Calibre per-check time is estimated by differencing 5- and 10-repetition decks to remove license/startup overhead; its minimum-area entry is not directly comparable. EasyMRC-R is a reimplementation of the EasyMRC representative edge-sampling method.</sub>

### 2. Representative Layout Runtime Comparison (Single-Thread, ms)

<table>
  <thead>
    <tr>
      <th rowspan="2" align="left">Source</th>
      <th rowspan="2" align="left">Design</th>
      <th rowspan="2" align="right">Polygons</th>
      <th rowspan="2" align="right">Edges</th>
      <th colspan="4" align="center">Minimum Spacing (50 nm)</th>
      <th colspan="4" align="center">Minimum Width (50 nm)</th>
    </tr>
    <tr>
      <th align="right">KLayout</th>
      <th align="right">Calibre</th>
      <th align="right">RollMRC</th>
      <th align="right">vs. KL</th>
      <th align="right">KLayout</th>
      <th align="right">Calibre</th>
      <th align="right">RollMRC</th>
      <th align="right">vs. KL</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td rowspan="3"><b>ICCAD 2013</b></td>
      <td><b>Mask1</b></td>
      <td align="right">33</td>
      <td align="right">9,078</td>
      <td align="right">525.1</td>
      <td align="right">6.91</td>
      <td align="right"><b>0.707</b></td>
      <td align="right">742.7&times;</td>
      <td align="right">940.8</td>
      <td align="right">51.96</td>
      <td align="right"><b>12.24</b></td>
      <td align="right">76.9&times;</td>
    </tr>
    <tr>
      <td><b>Mask6</b></td>
      <td align="right">24</td>
      <td align="right">8,625</td>
      <td align="right">655.2</td>
      <td align="right">1.62</td>
      <td align="right"><b>0.519</b></td>
      <td align="right">1,262.4&times;</td>
      <td align="right">730.3</td>
      <td align="right">37.39</td>
      <td align="right"><b>11.07</b></td>
      <td align="right">66.0&times;</td>
    </tr>
    <tr>
      <td><b>Mask8</b></td>
      <td align="right">28</td>
      <td align="right">8,434</td>
      <td align="right">770.1</td>
      <td align="right">3.48</td>
      <td align="right"><b>0.733</b></td>
      <td align="right">1,050.6&times;</td>
      <td align="right">1,642.4</td>
      <td align="right">53.91</td>
      <td align="right"><b>13.18</b></td>
      <td align="right">124.6&times;</td>
    </tr>
    <tr>
      <td rowspan="5"><b>PDB</b></td>
      <td><b>Arbiter M1</b></td>
      <td align="right">277</td>
      <td align="right">59,114</td>
      <td align="right">1,710.7</td>
      <td align="right">6.63</td>
      <td align="right"><b>3.03</b></td>
      <td align="right">564.6&times;</td>
      <td align="right">896.2</td>
      <td align="right">84.81</td>
      <td align="right"><b>48.11</b></td>
      <td align="right">18.6&times;</td>
    </tr>
    <tr>
      <td><b>ALU M4</b></td>
      <td align="right">384</td>
      <td align="right">58,022</td>
      <td align="right">531.3</td>
      <td align="right">25.25</td>
      <td align="right"><b>5.24</b></td>
      <td align="right">101.4&times;</td>
      <td align="right">1,048.3</td>
      <td align="right">156.1</td>
      <td align="right"><b>88.20</b></td>
      <td align="right">11.9&times;</td>
    </tr>
    <tr>
      <td><b>ALU M1</b></td>
      <td align="right">6,573</td>
      <td align="right">1,157,633</td>
      <td align="right">28,550.3</td>
      <td align="right">322.5</td>
      <td align="right"><b>90.62</b></td>
      <td align="right">315.1&times;</td>
      <td align="right">15,690.2</td>
      <td align="right">1,735.5</td>
      <td align="right"><b>911.1</b></td>
      <td align="right">17.2&times;</td>
    </tr>
    <tr>
      <td><b>GCD M2</b></td>
      <td align="right">9,966</td>
      <td align="right">1,230,623</td>
      <td align="right">14,189.8</td>
      <td align="right">491.6</td>
      <td align="right"><b>88.34</b></td>
      <td align="right">160.6&times;</td>
      <td align="right">18,352.8</td>
      <td align="right">2,607.2</td>
      <td align="right"><b>972.1</b></td>
      <td align="right">18.9&times;</td>
    </tr>
    <tr>
      <td><b>GCD M1</b></td>
      <td align="right">9,122</td>
      <td align="right">1,763,035</td>
      <td align="right">44,305.4</td>
      <td align="right">472.4</td>
      <td align="right"><b>109.4</b></td>
      <td align="right">405.0&times;</td>
      <td align="right">23,782.9</td>
      <td align="right">2,269.3</td>
      <td align="right"><b>1,109.1</b></td>
      <td align="right">21.4&times;</td>
    </tr>
  </tbody>
</table>

<details>
<summary>Full 22-Layout Single-Thread Results (Spacing, Width, Bend, and Min. Area)</summary>

<br/>

| Source | Design | Polygons | Edges | Spacing KL (ms) | Spacing RollMRC (ms) | Width KL (ms) | Width RollMRC (ms) | Bend KL* (ms) | Bend RollMRC (ms) | Area KL (ms) | Area RollMRC (ms) |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| ICCAD 2013 | Mask1 | 33 | 9,078 | 525.1 | **0.707** | 940.8 | **12.24** | 49.84 | **2.67** | 0.054 | **0.003** |
| ICCAD 2013 | Mask2 | 22 | 8,119 | 441.0 | **0.861** | 721.5 | **10.55** | 52.51 | **2.46** | 0.086 | **<0.001** |
| ICCAD 2013 | Mask3 | 32 | 9,950 | 828.6 | **1.92** | 769.0 | **13.24** | 65.30 | **3.08** | 0.097 | **0.003** |
| ICCAD 2013 | Mask4 | 33 | 7,743 | 485.9 | **0.800** | 716.8 | **10.64** | 41.84 | **2.23** | 0.084 | **0.004** |
| ICCAD 2013 | Mask5 | 24 | 8,055 | 505.0 | **0.987** | 508.6 | **10.70** | 43.97 | **2.10** | 0.052 | **0.002** |
| ICCAD 2013 | Mask6 | 24 | 8,625 | 655.2 | **0.519** | 730.3 | **11.07** | 56.70 | **2.44** | 0.050 | **0.002** |
| ICCAD 2013 | Mask7 | 28 | 7,240 | 644.3 | **1.47** | 802.6 | **9.91** | 46.64 | **2.21** | 0.188 | **0.003** |
| ICCAD 2013 | Mask8 | 28 | 8,434 | 770.1 | **0.733** | 1,642.4 | **13.18** | 43.71 | **3.26** | 0.068 | **0.004** |
| ICCAD 2013 | Mask9 | 27 | 9,060 | 494.6 | **0.672** | 631.7 | **11.66** | 52.88 | **2.63** | 0.083 | **0.003** |
| ICCAD 2013 | Mask10 | 29 | 5,957 | 47.99 | **0.044** | 442.3 | **7.83** | 32.76 | **1.86** | 0.099 | **0.003** |
| PDB | Arbiter M1 | 277 | 59,114 | 1,710.7 | **3.03** | 896.2 | **48.11** | 326.35 | **3.00** | 0.379 | **0.010** |
| PDB | Arbiter M2 | 250 | 24,695 | 287.7 | **2.94** | 338.9 | **18.77** | 153.45 | **1.39** | 0.260 | **0.011** |
| PDB | Arbiter M3 | 91 | 18,466 | 147.8 | **0.554** | 256.3 | **16.23** | 117.40 | **0.603** | 0.092 | **0.003** |
| PDB | Arbiter M4 | 9 | 1,395 | 8.14 | **0.043** | 21.20 | **1.20** | 8.81 | **0.067** | 0.056 | **0.001** |
| PDB | ALU M1 | 6,573 | 1,157,633 | 28,550.3 | **90.62** | 15,690.2 | **911.1** | 7,406.3 | **142.6** | 24.25 | **0.682** |
| PDB | ALU M2 | 6,854 | 842,653 | 8,774.4 | **59.57** | 10,929.2 | **647.7** | 4,115.2 | **86.67** | 52.88 | **0.398** |
| PDB | ALU M3 | 3,001 | 528,202 | 4,633.5 | **34.15** | 6,606.7 | **513.9** | 2,919.4 | **44.27** | 6.61 | **0.331** |
| PDB | ALU M4 | 384 | 58,022 | 531.3 | **5.24** | 1,048.3 | **88.20** | 301.76 | **2.72** | 0.733 | **0.018** |
| PDB | GCD M1 | 9,122 | 1,763,035 | 44,305.4 | **109.4** | 23,782.9 | **1,109.1** | 11,632.4 | **220.1** | 21.98 | **0.490** |
| PDB | GCD M2 | 9,966 | 1,230,623 | 14,189.8 | **88.34** | 18,352.8 | **972.1** | 6,288.7 | **173.6** | 37.65 | **3.91** |
| PDB | GCD M3 | 4,864 | 829,813 | 8,628.2 | **45.77** | 12,156.5 | **708.1** | 3,991.2 | **52.19** | 11.33 | **0.214** |
| PDB | GCD M4 | 1,274 | 175,576 | 2,037.3 | **20.07** | 3,205.7 | **197.1** | 826.27 | **10.22** | 1.62 | **0.063** |

</details>

### 3. Multi-Thread Scalability (Geomean Speedup vs. 1 Thread, 22 Masks)

| Rule | 1 Thread | 2 Threads | 4 Threads | 8 Threads | 16 Threads |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Spacing** | 1.00× | 1.56× | 2.26× | 2.88× | **2.98×** |
| **Width** | 1.00× | 1.65× | 2.24× | 2.77× | **2.79×** |
| **Bend** | 1.00× | 1.19× | 1.28× | **1.52×** | 1.40× |

![RollMRC vs. KLayout Performance](assets/klayout_benchmark.png)

## Benchmark Layouts

Both `data/` (`.poly`) and `gds/` (`.gds`) contain the same 22 curvilinear layouts:

| Source | Suite | Count | Grid | Description |
| :--- | :--- | :---: | :---: | :--- |
| **ICCAD 2013 / LithoBench** | `CurvILT_mask1..10` | 10 | `1.0 nm` | Post-ILT curvilinear masks from the ICCAD 2013 CAD Contest in LithoBench |
| **PDB / Calibre pxOPC** | `arbiter` (`M1`–`M4`) | 4 | `0.1 nm` | Calibre pxOPC 45 nm Arbiter masks from PDB (`237/0`–`267/0`) |
| **PDB / Calibre pxOPC** | `alu` (`M1`–`M4`) | 4 | `0.1 nm` | Calibre pxOPC 45 nm ALU masks from PDB (`237/0`–`267/0`) |
| **PDB / Calibre pxOPC** | `gcd` (`M1`–`M4`) | 4 | `0.1 nm` | Calibre pxOPC 45 nm GCD masks from PDB (`237/0`–`267/0`) |

## Requirements

- **Linux:** `x86_64` (`x86-64-v2`), `glibc 2.27+` (Ubuntu 18.10+, Debian 10+, RHEL/CentOS 8+).
- **Windows:** Windows 10 / 11 (64-bit).
- **macOS:** macOS 12.0+ (Apple Silicon `arm64` or Intel `x86_64`).
- **KLayout Plugin:** KLayout `0.28`–`0.30+` with Python support.

## License

Precompiled binaries are provided under [`LICENSE`](LICENSE). Third-party runtime libraries remain under their respective licenses; see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
