#!/usr/bin/env bash

# =========================
# WebReconX Configuration
# =========================
VERSION="1.0"
AUTHOR="Aditya Pachghare"
TMP_DIR="/tmp/webreconx"
JSON=true
SILENT=false
ONLY="all"

# =========================
# Root Check (FIRST)
# =========================
if [[ $EUID -ne 0 ]]; then
    echo "[!] Script requires sudo. Re-running..."
    exec sudo bash "$0" "$@"
fi

# =========================
# Colors
# =========================
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
CYAN="\e[36m"
RESET="\e[0m"

# =========================
# Banner (ONCE)
# =========================
banner() {
    echo -e "${RED}"
    echo "██╗    ██╗███████╗██████╗ ██████╗ ███████╗ ██████╗ ███╗   ██╗██╗  ██╗"
    echo "██║    ██║██╔════╝██╔══██╗██╔══██╗██╔════╝██╔═══██╗████╗  ██║╚██╗██╔╝"
    echo "██║ █╗ ██║█████╗  ██████╔╝██████╔╝█████╗  ██║   ██║██╔██╗ ██║ ╚███╔╝ "
    echo "██║███╗██║██╔══╝  ██╔══██╗██╔══██╗██╔══╝  ██║   ██║██║╚██╗██║ ██╔██╗ "
    echo "╚███╔███╔╝███████╗██████╔╝██║  ██║███████╗╚██████╔╝██║ ╚████║██╔╝ ██╗"
    echo " ╚══╝╚══╝ ╚══════╝╚═════╝ ╚═╝  ╚═╝╚══════╝ ╚═════╝ ╚═╝  ╚═══╝╚═╝  ╚═╝"
    echo "           WebReconX v$VERSION | Author: $AUTHOR"
    echo -e "${RESET}"
}

banner

# =========================
# Help & Version
# =========================
help_menu() {
    echo
    echo "Usage:"
    echo "  ./WebReconX.sh --live <url> [options]"
    echo
    echo "Options:"
    echo "  --only urls,apis,secrets   Run specific sections only"
    echo "  --silent                  Disable CLI output"
    echo "  --no-json                 Disable JSON output"
    echo "  -v, --version              Show version"
    echo "  -h, --help                 Help"
    exit 0
}

version_info() {
    echo
    echo "Version : $VERSION"
    echo "Author  : $AUTHOR"
    exit 0
}

# =========================
# Argument Parsing
# =========================
while [[ $# -gt 0 ]]; do
    case "$1" in
        --live)
            TARGET="$2"
            shift 2
            ;;
        --only)
            ONLY="$2"
            shift 2
            ;;
        --silent)
            SILENT=true
            shift
            ;;
        --no-json)
            JSON=false
            shift
            ;;
        -h|--help)
            help_menu
            ;;
        -v|--version)
            version_info
            ;;
        *)
            echo "[!] Unknown option: $1"
            exit 1
            ;;
    esac
done

[[ -z "$TARGET" ]] && { echo "[!] Target URL required"; exit 1; }

# =========================
# Normalize Domain
# =========================
# Remove protocol, www., and TLD (.com, .org, .net, etc.)
DOMAIN=$(echo "$TARGET" | sed -E 's|https?://||;s|/.*||' | sed 's/^www\.//' | sed 's/\.com$//' | sed 's/\.org$//' | sed 's/\.net$//' | sed 's/\.io$//' | sed 's/\.co$//' | sed 's/\.edu$//' | sed 's/\.gov$//' | sed 's/\.info$//')
OUTPUT_DIR="${DOMAIN}_Output"
mkdir -p "$OUTPUT_DIR"
HTML_TMP="$TMP_DIR/page.html"

# =========================
# Fetch Page (SAVE HTML)
# =========================
curl -skL "$TARGET" -o "$HTML_TMP"
HTML_OUT="$OUTPUT_DIR/${DOMAIN}.html"
cp "$HTML_TMP" "$HTML_OUT"

