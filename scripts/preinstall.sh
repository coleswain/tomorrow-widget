#!/bin/bash

# Preinstall script to configure GitHub token for npm

# Exit on error
set -e

# Configuration
SECRET_NAME="prod_rd_devopsgithubpatoken"
PROJECT_ID="climacell-security-tools"

# Text formatting (with fallback for terminals that don't support tput)
safe_tput() { tput "$@" 2>/dev/null || echo ""; }
BOLD=$(safe_tput bold)
NORMAL=$(safe_tput sgr0)
GREEN=$(safe_tput setaf 2)
YELLOW=$(safe_tput setaf 3)

# Ensure Python 3.10+ is available for gcloud
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/ensure_python.sh"
if ! ensure_python_for_gcloud; then
  echo "${BOLD}${YELLOW}Failed to configure Python for gcloud. npm install may fail.${NORMAL}"
  exit 1
fi

# Configure Google Cloud authentication
if ! gcloud auth print-access-token --verbosity=none &> /dev/null; then
    gcloud auth login --quiet
fi

# Configure GitHub token for npm
echo "${BOLD}Setting up GitHub token for npm...${NORMAL}"
echo "${YELLOW}Fetching GitHub token from Secret Manager...${NORMAL}"
export GITHUB_TOKEN=$(gcloud secrets versions access latest --secret="${SECRET_NAME}" --project="${PROJECT_ID}")
echo "${GREEN}GitHub token configured successfully.${NORMAL}"

# Setup .npmrc with GitHub token
echo "${BOLD}Creating .npmrc file...${NORMAL}"
cat > .npmrc <<EOF
@climacell:registry=https://npm.pkg.github.com/climacell
//npm.pkg.github.com/:_authToken=${GITHUB_TOKEN}
EOF
echo "${GREEN}.npmrc file created successfully.${NORMAL}"
