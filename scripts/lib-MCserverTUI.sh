#============================ Functions List ============================
# load_vars # Load variables: Title, Config files and Log files

# GENERIC
# term_size # set TUI size to console size
# color_tui # Set color schemes for newt/whiptail
# error "Das Kaput!" # Error Mesage Handler
# echlog "Alles Gute" # Echo and/or Log into file
# "$(choose_editor)" README.MD # Choose editor for viewing/editing the docs
# input=+$(select_directory "/$HOME/Pictures/") # NNN file selection
# input_output=$(normalize_dir "$input_output") # Ensure directory path ends with a trailing slash for rsync
# fold_tui "$LOGFILE" # Read file into tui using coreutils/busybox fold
# exited # Exit 0 with debug notice



# MCSERVERTUI
# checks_deps # List of required utils to check
# checks_dirs # Check if the OS has folder parameters set + finds script location
# change_conf_file # Menu to make new config file. For enableing/diableing logs and setting mcserver/backup locations.
# conf_file # Config file to read: Logging, mcservers and Backups Location. If not existing, run change_conf_file
# modules_manager "Backups-RSYNC-TUI" "run" # Manage modules for MCserverTUI
#============================ Variables ============================
load_vars()
{
    SCRIPT_TITLE="MCserverTUI-26.12-B"
    TITLE="$SCRIPT_TITLE" # Set default value just in case

    # mcservertui
    LOGDIR_MCTUI="$HOME/.local/state/MCserverTUI" # Folder for logs and configs
    MCSERVERTUI_CONF="$LOGDIR_MCTUI/MCserverTUI.conf" # log or not, mcserver and backup locaitons
    NEWT_COLORS_FILE="$LOGDIR_MCTUI/colors.conf" # TUI colors
    LOGFILE_TUI="$LOGDIR_MCTUI/mcservertui.log" # Logs for the TUI menus
    mkdir -p "$LOGDIR_MCTUI" ## Directory for Logs and Config files

    # backups-rsync-tui
    LOGDIR="$HOME/.local/state/Backups-RSYNC-TUI" # Folder for logs and configs
    RSYNC_TUI_CONF="$LOGDIR/rsync-tui.conf" # log or not
    LOGFILE_CRON="$LOGDIR/rsync-periodic-backups.log" # Logs from periodic backups
    LOGFILE_MANUAL="$LOGDIR/rsync-manual-backups.log" # Logs from Manual and Restore backups
    LOGFILE_CRON_TMP="/tmp/Backups-RSYNC-TUI/rsync-periodic-backups.log" # Logs from dry-runs

    # Config
    BACKUP_SCRIPTS_DIR="$HOME/.local/share/Backups-RSYNC-TUI/backup-scripts" # periodic backup sciprts
    mkdir -p "$LOGDIR" ## Directory for Logs and Config files

} #load_vars()

#============================
#           GENERIC
#============================
#============================ Term Size ============================
term_size()
{
    ## Detect terminal size
    ### Incase tput is not found, sets to fixed value (edge case)
    TERM_HEIGHT=$(tput lines 2>/dev/null || echo 24)
    TERM_WIDTH=$(tput cols 2>/dev/null || echo 80)
    ## Set TUI size based on terminal size
    HEIGHT=$(( TERM_HEIGHT  ))
    WIDTH=$(( TERM_WIDTH  ))
    MENU_HEIGHT=$(( HEIGHT - 10 ))
    ## Example implementations
    ### use "$HEIGHT" "$WIDTH" for --inputbox --msgbox --yesno --infobox --passwordbox
    ### or "$HEIGHT" "$WIDTH" "$MENU_HEIGHT" for --menu --checklist --radiolist --gauge
} #term_size()

#============================ Term Color ============================
color_tui()
{

    if [ -f "$NEWT_COLORS_FILE" ]; then
        export NEWT_COLORS_FILE
    else
    ## Set default color scheme
cat > "$NEWT_COLORS_FILE" <<EOF
# Matrix
root=,black
window=,black
title=brightgreen,black
border=green,black
textbox=brightgreen,black
button=black,green
compactbutton=green,black
listbox=green,black
actlistbox=black,brightgreen
helpline=green,black
roottext=brightgreen,black
EOF
    export NEWT_COLORS_FILE
    whiptail --title "$TITLE" --msgbox "Colors set to Matrix Green, you can later change this in settings" "$HEIGHT" "$WIDTH"
    fi
} #color_tui()

