#!/bin/bash

# Script to install prerequisites for the deployment workflow
# macOS ONLY - For Windows/Linux, see instructions when running this script

# Exit on error
set -e

# Configuration
REQUIRED_NODE_VERSION=24
SECRET_NAME="prod_rd_devopsgithubpatoken"
PROJECT_ID="climacell-security-tools"

# Text formatting (with fallback for terminals that don't support tput)
safe_tput() { tput "$@" 2>/dev/null || echo ""; }
BOLD=$(safe_tput bold)
NORMAL=$(safe_tput sgr0)
GREEN=$(safe_tput setaf 2)
YELLOW=$(safe_tput setaf 3)
RED=$(safe_tput setaf 1)

# Print header
echo "${BOLD}${GREEN}=====================================${NORMAL}"
echo "${BOLD}${GREEN}  Deployment Prerequisites Installer ${NORMAL}"
echo "${BOLD}${GREEN}=====================================${NORMAL}"
echo ""

# Ask for sudo privileges upfront to cache credentials
echo "${BOLD}Requesting administrator privileges for setup...${NORMAL}"
sudo -v

# Keep sudo credential alive (optional, uncomment if needed for long scripts)
# while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# Check if running on macOS
if [[ "$(uname)" != "Darwin" ]]; then
  echo "${BOLD}${RED}This script is designed for macOS only.${NORMAL}"
  exit 1
fi

# Check for Command Line Tools for Xcode on macOS
if [[ "$(uname)" == "Darwin" ]]; then
  echo "${BOLD}Checking for Command Line Tools for Xcode...${NORMAL}"
  if ! xcode-select -p &>/dev/null; then
    echo "${YELLOW}Command Line Tools for Xcode not found. Installing...${NORMAL}"
    echo "${BOLD}A dialog will appear requesting to install the Command Line Tools.${NORMAL}"
    echo "${BOLD}Please click 'Install' and follow the instructions.${NORMAL}"
    xcode-select --install
    echo "${YELLOW}Waiting for Command Line Tools installation to complete...${NORMAL}"
    echo "${YELLOW}Press any key once installation is complete.${NORMAL}"
    read -n 1 -s
  else
    echo "${GREEN}Command Line Tools for Xcode already installed.${NORMAL}"
  fi
fi

# Check if Homebrew is installed
echo "${BOLD}Checking for Homebrew...${NORMAL}"
if ! command -v brew &> /dev/null; then
  echo "${YELLOW}Homebrew not found. Installing...${NORMAL}"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  # Add Homebrew to PATH if needed
  if [[ "$(uname)" == "Darwin" ]]; then
    if [[ $(arch) == "arm64" ]]; then
      echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
      eval "$(/opt/homebrew/bin/brew shellenv)"
    else
      echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi
else
  echo "${GREEN}Homebrew is already installed.${NORMAL}"
fi

# Install or update Node.js and npm
echo "${BOLD}Checking for Node.js and npm...${NORMAL}"
if ! command -v node &> /dev/null; then
  echo "${YELLOW}Node.js not found. Installing Node.js v$REQUIRED_NODE_VERSION...${NORMAL}"
  brew install node@$REQUIRED_NODE_VERSION
  brew link --overwrite node@$REQUIRED_NODE_VERSION
