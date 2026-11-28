#!/bin/bash

echo "[*] Starting tool installation..."

# Function to check and install APT packages
install_apt() {
  if ! command -v "$1" &>/dev/null; then
    echo "[+] Installing $1..."
    sudo apt install -y "$1"
  else
    echo "[-] $1 already installed, skipping."
  fi
}

# Function to check and install Python tools
install_pip3() {
  if ! pip3 show "$1" &>/dev/null; then
    echo "[+] Installing Python tool $1..."
    pip3 install "$1"
  else
    echo "[-] Python tool $1 already installed, skipping."
  fi
}

# Function to install Go tools
install_go_tool() {
  if ! command -v "$1" &>/dev/null; then
    echo "[+] Installing Go tool $1..."
    go install -v "$2"
    export PATH=$PATH:$(go env GOPATH)/bin
  else
    echo "[-] $1 already installed, skipping."
  fi
}

# --- APT tools ---
install_apt nmap
install_apt netdiscover
install_apt traceroute
install_apt masscan
install_apt fping
install_apt nikto
install_apt whatweb
install_apt dirb
install_apt gobuster
install_apt wfuzz

# --- Wappalyzer CLI ---
if ! command -v wappalyzer &>/dev/null; then
  echo "[+] Installing Wappalyzer CLI..."
  sudo apt install -y nodejs npm
  sudo npm install -g wappalyzer
else
  echo "[-] Wappalyzer CLI already installed, skipping."
fi

# --- ParamSpider ---
if [ ! -d "paramspider" ]; then
  echo "[+] Cloning and setting up ParamSpider..."
  git clone https://github.com/devanshbatham/paramspider.git
  cd paramspider && pip3 install -r requirements.txt && cd ..
else
  echo "[-] ParamSpider already cloned, skipping."
fi

# --- Nuclei ---
if ! command -v nuclei &>/dev/null; then
  echo "[+] Installing Nuclei..."
  curl -s https://api.github.com/repos/projectdiscovery/nuclei/releases/latest \
  | grep browser_download_url | grep linux_amd64.zip \
  | cut -d '"' -f 4 | wget -i -
  unzip nuclei*linux_amd64.zip
  chmod +x nuclei
  sudo mv nuclei /usr/local/bin
  nuclei -update
else
  echo "[-] Nuclei already installed, skipping."
fi

# --- SSLyze ---
install_pip3 sslyze

# --- HTTPX ---
install_go_tool httpx github.com/projectdiscovery/httpx/cmd/httpx@latest

echo "[*] Tool installation completed."
