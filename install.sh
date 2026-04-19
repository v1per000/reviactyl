#!/bin/bash

if (( $EUID != 0 )); then
    echo "Please run as root"
    exit
fi

clear

installTheme(){
    cd /var/www/
    # Creamos un backup por seguridad antes de borrar nada
    tar -cvf MinecraftPurpleThemebackup.tar.gz pterodactyl
    echo "Installing theme..."
    
    cd /var/www/pterodactyl
    rm -r MinecraftPurpleTheme
    git clone https://github.com/Angelillo15/MinecraftPurpleTheme.git
    cd MinecraftPurpleTheme
    rm /var/www/pterodactyl/resources/scripts/MinecraftPurpleTheme.css
    rm /var/www/pterodactyl/resources/scripts/index.tsx
    mv index.tsx /var/www/pterodactyl/resources/scripts/index.tsx
    mv MinecraftPurpleTheme.css /var/www/pterodactyl/resources/scripts/MinecraftPurpleTheme.css
    
    cd /var/www/pterodactyl
    curl -sL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    apt update
    apt install -y nodejs
    npm i -g yarn
    yarn
    yarn build:production
    sudo php artisan optimize:clear

    # --- NUEVOS COMANDOS AGREGADOS ---
    echo "Updating panel and setting permissions..."
    cd /var/www/pterodactyl
    rm -rf *

    curl -Lo panel.tar.gz https://github.com/reviactyl/panel/releases/latest/download/panel.tar.gz
    tar -xzvf panel.tar.gz
    chmod -R 755 storage/* bootstrap/cache/

    COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader

    php artisan migrate --seed --force

    chown -R www-data:www-data /var/www/pterodactyl/*

    sudo systemctl restart pteroq.service
    echo "Process completed successfully."
}

installThemeQuestion(){
    while true; do
        read -p "Are you sure that you want to install the theme and update the panel [y/n]? " yn
        case $yn in
            [Yy]* ) installTheme; break;;
            [Nn]* ) exit;;
            * ) echo "Please answer yes or no.";;
        esac
    done
}

repair(){
    bash <(curl https://raw.githubusercontent.com/Angelillo15/MinecraftPurpleTheme/main/repair.sh)
}

restoreBackUp(){
    echo "Restoring backup..."
    cd /var/www/
    tar -xvf MinecraftPurpleThemebackup.tar.gz
    rm MinecraftPurpleThemebackup.tar.gz

    cd /var/www/pterodactyl
    yarn build:production
    sudo php artisan optimize:clear
}

echo "---------------------------------------------------"
echo "Copyright (c) 2026 - ShadeX"
echo "---------------------------------------------------"
echo ""
echo "[1] Install theme & Update Panel"
echo "[2] Restore backup"
echo "[3] Repair panel (use if you have an error in the theme installation)"
echo "[4] Exit"

read -p "Please enter a number: " choice
case $choice in
    1) installThemeQuestion;;
    2) restoreBackUp;;
    3) repair;;
    4) exit;;
    *) echo "Invalid option"; exit;;
esac
