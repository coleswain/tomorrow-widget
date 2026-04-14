#!/bin/bash

# Ensure Python 3.10+ is available for gcloud.
# Source this from other scripts, or run directly.
#
# Logic:
#   1. Have Python? Check version.
#   2. Version >= 3.10? No-op.
#   3. Version < 3.10 or no Python? Install latest via brew.
#   4. Fix OpenSSL if broken.

MIN_MINOR=10
BREW_PY="3.12"

ensure_python_for_gcloud() {
  # --- Step 1: Find the best available Python ---
  local py_path=""
  local py_minor=""

  for cmd in python3.12 python3.11 python3.10 python3; do
    local p
    p=$(command -v "$cmd" 2>/dev/null) || continue
    local v
    v=$("$p" -c 'import sys; print(sys.version_info.minor)' 2>/dev/null) || continue
    if [ "$v" -ge $MIN_MINOR ]; then
      py_path="$p"
      py_minor="$v"
      break
    fi
  done

  # --- Step 2: If found and good, verify SSL, then we're done ---
  if [ -n "$py_path" ]; then
    echo "✅ Python 3.$py_minor found at $py_path"
    _fix_openssl_if_broken "$py_path"
    return 0
  fi

  # --- Step 3: Not found or too old — install via brew ---
  echo "⚠️  No Python 3.${MIN_MINOR}+ found. Installing python@${BREW_PY} via Homebrew..."

  if ! command -v brew &>/dev/null; then
    echo "❌ Homebrew is not installed. Please install it from https://brew.sh"
    return 1
  fi

  if ! brew install "python@${BREW_PY}"; then
    echo "❌ Failed to install python@${BREW_PY}"
    return 1
  fi

  py_path="$(brew --prefix "python@${BREW_PY}")/bin/python${BREW_PY}"
  if [ ! -x "$py_path" ]; then
    echo "❌ python@${BREW_PY} installed but binary not found at $py_path"
    return 1
  fi

  echo "✅ Installed python@${BREW_PY}"
  _fix_openssl_if_broken "$py_path"
  return 0
}

# Fix Homebrew OpenSSL 3.x config bug (duplicate openssl_conf + config_diagnostics)
# This causes "library has no ciphers" errors because providers fail to load.
_fix_openssl_if_broken() {
  local py_path="$1"

  # Quick check: can Python create an SSL context?
  if "$py_path" -c "import ssl; ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)" 2>/dev/null; then
    return 0
  fi

  echo "⚠️  SSL is broken for $py_path — attempting fix..."

  local cnf="/opt/homebrew/etc/openssl@3/openssl.cnf"
  if [ ! -f "$cnf" ]; then
    cnf="/usr/local/etc/openssl@3/openssl.cnf"
  fi
  if [ ! -f "$cnf" ]; then
    echo "❌ Cannot find openssl@3 config to fix. gcloud may fail with SSL errors."
    return 1
  fi

  # Check for the known duplicate: openssl_conf appears more than once
  local count
  count=$(grep -c '^openssl_conf' "$cnf" 2>/dev/null)
  if [ "$count" -gt 1 ]; then
    # Comment out the second occurrence and config_diagnostics
    # Use awk to only comment the 2nd+ occurrences
    awk '
      /^openssl_conf[[:space:]]*=/ { seen++; if (seen > 1) { $0 = "# " $0 " # duplicate - fixed by widget setup"; } }
      /^config_diagnostics[[:space:]]*=/ { $0 = "# " $0 " # fixed by widget setup"; }
      { print }
    ' "$cnf" > "${cnf}.tmp" && mv "${cnf}.tmp" "$cnf"
    echo "✅ Fixed OpenSSL config (commented out duplicate entries)"
  fi

  # Verify the fix worked
  if "$py_path" -c "import ssl; ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)" 2>/dev/null; then
    echo "✅ SSL is working now"
    return 0
  else
    echo "❌ SSL still broken after fix attempt. gcloud may fail."
    return 1
  fi
}
