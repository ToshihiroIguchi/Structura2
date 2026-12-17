<p align="center">
  <img src="www/logo.png" width="120" alt="Structura2 Logo" />
</p>

<h1 align="center">Structura2</h1>
<p align="center"><strong>Structural Insights, Simplified.</strong></p>

<p align="center">
  <a href="https://toshihiroiguchi.github.io/Structura2/"><img src="https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-blue?style=flat-square" alt="Live Demo" /></a>
  <img src="https://img.shields.io/badge/R-%3E%3D%204.0.0-blue?style=flat-square" alt="R version" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="License" />
</p>

---

<p align="center">
  <img src="image.png" alt="Structura2 Screenshot" width="100%" />
</p>

## Description

Structura2 is an interactive Shiny application for Structural Equation Modeling (SEM) in **R** ([r-project.org](https://www.r-project.org/)), making it easy to upload data, specify models, and visualize results in a unified interface. It leverages the **lavaan** package for comprehensive latent variable analysis ([cran.r-project.org](https://cran.r-project.org/package=lavaan)).

## Features

* **Data Upload & Inspection**: Upload CSV files with automatic encoding detection (UTF-8, Shift-JIS, etc.) handled directly in the browser.
* **Variables Tab**: Choose which columns enter the analysis, apply the common logarithm (log10) to positive numeric columns, and one-hot encode categorical variables into dummy indicators for SEM compatibility.
* **Model Specification**: Define measurement (`Latent =~ Indicators`) and structural (`Dependent ~ Predictors`) models in interactive Handsontable grids powered by **rhandsontable** and **DT** ([rhandsontable](https://cran.r-project.org/package=rhandsontable), [DT](https://cran.r-project.org/package=DT)).
* **SEM Fitting**: Fit models using **lavaan** with support for mean structures and detailed fit measures.
* **Model Optimization & Recommendations**: Automatically prune non-significant paths to minimize AIC/BIC, or discover promising paths to add with the top N paths by Modification Index highlighted directly in the structural matrix.
* **Visualization**: Render path diagrams via browser-side **@hpcc-js/wasm**/**semDiagram**.
* **Comprehensive Reporting**: View fit indices (p-value, SRMR, RMSEA, AIC, BIC, GFI, AGFI, NFI, CFI) listed against their conventional criteria (e.g. SRMR ≤ .08, CFI ≥ .90) with a check mark for each index that meets it, plus parameter tables and formatted equations in real time.
* **Saved Models**: Save model definitions in the browser and restore them later, export/import them as JSON, and pick up the model from a previous session.
* **Export & Reporting**: Export publication-grade vector SVG and high-resolution PNG path diagrams, generate comprehensive A4 PDF analysis reports, and download a results ZIP (text results plus the path diagram as SVG and PNG) directly from the browser.

## Prerequisites & Installation (For Local Runs)

To run **Structura2** locally on your machine (Options 2 to 6), you need to have **R** installed. Using **RStudio** is highly recommended for an optimal experience.

1. **Install R**: Download and install R for your operating system from the [Comprehensive R Archive Network (CRAN)](https://cran.r-project.org/).
2. **Install RStudio**: Download and install RStudio Desktop from [Posit](https://posit.co/download/rstudio-desktop/).
3. **Build Tools (Optional but Recommended)**:
   Some R packages (like `lavaan` or `rhandsontable`) might occasionally require compilation from source if binary packages are not yet available for your specific R version.
   - **Windows**: Install [Rtools](https://cran.r-project.org/bin/windows/Rtools/) to compile source packages.
   - **macOS**: Install Xcode Command Line Tools by running `xcode-select --install` in your terminal.
   - **Linux**: Install development tools (e.g., `build-essential` on Ubuntu/Debian) and the R development package (`r-base-dev`).

---

## Launch Application

There are several ways to launch and run **Structura2**, depending on whether you want to run it instantly online, locally as a traditional Shiny app, or locally as a compiled WebAssembly static site.

### Option 1: Live Demo (No Setup Required)

Simply access the application online via GitHub Pages:
**[Structura2 Live Demo](https://toshihiroiguchi.github.io/Structura2/)**

* **How it works**: This version is compiled into WebAssembly using **ShinyLive** and runs entirely inside your web browser.
* **Requirements**: A modern web browser (Google Chrome, Microsoft Edge, Mozilla Firefox, or Apple Safari). No R installation or setup is needed.
* **Privacy & Security**: All uploaded CSV datasets and model configurations are processed locally inside your browser's WebAssembly sandbox. **Your data is never uploaded to any external server.**
* **Note**: On the first load, it may take a minute or two to download the WebR environment and required packages. Subsequent loads will be faster due to browser caching.

---

### Option 1b: Offline Bundle (Python Only, No R)

Download the prebuilt static site and run it on your own machine with nothing but **Python 3.7+** (standard library only). No R installation and no internet connection are needed after the download.

1. **Download**: [Structura2-offline.zip](https://github.com/ToshihiroIguchi/Structura2/releases/download/offline-latest/Structura2-offline.zip) (rebuilt automatically on every push to `main`).
2. **Unzip** it anywhere.
3. **Run** in a terminal inside the extracted `Structura2` folder:
   ```bash
   python serve_site.py
   ```
   (Use `python3` on macOS/Linux if `python` is not available.) The app opens in your default browser at `http://localhost:8100/`; if port 8100 is busy, the next free port is used. Stop it with `Ctrl+C`.

Options: `--port PORT` (first port to try), `--no-browser` (do not open a browser), `--dir PATH` (site folder to serve).

---

### Option 2: Launch Directly from GitHub (Fastest Local Run)

You can launch the application instantly from your R console without cloning or downloading the repository.

1. **Install Dependencies**: Open RStudio or your R console and run the following command to install the required packages:
   ```r
   install.packages(c("shiny", "shinyjs", "DT", "rhandsontable", "lavaan", "markdown"))
   ```
2. **Run the App**: Execute the following command in the R console:
   ```r
   shiny::runGitHub("Structura2", "ToshihiroIguchi", ref = "main")
   ```
   The app will automatically open in your default browser.

> [!NOTE]
> The Regularized SEM (Lasso / Elastic Net) search strategy additionally needs `regsem`. If you plan to use it, also run `install.packages("regsem")`; without it that strategy is unavailable (Options 2, 3, 5, 5b and 6).

---

### Option 3: Run Locally (Cloned Repository)

To run the application locally using the source files, follow these steps:

1. **Obtain the Code**:
   - **Using Git**: Clone this repository to your local machine:
     ```bash
     git clone https://github.com/ToshihiroIguchi/Structura2.git
     ```
   - **Without Git**: Click the green **Code** button at the top right of this GitHub page, select **Download ZIP**, and extract the contents to a folder on your computer.
2. **Install Dependencies**: Open R or RStudio and run:
   ```r
   install.packages(c("shiny", "shinyjs", "DT", "rhandsontable", "lavaan", "markdown"))
   ```
3. **Open the Project & Run**:
   - **Via RStudio (Recommended)**: Double-click the file named `app.R` inside the project folder. Once opened in RStudio, click the **Run App** button located at the top-right corner of the editor panel.
   - **Via R Console**: Open your R console, set your working directory to the project folder, and run:
     ```r
     setwd("/path/to/Structura2") # Replace with your actual directory path
     shiny::runApp(".")
     ```
     The app will start and open in your default browser (usually at `http://127.0.0.1:xxxx`).

---

### Option 4: Compile and Serve Static Site Locally (ShinyLive WebAssembly)

You can compile the app into a static WebAssembly site and serve it locally. This is useful for offline distribution or deploying to a static file host.

> [!IMPORTANT]
> **Why a web server is required**: Due to browser security (CORS) restrictions, you cannot run the compiled WebAssembly app by simply double-clicking the `index.html` file in your file explorer. It must be served via a local or remote web server.

1. **Install ShinyLive and the app's packages**: The export bundles the R packages installed on your machine into the site, and pre-renders the Help tab with `markdown`, so install them all first (`regsem` is bundled for the Regularized SEM strategy, as in the GitHub Pages build):
   ```r
   install.packages(c("shinylive", "shiny", "shinyjs", "DT", "rhandsontable", "lavaan", "markdown", "regsem"))
   ```
2. **Export the App**: Open your terminal (or RStudio terminal) in the project root directory and run the export script:
   ```bash
   Rscript export_shinylive.R
   ```
   This prepares a clean source structure and generates the static site inside the `site/` directory.
3. **Serve the Directory**: Use any of the following methods to start a local server:
   * **Method A: Using R alone (No external tools required)**
     In R, install the `servr` package and serve the directory:
     ```r
     install.packages("servr")
     servr::httd("site", port = 8100)
     ```
   * **Method B: Using Python 3**
     In your terminal, run:
     ```bash
     python -m http.server 8100 --directory site
     ```
     Or use the bundled launcher, which also opens the browser and picks a free port: `python serve_site.py`
   * **Method C: Using Node.js (http-server)**
     In your terminal, run:
     ```bash
     npx http-server site -p 8100
     ```
4. **Access the App**: Open your web browser and navigate to `http://localhost:8100`.

---

### Option 5: Share on Your Local Network (LAN) with Automatic Restart

Serve **Structura2** as a traditional Shiny application to other devices on your local network (PCs, tablets, smartphones). Unlike the static site, this works over plain HTTP from any device, because the computation runs in R on the hosting PC. `run_lan.R` keeps the app available:

* **Automatic restart**: the app runs in a child R process that is restarted 5 seconds after it stops (crash, out-of-memory, killed process). The launcher itself never runs app code, so it stays up. Ending the launcher also ends the app.
* **No duplicate servers**: if the port is already in use (for example the launcher is already running), it says so and retries instead of failing silently.
* **Stable address**: the app listens on all network interfaces (`0.0.0.0`), so it keeps working when the PC's LAN address changes (DHCP, Wi-Fi reconnects).
* **No internet needed**: it serves the local copy of the code (no download from GitHub at each start).

Which LAN option to use:

| Situation | Use |
|-----------|-----|
| Windows PC (no WSL2 or Docker needed) | **This option** (`run_lan.R`); add the scheduled task below to start it at sign-in |
| Only a quick, one-off session | Option 5b, or `shiny::runApp()` (see *Without the launcher* below) |
| Linux server, or Docker is available | Option 6 (Shiny Server) or Option 7 (Docker) |
| Only the hosting PC itself uses the app | Option 1b (offline bundle): nothing to share, and no R process that can stop |

[Shiny Server](https://docs.posit.co/platform-support.html) runs on Linux only, so on Windows `run_lan.R` takes over its restart role.

Quick start (any OS, `Rscript` on the `PATH`):

1. **Get the code** (see Option 3, step 1) and install the R packages (Option 3, step 2).
2. **Start the launcher** in a terminal inside the Structura2 folder:
   ```bash
   Rscript run_lan.R          # port 8100; or: Rscript run_lan.R 8200
   ```
   It prints the address(es) other devices should open, e.g. `http://192.168.11.5:8100/`. Stop it with `Ctrl+C`.
3. **Allow the port in the firewall** (Windows: see step 6 of the guide below).
4. **Open from another device** on the same network: `http://<printed IP>:8100/`.

#### Step-by-step guide for Windows

The hosting PC runs Windows 10/11 with R; the other devices only need a web browser and must be on the same network (same router / Wi-Fi, not a guest network that isolates clients). All commands below are for **PowerShell** (Start menu > type `PowerShell`, or right-click the Structura2 folder in Explorer > **Open in Terminal**).

**1. Install R.** Download the Windows installer from [CRAN](https://cran.r-project.org/bin/windows/base/) and install it with the default options (to `C:\Program Files\R\R-x.y.z`). RStudio and Rtools are not needed for LAN sharing.

**2. Get the Structura2 code** into a folder such as `C:\Structura2` (the folder that directly contains `app.R` and `run_lan.R`). Either run `git clone https://github.com/ToshihiroIguchi/Structura2.git C:\Structura2`, or on GitHub click **Code > Download ZIP**, extract it, and move or rename the extracted `Structura2-main` folder to `C:\Structura2` (extracting the ZIP *into* `C:\Structura2` gives `C:\Structura2\Structura2-main\app.R`, and step 5 then cannot find `run_lan.R`). Do not use the folder of the offline bundle (Option 1b): it contains only the static site, not `app.R`.

**3. Locate `Rscript.exe`.** The R installer does not add R to the `PATH`, so `Rscript` alone usually gives "not recognized". In PowerShell, store the path of the newest installed R in a variable (repeat this line in every new PowerShell window, or use the full path):

```powershell
$rscript = Join-Path (Get-ChildItem "C:\Program Files\R\R-*", "$env:LOCALAPPDATA\Programs\R\R-*" -Directory -ErrorAction SilentlyContinue | Sort-Object { [version]($_.Name -replace '^R-', '') } | Select-Object -Last 1).FullName "bin\x64\Rscript.exe"
& $rscript --version
```

The second line should print the R version. The first line looks in both default install locations (`C:\Program Files\R` and, for an install "for the current user only", `%LOCALAPPDATA%\Programs\R`). If it fails with *Cannot bind argument to parameter 'Path' because it is null*, R is in neither location: set the path directly, e.g. `$rscript = "D:\R\R-x.y.z\bin\x64\Rscript.exe"`.

**4. Install the R packages** (once, and again after upgrading to a new R x.y version):

```powershell
& $rscript -e "lib <- strsplit(Sys.getenv('R_LIBS_USER'), ';')[[1]][1]; dir.create(lib, recursive = TRUE, showWarnings = FALSE); .libPaths(c(lib, .libPaths())); install.packages(c('shiny','shinyjs','DT','rhandsontable','lavaan','markdown','regsem'), lib = lib, repos = 'https://cloud.r-project.org')"
```

`regsem` is optional (Regularized SEM strategy only). The command installs into your personal R library (`%LOCALAPPDATA%\R\win-library\x.y`) and creates it if needed: without Administrator rights the library under `C:\Program Files` is read-only, and a non-interactive `Rscript` does not offer the personal library the way the R console does (it stops with *unable to install packages*). R finds this library automatically from then on, but only for your Windows account, so run the launcher under the same account (the scheduled task below does).

**5. Start the launcher** from the Structura2 folder:

```powershell
cd C:\Structura2
& $rscript run_lan.R 8100
```

The window shows lines such as:

```text
[2026-01-15 09:00:00] Structura2 LAN launcher: serving C:\Structura2 on port 8100
[2026-01-15 09:00:00] Open from other devices: http://192.168.11.5:8100/
[2026-01-15 09:00:00] If other devices cannot connect, allow inbound TCP port 8100 in the firewall.
[2026-01-15 09:00:00] Press Ctrl+C to stop.
[2026-01-15 09:00:00] Starting the app (C:\Program Files\R\R-4.5.1\bin\x64\Rscript.exe)
Listening on http://0.0.0.0:8100
```

Keep this window open while sharing; closing it or pressing `Ctrl+C` stops the server. First check on the hosting PC itself that `http://localhost:8100/` opens Structura2. If several addresses are printed (for example from VPN or Hyper-V/WSL adapters), use the one in your LAN's range; `ipconfig` shows it as **IPv4 Address** of the Wi-Fi or Ethernet adapter.

To keep a record for troubleshooting, write the output to a file instead of the window (the window then stays empty; this is normal):

```powershell
& $rscript run_lan.R 8100 --log=run_lan.log
```

Follow the log, including the addresses to open, from a second PowerShell window in the same folder (`Ctrl+C` there only stops the display):

```powershell
Get-Content run_lan.log -Tail 20 -Wait -Encoding UTF8
```

**6. Open the port in Windows Firewall.** Windows blocks incoming connections by default. Open **PowerShell as Administrator** (right-click Start > **Terminal (Admin)**) and run:

```powershell
New-NetFirewallRule -DisplayName "Structura2 (Shiny 8100)" -Direction Inbound -Protocol TCP -LocalPort 8100 -Action Allow -Profile Private,Domain -RemoteAddress LocalSubnet
```

* `-RemoteAddress LocalSubnet` accepts only devices in the PC's own subnet; drop it if devices on other subnets of your network need access. If you use another port, change both `-LocalPort` and the rule name.
* The rule applies only while Windows treats the network as **Private** (or Domain). Wi-Fi is often **Public**. Check it, and change it if needed (Administrator):
  ```powershell
  Get-NetConnectionProfile
  Set-NetConnectionProfile -InterfaceAlias "Wi-Fi" -NetworkCategory Private
  ```
  (Use the `InterfaceAlias` shown by `Get-NetConnectionProfile`, e.g. `Ethernet`.) Alternatively: Settings > Network & internet > (your network) > Network profile type > **Private network**. Only do this on a network you trust (home or office), never on public Wi-Fi.
* When Windows asks on the first start whether to allow R (Rscript) through the firewall, choose **Allow**. If it was cancelled or denied, Windows creates a **block** rule for Rscript that overrides the port rule. List and remove such rules (Administrator):
  ```powershell
  Get-NetFirewallApplicationFilter | Where-Object Program -like "*\R\R-*" | Get-NetFirewallRule | Where-Object Action -eq Block | Format-Table DisplayName, Profile, Enabled
  Get-NetFirewallApplicationFilter | Where-Object Program -like "*\R\R-*" | Get-NetFirewallRule | Where-Object Action -eq Block | Remove-NetFirewallRule
  ```
* Third-party security software (ESET, Norton, etc.) has its own firewall; allow TCP 8100 there as well.

**7. Open Structura2 from another device** on the same network: `http://192.168.11.5:8100/` (the address printed in step 5). From another Windows PC you can test the connection first:

```powershell
Test-NetConnection 192.168.11.5 -Port 8100
```

`TcpTestSucceeded : True` means the server is reachable; `False` usually means the firewall or the network profile (step 6), a different network, or a router with client isolation (guest Wi-Fi, "AP isolation").

**8. Keep the address stable (optional).** The launcher listens on all interfaces, so it keeps working when the PC gets a new IP address, but the users then need the new URL. To avoid that, reserve a fixed IP address for the PC in your router's DHCP settings (often called "DHCP reservation" or "static lease"). On many networks the computer name also works instead of the IP address: `http://<computer name>:8100/` (run `hostname` to see it).

**9. Update Structura2.** Stop the launcher (`Ctrl+C`), update the code, and start the launcher again. To update, run `git pull`, or extract a new ZIP somewhere else and copy the *contents* of its `Structura2-main` folder over `C:\Structura2`, replacing the existing files (extracting the ZIP directly into `C:\Structura2` only adds a subfolder, and the old version keeps running). The running app does not pick up changes to `app.R` by itself.

**Without the launcher.** For a short, one-off session you can also start the app from the R console or RStudio. There is no automatic restart, and the console stays busy until you press `Esc`/`Ctrl+C`:

```r
shiny::runApp("C:/Structura2", host = "0.0.0.0", port = 8100, launch.browser = FALSE)
```

#### Troubleshooting (Windows)

| Symptom | Cause and fix |
|---------|---------------|
| `Rscript` is not recognized | R is not on the `PATH`; use `& $rscript ...` from step 3 or the full path to `Rscript.exe`. |
| `there is no package called 'shiny'` (or another package), the app restarts again and again | Install the packages (step 4) for the same Windows account and R version that runs the launcher. |
| "Port 8100 is already in use" | Another launcher or program uses the port. Find it with `Get-NetTCPConnection -LocalPort 8100 -State Listen \| Select-Object OwningProcess`, then `Get-Process -Id <PID>`; stop it, or start on another port (`run_lan.R 8200`) and add a firewall rule for that port. |
| Works on `localhost` but not from other devices | Firewall rule missing, network profile **Public**, a Rscript block rule, third-party firewall, or guest Wi-Fi isolation (step 6/7). |
| Page shows "Disconnected from the server" | The session was dropped (sleep, network change, app restart). Reload the page; data loaded in that session must be loaded again. |
| Other devices cannot connect after the PC woke up or moved to another Wi-Fi | The IP address may have changed; check the new one with `ipconfig` (step 8). |
| The app stops or freezes from time to time | See *If the app stops or freezes* below. |

> [!WARNING]
> The Shiny server has **no login and no HTTPS**: anyone who can reach the port can use the app and see what is uploaded in their own session. Share it only on a trusted LAN, keep the firewall rule limited to the Private profile (and `LocalSubnet`), and never forward the port on your router to the internet.

#### If the app stops or freezes (Windows)

Start the launcher with `--log=run_lan.log` (step 5) and look at the end of the log after the problem occurs:

| In the log | Meaning | What to do |
|------------|---------|------------|
| `The app stopped (exit status ...)` | The R process ended and the launcher restarts it. | Reload the page and load the data again. The lines just above usually show the reason; if there are none, check **Event Viewer > Windows Logs > Application** for an error of `Rterm.exe` or `Rscript.exe` at that time. |
| `cannot open file ...` with a path containing `Rtmp`, and the app does not recover | The temporary folder of the running R process was deleted, for example by Windows cleanup. The process keeps running, so it is not restarted. | Restart the launcher, then prevent the cleanup (below). |
| Nothing new, but the page does not respond | Usually a long computation, which blocks all users. | Wait for it to finish; if it never does, restart the launcher. |

**Keep Windows from deleting R's temporary files.** R creates its temporary folder under `%TEMP%` at start and needs it until it stops. Windows Storage Sense can delete unused files there, which has [broken a Shiny app left idle for days](https://forum.posit.co/t/shiny-app-unresponsive-after-r-sessions-tempdir-is-deleted/36507). If the launcher runs for days, do one of the following:

* Turn off the automatic cleanup of temporary files in **Settings > System > Storage > Storage Sense**.
* Or give R a temporary folder outside `%TEMP%`. Run these lines in the same PowerShell window before starting the launcher (step 5):
  ```powershell
  $env:TMPDIR = "$env:LOCALAPPDATA\Structura2\Rtmp"
  New-Item -ItemType Directory -Force $env:TMPDIR | Out-Null
  ```
  This lasts until the window is closed and does not affect the scheduled task below; for the task, use the Storage Sense setting. R removes its own subfolder when it ends normally; `Rtmp*` folders left after a crash can be deleted while the launcher is stopped.

#### Start automatically when you sign in to Windows (optional)

Register a scheduled task (PowerShell, in the Structura2 folder). All output of the launcher and the app is appended to `run_lan.log` (rotated to `run_lan.log.old` above 10 MB):

```powershell
$r_home = (Get-ChildItem "C:\Program Files\R\R-*", "$env:LOCALAPPDATA\Programs\R\R-*" -Directory -ErrorAction SilentlyContinue | Sort-Object { [version]($_.Name -replace '^R-', '') } | Select-Object -Last 1).FullName
$rscript = Join-Path $r_home "bin\x64\Rscript.exe"
$dir = (Get-Location).Path
$action = New-ScheduledTaskAction -Execute $rscript -Argument "run_lan.R 8100 --log=run_lan.log" -WorkingDirectory $dir
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName "Structura2 LAN" -Action $action -Trigger $trigger -Settings $settings
```

* The task starts `bin\x64\Rscript.exe` directly (not through `cmd.exe` or `bin\Rscript.exe`): ending a wrapper process would leave the launcher and the app running, whereas ending the launcher ends the app too.
* It runs while you are signed in, under your account, so it uses the R packages installed for you. An empty console window opens at sign-in; closing it stops the server.
* Stop it with `Stop-ScheduledTask -TaskName "Structura2 LAN"`, start it now with `Start-ScheduledTask -TaskName "Structura2 LAN"`, and remove it with `Stop-ScheduledTask` followed by `Unregister-ScheduledTask -TaskName "Structura2 LAN"` (unregistering alone does not stop a running server).
* After upgrading R, register the task again so it points to the new `Rscript.exe`.

> [!NOTE]
> * **A frozen app is not restarted**: only a stopped app process is restarted. If the page stops responding for a long time without a long computation running, restart the launcher.
> * **Sleep stops the server**: set the hosting PC's sleep to "Never" while sharing (Settings > System > Power).
> * **Disconnected sessions cannot be resumed**: when a phone locks its screen or a connection drops, that user's session (loaded data, results) is lost and the page shows "Disconnected"; reload the page. Use **Saved Models** to keep model definitions across sessions.
> * **One R process serves everyone**: while one user runs a long computation (for example Auto-Optimize), the others wait until it finishes.
> * **Data stays on the hosting PC**: uploaded CSV files are sent to and processed by R on the hosting PC (not in each browser, unlike Options 1 and 1b).

---

### Option 5b: Hosting Directly from GitHub for Local Network (Sharing Across LAN)

You can launch **Structura2** directly from its GitHub repository as a traditional Shiny application (without manually cloning) and make it accessible across your local area network (LAN) to other devices (PCs, tablets, smartphones). Start R (or RStudio) normally and paste the script below; nothing else needs to be downloaded by hand.

The script makes Shiny listen on all network interfaces (`0.0.0.0`) on port `8100`, so devices on your local network can connect, and prints this PC's LAN IPv4 address(es) for them to open.

1. **Prerequisites**: Make sure the hosting machine and the client devices are connected to the same Wi-Fi or local network, and install the R packages (Option 2, step 1).
2. **Firewall Settings**: If client devices cannot connect, check your hosting machine's firewall settings. Ensure that incoming TCP traffic is allowed on port `8100` (on Windows, see step 6 of the Windows guide in Option 5).
3. **Run the Script**: Copy the script below, save it as an R script (e.g., `run_lan_github.R`), or run it directly in your R/RStudio console.
4. **Open from another device**: Browse to `http://<printed IP>:8100/` (the script prints the addresses it detected).

> [!NOTE]
> * The detected addresses are only displayed; the server answers on every one of them. If several are printed (wired and Wi-Fi together, VPN, Hyper-V/WSL virtual adapters), use the one in your LAN's range (e.g. `192.168.x.x`). If none is printed, look it up with `ipconfig` (Windows) or `ip addr` / `ifconfig` (Linux / macOS).
> * `runGitHub()` always fetches the current `main` branch from GitHub, so uncommitted or unpushed local changes are not served, and an internet connection is needed at every start.
> * Unlike Option 5 (`run_lan.R`), there is no automatic restart: if R stops, run the script again. If the PC's LAN address changes, the server keeps running, but users need the new address.

<details>
<summary>Click to expand the complete LAN-hosting script</summary>

```r
# ── Packages ──────────────────────────────────────────────────
library(shiny)

# ── Function: Detect the host's LAN IPv4 addresses (display only) ──
get_ips <- function() {
  ipv4 <- "([0-9]{1,3}\\.){3}[0-9]{1,3}"
  out <- tryCatch({
    if (.Platform$OS.type == "windows") {
      # ipconfig prints in the console code page (e.g. CP932); match bytes,
      # the parts we need are ASCII
      lines <- system2("ipconfig", stdout = TRUE, stderr = FALSE)
      lines <- lines[grepl("IPv4", lines, useBytes = TRUE)]
    } else if (nzchar(Sys.which("ip"))) {
      # Linux
      lines <- system2("ip", c("-4", "addr"), stdout = TRUE, stderr = FALSE)
      lines <- lines[grepl("inet ", lines)]
    } else {
      # macOS (no ip command)
      lines <- system2("ifconfig", stdout = TRUE, stderr = FALSE)
      lines <- lines[grepl("inet ", lines)]
    }
    regmatches(lines, regexpr(ipv4, lines, useBytes = TRUE))
  }, error = function(e) character(0))
  out <- unique(out[!is.na(out)])
  # Loopback and link-local (no DHCP) addresses cannot be used from other devices
  out[!startsWith(out, "127.") & !startsWith(out, "169.254.")]
}

# ── Configuration & launch ────────────────────────────────────
port <- 8100
ips  <- get_ips()
cat("Launching Structura2 on port", port, "\n")
if (length(ips) > 0) {
  cat("Open from other devices:", paste0("http://", ips, ":", port, "/"), "\n")
} else {
  cat("Open from other devices: http://<this PC's IP address>:", port, "/\n", sep = "")
}

# Listen on all network interfaces, so every address above works and the
# server keeps running when the LAN address changes (runApp(), called by
# runGitHub(), reads these options)
options(
  shiny.host = "0.0.0.0",
  shiny.port = port
)

# Launch Structura2 from GitHub
shiny::runGitHub(
  repo           = "Structura2",
  username       = "ToshihiroIguchi",
  ref            = "main",
  launch.browser = FALSE,
  port           = port
)
```

</details>

---

### Option 6: Deploy on Shiny Server

You can host **Structura2** as a regular Shiny app on [Shiny Server](https://posit.co/products/open-source/shiny-server/) (Linux).

1. **Install the packages on the server**: In the R installation that Shiny Server uses (as a system-wide library, so that the `shiny` user can load them), install:
   ```r
   install.packages(c("shiny", "shinyjs", "DT", "rhandsontable", "lavaan", "markdown"))
   ```
   Add `"regsem"` if you want the Regularized SEM search strategy.

   > [!NOTE]
   > Install these from CRAN rather than from your Linux distribution (e.g. `r-cran-dt` from `apt`). The Debian/Ubuntu build of DT 0.31 replaces its bundled jQuery noUiSlider with a system copy that has no jQuery plugin, so the numeric column filters on the Data and Variables tabs fail with `$x.noUiSlider is not a function`. If you upgraded DT and still see this, reload the page once to clear the browser cache (the script keeps the same URL).
2. **Copy the app files**: Copy `app.R`, `help.md` and the `www/` directory into one folder under the Shiny Server site directory, for example:
   ```bash
   sudo mkdir -p /srv/shiny-server/structura2
   sudo cp -r app.R help.md www /srv/shiny-server/structura2/
   sudo chmod -R a+rX /srv/shiny-server/structura2
   ```
3. **Open the App**: Browse to `http://<server>:3838/structura2/` (the default Shiny Server port). No restart is needed; Shiny Server picks up new directories automatically.

> [!NOTE]
> The path diagram is drawn in the browser by the bundled `www/hpcc-js/graphviz.umd.js`, so Graphviz does not need to be installed on the server.

### Option 7: Docker (Shiny Server) on your LAN

Run **Structura2** in the [`rocker/shiny`](https://rocker-project.org/images/versioned/shiny.html) image (Shiny Server in a container) and let other PCs on the same LAN open it in a browser.

1. **Create a `Dockerfile`** in the repository root:
   ```dockerfile
   FROM rocker/shiny:latest
   RUN install2.r --error --skipinstalled shinyjs DT rhandsontable lavaan markdown regsem
   COPY app.R help.md /srv/shiny-server/structura2/
   COPY www /srv/shiny-server/structura2/www
   RUN chmod -R a+rX /srv/shiny-server/structura2
   ```
   `regsem` is only needed for the Regularized SEM search strategy and can be removed.
2. **Build and start the container**, publishing host port 8100 (mapped to Shiny Server's port 3838 inside the container) on all host interfaces:
   ```bash
   docker build -t structura2 .
   docker run -d --name structura2 --restart unless-stopped -p 8100:3838 structura2
   ```
3. **Find the host's LAN IP address**: `ipconfig` (Windows) or `ip addr` / `hostname -I` (Linux), e.g. `192.168.1.20`.
4. **Allow the port through the host firewall** (Windows example, run in an administrator PowerShell; limit it to the private profile):
   ```powershell
   New-NetFirewallRule -DisplayName "Structura2 (Shiny Server)" -Direction Inbound -Protocol TCP -LocalPort 8100 -Action Allow -Profile Private
   ```
   On Linux with `ufw`: `sudo ufw allow from 192.168.1.0/24 to any port 8100 proto tcp`.
5. **Open the App** from any device on the LAN: `http://192.168.1.20:8100/structura2/`.

> [!WARNING]
> Shiny Server (open source) has no authentication or HTTPS. Expose it only on a trusted LAN, never forward port 8100 on your router, and bind to a single interface if needed, e.g. `-p 192.168.1.20:8100:3838`. To update the app, rebuild the image and recreate the container (`docker rm -f structura2`, then `docker build` and `docker run` again). To stop it, run `docker stop structura2`.

## License

Released under the **MIT License** © 2025-2026 Toshihiro Iguchi.

## Author

**Toshihiro Iguchi**
