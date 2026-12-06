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
* **Model Specification**: Define measurement (`Latent =~ Indicators`) and structural (`Dependent ~ Predictors`) models in interactive Handsontable grids powered by **rhandsontable** and **DT** ([cran.r-project.org](https://cran.r-project.org/package=shiny), [shiny.posit.co](https://shiny.posit.co/)).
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
> The Regularized SEM (Lasso / Elastic Net) search strategy additionally needs `regsem`. If you plan to use it, also run `install.packages("regsem")`; without it that strategy is unavailable (Options 2, 3, 5 and 6).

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

1. **Install ShinyLive**: In R, install the `shinylive` package:
   ```r
   install.packages("shinylive")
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

### Option 5: Hosting Directly from GitHub for Local Network (Sharing Across LAN)

You can launch **Structura2** directly from its GitHub repository as a traditional Shiny application (without manually cloning) and make it accessible across your local area network (LAN) to other devices (PCs, tablets, smartphones).

This script automatically detects your host's local IPv4 address and configures Shiny's host and port settings (`8100`) so devices on your local network can connect.

1. **Prerequisites**: Make sure the hosting machine and the client devices are connected to the same Wi-Fi or local network.
2. **Firewall Settings**: If client devices cannot connect, check your hosting machine's firewall settings. Ensure that incoming TCP traffic is allowed on port `8100`.
3. **Run the Script**: Copy the script below, save it as an R script (e.g., `run_lan.R`), or run it directly in your R/RStudio console.
4. **Open from another device**: Browse to `http://<printed IP>:8100` (the script prints the address it uses).

> [!NOTE]
> * `get_ip()` takes the first IPv4 address it finds. On a machine with several network adapters (wired and Wi-Fi together, VPN, virtual adapters), it may pick the wrong one; in that case set `host_ip` to the correct address by hand.
> * `runGitHub()` always fetches the current `main` branch from GitHub, so uncommitted or unpushed local changes are not served.

<details>
<summary>Click to expand the complete LAN-hosting script</summary>

```r
# ── Packages ──────────────────────────────────────────────────
if (!requireNamespace("stringr", quietly = TRUE)) {
  install.packages("stringr")
}
library(stringr)
library(shiny)

# ── Function: Detect host IPv4 address ───────────────────────
get_ip <- function() {
  sysname <- Sys.info()[["sysname"]]
  
  if (sysname == "Windows") {
    # Run ipconfig and convert CP932 output to UTF-8
    raw   <- system("ipconfig", intern = TRUE)
    lines <- iconv(raw, from = "CP932", to = "UTF-8")
    
    # Grab the first line that contains the token "IPv4"
    ipv4_lines <- grep("IPv4", lines, value = TRUE, ignore.case = TRUE)
    line <- if (length(ipv4_lines) > 0) ipv4_lines[1] else ""
    
    # Fallback: use findstr if nothing was found
    if (!nzchar(line)) {
      line <- shell('ipconfig | findstr /i "IPv4"', intern = TRUE)[1]
    }
    
    # Final fallback: netsh provides a locale-independent label
    if (!nzchar(line)) {
      out  <- system("netsh interface ipv4 show ipaddresses", intern = TRUE)
      line <- grep("IP Address", out, value = TRUE)[1]
    }
    
    # Extract the IPv4 numeric pattern
    ip <- str_extract(line, "\\b(?:[0-9]{1,3}\\.){3}[0-9]{1,3}\\b")
    
  } else {
    # Linux / macOS: primary approach
    addr4 <- system("ip -4 addr", intern = TRUE)
    inet  <- addr4[grep("inet ", addr4)[1]]
    ip    <- sub(".*inet\\s+([0-9\\.]+)/.*", "\\1", inet)
    
    # Fallback: use routing information
    if (!nzchar(ip)) {
      rt <- system("ip route get 8.8.8.8", intern = TRUE)[1]
      ip    <- str_extract(rt, "\\b(?:[0-9]{1,3}\\.){3}[0-9]{1,3}\\b")
    }
  }
  
  ip
}

# ── Configuration & launch ────────────────────────────────────
port    <- 8100
host_ip <- get_ip()
cat("Launching Structura2 on", host_ip, "port", port, "\n")

# runGitHub() cannot take host directly; set Shiny options
options(
  shiny.host = host_ip,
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
