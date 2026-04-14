#!/bin/bash

# Exit on error
set -e

# Configuration
SECRET_NAME="prod_rd_devopsgithubpatoken"
PROJECT_ID="climacell-security-tools"

# Shared Python helper
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/ensure_python.sh"

echo "🔍 Starting deployment prerequisites check..."
echo "============================================"

# Check if gcloud is installed
echo -n "✓ Checking if gcloud is installed: "
if ! command -v gcloud &> /dev/null; then
    echo "❌ NOT FOUND"
    echo "Please install Google Cloud SDK by running ./scripts/setup.sh"
    exit 1
else
    GCLOUD_VERSION=$(gcloud --version | head -n 1)
    echo "✅ Found ($GCLOUD_VERSION)"
fi

# Check/ensure Python 3.10+ for gcloud compatibility
echo -n "✓ Checking Python version for gcloud: "
if ! ensure_python_for_gcloud; then
    exit 1
fi

# Check if Cursor IDE is installed
echo -n "✓ Checking if Cursor IDE is installed: "
if ! [ -d "/Applications/Cursor.app" ]; then
    echo "❌ NOT FOUND"
    echo "Please install Cursor IDE from https://cursor.sh"
else
    echo "✅ Found"
fi

# Check gcloud authentication
echo -n "✓ Checking gcloud authentication: "
if ! gcloud auth print-access-token --verbosity=none &> /dev/null; then
    gcloud auth login --quiet
fi
CURRENT_USER=$(gcloud auth list --filter=status:ACTIVE --format="value(account)")
echo "✅ Authenticated as $CURRENT_USER"

# Test secret access without echoing the value
echo -n "✓ Testing secret access: "
if ! GITHUB_TOKEN=$(gcloud secrets versions access latest --secret="${SECRET_NAME}" --project="${PROJECT_ID}" 2>/dev/null); then
    echo "❌ FAILED"
    echo "Cannot access secret. Please verify you have the correct permissions."
    exit 1
else
    echo "✅ Success (token retrieved successfully)"
fi

echo "============================================"
echo "🎉 All checks passed! You're ready to deploy."
