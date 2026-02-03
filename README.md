<h1 align="center">🕵️ WebReconX</h1>

<p align="center">
  <img src="https://img.shields.io/badge/Bash-Tool-black?style=for-the-badge&logo=gnu-bash" />
  <img src="https://img.shields.io/badge/Recon-Automation-red?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Version-1.0-green?style=for-the-badge" />
  <img src="https://img.shields.io/github/stars/MrAdi46/WebReconX?style=for-the-badge">
  <img src="https://img.shields.io/github/license/MrAdi46/WebReconX?style=for-the-badge">
</p>

<p align="center">
<strong>WebReconX</strong> is a fast, lightweight, and automation‑friendly web reconnaissance tool written in pure Bash.  
It fetches live web pages, extracts critical artifacts, assigns risk levels, and saves everything cleanly for bug bounty, pentesting, and security research.
</p>

---

## ✨ Key Features

* 🚀 **Live Web Recon (`--live`)**
* 📂 **Domain-Specific Output Folders** (`{domain}_Output/`)
* 💾 **HTML Page Saved Automatically** (per domain)
* 🎨 **Color‑Coded Risk Levels & Organized Categories**

  * 🟢 URLs – Low Risk (GitHub Repos, API Endpoints, Sensitive Files, JavaScript Files, General URLs)
  * 🟡 API Endpoints – Medium Risk
  * 🔴 Secrets / Tokens – High Risk (API Keys, Tokens, Passwords, AWS Keys)
* 🧠 **Hardened & Optimized Regex** (large‑page safe)
* 🧾 **Dual Output Formats**

  * TXT (human‑readable, categorized)
  * JSON (automation‑ready, categorized)
* 🎯 **Section Filtering** (`--only urls,apis,secrets`)
* 🔇 **Silent Mode** (`--silent`)
* 🏷️ **Smart Domain Naming** (removes `www.` and TLDs for clean output)

---

## 📸 Banner Preview

The banner is displayed **every time** the script runs — even with `-h`, `-v`, or invalid arguments.

```text
WebReconX v1.0 | Author: Aditya Pachghare
```

---

## 🛠️ Installation

```bash
git clone https://github.com/yourusername/WebReconX.git
cd WebReconX
chmod +x WebReconX.sh
```

> ⚠️ **Requires:** `curl`, `jq`, `sudo`

---

## 🚀 Usage

### Basic Live Scan

```bash
sudo ./WebReconX.sh --live https://example.com
```

### Section‑Only Scan

```bash
sudo ./WebReconX.sh --live https://example.com --only urls,apis
```

### Silent Mode

```bash
sudo ./WebReconX.sh --live https://example.com --silent
```

### Version / Help

```bash
./WebReconX.sh -v
./WebReconX.sh -h
```

---

## 📂 Output Structure

### Example for `https://www.example.com`:

```text
example_Output/
├── example.html           # Saved HTML page
├── example.txt            # Human readable output (categorized)
└── example.json           # Machine readable output (categorized)
```

### Output Categories

**URLs (Low Risk) - Categorized:**
- `[GitHub Repos]` - GitHub repository URLs
- `[API Endpoints]` - API endpoint URLs  
- `[Sensitive Files/Directories]` - .json, .xml, .env, .config, .bak, etc.
- `[JavaScript Files]` - .js files
- `[General URLs]` - All other URLs

**Secrets (High Risk) - Categorized:**
- `[API Keys]` - API keys and APIKEY patterns
- `[Tokens/Auth]` - Authorization tokens, bearer tokens
- `[Passwords/Secrets]` - Passwords and secret values
- `[AWS Keys]` - AWS access keys (AKIA, ABIA, ACCA, ASIA)

### JSON Output Structure:

```json
{
  "github_repos": [...],
  "api_endpoints": [...],
  "sensitive_files": [...],
  "javascript_files": [...],
  "general_urls": [...],
  "secrets": {
    "api_keys": [...],
    "tokens": [...],
    "passwords": [...],
    "aws_keys": [...]
  },
  "all_api_endpoints": [...]
}
```

> 📌 HTML is always saved when using `--live` for offline analysis.
> 📌 Output folder and file names are cleaned (www. and TLDs removed) for easy management.

---

## ⚠️ About JavaScript Artifacts

WebReconX may extract URLs that look like:

```js
`${e}` or `${ze}${e}`
```

These are **JavaScript template literals**, commonly found in modern frameworks (React, Vue, Wix, etc.).
They are **not real URLs** but placeholders resolved at runtime.

✅ This behavior is intentional and documented to avoid false negatives.

---

## 🧩 Why WebReconX?

* No heavy dependencies
* No bloated frameworks
* Perfect for:

  * Bug bounty recon
  * Pentest automation
  * CI/CD security checks
  * Offline JS analysis

---

## 📈 GitHub Growth Tips

If you like this project:

* ⭐ Star the repo
* 🍴 Fork it
* 🐛 Open issues / PRs

Stars help WebReconX reach **GitHub Trending** 🚀

---

## 📜 License

MIT License

---

## 👤 Author

**Aditya Pachghare**
Bugbounty Hunter | Cyber Security | vulnerability Assesstment| Risk Assesstment | Automation | Recons

---

Happy Hunting 🔥
