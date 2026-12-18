#!/usr/bin/env bash
# MCserverTUI
# https://github.com/squidnose/MCserverTUI
# Settings.sh
set -euo pipefail
# Settings for MCserverTUI.sh

#============================ Info ============================
# Features
## Read logs
## watch java processes
## analyze disk usage
## configure logging, MC server an MC backups directories
## Set the color of the TUI

#============================ Initialization ============================
SCRIPT_DIR="$(dirname "$(realpath "$0")")/scripts" # Find script location
source "$SCRIPT_DIR/lib-MCserverTUI.sh" # Load Library of aditional/modified functions from MCserverTUI
load_vars # Load variables: Title, Config files and Log files
term_size # set TUI size to console size
color_tui # Set color schemes for newt/whiptail
conf_file # Load config file or make new one. For enableing/diableing logs.
checks_dirs # Check if the OS has folder parameters set
TITLE="Settings - $SCRIPT_TITLE"

#============================ 6 - Main Menu ============================
while true; do
    CHOICE=$(whiptail --title "$TITLE" --menu "Select an action:" "$HEIGHT" "$WIDTH" "$MENU_HEIGHT" \
        logs            "📜 View Logs from TUI's and Backups" \
        watch_java      "👁️ Watch All java processes" \
        crontab         "⏱️ Edit or View ${USER:-$(id -un 2>/dev/null || echo User)}"s" crontab line by line" \
        term_util       "📟 Open $mcdir with Terminal Tools(Eg: Disk Usage)" \
        config          "📂 Change: Logging, MCserver Directory, Backups Directory config" \
        colors          "🎨 Change the Colors of the TUI" \
        go_back         ".. Go Back" \
        3>&1 1>&2 2>&3) || break
    case "$CHOICE" in
    logs)
    # Choose a log file
    LOGFILE_CHOICE=$(whiptail --title "Log File Choice" --menu "Choose what log file to load?" $HEIGHT $WIDTH $MENU_HEIGHT \
    "$LOGFILE_CRON"    "Automated Backups with Cron" \
    "$LOGFILE_MANUAL"  "Manual backups and backup Restore operations" \
    "$LOGFILE_TUI"  "MCserverTUI output logs" \
    3>&1 1>&2 2>&3) || continue

    # See if the log file exists
    if [ ! -f "$LOGFILE_CHOICE" ]; then
        whiptail --title "Logfile not found" --msgbox "No logfile found at:$LOGFILE_CHOICE" $HEIGHT $WIDTH
        echlog "📜 Log File: $LOGFILE_CHOICE Not Found!"
    else

    ##Choose editor
    EDITOR=$(choose_editor) || continue
    echlog "📜 Opening $LOGFILE_CHOICE using $EDITOR"
    "$EDITOR" "$LOGFILE_CHOICE"
    fi
    ;;
    watch_java)
        echlog "👁️ wathing java processes "
        watch -n 1 "ps -ef | grep java" || error "Failed to watch java proceses - This may be a permissions issue"
    ;;
    crontab)
        echlog "⏱️ Opening Crontab using Line By Line Editor"
        "$SCRIPT_DIR/more-scripts/Backups-RSYNC-TUI/crontab-line-by-line-editor.sh"
    ;;
    term_util)
        TERMINAL_UTIL=$(whiptail --title "$TITLE" --menu \
        "What terminal util for All MCservers woudld you like to run?\nQ to Quit" \
        "$HEIGHT" "$WIDTH" "$MENU_HEIGHT" \
        "ncdu"  "Disk Space Usage Analyzer" \
        "nnn"   "File Explorer" \
        "crontab -e" "Manually edit crontab with systems default editor" \
        3>&1 1>&2 2>&3)
        echlog "📟 using $TERMINAL_UTIL"
        cd $mcdir
        $TERMINAL_UTIL
    ;;
    config) change_conf_file ;;
    colors)
        echlog "🎨 Running Color Changing Script"
        "$SCRIPT_DIR/Colors/set-colors.sh"
    ;;
    *) exit 0 ;;
    esac
done