else
  NODE_VERSION=$(node -v | sed 's/v//')
  NODE_MAJOR_VERSION=$(echo $NODE_VERSION | cut -d. -f1)

  if [ "$NODE_MAJOR_VERSION" -lt $REQUIRED_NODE_VERSION ]; then
    echo "${YELLOW}Node.js version v$NODE_VERSION is installed, but version $REQUIRED_NODE_VERSION or higher is required.${NORMAL}"
    echo "${YELLOW}Attempting to upgrade Node.js...${NORMAL}"

    # Option 1: Load nvm if it exists (more robust detection)
    NVM_LOADED=false
    if [ -s "$HOME/.nvm/nvm.sh" ]; then
      echo "${GREEN}Loading nvm from $HOME/.nvm/nvm.sh${NORMAL}"
      source "$HOME/.nvm/nvm.sh"
      NVM_LOADED=true
    elif [ -s "/usr/local/opt/nvm/nvm.sh" ]; then
      echo "${GREEN}Loading nvm from /usr/local/opt/nvm/nvm.sh${NORMAL}"
      source "/usr/local/opt/nvm/nvm.sh"
      NVM_LOADED=true
    elif [ -s "/opt/homebrew/opt/nvm/nvm.sh" ]; then
      echo "${GREEN}Loading nvm from /opt/homebrew/opt/nvm/nvm.sh${NORMAL}"
      source "/opt/homebrew/opt/nvm/nvm.sh"
      NVM_LOADED=true
    fi

    # Try nvm first if available
    if [ "$NVM_LOADED" = true ] && command -v nvm &> /dev/null; then
      echo "${GREEN}Using nvm to upgrade Node.js...${NORMAL}"
      nvm install $REQUIRED_NODE_VERSION
      nvm use $REQUIRED_NODE_VERSION
      nvm alias default $REQUIRED_NODE_VERSION
    # Option 2: Fall back to Homebrew (force upgrade)
    elif command -v brew &> /dev/null; then
      echo "${YELLOW}nvm not available. Using Homebrew to upgrade Node.js...${NORMAL}"

      # Unlink any existing node to avoid conflicts
      brew unlink node 2>/dev/null || true

      # Install specific Node.js version
      echo "${YELLOW}Installing Node.js v$REQUIRED_NODE_VERSION via Homebrew...${NORMAL}"
      brew install node@$REQUIRED_NODE_VERSION
      brew link --overwrite node@$REQUIRED_NODE_VERSION

      # Update PATH to ensure Homebrew's node is found first
      if [[ $(arch) == "arm64" ]]; then
        export PATH="/opt/homebrew/bin:$PATH"
        echo "${GREEN}Updated PATH for Apple Silicon (ARM64)${NORMAL}"
      else
        export PATH="/usr/local/bin:$PATH"
        echo "${GREEN}Updated PATH for Intel${NORMAL}"
      fi
    else
      echo "${BOLD}${RED}Neither nvm nor Homebrew is available to upgrade Node.js.${NORMAL}"
      echo "${BOLD}${RED}Please upgrade Node.js manually to version $REQUIRED_NODE_VERSION or higher.${NORMAL}"
      echo "${BOLD}${RED}You can download it from https://nodejs.org/${NORMAL}"
      echo "${BOLD}${YELLOW}After upgrading manually, please rerun this script: ./scripts/setup.sh${NORMAL}"
      exit 1
    fi

    # Re-check version after attempting upgrade
    NODE_VERSION=$(node -v | sed 's/v//')
    NODE_MAJOR_VERSION=$(echo $NODE_VERSION | cut -d. -f1)
    if [ "$NODE_MAJOR_VERSION" -lt $REQUIRED_NODE_VERSION ]; then
        echo "${BOLD}${RED}Node.js upgrade failed or was not completed. Current version is v$NODE_VERSION.${NORMAL}"
        echo "${BOLD}${RED}Please ensure Node.js version $REQUIRED_NODE_VERSION or higher is installed and available in your PATH.${NORMAL}"
        echo "${BOLD}${YELLOW}Diagnostic info:${NORMAL}"
        echo "  Node location: $(which node)"
        echo "  Node version: $(node -v)"
        echo "${BOLD}${YELLOW}There may be another Node installation taking priority in your PATH.${NORMAL}"
        echo "${BOLD}${YELLOW}After fixing the Node.js installation, please rerun this script: ./scripts/setup.sh${NORMAL}"
        exit 1
    else
        echo "${GREEN}Node.js is now up to date (v$NODE_VERSION).${NORMAL}"
    fi
  else
    echo "${GREEN}Node.js is already installed (v$NODE_VERSION) and meets the minimum version requirement.${NORMAL}"
  fi
fi

# Ensure Python 3.10+ is available for gcloud (must run before any gcloud command)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/ensure_python.sh"
if ! ensure_python_for_gcloud; then
  echo "${BOLD}${RED}Failed to configure Python for gcloud. Please install Python 3.10+ manually.${NORMAL}"
  exit 1
fi

# Install or update Google Cloud SDK
echo "${BOLD}Checking for Google Cloud SDK...${NORMAL}"
if ! command -v gcloud &> /dev/null; then
  echo "${YELLOW}Google Cloud SDK not found. Installing...${NORMAL}"
  brew install --cask google-cloud-sdk

  # Initialize gcloud with default project and region
  echo "${YELLOW}Initializing Google Cloud SDK...${NORMAL}"
  gcloud init --project=climacell-platform-production --console-only
else
  GCLOUD_VERSION=$(gcloud --version | head -n 1)
  echo "${GREEN}Google Cloud SDK is already installed (${GCLOUD_VERSION}).${NORMAL}"
  echo "${YELLOW}Updating Google Cloud SDK...${NORMAL}"
  gcloud components update --quiet
fi

# Configure Google Cloud authentication
if ! gcloud auth print-access-token --verbosity=none &> /dev/null; then
    gcloud auth login --quiet
fi

# Set default project and region
echo "${YELLOW}Setting default project and region...${NORMAL}"
gcloud config set project climacell-platform-production --quiet
gcloud config set compute/region us-east1 --quiet

CURRENT_USER=$(gcloud auth list --filter=status:ACTIVE --format="value(account)")
echo "${BOLD}Current Google Cloud user:${NORMAL} ${CURRENT_USER}"

# Install or update Cursor IDE
echo "${BOLD}Checking for Cursor IDE...${NORMAL}"
if ! [ -d "/Applications/Cursor.app" ]; then
  echo "${YELLOW}Cursor IDE not found. Installing...${NORMAL}"
  echo "Please install Cursor IDE from https://cursor.sh"
fi

# Verify installations
echo "${BOLD}${GREEN}=====================================${NORMAL}"
echo "${BOLD}${GREEN}  Verification of Installations     ${NORMAL}"
echo "${BOLD}${GREEN}=====================================${NORMAL}"
echo ""

echo "${BOLD}Node.js:${NORMAL} $(node -v)"
echo "${BOLD}npm:${NORMAL} $(npm -v)"
echo "${BOLD}Google Cloud SDK:${NORMAL} $(gcloud --version | head -n 1)"
echo "${BOLD}Cursor IDE:${NORMAL} Installed"

echo ""
echo "${BOLD}${GREEN}=====================================${NORMAL}"
echo "${BOLD}${GREEN}  All prerequisites installed!      ${NORMAL}"
echo "${BOLD}${GREEN}=====================================${NORMAL}"
echo ""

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

# Install npm dependencies
echo "${BOLD}Installing npm dependencies...${NORMAL}"
npm i
echo "${GREEN}Dependencies installed successfully.${NORMAL}"