# =========================
# Output Files (Domain-specific)
# =========================
TXT_OUT="$OUTPUT_DIR/${DOMAIN}.txt"
JSON_OUT="$OUTPUT_DIR/${DOMAIN}.json"

: > "$TXT_OUT"
$JSON && echo '{"urls": {}, "apis": {}, "secrets": {}}' > "$JSON_OUT"

# =========================
# Helpers
# =========================
log() {
    $SILENT || echo -e "$1"
    echo -e "$1" >> "$TXT_OUT"
}

# =========================
# URL Extraction (LOW) - Categorized
# =========================
extract_urls() {
    log "${BLUE}[+] URLs (Low Risk)${RESET}"
    
    # Clear temp files
    > /tmp/urls.txt
    > /tmp/apis.txt
    > /tmp/secrets.txt
    
    # Extract GitHub Repo URLs
    local github_urls
    github_urls=$(grep -Eo 'https?://github\.com/[^"'\'' >]+' "$HTML_TMP" | sort -u)
    
    # Extract API Endpoints
    local api_urls
    api_urls=$(grep -Eo 'https?://[^"'\'' >]+/api/[^"'\'' >]+' "$HTML_TMP" | sort -u)
    
    # Extract Sensitive Files/Directories
    local sensitive_urls
    sensitive_urls=$(grep -Eo 'https?://[^"'\'' >]+\.(json|xml|yml|yaml|env|config|conf|ini|csv|xls|xlsx|doc|docx|pdf|txt|log|bak|backup|swp|swo|tmp|temp)/?' "$HTML_TMP" | sort -u)
    
    # Extract JavaScript Files
    local js_urls
    js_urls=$(grep -Eo 'https?://[^"'\'' >]+\.(js)/?' "$HTML_TMP" | sort -u)
    
    # General URLs (excluding already categorized)
    local general_urls
    general_urls=$(grep -Eo '(https?|wss?)://[^"'\'' >]+' "$HTML_TMP" | grep -vE 'github\.com|/api/' | grep -vE '\.(js|json|xml|yml|yaml|env|config|conf|ini|csv|xls|xlsx|doc|docx|pdf|txt|log|bak|backup|swp|swo|tmp|temp)' | sort -u)
    
    # Display and save GitHub URLs
    if [[ -n "$github_urls" ]]; then
        echo "  [GitHub Repos]" | tee -a /tmp/urls.txt
        echo "$github_urls" | tee -a /tmp/urls.txt
        echo "$github_urls" >> "$TXT_OUT"
    fi
    
    # Display and save API Endpoints
    if [[ -n "$api_urls" ]]; then
        echo "  [API Endpoints]" | tee -a /tmp/apis.txt
        echo "$api_urls" | tee -a /tmp/apis.txt
        echo "$api_urls" >> "$TXT_OUT"
    fi
    
    # Display and save Sensitive URLs
    if [[ -n "$sensitive_urls" ]]; then
        echo "  [Sensitive Files/Directories]" | tee -a /tmp/secrets.txt
        echo "$sensitive_urls" | tee -a /tmp/secrets.txt
        echo "$sensitive_urls" >> "$TXT_OUT"
    fi
    
    # Display and save JavaScript URLs
    if [[ -n "$js_urls" ]]; then
        echo "  [JavaScript Files]" | tee -a /tmp/urls.txt
        echo "$js_urls" | tee -a /tmp/urls.txt
        echo "$js_urls" >> "$TXT_OUT"
    fi
    
    # Display and save General URLs
    if [[ -n "$general_urls" ]]; then
        echo "  [General URLs]" | tee -a /tmp/urls.txt
        echo "$general_urls" | tee -a /tmp/urls.txt
        echo "$general_urls" >> "$TXT_OUT"
    fi
    
    # Handle empty results
    if [[ -z "$github_urls" && -z "$api_urls" && -z "$sensitive_urls" && -z "$js_urls" && -z "$general_urls" ]]; then
        echo "No URLs found" | tee /tmp/urls.txt
        echo "No URLs found" >> "$TXT_OUT"
    fi
}

# =========================
# API Endpoints (MEDIUM) - Detailed
# =========================
extract_apis() {
    log "${YELLOW}[+] API Endpoints (Medium Risk)${RESET}"
    
    # Extract all API patterns
    local api_patterns
    api_patterns=$(grep -Eo '(https?://[^"'\'' >]+|/api/[a-zA-Z0-9/_\-\.]+)' "$HTML_TMP" | grep '/api/' | sort -u)
    
    if [[ -n "$api_patterns" ]]; then
        echo "$api_patterns" | tee /tmp/apis.txt
        echo "$api_patterns" >> "$TXT_OUT"
    else
        echo "No API endpoints found" | tee /tmp/apis.txt
        echo "No API endpoints found" >> "$TXT_OUT"
    fi
}

