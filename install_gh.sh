#!/bin/bash
set -euo pipefail

echo "Installing dependencies..."
type -p curl >/dev/null || (sudo apt update && sudo apt install curl -y)
type -p wget >/dev/null || (sudo apt update && sudo apt install wget -y)

echo "Installing gh CLI..."
sudo mkdir -p -m 755 /etc/apt/keyrings
wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null
sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update
sudo apt install gh -y

echo "gh CLI installed successfully!"

echo "Installing GitHub Copilot CLI (Standalone)..."
# Using the official install script for Linux/WSL
curl -fsSL https://gh.io/copilot-install | sudo bash

echo "Installation complete!"
echo "Please run 'copilot' to authenticate and start using the CLI."

