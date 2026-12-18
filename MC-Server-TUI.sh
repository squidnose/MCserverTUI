#!/usr/bin/env bash
# MCserverTUI
# https://github.com/squidnose/MCserverTUI
## MC-server-TUI.sh
set -euo pipefail
# Main Menu

#============================ Info ============================
# Features
## Setup, Configure and Manage Minecraft server with mods/plugins support
## Add and Update modules such as:
### Backup MCservers using: https://codeberg.org/squidnose-code/Backups-RSYNC-TUI
### Setup reverse proxy services using: https://codeberg.org/squidnose-code/Tunneling-Services

#============================ Basic Dependency Check ============================
# whiptail
if ! command -v whiptail >/dev/null 2>&1; then
    echo "Please install the Newt package for whiptail menu support!!!"
    exit 0
fi

#============================ Initialization ============================
SCRIPT_DIR="$(dirname "$(realpath "$0")")" # Find script location
source "$SCRIPT_DIR/scripts/lib-MCserverTUI.sh" # Load Library of aditional/modified functions from MCserverTUI
load_vars # Load variables: Title, Config files and Log files
term_size # set TUI size to console size
color_tui # Set color schemes for newt/whiptail
conf_file # Load config file or make new one. For enableing/diableing logs.
checks_deps # Check for dependencies: whiptail, rsync and crontab
checks_dirs # Check if the OS has folder parameters set
TITLE="Main Menu - $SCRIPT_TITLE"

#============================ Debug============================
clear # Clear the screen before the first menu appears.
echlog "=========================================="
echlog " Debug Output, please check for any errors:"
echlog "=========================================="

#============================ 3 - Main menu ============================
while true; do
    # 3.1 Check if the user had not removed mcdir or backups
    [ -z "$mcdir" ] && change_conf_file
    [ -z "$backups" ] && change_conf_file

    CHOICE=$(whiptail --title "🏠 Main Menu - $TITLE" --menu "Select an action:" "$HEIGHT" "$WIDTH" "$MENU_HEIGHT" \
        docs            "ℹ️ Info - What to Do?" \
        new_server      "➕ Setup a New MC server" \
        manage_servers  "🛠️ Manage existing MC servers" \
        modules         "🌐 Aditional scripts" \
        settings        "⚙️ TUI Settings and Logs" \
        exit            "X  Exit" \
        3>&1 1>&2 2>&3) || break
case "$CHOICE" in
    docs)
        INFO_FILE=$(whiptail --title "ℹ️ Info - $TITLE" --menu "What are you curious about?" "$HEIGHT" "$WIDTH" "$MENU_HEIGHT" \
            "Dependencies.md"   "List of Dependencies for the TUI and MC" \
            "Plan-MC-server.md" "What do you want to achive?" \
            "General.md"        "Basic usage of MCserverTUI" \
            "New-Server.md"     "Explanations for Setting up a New server" \
            "Downloads-Mods.md" "How Downloading Content Works(.jar files)" \
            "Tunneling.md"      "How to reverse proxy using Tunnels?" \
            "TUI-Settings.md"   "Explanations For Settings" \
            "README.md"         "Front page - Git Readme file" \
        3>&1 1>&2 2>&3) || continue
        EDITOR=$(choose_editor)

        if [[ "$INFO_FILE" == "README.md" ]]; then
            echlog "ℹ️ Opening $INFO_FILE Documentation using $EDITOR"
            "$EDITOR" "$INFO_FILE" || error "File not found... sorry"
        else
            echlog "ℹ️ Opening $INFO_FILE Documentation using $EDITOR"
            "$EDITOR" "$SCRIPT_DIR/Docs/$INFO_FILE" || error "File not found... sorry"
        fi
        ;;
    new_server)
        echlog "➕ Running New Server Script"
        "$SCRIPT_DIR/scripts/New-Server.sh" || error "New server script - not found, this could be a sign of CORUPTION. Go into settings and re-install MCserverTUI"
    ;;
    manage_servers)
        echlog "🛠️  Running Manage Servers Script"
        "$SCRIPT_DIR/scripts/Manage-Servers.sh"  || error "Manage Servers script - not found, this could be a sign of CORUPTION. Go into settings and re-install MCserverTUI"
    ;;
    modules)
        while true; do
        CHOICE_MODULES=$(whiptail --title "🌐 Modules - $TITLE" --menu "Select a Module" "$HEIGHT" "$WIDTH" "$MENU_HEIGHT" \
        backups_rsync_tui       "📂 Manage MC server Backups" \
        tunneling_services      "🔃 Setup Tunneling services" \
        cronutils_tui           "⏱️ TBD" \
        system_updater_tui      "📟 TBD" \
        UPDATE                  "⬆️ Update Modules" \
        exit                    "🏠 Back to Main Menu " \
        3>&1 1>&2 2>&3) || break
        case "$CHOICE_MODULES" in
            backups_rsync_tui) modules_manager "Backups-RSYNC-TUI" "run"  ;;
            tunneling_services) modules_manager "Tunneling-Services" "run" ;;
            cronutils_tui) error "Cronutils not done yet" ;;
            system_updater_tui) error "System Updater not done yet" ;;
            UPDATE) # ughhhhhhh... yeah its a copy of the menu but with update instead of run...
                while true; do
                CHOICE_MODULES_UPDATE=$(whiptail --title "⬆️ Update Modules - $TITLE" --menu "Select a Module to update" "$HEIGHT" "$WIDTH" "$MENU_HEIGHT" \
                backups_rsync_tui       "📂 Update - MC server Backups" \
                tunneling_services      "🔃 Update - Tunneling services" \
                cronutils_tui           "⏱️ TBD" \
                system_updater_tui      "📟 TBD" \
                exit                    "🌐 Back to Modules Menu" \
                3>&1 1>&2 2>&3) || break
                case "$CHOICE_MODULES_UPDATE" in
                    backups_rsync_tui) modules_manager "Backups-RSYNC-TUI" "update"  ;;
                    tunneling_services) modules_manager "Tunneling-Services" "update" ;;
                    cronutils_tui) error "Cronutils not done yet" ;;
                    system_updater_tui) error "System Updater not done yet" ;;
                    *) break ;;
                esac
                done
            ;; #UPDATE
            *) break ;;
        esac
        done
    ;;
    settings)
        echlog "⚙️ Opening Settings"
        "$SCRIPT_DIR/Settings.sh" || error "Settings not found... yeah you cant really update from settings when it is missing...\n REINSTALL MCSERVERTUI!"
    ;;
    *) break ;;
    esac
done

echlog "=========================================="
echlog "   Thank you for using MC-server-TUI!     "
echlog "=========================================="
exit 0
