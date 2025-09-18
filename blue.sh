#!/bin/bash

# Zatex ASCII Art Banner

# Function: Install (Fresh Setup)
install_zatex() {
    echo ">>> Starting Fresh Install for Zatex Hosting..."

    # --- Step 1: Install Node.js 20.x ---
    sudo apt-get install -y ca-certificates curl gnupg
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | \
      sudo gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x $(lsb_release -cs) main" | \
      sudo tee /etc/apt/sources.list.d/nodesource.list
    sudo apt-get update
    sudo apt-get install -y nodejs

    # --- Step 2: Install Yarn, Dependencies & Zatex Hosting Release ---
    npm i -g yarn
    sudo mkdir -p /var/www/pterodactyl
    cd /var/www/pterodactyl || exit 1
    yarn
    sudo apt install -y zip unzip git curl wget

    echo ">>> Downloading latest Zatex Hosting release..."
    wget "$(curl -s https://api.github.com/repos/BlueprintFramework/framework/releases/latest | \
    grep 'browser_download_url' | cut -d '"' -f 4)" -O release.zip

    echo ">>> Extracting release files..."
    unzip -o release.zip
    rm -f release.zip

    # --- Step 3: Run Zatex Hosting Installer ---
    if [ ! -f "blueprint.sh" ]; then
        echo "❌ Error: blueprint.sh not found in release package."
        exit 1
    fi

    chmod +x blueprint.sh
    bash blueprint.sh
}

# Function: Reinstall (Rerun Only)
reinstall_zatex() {
    echo ">>> Starting Reinstall for Zatex Hosting..."
    blueprint -rerun-install
}

# Function: Update Zatex Hosting
update_zatex() {
    echo ">>> Starting Update for Zatex Hosting..."
    blueprint -upgrade
    echo "✅ Update completed!"
}

# --- Menu Selector ---
while true; do
    echo ""
    echo "============================"
    echo " Zatex Installer"
    echo "============================"
    echo "1) Install (Fresh Install)"
    echo "2) Reinstall (Rerun Only)"
    echo "3) Update Zatex Hosting"
    echo "0) Exit"
    echo "============================"
    read -p "👉 Select option: " choice

    case $choice in
        1) install_zatex ;;
        2) reinstall_zatex ;;
        3) update_zatex ;;
        0) echo "Exiting..."; exit 0 ;;
        *) echo "⚠️ Invalid choice, try again!" ;;
    esac
done