#============================ Error handle ============================
error()
{
    whiptail --title "⚠️!ERROR!⚠️ - $TITLE" --msgbox "$1" $HEIGHT $WIDTH
    echlog "⚠️!ERROR!⚠️ message: $1"
} #error()

#============================ Logs ============================
echlog()
{
    local msg="$*"
    echo "$msg"
    if [ "$loggs" == "true" ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') $msg" >> "$LOGFILE_TUI"
    fi
} #echlog()

#============================ Text Editors/Viewers ============================
choose_editor()
{
    whiptail --title "$TITLE - ✏️ Choose editor" --menu "Select editor:" $HEIGHT $WIDTH $MENU_HEIGHT \
        fold_tui    "Simple reader using coreutils and whiptail" \
        less        "Simple, read only (q to quit) (CLI)" \
        nano        "Simple terminal editor (CTR+X to quit) (CLI)" \
        mdr         "Simple Terminal Markdown Reader (q to quit) (CLI)" \
        vim         "Advanced terminal editor (No one knows how to quit) (CLI)" \
        kate        "KDEs graphical notepad (GUI)" \
        mousepad    "XFCEs graphical notepad (GUI)" \
        3>&1 1>&2 2>&3
} #choose_editor()

#============================ File Selector NNN ============================
select_directory()
{
    ## Take from input where to start or set to $HOME
    if [ -d "$1" ]; then
        local START_DIR="$1"
    else
        local START_DIR="$HOME"
    fi
    ## Inform the user on how to use it
    whiptail --title "Select File or Directory - $TITLE" --msgbox \
    "Directory selection controls:

    Enter       : open directory
    left arrow  : go back a directory
    right arrow : go forward a directory
    Space       : select directory
    q           : confirm selection

    You will now enter the directory browser." \
    "$HEIGHT" "$WIDTH" 3>&1 1>&2 2>&3 || return 0
    ## Create a temporary file to store the selected path
    local TMPFILE
    TMPFILE=$(mktemp)
    ## d - open directories only (no file selection)
    ## Q - quit automatically after selection
    ## -p "$TMPFILE" - tells nnn to write the selected path into this file when exiting
    NNN_OPTS="dQ" nnn -p "$TMPFILE" "$START_DIR"
    ## If content exists then output it:
    [ -s "$TMPFILE" ] && cat "$TMPFILE"
    ## Remove the tmp file
    rm -f "$TMPFILE"
} #select_directory()

#============================ Normalize Dir ============================
normalize_dir()
{
    local dir="$1"
    [[ "$dir" != */ ]] && dir="${dir}/"
    echo "$dir"
} #normalize_dir()

#============================ fold_tui ============================
fold_tui()
{
    local file="$1"
    local tmpfile
    tmpfile=$(mktemp)
    fold -s -w $((WIDTH-4)) "$file" > "$tmpfile"
    whiptail --title "$(basename "$file")" --textbox \
    "$tmpfile" "$HEIGHT" "$WIDTH" --scrolltext
    rm -f "$tmpfile"
} #fold_tui()

#============================ Exit 0 debug ============================
exited()
{
    echlog "exited out of $TITLE mid script"
    echlog "=========================================="
    exit 0
} #exited()

#============================
#       MCserverTUI
#============================
#============================ Dependency Checker ============================
checks_deps()
{
    local show="false" # Whether or not to show list of dependencies, default to show false
    # Check utils
    tools=("crontab" "curl" "wget" "python3" "rsync" "tmux" "jq" "tput" "ncdu" "nano" "nnn" "less")
    for tool in "${tools[@]}"; do
        if command -v "$tool" >/dev/null 2>&1; then
            current_display+="\n  ✅ $tool: [ Installed ]"
        else
            current_display+="\n  ❌ $tool: [ Missing ]"
            local show="true"
        fi
    done
show="true"
    # Check java install
    current_display+="\n\nJava:\n"
    if command -v java >/dev/null 2>&1; then
        local java_version
        java_version=$(java -version) || java_version="⚠️Failed to detect version⚠️"
        current_display+="\n  ✅ $java_version: [ Installed ]"
    else
        current_display+="\n  ❌ Java: Missing"
        show="true"
    fi
    ## Display the result in whiptail only if something is missing, ie show=true
    if [ "$show" = "true" ]; then
        whiptail --title "Dependency Status - $TITLE" --msgbox "Some dependencies are missing!\n\n$current_display" "$HEIGHT" "$WIDTH"
    fi
} #checks_deps()

#============================ Direcotory checks ============================
checks_dirs()
{
    # Checking if $HOME parameter is set by OS
    if [ -z "$HOME" ]; then
        error "Your Operating System did not set the \$HOME parameter, please set it..."
        exit 1
    fi

    # Script location
    if [ -z "$SCRIPT_DIR" ]; then
        error "This script has no idea where it is.\n you will have to find a way to get dirname and realpath to work on your OS"
        exit 1
    fi
} #checks_dirs()

#============================ Change Config File ============================
change_conf_file()
{
if whiptail --title "$TITLE - loggs" --yesno "Do you wish to have loggs enabled?" $HEIGHT $WIDTH; then
    loggs="true"
else
    loggs="false"
fi

mcdir=$(whiptail --title "$TITLE - mcdir" --inputbox \
    "Input the directory for your MCservers:" "$HEIGHT" "$WIDTH" "$HOME/mcservers" \
    3>&1 1>&2 2>&3) || exit 0

backups=$(whiptail --title "$TITLE - backups" --inputbox \
    "Input the directory for backups:" "$HEIGHT" "$WIDTH" "$HOME/Backups/mcservers" \
    3>&1 1>&2 2>&3) || exit 0

cat > "$MCSERVERTUI_CONF" <<EOF
loggs="$loggs"
mcdir="$mcdir"
backups="$backups"
EOF

## Make the direcotries
mkdir -p "$mcdir"
mkdir -p "$backups"
} #change_conf_file()

#============================ Config File ============================
conf_file()
{
    if [ -f "$MCSERVERTUI_CONF" ]; then
        source "$MCSERVERTUI_CONF"
    else
        change_conf_file
    fi

    ## Check if MCservers directory  exists
    if ! [ -d "$mcdir" ]; then
        whiptail --msgbox "$mcdir not found!\nWill re-run directory selection.\nThis could be a sign of coruption or Malice!!!" "$HEIGHT" "$WIDTH"
        change_conf_file
    fi
    ## Check if Backups directory exists
    if ! [ -d "$backups" ]; then
        whiptail --msgbox "$backups not found!\nWill re-run directory selection.\nThis could be a sign of coruption or Malice!!!" "$HEIGHT" "$WIDTH"
        change_conf_file
    fi
} #conf_file()

#============================ Manage Modules ============================
modules_manager() {
    local module="$1" # Selected module
    local action="$2" # Parameters: run (run or install), update (Find version and offer updates)

    # Define repository URLs and entry scripts based on the module name
    local module_repo=""
    local module_script=""
    local module_dir="$SCRIPT_DIR/Modules/$module"

    case "$module" in
        Backups-RSYNC-TUI)
            module_repo="https://codeberg.org/squidnose-code/Backups-RSYNC-TUI.git"
            module_script="Backup-MC-Servers.sh"
            ;;
        Tunneling-Services)
            module_repo="https://codeberg.org/squidnose-code/Tunneling-Services.git"
            module_script="tunneling.sh"
            ;;
        *)
            error  "Unknown module '$module'."
            return 0
            ;;
    esac

    if [[ "$action" = "update" || ! -f "$module_dir/$module_script" ]]; then

        # Fetch latest remote tags
        local git_tags
        git_tags=$(git ls-remote --tags --refs "$module_repo" | awk -F'/' '{print $3}' | sort -V)

        if [ -z "$git_tags" ]; then
            error "Could not retrieve remote tags for '$module'."
            return 0
        fi

        # Build the whiptail options array from the tags
        local options=()
        while IFS= read -r tag; do
            [ -n "$tag" ] && options+=("$tag" "Release $tag")
        done <<< "$git_tags"

        # Show versions list menu
        local chosen_tag
        chosen_tag=$(whiptail --title "$TITLE" --menu "Install/Update '$module'.\nSelect a Version:" "$HEIGHT" "$WIDTH" "$MENU_HEIGHT" "${options[@]}" 3>&1 1>&2 2>&3) || return 0

        # Clean old directory and clone the chosen tagged version
        mkdir -p "$SCRIPT_DIR/Modules" # Make it just in case of install
        rm -rf "$module_dir"
        mkdir -p "$SCRIPT_DIR/Modules"

        if ! whiptail --title "$TITLE" --yesno "Download  '$module' version $chosen_tag ?" "$HEIGHT" "$WIDTH"; then
            return 0
        fi

        git clone --branch "$chosen_tag" --depth 1 "$module_repo" "$module_dir"
        # If the user wanted to run, allow to run
    fi

    # if the user presed run and script exists, then run
    if [ "$action" = "run" ] && [ -f "$module_dir/$module_script" ]; then
        "$module_dir/$module_script"
    fi
} #modules_manager()