# =========================
# Secrets (HIGH) - Detailed
# =========================
extract_secrets() {
    log "${RED}[+] Possible Secrets (High Risk)${RESET}"
    
    # Extract API Keys
    local api_keys
    api_keys=$(grep -Eoi '(api[_-]?key|apikey)["'\'']?\s*[:=]\s*["'\''][a-zA-Z0-9\-_]{20,}["'\'']' "$HTML_TMP" | sort -u)
    
    # Extract Tokens
    local tokens
    tokens=$(grep -Eoi '(token|authorization|bearer)["'\'']?\s*[:=]\s*["'\''][a-zA-Z0-9\-_.=]+["'\'']' "$HTML_TMP" | sort -u)
    
    # Extract Secrets/Passwords
    local secrets
    secrets=$(grep -Eoi '(secret|password|passwd|pwd)["'\'']?\s*[:=]\s*["'\''][^"'\'']{4,}["'\'']' "$HTML_TMP" | sort -u)
    
    # Extract AWS Keys
    local aws_keys
    aws_keys=$(grep -Eo '(AKIA|ABIA|ACCA|ASIA)[A-Z0-9]{16}' "$HTML_TMP" | sort -u)
    
    # Display and save API Keys
    if [[ -n "$api_keys" ]]; then
        echo "  [API Keys]" | tee -a /tmp/secrets.txt
        echo "$api_keys" | tee -a /tmp/secrets.txt
        echo "$api_keys" >> "$TXT_OUT"
    fi
    
    # Display and save Tokens
    if [[ -n "$tokens" ]]; then
        echo "  [Tokens/Auth]" | tee -a /tmp/secrets.txt
        echo "$tokens" | tee -a /tmp/secrets.txt
        echo "$tokens" >> "$TXT_OUT"
    fi
    
    # Display and save Secrets
    if [[ -n "$secrets" ]]; then
        echo "  [Passwords/Secrets]" | tee -a /tmp/secrets.txt
        echo "$secrets" | tee -a /tmp/secrets.txt
        echo "$secrets" >> "$TXT_OUT"
    fi
    
    # Display and save AWS Keys
    if [[ -n "$aws_keys" ]]; then
        echo "  [AWS Keys]" | tee -a /tmp/secrets.txt
        echo "$aws_keys" | tee -a /tmp/secrets.txt
        echo "$aws_keys" >> "$TXT_OUT"
    fi
    
    # Handle empty results
    if [[ -z "$api_keys" && -z "$tokens" && -z "$secrets" && -z "$aws_keys" ]]; then
        echo "No secrets found" | tee /tmp/secrets.txt
        echo "No secrets found" >> "$TXT_OUT"
    fi
}

# =========================
# Run Sections
# =========================
IFS=',' read -ra SECTIONS <<< "$ONLY"
run_all=true
[[ "$ONLY" != "all" ]] && run_all=false

$run_all || printf "%s\n" "${SECTIONS[@]}" | grep -qx "urls" && extract_urls
$run_all || printf "%s\n" "${SECTIONS[@]}" | grep -qx "apis" && extract_apis
$run_all || printf "%s\n" "${SECTIONS[@]}" | grep -qx "secrets" && extract_secrets

# =========================
# JSON Export - Categorized
# =========================
if $JSON; then
    # URLs categorization for JSON
    if [[ -f /tmp/urls.txt ]]; then
        github_json=$(grep -E 'github\.com' /tmp/urls.txt 2>/dev/null | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        api_urls_json=$(grep -E '/api/' /tmp/urls.txt 2>/dev/null | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        sensitive_json=$(grep -E '\.(json|xml|yml|yaml|env|config|conf|ini|csv|xls|xlsx|doc|docx|pdf|txt|log|bak|backup|swp|swo|tmp|temp)' /tmp/urls.txt 2>/dev/null | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        js_json=$(grep -E '\.js' /tmp/urls.txt 2>/dev/null | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        general_json=$(grep -vE 'github\.com|/api/' /tmp/urls.txt 2>/dev/null | grep -vE '\.(js|json|xml|yml|yaml|env|config|conf|ini|csv|xls|xlsx|doc|docx|pdf|txt|log|bak|backup|swp|swo|tmp|temp)' | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        
        jq -n --argjson github "$github_json" --argjson api "$api_urls_json" --argjson sensitive "$sensitive_json" --argjson js "$js_json" --argjson general "$general_json" '{"github_repos": $github, "api_endpoints": $api, "sensitive_files": $sensitive, "javascript_files": $js, "general_urls": $general}' > "${JSON_OUT}.tmp" && mv "${JSON_OUT}.tmp" "$JSON_OUT"
    fi
    
    # Secrets categorization for JSON
    if [[ -f /tmp/secrets.txt ]]; then
        api_keys_json=$(grep -iE 'api[_-]?key|apikey' /tmp/secrets.txt 2>/dev/null | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        tokens_json=$(grep -iE 'token|authorization|bearer' /tmp/secrets.txt 2>/dev/null | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        secrets_json=$(grep -iE 'secret|password|passwd|pwd' /tmp/secrets.txt 2>/dev/null | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        aws_keys_json=$(grep -Eo '(AKIA|ABIA|ACCA|ASIA)[A-Z0-9]{16}' /tmp/secrets.txt 2>/dev/null | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        
        jq -n --argjson keys "$api_keys_json" --argjson tokens "$tokens_json" --argjson passwords "$secrets_json" --argjson aws "$aws_keys_json" '{"api_keys": $keys, "tokens": $tokens, "passwords": $passwords, "aws_keys": $aws}' > "${JSON_OUT}.secrets.tmp"
        jq -s '.[0] * {secrets: .[1]}' "$JSON_OUT" "${JSON_OUT}.secrets.tmp" > "${JSON_OUT}.tmp" && mv "${JSON_OUT}.tmp" "$JSON_OUT"
        rm -f "${JSON_OUT}.secrets.tmp"
    fi
    
    # API endpoints for JSON
    if [[ -f /tmp/apis.txt ]]; then
        apis_json=$(cat /tmp/apis.txt | jq -R -s -c 'split("\n")[:-1]' || echo '[]')
        jq -s '.[0] * {all_api_endpoints: .[1]}' "$JSON_OUT" <(jq -n --argjson apis "$apis_json" '$apis') > "${JSON_OUT}.tmp" && mv "${JSON_OUT}.tmp" "$JSON_OUT"
    fi
fi

log "${GREEN}[✔] Scan Completed${RESET}"
log "${CYAN}[+] Output folder: $OUTPUT_DIR${RESET}"
log "${CYAN}[+] HTML saved as: $HTML_OUT${RESET}"
log "${CYAN}[+] JSON results: $JSON_OUT${RESET}"
log "${CYAN}[+] TXT results: $TXT_OUT${RESET}"

