#!/bin/bash
#
# Script:      gamepad_config_loader.sh
#
# Name:        'GCM Loader' - Loader for the Gamepad Config Manager - for MiSTer FPGA
# Description: Select a gamepad and a CORE, and load a SLOT saved with
#              gamepad_config_manager.sh. Both scripts share the same files.
# Author:      Marcelo Marino - email.infomarc@gmail.com
#
# Copyright (c) 2026 Marcelo Marino
# License: GNU General Public License v3 (GPL v3)
# URL: https://www.gnu.org/licenses/gpl-3.0.html
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program. If not, see https://www.gnu.org/licenses/.
#
# Started: 2026-12-29
# Version: 1.0 (2026-12-31)
#
# SCRIPT INDEX:                  starts at line:
#   PATHS_AND_CONFIGURATIONS_FILES   66
#     MAIN                           111
#   LOADER_INIT                      174
#   LOADER_MENUS                     360
#   SHARED_FUNCTIONS                 536
#     loading                        539
#     dialog settings                614
#     menuCoreMain options           902
#     generate                       1263
#     run and store                  1722
#     gamepad                        1802
#     message and dialog             1925
#     CORES                          2188
#     SLOTS                          2316
#     language and font              2589
#     exit                           2608
#   LAUNCH_MAIN_APPLICATION          2649
#     END OF SCRIPT                  2655
#
# ========================================================= #

# shellcheck disable=SC2086,SC2115,SC1090,SC1091,SC2001,SC2153,SC2034,SC2059,SC2129,SC2154,SC2119,SC2120

ERR_OUT="/dev/null"
LANG_VERSION_MIN=12
GCM_SCRIPT="gamepad_config_manager.sh"

# Check if running on MiSTer
if [ ! -f "/media/fat/MiSTer" ]; then
    echo "Exiting. Use GCM only in MiSTer!" 2>/dev/null
    exit 1
fi


# ============================================================================= #
# === PATHS_AND_CONFIGURATIONS_FILES - Initialize paths and configuration files #
# ============================================================================= #

### initLoaderPaths - Initialize the paths shared with GCM, without creating the GCM folder or its configuration files
initLoaderPaths() {
    # MiSTer system folders for configuration, CORES, and inputs
    INPUT_MISTER="/media/fat/config/inputs" # General directory for MiSTer input files
    GCM_DIR="/media/fat/Scripts/gcm"        # Directory for GCM input configuration files
    RAM_TMP="/tmp/gcm"                      # Temporary files kept in RAM (tmpfs), avoids writes to the SD card

    RAM_TMP="${RAM_TMP}_loader" # Temporary files of the Loader, separate from the full version

    # Directories and configuration files used by the GCM (Game Controller Manager)
    GCM_CFG="${GCM_DIR}/configs"                 # Directory for GCM configuration files
    GCM_TMP="$RAM_TMP"                           # Directory for temporary files used by GCM (RAM)
    GCM_SDT="${GCM_DIR}/tmp"                     # Directory for temporary files that must stay on the SD card
    GCM_DAT="${GCM_DIR}/data"                    # Directory for language text files
    GCM_GPD="${GCM_DIR}/gamepads"                # Directory for registered gamepads
    GCM_FNT="${GCM_DIR}/fonts"                   # Directory for fonts
    GCM_INI="${GCM_CFG}/gcm.ini"                 # Main configuration file for GCM settings
    GCM_RGP="${GCM_CFG}/registered_gamepads.cfg" # Configuration file for registered gamepads
    GCM_SGP="${GCM_CFG}/selected_gamepad.cfg"    # Configuration file for the selected gamepad

    # Temporary files used during the script's execution
    TMP_FILE="${GCM_TMP}/file.temp"      # General temporary file for storing intermediate data
    TMP_SAFE="${GCM_SDT}/file.safe"      # Temporary file moved over a configuration file (same filesystem, atomic mv)

    # Fonts used by GCM and current terminal font
    SMALL_FONT="${GCM_FNT}/GCM-TerminusBold16.psf.gz"                         # small font
    MEDIUM_FONT="${GCM_FNT}/GCM-TerminusBold22x11.psf.gz"                     # medium font
    LARGE_FONT="${GCM_FNT}/GCM-TerminusBold28x14.psf.gz"                      # large font
    EXTRA_LARGE_FONT="${GCM_FNT}/GCM-TerminusBold32x16.psf.gz"                # extra large font
    CURRENT_FONT=$(setfont -v 2>&1 | grep -o '/usr/share/consolefonts/[^ ]*') # current font

    FIRST_RUN="OFF"
    MENUS_WIDTH=69

    mkdir -p "$GCM_TMP" 2>>"$ERR_OUT"

    if [ -d "$GCM_DIR" ]; then
        mkdir -p "$GCM_SDT" 2>>"$ERR_OUT"
    fi
}

# ============================= #
# === MAIN - Main state machine #
# ============================= #

MAIN() {
    clear

    while true; do
        watchLoaderLoop

        case "$STATE" in
        LOADER_INIT)
            loaderInit
            ;;
        MENU_SELECT_GAMEPAD)
            menuLoaderGamepads
            ;;
        MENU_HOME)
            menuLoaderCores
            ;;
        MENU_CORE_MAIN)
            menuLoaderCoreOptions
            ;;
        MENU_LOAD_SLOT)
            menuLoadSlot
            ;;
        MENU_LOAD_GAME)
            menuLoadGameSlot
            ;;
        MENU_SHOW_LAYOUTS)
            menuShowLayouts "$STATE_ARG_1"
            ;;
        MENU_SHOW_GAMES)
            menuShowGames
            ;;
        MENU_SHOW_NOTES)
            menuLoaderNotes
            ;;
        EXIT_SCRIPT)
            exitLoader "$STATE_ARG_1"
            ;;
        *)
            STATE="MENU_SELECT_GAMEPAD"
            ;;
        esac
    done
}

### watchLoaderLoop - Detect a state loop (too many iterations in one second) and close the Loader
watchLoaderLoop() {
    if [ "$SECONDS" != "$WATCH_SECOND" ]; then
        WATCH_SECOND="$SECONDS"
        WATCH_COUNT=0
    fi

    WATCH_COUNT=$((WATCH_COUNT + 1))

    if [ "$WATCH_COUNT" -ge 400 ]; then
        STATE="EXIT_SCRIPT"
        STATE_ARG_1="NO_QUESTION"
    fi
}

# ========================================= #
# === LOADER_INIT - Initialize the Loader #
# ========================================= #

### loaderInit - Load the GCM settings, check the requirements and open the gamepad selection
loaderInit() {
    SLOGAN="GCM Loader"

    initLoaderPaths
    loadLoaderSettings

    if [ -f "$GCM_INI" ]; then
        initializeDialogSettingsDefinitions
        generateDialogSettings
        messageInitializingGCM
        setFontSize "$FONT_SIZE"
    fi

    if ! checkLoaderLanguage; then
        showLoaderError
        return
    fi

    loadLoaderMenus
    formatLoaderMenus

    if ! checkLoaderRequirements; then
        return
    fi

    ID=""
    MODEL=""
    MODEL_CUT=""

    if [ -f "$GCM_SGP" ]; then
        importSelectedGamepadData
    fi

    SHOW_MESSAGE_PLEASE_WAIT="OFF"
    STATE="MENU_SELECT_GAMEPAD"
    return
}

### loadLoaderSettings - Load the settings saved by GCM, with default values if any is missing
loadLoaderSettings() {
    if [ -f "$GCM_INI" ]; then
        loadDialogSettings
        loadFontSize
        FLAG_SHOW_TIPS=$(readIniValue tips)
    fi

    INIT_COLOR="${INIT_COLOR:-37}"
    SELECTOR_COLOR="${SELECTOR_COLOR:-1}"
    FONT_SIZE="${FONT_SIZE:-SMALL}"
    FLAG_SHOW_TIPS="${FLAG_SHOW_TIPS:-ON}"
}

### checkLoaderLanguage - Load the GCM texts and check that they are complete and recent enough
checkLoaderLanguage() {
    GCM_LANG_VERSION=""

    if [ ! -f "$GCM_INI" ] || [ ! -s "${GCM_DAT}/LANGUAGE.txt" ]; then
        return 1
    fi

    source "${GCM_DAT}/LANGUAGE.txt" 2>>"$ERR_OUT"

    if ! [[ "$GCM_LANG_VERSION" =~ ^[0-9]+$ ]] || [ "$GCM_LANG_VERSION" -lt "$LANG_VERSION_MIN" ]; then
        return 1
    fi

    return 0
}

### loadLoaderMenus - Load the menu arrays of the Loader
loadLoaderMenus() {
    # MENU_LOADER
    MENU_LOADER_COL1=(LOADER_BACK_COL1 "" CORE_LOAD_COL1 CORE_LOAD_GAME_COL1 "" CORE_VIEW_LAYOUTS_COL1
        CORE_VIEW_GAMES_COL1 "" CORE_NOTES_COL1 "")

    MENU_LOADER_COL2=(LOADER_BACK_COL2 "" CORE_LOAD_COL2 CORE_LOAD_GAME_COL2 "" CORE_VIEW_LAYOUTS_COL2
        CORE_VIEW_GAMES_COL2 "" LOADER_NOTES_COL2 "")

    MENU_LOADER_KEYS=("X" "-" "L" "E" "-" "V" "G" "-" "N" "--")

    MENU_LOADER_STATES=("MENU_HOME" "MENU_CORE_MAIN" "MENU_LOAD_SLOT" "MENU_LOAD_GAME" "MENU_CORE_MAIN"
        "MENU_SHOW_LAYOUTS" "MENU_SHOW_GAMES" "MENU_CORE_MAIN" "MENU_SHOW_NOTES" "MENU_CORE_MAIN")

    # MENU_LOADER_CORES
    MENU_LOADER_CORES_COL1=(LOADER_BACK_GAMEPADS "")

    MENU_LOADER_CORES_KEYS=("X" "-")

    MENU_LOADER_CORES_STATES=("MENU_SELECT_GAMEPAD" "MENU_HOME")
}

### formatLoaderMenus - Align the menus of the Loader in RAM, without changing the menu files of GCM
formatLoaderMenus() {
    local data_dir
    local menu_item

    data_dir="$GCM_DAT"
    GCM_DAT="$GCM_TMP"

    rm -f "${GCM_DAT}/MENUS_COL1.txt" "${GCM_DAT}/MENUS_COL2.txt" "${GCM_DAT}/MENUS_ONLY_COL1.txt" 2>>"$ERR_OUT"

    for menu_item in MENU_LOADER MENU_LOADER_CORES; do
        addMenuSpaces "$menu_item"
    done

    source "${GCM_DAT}/MENUS_COL1.txt"
    source "${GCM_DAT}/MENUS_COL2.txt"
    source "${GCM_DAT}/MENUS_ONLY_COL1.txt"

    GCM_DAT="$data_dir"
}

### checkLoaderRequirements - Check for at least one registered gamepad with a CORE and a saved SLOT
checkLoaderRequirements() {
    local line
    local core_path
    local slot_path
    local flag_gamepad
    local flag_core

    flag_gamepad="OFF"
    flag_core="OFF"

    if [ -f "$GCM_RGP" ]; then
        while IFS= read -r line || [ -n "$line" ]; do
            if [[ "$line" != ?????????" - "* ]]; then
                continue
            fi

            flag_gamepad="ON"

            for core_path in "${GCM_GPD}/${line:0:9}"/*; do
                if [ ! -d "$core_path" ] || [[ "$core_path" == *-stored ]]; then
                    continue
                fi

                flag_core="ON"

                for slot_path in "$core_path"/SLOT_*; do
                    if [ -d "$slot_path" ]; then
                        return 0
                    fi
                done
            done
        done <"$GCM_RGP"
    fi

    if [ "$flag_gamepad" = "OFF" ]; then
        showLoaderRequirement "${NO_GAMEPAD}." "$LOADER_OPEN_GCM"
    elif [ "$flag_core" = "OFF" ]; then
        showLoaderRequirement "$LOADER_NO_CORE" "$LOADER_OPEN_GCM"
    else
        showLoaderRequirement "$SLOTS_NOT_FOUND" "$LOADER_OPEN_GCM"
    fi

    return 1
}

### showLoaderRequirement - Show what is missing to use the Loader and close it
showLoaderRequirement() {
    MESSAGE_LN1=("$1")
    MESSAGE_LN2=("$2")
    MESSAGE_LN3=("$GCM_SCRIPT")
    showMessageAttention

    STATE="EXIT_SCRIPT"
    STATE_ARG_1="NO_QUESTION"
}

### showLoaderError - Show the only message stored in the Loader, when the GCM files are missing or outdated, and close it
showLoaderError() {
    EXIT="EXIT"
    TITLE=("$SLOGAN")
    MESSAGE_LN1=("ERROR: GCM files are missing or outdated.")
    MESSAGE_LN2=("Open %s once to fix it." "$GCM_SCRIPT")
    showDialogMessage

    STATE="EXIT_SCRIPT"
    STATE_ARG_1="NO_QUESTION"
}

# ====================================================== #
# === LOADER_MENUS - Gamepad, CORE and options screens #
# ====================================================== #

### menuLoaderGamepads - List the registered gamepads and select the default gamepad
menuLoaderGamepads() {
    local cancel_current
    local dialog_status

    MENU_CORE_OPEN="OFF"

    prepareGamepadMenu "$LOADER_GAMEPADS_MENU"

    cancel_current="$CANCEL"
    CANCEL="$HOME_EXIT_COL1"

    generateHeader "$MESSAGE_MENU" SHOW_CANCELL_BUTTON

    CANCEL="$cancel_current"

    generateMenuLines LINES_ARRAY COUNTER_LINES CUT_OUTPUT GAMEPAD

    ID_CHOICE=""
    MODEL_CHOICE=""

    runDialogRegisteredGamepads LOAD_GAMEPAD
    dialog_status="$?"

    STATE_ARG_1=""

    if [ "$dialog_status" -ne 0 ]; then
        STATE="EXIT_SCRIPT"
        return
    fi

    STATE="MENU_SELECT_GAMEPAD"

    if [ -z "$ID_CHOICE" ]; then
        return
    fi

    GAMEPAD_DIR="${GCM_GPD}/${ID_CHOICE}"
    FLAG_COUNTER_CORES="ON"
    counterCores

    if [ "$COUNTER_CORES" -eq 0 ]; then
        MESSAGE_LN1=("$LOADER_GAMEPAD_NO_CORE")
        MESSAGE_LN2=("$LOADER_OPEN_GCM")
        MESSAGE_LN3=("$GCM_SCRIPT")
        showMessageAttention
        return
    fi

    if [ "$ID_CHOICE" != "$ID" ] || [ "$CHOICE" != "1" ]; then
        recordGamepadData
        importSelectedGamepadData
    fi

    STATE="MENU_HOME"
    return
}

### menuLoaderCores - List the CORES of the selected gamepad
menuLoaderCores() {
    MENU_CORE_OPEN="OFF"
    FLAG_SLOT_CURRENT_CHECK="ON"
    FLAG_COUNTER_CORES="ON"

    counterCores

    if [ "$COUNTER_CORES" -eq 0 ]; then
        STATE="MENU_SELECT_GAMEPAD"
        return
    fi

    generateCoresData

    prepareMenu MENU_LOADER_CORES "$LIST_CORES_MENU" "$LINES_MENU" "$MENUS_WIDTH" "$((LINES_MENU - 7))"

    generateMenuLines LINES_CORES COUNTER_CORES

    runDialog CORE_CHOICE

    processMenuChoice MENU_LOADER_CORES

    if [ -n "$STATE" ]; then
        return
    fi

    if [ -z "$CORE" ]; then
        STATE="MENU_HOME"
        return
    fi

    STATE="MENU_CORE_MAIN"
    return
}

### menuLoaderCoreOptions - Show the loading options of the selected CORE
menuLoaderCoreOptions() {
    local message_dialog

    messageWait "$PROCESSING_DIALOG"

    MENU_CORE_OPEN="ON"
    CORE_DIR="${GCM_GPD}/${ID}/${CORE}"
    LAYOUT_TAG=""

    renameCoreDisplayIfNeeded "$CORE"

    if [ -f "${GCM_GPD}/${ID}/gamepad_tag.txt" ]; then
        readFileContent "${GCM_GPD}/${ID}/gamepad_tag.txt" LAYOUT_TAG
    fi

    checkCoreConfig "$CORE"

    if ! checkLoaderSlots; then
        STATE="MENU_HOME"
        return
    fi

    CURRENT=$(readIniValue selected_SLOT "${CORE_DIR}/${CORE}.cfg")
    checkCurrentSlotStatus

    SEPARATOR_MENU_UNDERLINE="$MENU_LOADER_SEPARATOR_UNDERLINE"

    prepareMenu MENU_LOADER "$CORE_MENU - $SELECT_OPTIONS" 18 "$MENUS_WIDTH" 11 CORE

    message_dialog="SLOTS:$COUNTER_SLOTS / LOADED SLOT:$CURRENT"
    calculateFooterSpaces "$message_dialog"

    DIALOG_ARGS+=("-" "${MENU_LEFT_SPACES}${message_dialog}${MENU_RIGHT_SPACES}")

    while true; do
        runDialog

        processMenuChoice MENU_LOADER

        if [ "$STATE" = "MENU_CORE_MAIN" ]; then
            continue
        fi

        break
    done
}

### menuLoaderNotes - Show the notes of the selected CORE and return to the options
menuLoaderNotes() {
    showNotes

    STATE="MENU_CORE_MAIN"
}

### checkLoaderSlots - Count the SLOTS and check their structure, without repairing or deleting anything
checkLoaderSlots() {
    local i

    countSlotFolders

    for ((i = 1; i <= COUNTER_SLOTS; i++)); do
        if [ ! -f "${CORE_DIR}/SLOT_${i}/LAYOUT.cfg" ] ||
            [ ! -f "${CORE_DIR}/SLOT_${i}/GAMES.cfg" ] ||
            ! hasMapFile "${CORE_DIR}/SLOT_${i}"; then

            MESSAGE_LN1=("$CORE_STRUCTURE_ERROR_1")
            MESSAGE_LN2=("$LOADER_FIX_SLOTS")
            MESSAGE_LN3=("$GCM_SCRIPT")
            showMessageAttention

            return 1
        fi
    done

    return 0
}

# ========================================================================= #
# === SHARED_FUNCTIONS - Functions shared with gamepad_config_manager.sh #
# ========================================================================= #

# === loading

### readFileContent - Read a whole file into a variable without trailing newlines (same result as $(cat FILE))
readFileContent() {
    local file
    local file_content

    # ARGUMENTS:
    file="$1"

    local -n content_target="$2"

    file_content=""
    IFS= read -r -d '' file_content <"$file" 2>>"$ERR_OUT"

    while [[ "$file_content" == *$'\n' ]]; do
        file_content="${file_content%$'\n'}"
    done

    content_target="$file_content"
}

### readIniValue - Read a value by key from gcm.ini or from the configuration file given as second argument
readIniValue() {
    local key
    local ini_file
    local line
    local value

    # ARGUMENTS:
    key="$1"
    ini_file="${2:-$GCM_INI}"

    while IFS= read -r line || [ -n "$line" ]; do
        line="${line#"${line%%[![:space:]]*}"}"

        if [[ "$line" == "${key}="* ]]; then
            value="${line%%[[:space:]]*}"
            value="${value#*=}"
            printf '%s\n' "${value%%=*}"
        fi
    done <"$ini_file" 2>>"$ERR_OUT"
}

### setIniValue - Set the value of a key in a configuration file
setIniValue() {
    local file
    local key
    local value

    # ARGUMENTS:
    file="$1"
    key="$2"
    value="$3"

    sed -i "s/^${key}=[^ ]*/${key}=${value}/" "$file" 2>>"$ERR_OUT"
}

### loadFontSize - Load font size (SMALL, MEDIUM, LARGE or extra large)
loadFontSize() {
    FONT_SIZE=$(readIniValue font_size)
}

### loadDialogSettings - Load dialog settings
loadDialogSettings() {
    # dialog theme
    INIT_COLOR=$(readIniValue initializing_gcm_color)
    THEME_COLOR=$(readIniValue dialogrc_theme_color)
    SELECTOR_COLOR=$(readIniValue dialogrc_selector_color)

    if [ -z "$THEME_COLOR" ]; then
        THEME_COLOR=BLUE
    fi
}

# === dialog settings

### initializeDialogSettingsDefinitions - Load strings used by generateDialogSettings
initializeDialogSettingsDefinitions() {
    # Dialog color themes and styles

    # ============ STYLES - NORMAL COLORS - DEFAULT ============ #
    THEME_DEFAULT_STYLE1=(BLACK WHITE YELLOW YELLOW YELLOW OFF ON)
    THEME_DEFAULT_STYLE2=(BLACK WHITE WHITE WHITE WHITE OFF OFF)
    THEME_DEFAULT_STYLE3=(BLACK WHITE BLUE BLUE BLUE OFF OFF)
    THEME_DEFAULT_STYLE4=(WHITE BLACK BLACK BLACK BLACK OFF OFF)
    THEME_DEFAULT_STYLE5=(GREEN WHITE WHITE WHITE WHITE OFF ON)
    THEME_DEFAULT_STYLE6=(RED WHITE WHITE WHITE WHITE OFF ON)

    # BLUE
    THEME_BLUE=(BLUE WHITE BLUE WHITE VALUE_4 BLACK WHITE DEFAULT BLACK VALUE_9 VALUE_10 BLACK VALUE_12 VALUE_13 BLUE BLACK WHITE WHITE VALUE_18 VALUE_19)
    THEME_BLUE_STYLE1=("${THEME_DEFAULT_STYLE1[@]}")
    THEME_BLUE_STYLE2=("${THEME_DEFAULT_STYLE2[@]}")
    THEME_BLUE_STYLE3=("${THEME_DEFAULT_STYLE3[@]}")
    THEME_BLUE_STYLE4=("${THEME_DEFAULT_STYLE4[@]}")
    THEME_BLUE_STYLE5=("${THEME_DEFAULT_STYLE5[@]}")
    THEME_BLUE_STYLE6=("${THEME_DEFAULT_STYLE6[@]}")
    THEME_BLUE_INIT=(33 37 34 37 32 31)

    # CYAN
    THEME_CYAN=(CYAN BLACK BLACK WHITE VALUE_4 BLACK WHITE BLACK BLACK VALUE_9 VALUE_10 BLACK VALUE_12 VALUE_13 CYAN BLACK WHITE WHITE VALUE_18 VALUE_19)
    THEME_CYAN_STYLE1=("${THEME_DEFAULT_STYLE1[@]}")
    THEME_CYAN_STYLE2=("${THEME_DEFAULT_STYLE2[@]}")
    THEME_CYAN_STYLE3=(BLACK WHITE CYAN CYAN CYAN OFF OFF)
    THEME_CYAN_STYLE4=("${THEME_DEFAULT_STYLE4[@]}")
    THEME_CYAN_STYLE5=("${THEME_DEFAULT_STYLE5[@]}")
    THEME_CYAN_STYLE6=("${THEME_DEFAULT_STYLE6[@]}")
    THEME_CYAN_INIT=(33 37 36 37 32 31)

    # GREEN
    THEME_GREEN=(GREEN BLACK GREEN WHITE VALUE_4 BLACK WHITE DEFAULT BLACK VALUE_9 VALUE_10 BLACK VALUE_12 VALUE_13 GREEN BLACK WHITE WHITE VALUE_18 VALUE_19)
    THEME_GREEN_STYLE1=("${THEME_DEFAULT_STYLE1[@]}")
    THEME_GREEN_STYLE2=("${THEME_DEFAULT_STYLE2[@]}")
    THEME_GREEN_STYLE3=(BLACK WHITE GREEN GREEN GREEN OFF OFF)
    THEME_GREEN_STYLE4=("${THEME_DEFAULT_STYLE4[@]}")
    THEME_GREEN_STYLE5=(BLUE WHITE WHITE WHITE WHITE OFF ON)
    THEME_GREEN_STYLE6=("${THEME_DEFAULT_STYLE6[@]}")
    THEME_GREEN_INIT=(33 37 32 37 34 31)

    # YELLOW
    THEME_YELLOW=(YELLOW WHITE YELLOW WHITE VALUE_4 BLACK WHITE DEFAULT BLACK VALUE_9 VALUE_10 BLACK VALUE_12 VALUE_13 YELLOW BLACK WHITE WHITE VALUE_18 VALUE_19)
    THEME_YELLOW_STYLE1=("${THEME_DEFAULT_STYLE1[@]}")
    THEME_YELLOW_STYLE2=("${THEME_DEFAULT_STYLE2[@]}")
    THEME_YELLOW_STYLE3=(BLACK YELLOW YELLOW YELLOW YELLOW OFF OFF)
    THEME_YELLOW_STYLE4=("${THEME_DEFAULT_STYLE4[@]}")
    THEME_YELLOW_STYLE5=("${THEME_DEFAULT_STYLE5[@]}")
    THEME_YELLOW_STYLE6=("${THEME_DEFAULT_STYLE6[@]}")
    THEME_YELLOW_INIT=(33 37 33 37 32 31)

    # MAGENTA
    THEME_MAGENTA=(MAGENTA WHITE MAGENTA WHITE VALUE_4 BLACK WHITE DEFAULT BLACK VALUE_9 VALUE_10 BLACK VALUE_12 VALUE_13 MAGENTA BLACK WHITE WHITE VALUE_18 VALUE_19)
    THEME_MAGENTA_STYLE1=("${THEME_DEFAULT_STYLE1[@]}")
    THEME_MAGENTA_STYLE2=("${THEME_DEFAULT_STYLE2[@]}")
    THEME_MAGENTA_STYLE3=(BLACK WHITE MAGENTA MAGENTA MAGENTA OFF OFF)
    THEME_MAGENTA_STYLE4=("${THEME_DEFAULT_STYLE4[@]}")
    THEME_MAGENTA_STYLE5=("${THEME_DEFAULT_STYLE5[@]}")
    THEME_MAGENTA_STYLE6=("${THEME_DEFAULT_STYLE6[@]}")
    THEME_MAGENTA_INIT=(33 37 35 37 32 31)

    # RED
    THEME_RED=(RED WHITE WHITE WHITE VALUE_4 WHITE WHITE BLACK BLACK VALUE_9 VALUE_10 BLACK VALUE_12 VALUE_13 RED BLACK WHITE WHITE VALUE_18 VALUE_19)
    THEME_RED_STYLE1=("${THEME_DEFAULT_STYLE1[@]}")
    THEME_RED_STYLE2=("${THEME_DEFAULT_STYLE2[@]}")
    THEME_RED_STYLE3=(BLACK WHITE RED RED RED OFF OFF)
    THEME_RED_STYLE4=("${THEME_DEFAULT_STYLE4[@]}")
    THEME_RED_STYLE5=(GREEN BLACK WHITE WHITE WHITE OFF ON)
    THEME_RED_STYLE6=(BLUE WHITE WHITE WHITE WHITE OFF ON)
    THEME_RED_INIT=(33 37 31 37 32 34)

    # BLACK_WHITE
    THEME_BLACK_WHITE=(WHITE BLACK BLACK BLACK VALUE_4 BLACK WHITE DEFAULT BLACK VALUE_9 VALUE_10 BLACK VALUE_12 VALUE_13 WHITE WHITE WHITE WHITE VALUE_18 VALUE_19)
    THEME_BLACK_WHITE_STYLE1=("${THEME_DEFAULT_STYLE1[@]}")
    THEME_BLACK_WHITE_STYLE2=("${THEME_DEFAULT_STYLE2[@]}")
    THEME_BLACK_WHITE_STYLE3=(MAGENTA WHITE WHITE WHITE WHITE OFF OFF)
    THEME_BLACK_WHITE_STYLE4=(YELLOW BLACK BLACK BLACK BLACK OFF OFF)
    THEME_BLACK_WHITE_STYLE5=(BLACK WHITE GREEN GREEN GREEN OFF ON)
    THEME_BLACK_WHITE_STYLE6=("${THEME_DEFAULT_STYLE6[@]}")
    THEME_BLACK_WHITE_INIT=(33 37 35 33 32 31)

    # ============= STYLES - NEON COLORS - DEFAULT ============= #
    THEME_NEON_DEFAULT_STYLE1=(RED WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_DEFAULT_STYLE2=(WHITE BLACK BLACK BLACK BLACK ON OFF)
    THEME_NEON_DEFAULT_STYLE3=(BLUE WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_DEFAULT_STYLE4=(WHITE BLACK BLACK BLACK BLACK ON OFF)
    THEME_NEON_DEFAULT_STYLE5=(GREEN WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_DEFAULT_STYLE6=(MAGENTA WHITE WHITE WHITE WHITE ON ON)

    # NEON_BLUE
    THEME_NEON_BLUE=(DEFAULT BLUE BLUE BLUE VALUE_4 BLUE BLUE BLUE DEFAULT VALUE_9 VALUE_10 DEFAULT VALUE_12 VALUE_13 DEFAULT DEFAULT DEFAULT BLUE VALUE_18 VALUE_19)
    THEME_NEON_BLUE_STYLE1=("${THEME_NEON_DEFAULT_STYLE1[@]}")
    THEME_NEON_BLUE_STYLE2=("${THEME_NEON_DEFAULT_STYLE2[@]}")
    THEME_NEON_BLUE_STYLE3=("${THEME_NEON_DEFAULT_STYLE3[@]}")
    THEME_NEON_BLUE_STYLE4=("${THEME_NEON_DEFAULT_STYLE4[@]}")
    THEME_NEON_BLUE_STYLE5=("${THEME_NEON_DEFAULT_STYLE5[@]}")
    THEME_NEON_BLUE_STYLE6=("${THEME_NEON_DEFAULT_STYLE6[@]}")
    THEME_NEON_BLUE_INIT=(31 37 34 37 32 35)

    # NEON_CYAN
    THEME_NEON_CYAN=(DEFAULT CYAN CYAN CYAN VALUE_4 CYAN CYAN CYAN DEFAULT VALUE_9 VALUE_10 DEFAULT VALUE_12 VALUE_13 DEFAULT DEFAULT DEFAULT CYAN VALUE_18 VALUE_19)
    THEME_NEON_CYAN_STYLE1=("${THEME_NEON_DEFAULT_STYLE1[@]}")
    THEME_NEON_CYAN_STYLE2=("${THEME_NEON_DEFAULT_STYLE2[@]}")
    THEME_NEON_CYAN_STYLE3=(CYAN WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_CYAN_STYLE4=("${THEME_NEON_DEFAULT_STYLE4[@]}")
    THEME_NEON_CYAN_STYLE5=("${THEME_NEON_DEFAULT_STYLE5[@]}")
    THEME_NEON_CYAN_STYLE6=("${THEME_NEON_DEFAULT_STYLE6[@]}")
    THEME_NEON_CYAN_INIT=(31 37 36 37 32 35)

    # NEON_GREEN
    THEME_NEON_GREEN=(DEFAULT GREEN GREEN GREEN VALUE_4 GREEN GREEN GREEN DEFAULT VALUE_9 VALUE_10 DEFAULT VALUE_12 VALUE_13 DEFAULT DEFAULT DEFAULT GREEN VALUE_18 VALUE_19)
    THEME_NEON_GREEN_STYLE1=("${THEME_NEON_DEFAULT_STYLE1[@]}")
    THEME_NEON_GREEN_STYLE2=("${THEME_NEON_DEFAULT_STYLE2[@]}")
    THEME_NEON_GREEN_STYLE3=(GREEN WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_GREEN_STYLE4=("${THEME_NEON_DEFAULT_STYLE4[@]}")
    THEME_NEON_GREEN_STYLE5=(BLUE WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_GREEN_STYLE6=("${THEME_NEON_DEFAULT_STYLE6[@]}")
    THEME_NEON_GREEN_INIT=(31 37 32 37 34 35)

    # NEON_YELLOW
    THEME_NEON_YELLOW=(DEFAULT YELLOW YELLOW YELLOW VALUE_4 YELLOW YELLOW YELLOW DEFAULT VALUE_9 VALUE_10 DEFAULT VALUE_12 VALUE_13 DEFAULT DEFAULT DEFAULT YELLOW VALUE_18 VALUE_19)
    THEME_NEON_YELLOW_STYLE1=("${THEME_NEON_DEFAULT_STYLE1[@]}")
    THEME_NEON_YELLOW_STYLE2=("${THEME_NEON_DEFAULT_STYLE2[@]}")
    THEME_NEON_YELLOW_STYLE3=(YELLOW WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_YELLOW_STYLE4=("${THEME_NEON_DEFAULT_STYLE4[@]}")
    THEME_NEON_YELLOW_STYLE5=("${THEME_NEON_DEFAULT_STYLE5[@]}")
    THEME_NEON_YELLOW_STYLE6=("${THEME_NEON_DEFAULT_STYLE6[@]}")
    THEME_NEON_YELLOW_INIT=(31 37 33 37 32 35)

    # NEON_MAGENTA
    THEME_NEON_MAGENTA=(DEFAULT MAGENTA MAGENTA MAGENTA VALUE_4 MAGENTA MAGENTA MAGENTA DEFAULT VALUE_9 VALUE_10 DEFAULT VALUE_12 VALUE_13 DEFAULT DEFAULT DEFAULT MAGENTA VALUE_18 VALUE_19)
    THEME_NEON_MAGENTA_STYLE1=("${THEME_NEON_DEFAULT_STYLE1[@]}")
    THEME_NEON_MAGENTA_STYLE2=("${THEME_NEON_DEFAULT_STYLE2[@]}")
    THEME_NEON_MAGENTA_STYLE3=(MAGENTA WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_MAGENTA_STYLE4=("${THEME_NEON_DEFAULT_STYLE4[@]}")
    THEME_NEON_MAGENTA_STYLE5=("${THEME_NEON_DEFAULT_STYLE5[@]}")
    THEME_NEON_MAGENTA_STYLE6=(BLUE WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_MAGENTA_INIT=(31 37 35 37 32 35)

    # NEON_RED
    THEME_NEON_RED=(DEFAULT RED RED RED VALUE_4 RED RED RED DEFAULT VALUE_9 VALUE_10 DEFAULT VALUE_12 VALUE_13 DEFAULT DEFAULT DEFAULT RED VALUE_18 VALUE_19)
    THEME_NEON_RED_STYLE1=("${THEME_NEON_DEFAULT_STYLE1[@]}")
    THEME_NEON_RED_STYLE2=("${THEME_NEON_DEFAULT_STYLE2[@]}")
    THEME_NEON_RED_STYLE3=(WHITE RED RED RED RED ON ON)
    THEME_NEON_RED_STYLE4=("${THEME_NEON_DEFAULT_STYLE4[@]}")
    THEME_NEON_RED_STYLE5=(BLUE WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_RED_STYLE6=("${THEME_NEON_DEFAULT_STYLE6[@]}")
    THEME_NEON_RED_INIT=(31 37 31 37 34 35)

    # NEON_WHITE
    THEME_NEON_WHITE=(DEFAULT WHITE WHITE BLACK VALUE_4 WHITE WHITE WHITE DEFAULT VALUE_9 VALUE_10 DEFAULT VALUE_12 VALUE_13 DEFAULT DEFAULT DEFAULT WHITE VALUE_18 VALUE_19)
    THEME_NEON_WHITE_STYLE1=("${THEME_NEON_DEFAULT_STYLE1[@]}")
    THEME_NEON_WHITE_STYLE2=("${THEME_NEON_DEFAULT_STYLE2[@]}")
    THEME_NEON_WHITE_STYLE3=("${THEME_NEON_DEFAULT_STYLE3[@]}")
    THEME_NEON_WHITE_STYLE4=(YELLOW WHITE WHITE WHITE WHITE ON ON)
    THEME_NEON_WHITE_STYLE5=("${THEME_NEON_DEFAULT_STYLE5[@]}")
    THEME_NEON_WHITE_STYLE6=("${THEME_NEON_DEFAULT_STYLE6[@]}")
    THEME_NEON_WHITE_INIT=(31 37 34 33 32 35)

    # dialogrc template
    DIALOGRC_TEMPLATE="UEsDBBQAAgAIAHubBl3ODQzJWQMAAKgMAAAIAAAAZGlhbG9ncmOlVttu2zAMffdXEOlLCyRBm3VX
bCuyS4ACbQps6V4DxWZtoYpk6NKuwD5+lHyp7dqouwUIbIo8R0cyReogOoAfTs4s3yPESt7w1Glm
uZJwwwXCjdKQcCZUGh1Q6NJZtSd3zIR4gBQlUjAmsHuASREGs1mskQZnOoaPnuPzxEMJvHnI0YC6
gTsmHJoPYXDt9jvU4H8zgI8ymJ/J8dNqLtPKMTHBJCr4opRAJivE1frP1WrlEUtLMTtnMTgOSTqm
WjmZTHcsvi1fM55mgv727Cjys6AFZnKM7axY9jwqTPgEx1WAwZyRl7bCk8LeCctz2px7nqRoaUnO
5s4ezaMyELeFhzgmk4rEst1MoExtVrBY/G136ncYp42/Q21oeiKhgS0FVgIu2S2GIKuZD2IifJQ4
w/hWcGOngDaeT4HLWLiEQjMEPz6P7rjhdsst7g2R0SYFKRlL1H35TYEEoDmDTcYNMGEUWKclLUhS
Lgil55EzuDUFpKbYUEzhB+PyXGkLV2sgy/s9IPjCnOswJSUElojIBKMIoYjDX8uL6+/b0+m376vl
9cVmerU+asgsMcHoYt5Ni+f78nnyPiC/1Ssr0cVSu+hFhRpEW24FlhzhvUvxthZQim6Ad0onlNYF
ujC68Fe1ghK+jC2/Q6AMtkpGxWPLwmAXe3Jcgl+Xz8VxoDiXrElSzV9QcdlPNrAVLTlwiw9tNhoY
EvdqnLheyv8SKdgORZszDP2n0EHaF4o9l1QmGpnJvU3mi+Gt7KpZ+tNsgOwnMh1nDTEmDPSoOa2A
rwcZmkflkWfcoWnQtJb1yDPy+Kx8v8oV1TzfvbhMqEv5ml3QVY5t7XhW2SVK19igPZnjP1YNbi2q
4hi5pHOq3dVXptfRn1ZQA6OuzDtwUzqenIOT/nOwYWlV/1j60sltC/wvUz/WB8/gi8M/SHhKMijl
tF/KV99pG3kQOu9LpcS9JINS3nVz8ToHpnXdEV0wBkW8qTuSupctYDISGDIvQ5HP/D2lkUR+bDBv
3/YWZ7qu7KFB4+2qIvvh51e/6mPogw4p+YF0g5B0ZQ1aGuciMIXDocuQobJwsuhp8ylzaVX4wnsX
/ebZa0ZRChatq8JiJE23Iyz6W8JYuieleDFQi8cSdorgorcKjiL7C1BLAQI/AxQAAgAIAHubBl3O
DQzJWQMAAKgMAAAIAAAAAAAAAAAAAAC0gQAAAABkaWFsb2dyY1BLBQYAAAAAAQABADYAAAB/AwAA
AAA="

    DIALOGRC_DEFAULT="UEsDBBQAAgAIAGZ0Gl2ohq2gZAMAAEsLAAAIAAAAZGlhbG9ncmONVt9P4zAMfu9fYY0XkLbptMcT
d2jAuEMHmwRDiKcp60wbkSVVfsAh3R9/TtpuTbsCSEi1/X224zj2jpIjuHNyZPkWIVXymWdOM8uV
hGcuEJ6Vhg1nQmXJEUGnzqotmVMmxDtkKJHAuIH1OwxKGIxGqUZSjnQKp97Hz4GnEnn5XqAB9Qyv
TDg034Ny7rZr1OD/RgCnMog/yXBvNZdZbRiYIJIrOFdKIJM1YzH/t7i68oypJczaWQyGY0odM62c
3AzXLH2pPnOe5YL+7dmQRNSCSzwbanxFbfDsJPGR0QIzBaZ2VJZinJQi/IBvNcBgwchK5fGBYOuE
5QUV7I1vMrR0TGcLZ0/GSQXEVWkhH4NB7cSy9UigzGxeerH4167V36Cny/A5UXhyQooVAesEbtkL
BpDVzIOYCBeV5pi+CG7sENCm4yFwmQq3IWiO4PXj5JUbblfc4taQMypcSCVnG/VW3TNQAmjOYJlz
A0wYBdZpSQeS1B9C6XHiDK5MSdm5WBKmtINxRaG0hcUcSPJ2Twi2EHMeQlKTYMVITBBKCCGOL56m
8+H5zfTiz3AxP2lkWMGDsIeXyAh/uTtKxSnP1uY8/r5ezoaUYptkuRVYUcN3k/kwq4mdYGulqacq
YinsmSUpok5Ty18RqGltXd+kFFYsmNrsEL0iX0vWT+ey5aBZgW7oF3yP+aRop3AgsUNpHHTVSef4
bnbZqn+ckWBrFLGjoOoU5ml2c7N4/LAyvb66aUWNUXujl9zoJe5lEntLuydE/bDjtRqjTb9HptO8
EdAExUcRG5Rm6+6JcRM3pBY7SnhPb2XcFL2DK78qCkWjxS8OLje0IPxoLAG1YbUz9CVyi9I1zr0l
8aNT7+BR1jXrk5yvaQbWF0OfH5RW0OinHcdbBFMZPnsfS5bVk4Rl/VdQRbERui9G9yXUkfavz/P9
02tRu6+xE7/ro5NHeL7NJ3fhd0/j7sIu+ryo6UHaV0v7UADTercYXBD2Of66m83mrVmt3mTE2cSc
potdl+QoipHfzY3r97rucA4rKB5ntJi30CB7uT6IV392xqtD/IhYRQ9bszrmHdKKlPQTLURvdG5g
h/bVFaS1dvs2W8ZcVo+V8N3XyZ1tOInW4eTLU3NyeGxOvjIEYw/tOTb56kSZHBwpPfT/UEsBAj8D
FAACAAgAZnQaXaiGraBkAwAASwsAAAgAAAAAAAAAAAAAALSBAAAAAGRpYWxvZ3JjUEsFBgAAAAAB
AAEANgAAAIoDAAAAAA=="
}

### extractBase64Zip - Decode a base64 variable into a zip file, extract it and remove the zip
extractBase64Zip() {
    local variable_name
    local zip_file
    local target_dir

    # ARGUMENTS:
    variable_name="$1"
    zip_file="$2"
    target_dir="$3"

    echo "${!variable_name}" | base64 --decode >"$zip_file" 2>>"$ERR_OUT" &&
        unzip -d "$target_dir" "$zip_file" >/dev/null 2>&1 &&
        rm -f "$zip_file" 2>>"$ERR_OUT"
}

### generateDialogSettings - Generate visual settings of the dialog
generateDialogSettings() {
    local apply_theme_color
    local apply_selector_color

    # Generate dialogrc
    if [ "$THEME_COLOR" != "DEFAULT" ]; then
        if [ ! -f "${GCM_CFG}/dialogrc" ]; then
            extractDialogString DIALOGRC_TEMPLATE
            apply_theme_color="THEME_${THEME_COLOR}"
            apply_selector_color="THEME_${THEME_COLOR}_STYLE${SELECTOR_COLOR}"
            applyColorTheme "$apply_theme_color" "$apply_selector_color"
        fi
    else
        if [ ! -f "${GCM_CFG}/dialogrc" ]; then
            extractDialogString DIALOGRC_DEFAULT
        fi
    fi

    # Export DIALOG config
    export DIALOGRC="${GCM_CFG}/dialogrc"
}

### extractDialogString - Extract a DIALOGRC string
extractDialogString() {
    local dialog_string

    # ARGUMENTS:
    dialog_string="$1"

    extractBase64Zip "$dialog_string" "${GCM_CFG}/${dialog_string}.zip" "$GCM_CFG"
}

### applyColorTheme - Set colors in dialogrc
applyColorTheme() {
    local apply_theme_color
    local apply_selector_color
    local total_colors
    local apply_color
    local sed_commands
    local i

    # ARGUMENTS:
    apply_theme_color="$1"
    apply_selector_color="$2"

    local -n theme_colors="$apply_theme_color"
    local -n selector_colors="$apply_selector_color"

    theme_colors[4]="${selector_colors[0]}"
    theme_colors[9]="${selector_colors[1]}"
    theme_colors[10]="${selector_colors[2]}"
    theme_colors[12]="${selector_colors[3]}"
    theme_colors[13]="${selector_colors[4]}"
    theme_colors[18]="${selector_colors[5]}"
    theme_colors[19]="${selector_colors[6]}"

    total_colors="${#theme_colors[@]}"
    sed_commands=""

    for ((i = total_colors; i >= 1; i--)); do
        apply_color="${theme_colors[$((i - 1))]}"
        sed_commands+="s/VALUE_$i/$apply_color/g;"
    done

    if [ -n "$sed_commands" ]; then
        sed -i "$sed_commands" "${GCM_CFG}/dialogrc" 2>>"$ERR_OUT"
    fi
}

# === menuCoreMain options

### menuLoadSlot - Set SLOT as default MiSTer CORE configuration
menuLoadSlot() {
    messageWait "$PROCESSING_DIALOG"

    if ! checkCounterSlots; then
        return
    fi

    generateSlotHeader "$LOAD_SLOT_MENU"
    generateLayoutsRun

    if ! storeChoiceAndClean; then
        STATE="MENU_CORE_MAIN"
        return
    fi

    case "$CHOICE" in
    "-")
        STATE="MENU_LOAD_SLOT"
        ;;
    "")
        STATE="MENU_CORE_MAIN"
        ;;
    *)
        if ! checkMapFiles SLOT "$CHOICE"; then
            return
        fi

        MESSAGE_LN1=("$ACTION: $LOAD_SLOT_ACTION")
        MESSAGE_LN2=("SLOT: $CHOICE --> $CORE")
        MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

        if yesNoDialog; then
            copySlotMapsToMister "$CHOICE"
            checkExtraMisterMaps "$CHOICE"
            setIniValue "${CORE_DIR}/${CORE}.cfg" selected_SLOT "$CHOICE"
            CURRENT="$CHOICE"

            MESSAGE_LN2=("$LOAD_SLOT_COMPLETED" "$CHOICE")
            showMessageActionDone

            FLAG_SLOT_CURRENT_CHECK="OFF"
        else
            showMessageActionCanceled
        fi

        STATE="MENU_CORE_MAIN"
        ;;
    esac

    return
}

### menuLoadGameSlot - Load the SLOT associated with the selected game
menuLoadGameSlot() {
    local i
    local line
    local game
    local slot
    local display
    local tab
    local game_count
    local game_index
    local title_formatted
    local slot_selected
    local game_entries
    local sorted_games
    local entry

    messageWait "$PROCESSING_DIALOG"

    if ! checkCounterSlots; then
        return
    fi

    printf -v tab "\t"

    game_entries=()
    sorted_games=()

    for ((i = 1; i <= COUNTER_SLOTS; i++)); do
        if [ ! -f "${CORE_DIR}/SLOT_${i}/GAMES.cfg" ]; then
            continue
        fi

        while IFS= read -r line; do
            OUTPUT="$line"
            game_entries+=("${OUTPUT}${tab}${i}")
        done <"${CORE_DIR}/SLOT_${i}/GAMES.cfg"
    done

    if [ "${#game_entries[@]}" -gt 0 ]; then
        while IFS= read -r entry; do
            sorted_games+=("$entry")
        done < <(printf '%s\n' "${game_entries[@]}" | sort -t "$tab" -k 1,1 -k 2,2n 2>>"$ERR_OUT")
    fi

    game_count="${#sorted_games[@]}"

    if [ "$game_count" -eq 0 ]; then
        {
            echo " "
            echo "$SHOW_GAMES_EMPTY_LIST"
        } >"$TMP_FILE" 2>>"$ERR_OUT"

        LINES_MENU=10
        adjustLinesMenuSize

        TITLE=("%s - %s" "$CORE_DISPLAY" "$MODEL_CUT")
        formatMessage

        dialog --exit-label "$EXIT" --title "$TITLE_FORMATTED" \
            --textbox "$TMP_FILE" "$LINES_MENU" 70

        rm -f "$TMP_FILE" 2>>"$ERR_OUT"

        STATE="MENU_CORE_MAIN"
        return
    fi

    LINES_MENU=$((game_count + 7))
    PARAM_2=70
    PARAM_3=$((LINES_MENU - 7))
    adjustLinesMenuSize

    printf -v title_formatted "%s - %s" "$CORE_DISPLAY" "$MODEL_CUT"

    DIALOG_ARGS=(--ok-label "$OK" --cancel-label "$CANCEL" --clear --no-tags --stdout
        --title "$title_formatted" --menu " ${LOAD_GAME_SLOT_MENU}" "$LINES_MENU" "$PARAM_2" "$PARAM_3")

    game_index=0

    for entry in "${sorted_games[@]}"; do
        ((game_index++))

        game="${entry%%"$tab"*}"
        slot="${entry#*"$tab"}"

        getSlotIndicator "$slot"

        printf -v display "%s %-52.52s SLOT %-3s" "$SLOT_INDICATOR" "$game" "$slot"

        DIALOG_ARGS+=("$game_index" "$display")
    done

    executeDialogArgs

    if ! storeChoiceAndClean; then
        STATE="MENU_CORE_MAIN"
        return
    fi

    case "$CHOICE" in
    "")
        STATE="MENU_CORE_MAIN"
        ;;
    *)
        slot_selected=""
        game_index=0

        for entry in "${sorted_games[@]}"; do
            ((game_index++))

            if [ "$game_index" = "$CHOICE" ]; then
                slot="${entry#*"$tab"}"
                slot_selected="$slot"
                break
            fi
        done

        if [ -z "$slot_selected" ]; then
            STATE="MENU_CORE_MAIN"
            return
        fi

        if ! checkMapFiles SLOT "$slot_selected"; then
            return
        fi

        MESSAGE_LN1=("$ACTION: $LOAD_SLOT_ACTION")
        MESSAGE_LN2=("SLOT: $slot_selected --> $CORE")
        MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

        if yesNoDialog; then
            copySlotMapsToMister "$slot_selected"
            checkExtraMisterMaps "$slot_selected"

            setIniValue "${CORE_DIR}/${CORE}.cfg" selected_SLOT "$slot_selected"

            CURRENT="$slot_selected"

            MESSAGE_LN2=("$LOAD_SLOT_COMPLETED" "$slot_selected")
            showMessageActionDone

            FLAG_SLOT_CURRENT_CHECK="OFF"
        else
            showMessageActionCanceled
        fi

        STATE="MENU_CORE_MAIN"
        ;;
    esac

    return
}

### menuShowLayouts - Show 'layouts' (button maps) for each SLOT
menuShowLayouts() {
    local option
    local flag_new_slot
    local index
    local i
    local layouts_lines
    local position
    local type

    # ARGUMENTS:
    option="$1"

    STATE="MENU_CORE_MAIN"

    if [ -n "$option" ] && [ "$option" != "ADD_SLOT" ]; then
        STATE="$option"
    fi

    if [ "$option" = "ADD_SLOT" ]; then
        flag_new_slot="ADD_SLOT"
    else
        flag_new_slot=""
    fi

    # RESET MAIN ARGUMENTS:
    STATE_ARG_1=""

    index=0

    messageWait "$PROCESSING_DIALOG"

    if ! checkCounterSlots; then
        return
    fi

    {
        if [ "$COUNTER_SLOTS" -lt 20 ]; then
            echo ""
        fi
        echo "    SLOT  $LAYOUT_TAG        $COMMENTS_2"
        echo "    ----  ------------------------------------------ --------------------"
    } >"$TMP_FILE" 2>>"$ERR_OUT"

    for ((i = 1; i <= COUNTER_SLOTS; i++)); do
        getSlotIndicator "$i"

        if [ "$index" = 20 ]; then
            {
                echo ""
                echo "    SLOT  $LAYOUT_TAG        $COMMENTS_2"
                echo "    ----  ------------------------------------------ --------------------"
            } >>"$TMP_FILE" 2>>"$ERR_OUT"
            index=0
        fi

        ((index++))
        layouts_lines=$(<"${CORE_DIR}/SLOT_${i}/LAYOUT.cfg")
        printf -v position "%3d" "$i"
        CHOICE="$i"

        if ! checkMapFiles SLOT "$i"; then
            return
        fi

        if [ "$TYPE" = "v4" ] || [ "$TYPE" = "v3" ] || [ "$TYPE" = "v4_v3" ]; then
            type="J"
        elif [ "$TYPE" = "v1" ] || [ "$TYPE" = "jk" ] || [ "$TYPE" = "v1_jk" ]; then
            type="R"
        else
            type="A"
        fi

        if [ "$i" = "$COUNTER_SLOTS" ] && [ "$flag_new_slot" = "ADD_SLOT" ]; then
            echo "${SLOT_INDICATOR} ${type} ${position})  ${NEW_SLOT_CREATED}" >>"$TMP_FILE" 2>>"$ERR_OUT"
        else
            echo "${SLOT_INDICATOR} ${type} ${position})  ${layouts_lines}" >>"$TMP_FILE" 2>>"$ERR_OUT"
        fi
    done

    LINES_MENU=$((COUNTER_SLOTS + 8))
    adjustLinesMenuSize

    TITLE=("%s - %s" "$CORE_DISPLAY" "$MODEL_CUT")
    formatMessage

    dialog --exit-label "$EXIT" --title "$TITLE_FORMATTED" --textbox "$TMP_FILE" "$LINES_MENU" 77
    rm -f "$TMP_FILE" 2>>"$ERR_OUT"

    return
}

### menuShowGames - Show the 'game list' for each SLOT
menuShowGames() {
    local i
    local line
    local lines_text
    local games_lines

    messageWait "$PROCESSING_DIALOG"

    if ! checkCounterSlots; then
        return
    fi

    games_lines=("")

    for ((i = 1; i <= COUNTER_SLOTS; i++)); do
        getSlotIndicator "$i"

        while IFS= read -r line; do
            OUTPUT="$line"
            games_lines+=("${SLOT_INDICATOR} ${OUTPUT} - ${i}")
        done <"${CORE_DIR}/SLOT_${i}/GAMES.cfg"
    done

    printf '%s\n' "${games_lines[@]}" | sort -k1.3 >"$TMP_FILE" 2>>"$ERR_OUT"

    lines_text="${#games_lines[@]}"
    LINES_MENU=$((lines_text + 5))
    adjustLinesMenuSize

    TITLE=("%s - %s" "$CORE_DISPLAY" "$MODEL_CUT")
    formatMessage

    if [ "${#games_lines[@]}" -eq 1 ]; then
        {
            echo " "
            echo "$SHOW_GAMES_EMPTY_LIST"
        } >"$TMP_FILE" 2>>"$ERR_OUT"
    fi

    dialog --exit-label "$EXIT" --title "$TITLE_FORMATTED" --textbox "$TMP_FILE" "$LINES_MENU" 70
    rm -f "$TMP_FILE" 2>>"$ERR_OUT"

    STATE="MENU_CORE_MAIN"
    return
}

### showNotes - Show the CORE notes, or a message if there are none
showNotes() {
    if [ ! -s "${CORE_DIR}/NOTES.txt" ] ||
        ! grep -q '[^[:space:]]' "${CORE_DIR}/NOTES.txt" 2>>"$ERR_OUT"; then

        MESSAGE_LN1=("$SHOW_NOTES_EMPTY")
        showMessageAttention
        return
    fi

    dialog --exit-label "$EXIT" --title "${CORE_DISPLAY} - ${MODEL_CUT}" \
        --textbox "${CORE_DIR}/NOTES.txt" 20 65
}

# === generate

### adjustLinesMenuSize - Limit LINES_MENU to a maximum of 26 lines
adjustLinesMenuSize() {
    if [ "$LINES_MENU" -gt 27 ]; then
        LINES_MENU=27
        PARAM_3=19
    fi
}

### generateHeader - Generate the header of the dialog menu
generateHeader() {
    local additional_option
    local message_menu
    local title
    local tittle_formatted
    local message_formatted

    # ARGUMENTS:
    # $1 = message to display in the --menu
    # $2 = total number of lines in the dialog
    # $3 = width of the dialog
    # $4 = size of the inner window frame (lines inside the dialog box)
    # $5 = additional options: INCREASE, SHOW_CANCELL_BUTTON or CORE

    additional_option="--no-cancel"
    title="$SLOGAN"

    # ARGUMENTS:
    if [ -n "$1" ]; then
        message_menu="$1"
    fi

    if [ -n "$2" ] && [ "$2" != "NULL" ] && [ "$2" != "SHOW_CANCELL_BUTTON" ]; then
        LINES_MENU="$2"
    elif [ "$2" = "SHOW_CANCELL_BUTTON" ]; then
        additional_option=""
    fi

    if [ -n "$3" ] && [ -n "$4" ]; then
        PARAM_2="$3"
        PARAM_3="$4"
    fi

    if [ "$5" = "INCREASE" ]; then
        LINES_MENU=$((COUNTER_LINES + LINES_MENU))
    elif [ "$5" = "SHOW_CANCELL_BUTTON" ]; then
        additional_option=""
    elif [ "$5" = "CORE" ]; then
        title="$CORE_DISPLAY"
    fi

    adjustLinesMenuSize

    if [ "$MENU_CORE_OPEN" = "ON" ] || [ "$FIRST_RUN" = "ON" ]; then
        printf -v tittle_formatted "%s - %s" "$title" "$MODEL_CUT"
    else
        printf -v tittle_formatted "%s - %s - %s" "$title" "$MODEL_CUT" "$ID"
    fi

    printf -v message_formatted " %s" "$message_menu"

    DIALOG_ARGS=(--ok-label "$OK" --cancel-label "$CANCEL" --clear)

    if [ -n "$additional_option" ]; then
        DIALOG_ARGS+=("$additional_option")
    fi

    DIALOG_ARGS+=(--no-tags --stdout --title "$tittle_formatted" --menu "$message_formatted" $LINES_MENU $PARAM_2 $PARAM_3)
}

### generateSlotHeader - Generate the dialog menu header in memory (DIALOG_ARGS)
generateSlotHeader() {
    local message_menu
    local title_formatted

    # ARGUMENTS:
    message_menu="$1"

    LINES_MENU=$((COUNTER_SLOTS + 8))
    PARAM_2=76
    PARAM_3=$((LINES_MENU - 7))
    adjustLinesMenuSize

    printf -v title_formatted "%s - %s" "$CORE_DISPLAY" "$MODEL_CUT"

    DIALOG_ARGS=(--ok-label "$OK" --cancel-label "$CANCEL" --clear --no-tags --stdout
        --title "$title_formatted" --menu " ${message_menu}" "$LINES_MENU" "$PARAM_2" "$PARAM_3")
}

### calculateFooterSpaces - Calculate left and right spaces to center message
calculateFooterSpaces() {
    local message_dialog
    local separator_length
    local spaces

    # ARGUMENTS:
    message_dialog="$1"

    separator_length="${#SEPARATOR_MENU_EQUAL}"

    spaces=$(((separator_length - ${#message_dialog}) / 2))
    printf -v MENU_LEFT_SPACES "%*s" "$spaces" ""

    spaces=$((separator_length - spaces - ${#message_dialog}))
    printf -v MENU_RIGHT_SPACES "%*s" "$spaces" ""
}

### addMenuSpaces - Add spaces to menu arrays to equalize their lengths
addMenuSpaces() {
    local menu_name
    local col1_name
    local col2_name
    local separator_name
    local string_name
    local string
    local max_col1
    local max_col2
    local col1_length
    local col2_length
    local spaces
    local line_length
    local separator_length
    local separator_equal
    local separator_underline
    local output_file
    local col1_file
    local col2_file
    local only_col1_file
    local i

    # ARGUMENTS:
    menu_name="$1"

    col1_name="${menu_name}_COL1"
    col2_name="${menu_name}_COL2"
    separator_name="${menu_name}_SEPARATOR"
    col1_file="${GCM_DAT}/MENUS_COL1.txt"
    col2_file="${GCM_DAT}/MENUS_COL2.txt"
    only_col1_file="${GCM_DAT}/MENUS_ONLY_COL1.txt"
    max_col1=0
    max_col2=0

    local -n col1="$col1_name"

    for ((i = 0; i < ${#col1[@]}; i++)); do
        string_name="${col1[$i]}"

        if [ -n "$string_name" ]; then
            string="${!string_name}"
            col1_length=${#string}

            if [ "$col1_length" -gt "$max_col1" ]; then
                max_col1="$col1_length"
            fi
        fi
    done

    if declare -p "$col2_name" &>/dev/null; then
        local -n col2="$col2_name"

        for ((i = 0; i < ${#col2[@]}; i++)); do
            string_name="${col2[$i]}"

            if [ -n "$string_name" ]; then
                string="${!string_name}"
                col2_length=${#string}

                if [ "$col2_length" -gt "$max_col2" ]; then
                    max_col2="$col2_length"
                fi
            fi
        done

        separator_length=$((max_col1 + 3 + max_col2))

        for ((i = 0; i < ${#col1[@]}; i++)); do
            string_name="${col1[$i]}"

            if [ -n "$string_name" ]; then
                string="${!string_name}"

                col1_length=${#string}
                spaces=$((max_col1 - col1_length))

                printf -v spaces '%*s' "$spaces" ""

                printf '%s="%s%s"\n' \
                    "$string_name" "$string" "$spaces" >>"$col1_file"
            fi
        done

        for ((i = 0; i < ${#col2[@]}; i++)); do
            string_name="${col2[$i]}"

            if [ -n "$string_name" ]; then
                string="${!string_name}"

                col2_length=${#string}
                line_length=$((max_col1 + 3 + col2_length))
                spaces=$((separator_length - line_length))

                printf -v spaces '%*s' "$spaces" ""

                printf '%s="%s%s"\n' \
                    "$string_name" "$string" "$spaces" >>"$col2_file"
            fi
        done

        output_file="$col2_file"

    else
        separator_length="$max_col1"

        for ((i = 0; i < ${#col1[@]}; i++)); do
            string_name="${col1[$i]}"

            if [ -n "$string_name" ]; then
                string="${!string_name}"

                col1_length=${#string}
                spaces=$((max_col1 - col1_length))

                printf -v spaces '%*s' "$spaces" ""

                printf '%s="%s%s"\n' \
                    "$string_name" "$string" "$spaces" >>"$only_col1_file"
            fi
        done

        output_file="$only_col1_file"
    fi

    printf -v separator_equal '%*s' "$separator_length" ""
    separator_equal=${separator_equal// /=}

    printf -v separator_underline '%*s' "$separator_length" ""
    separator_underline=${separator_underline// /_}

    printf '%s="%s"\n' \
        "${separator_name}_EQUAL" \
        "$separator_equal" >>"$output_file"

    printf '%s="%s"\n' \
        "${separator_name}_UNDERLINE" \
        "$separator_underline" >>"$output_file"
}

### generateMenu - Generate dialog items from menu arrays
generateMenu() {
    local menu_name
    local col1_name
    local col2_name
    local keys_name
    local string1_name
    local string1
    local string2_name
    local string2
    local i

    # ARGUMENTS:
    menu_name="$1"

    col1_name="${menu_name}_COL1"
    col2_name="${menu_name}_COL2"
    keys_name="${menu_name}_KEYS"

    local -n col1="$col1_name"
    local -n keys="$keys_name"

    if ! declare -p "$col2_name" &>/dev/null; then
        for ((i = 0; i < ${#col1[@]}; i++)); do
            if [ "${keys[$i]}" = "-" ]; then
                DIALOG_ARGS+=("-" "$SEPARATOR_MENU_EQUAL")
            elif [ "${keys[$i]}" = "--" ]; then
                DIALOG_ARGS+=("-" "$SEPARATOR_MENU_UNDERLINE")
            else
                string1_name="${col1[$i]}"
                string1="${!string1_name}"

                DIALOG_ARGS+=("${keys[$i]}" "${string1}")
            fi
        done

        return
    fi

    local -n col2="$col2_name"

    for ((i = 0; i < ${#col1[@]}; i++)); do
        if [ "${keys[$i]}" = "-" ]; then
            DIALOG_ARGS+=("-" "$SEPARATOR_MENU_EQUAL")
        elif [ "${keys[$i]}" = "--" ]; then
            DIALOG_ARGS+=("-" "$SEPARATOR_MENU_UNDERLINE")
        else
            string1_name="${col1[$i]}"
            string1="${!string1_name}"

            string2_name="${col2[$i]}"
            string2="${!string2_name}"

            DIALOG_ARGS+=("${keys[$i]}" "${string1} - ${string2}")
        fi
    done
}

### prepareMenu - Generate the header, set the separator and generate the items of the dialog menu
prepareMenu() {
    local prepare_menu_name
    local prepare_separator_variable

    # ARGUMENTS:
    prepare_menu_name="$1"
    prepare_separator_variable="${prepare_menu_name}_SEPARATOR_EQUAL"

    shift

    generateHeader "$@"

    SEPARATOR_MENU_EQUAL="${!prepare_separator_variable}"

    generateMenu "$prepare_menu_name"
}

### generateLayoutsRun - Generate layouts (button maps) in memory (DIALOG_ARGS) and run the menu
generateLayoutsRun() {
    local option_exclude_input
    local first_slot
    local i
    local output
    local position

    # ARGUMENTS:
    option_exclude_input="$1"
    first_slot="$2"

    DIALOG_ARGS+=("-" "       ${LAYOUT_TAG} -${LINE_TAG}${COMMENTS} ------")

    {
        for ((i = 1; i <= COUNTER_SLOTS; i++)); do
            getSlotIndicator "$i"

            if [ "$i" != "$first_slot" ] || [ "$option_exclude_input" != "EXCLUDE" ]; then
                { output=$(<"${CORE_DIR}/SLOT_${i}/LAYOUT.cfg"); } 2>>"$ERR_OUT"
                printf -v output "%-63.63s" "$output"
                printf -v position "%3d" "$i"
                DIALOG_ARGS+=("$i" "${SLOT_INDICATOR} ${position}) ${output}")
            else
                printf -v position "%3d" "$i"
                DIALOG_ARGS+=("-" "${SLOT_INDICATOR} ${position}) ${SELECTED}")
            fi
        done
    }

    executeDialogArgs
}

### generateMenuLines - Generate menu lines from arguments defining data and options
generateMenuLines() {
    local id
    local indicator
    local array_name
    local variable_name
    local cut_line
    local menu
    local output
    local output_length
    local spaces
    local i
    local item_count
    local separator_length
    local output_menu
    local output_spaces

    # ARGUMENTS:
    array_name="$1"    # Store the array name to be accessed dynamically
    variable_name="$2" # Store the name of the variable to be accessed indirectly
    cut_line="$3"      # Limit output to first 60 characters
    menu="$4"          # Define the menu type and alignment

    local -n menu_lines="$array_name"
    local -n menu_count="$variable_name"

    item_count="$menu_count"
    separator_length=0

    if [ "$menu" = "GAMEPAD" ]; then
        loadConnectedInputs

        for ((i = 0; i < item_count; i++)); do
            output="${menu_lines[$i]}"

            if [ "$cut_line" = "CUT_OUTPUT" ]; then
                output="${output:0:60}"
            fi

            output_length="${#output}"

            if [ "$output_length" -gt "$separator_length" ]; then
                separator_length="$output_length"
            fi
        done
    fi

    for ((i = 1; i <= item_count; i++)); do
        output="${menu_lines[$((i - 1))]}"

        if [ "$menu" = "GAMEPAD" ]; then
            id="${output:0:9}"

            if isGamepadConnected "$id"; then
                indicator="⇒ "
            else
                indicator="  "
            fi
        else
            indicator=""
        fi

        if [ "$cut_line" = "CUT_OUTPUT" ]; then
            output_menu="${output:0:60}"
        else
            output_menu="$output"
        fi

        if [ "$menu" = "GAMEPAD" ]; then
            output_length="${#output_menu}"
            spaces=$((separator_length - output_length))

            if [ "$spaces" -gt 0 ]; then
                printf -v output_spaces "%*s" "$spaces" ""
                output_menu="${output_menu}${output_spaces}"
            fi
        fi

        output_menu="${indicator}${output_menu}"

        DIALOG_ARGS+=("$i" "$output_menu")
    done
}

### generateLinesArray - Generate COUNTER_LINES and LINES_ARRAY from DIR_TARGET
generateLinesArray() {
    local dir_target
    local line

    # ARGUMENTS:
    dir_target="$1"

    sed -i '1{/^[[:space:]]*$/d}' "$dir_target" 2>>"$ERR_OUT"
    COUNTER_LINES=0
    LINES_ARRAY=()

    while IFS= read -r line; do
        LINES_ARRAY[COUNTER_LINES]="$line"
        ((COUNTER_LINES++))
    done <"$dir_target"
}

# === run and store

### runDialog - Execute the generated dialog menu and store CHOICE, STATUS_MESSAGE and CORE
runDialog() {
    local function_parameter

    # ARGUMENTS:
    function_parameter="$1"

    executeDialogArgs

    if [ "$function_parameter" = "CORE_CHOICE" ]; then
        CORE=""

        if [ "$STATUS_MESSAGE" -eq 0 ]; then
            if [[ "$CHOICE" =~ ^[0-9]+$ ]] && [ "$CHOICE" -ge 1 ]; then
                CORE="${CORES_NAMES[$((CHOICE - 1))]}"
            fi
        fi
    fi

    return "$STATUS_MESSAGE"
}

### processMenuChoice - Process selected menu choice
processMenuChoice() {
    local name
    local keys_name
    local states_name
    local state_data
    local args
    local i

    # ARGUMENTS:
    name="$1"

    keys_name="${name}_KEYS"
    states_name="${name}_STATES"

    local -n keys="$keys_name"

    # RESET MAIN ARGUMENTS:
    STATE=""
    STATE_ARG_1=""
    STATE_ARG_2=""

    for ((i = 0; i < ${#keys[@]}; i++)); do
        if [ "$CHOICE" = "${keys[$i]}" ]; then
            if [ -n "$states_name" ]; then
                local -n states="$states_name"

                state_data="${states[$i]}"

                STATE="${state_data%%/*}"

                if [ "$state_data" != "$STATE" ]; then
                    args="${state_data#*/}"

                    STATE_ARG_1="${args%%/*}"

                    if [ "$args" != "$STATE_ARG_1" ]; then
                        STATE_ARG_2="${args#*/}"
                    fi
                fi
            fi

            break
        fi
    done

    return
}

### storeChoiceAndClean - Check if the selection was confirmed (CHOICE is already stored by executeDialogArgs)
storeChoiceAndClean() {
    if [ "$STATUS_MESSAGE" -eq 1 ]; then
        return 1
    fi
}

# === gamepad

### prepareGamepadMenu - Start generating the menu with registered gamepads
prepareGamepadMenu() {
    local message_gamepad_menu
    local function_option
    local add_lines

    if [ "$SHOW_MESSAGE_PLEASE_WAIT" = "ON" ]; then
        messageWait "$PROCESSING_DIALOG"
    else
        SHOW_MESSAGE_PLEASE_WAIT="ON"
    fi

    # ARGUMENTS:
    message_gamepad_menu="$1"
    function_option="$2"

    if [ "$function_option" = "ADD_LINES" ]; then
        add_lines=2
    else
        add_lines=0
    fi

    generateLinesArray "$GCM_RGP"

    LINES_MENU=$((COUNTER_LINES + 7 + add_lines))
    MESSAGE_MENU="$message_gamepad_menu"
    PARAM_2="$MENUS_WIDTH"
    PARAM_3=$((LINES_MENU - 7))
}

### recordGamepadData - Register the gamepad, update SELECTED_GAMEPAD ID and MODEL, and sort
recordGamepadData() {
    {
        echo "ID=\"$ID_CHOICE\""
        echo "MODEL=\"$MODEL_CHOICE\""
    } >"$GCM_SGP" 2>>"$ERR_OUT"

    grep "^$ID_CHOICE " "$GCM_RGP" >"$TMP_SAFE" 2>>"$ERR_OUT"
    grep -v "^$ID_CHOICE " "$GCM_RGP" >>"$TMP_SAFE" 2>>"$ERR_OUT"
    mv "$TMP_SAFE" "$GCM_RGP" 2>>"$ERR_OUT"
}

### importSelectedGamepadData - Import the ID and MODEL of the registered controller
importSelectedGamepadData() {
    source "$GCM_SGP"
    MODEL_CUT="${MODEL:0:30}"
}

### loadConnectedInputs - Read once the uevent data of the input devices (CONNECTED_INPUTS, lowercase lines)
loadConnectedInputs() {
    local uevent_file
    local line

    CONNECTED_INPUTS=()

    for uevent_file in /sys/class/input/*/device/uevent; do
        if [ ! -f "$uevent_file" ]; then
            continue
        fi

        while IFS= read -r line || [ -n "$line" ]; do
            CONNECTED_INPUTS+=("${line,,}")
        done <"$uevent_file" 2>>"$ERR_OUT"
    done
}

### isGamepadConnected - Check if a gamepad ID (vendor_product) appears in CONNECTED_INPUTS
isGamepadConnected() {
    local gamepad_id
    local vendor
    local product
    local line

    # ARGUMENTS:
    gamepad_id="${1,,}"

    vendor="${gamepad_id%%_*}"
    product="${gamepad_id#*_}"

    for line in "${CONNECTED_INPUTS[@]}"; do
        if [[ "$gamepad_id" == *_* ]]; then
            if [[ "$line" == *"$vendor"*"$product"* ]]; then
                return 0
            fi
        elif [[ "$line" == *"$gamepad_id"* ]]; then
            return 0
        fi
    done

    return 1
}

### runDialogRegisteredGamepads - Show dialog with registered gamepads and/or save MODEL and ID
runDialogRegisteredGamepads() {
    local flag_load
    local status_message
    local gamepad_line

    # ARGUMENTS:
    flag_load="$1"

    # REPEAT DIALOG ON ESC:
    while true; do
        CHOICE=$(dialog "${DIALOG_ARGS[@]}")
        status_message="$?"

        [ "$status_message" -ne 255 ] && break
    done

    if [ "$status_message" -eq 1 ]; then
        STATE="MENU_GAMEPADS"
        return 1
    fi

    if [ "$flag_load" = "LOAD_GAMEPAD" ] && [[ "$CHOICE" =~ ^[0-9]+$ ]]; then
        gamepad_line=$(sed -n "${CHOICE}p" "$GCM_RGP" 2>>"$ERR_OUT")
        ID_CHOICE="${gamepad_line:0:9}"
        MODEL_CHOICE="${gamepad_line:12}"
    fi
}

# === message and dialog

### executeDialogArgs - Execute dialog with the arguments stored in DIALOG_ARGS and store CHOICE and STATUS_MESSAGE
executeDialogArgs() {
    while true; do
        CHOICE=$(dialog "${DIALOG_ARGS[@]}")
        STATUS_MESSAGE=$?

        if [ "$STATUS_MESSAGE" -ne 255 ]; then
            break
        fi
    done

    return "$STATUS_MESSAGE"
}

### messageInitializingGCM - Display an initialization message
messageInitializingGCM() {
    local color
    local selector
    local theme_name
    local -n theme
    local font_color
    local message

    selector="$SELECTOR_COLOR"
    ((selector--))

    theme_name="THEME_${THEME_COLOR}_INIT"
    theme="$theme_name"
    color="${INIT_COLOR:-37}"
    font_color="${theme[$selector]:-37}"

    if [ "$FIRST_RUN" = "ON" ]; then
        message="First Run..."
    else
        message="Initializing..."
    fi

    printf '\n'

    printf '\033[%sm    █████████    █████████  ██████   ██████\033[0m\n' \
        "$color"

    printf '\033[%sm   ███▒▒▒▒▒███  ███▒▒▒▒▒███▒▒██████ ██████\033[0m     \033[%sm%s\033[0m\n' \
        "$color" "$font_color" "$message"

    printf '\033[%sm  ███     ▒▒▒  ███     ▒▒▒  ▒███▒█████▒███\033[0m\n' \
        "$color"

    printf '\033[%sm ▒███         ▒███          ▒███▒▒███ ▒███\033[0m     \033[%smPlease wait...\033[0m\n' \
        "$color" "$font_color"

    printf '\033[%sm ▒███    █████▒███          ▒███ ▒▒▒  ▒███\033[0m\n' \
        "$color"

    printf '\033[%sm ▒▒███  ▒▒███ ▒▒███     ███ ▒███      ▒███\033[0m\n' \
        "$color"

    printf '\033[%sm  ▒▒█████████  ▒▒█████████  █████     █████\033[0m\n' \
        "$color"

    printf '\033[%sm   ▒▒▒▒▒▒▒▒▒    ▒▒▒▒▒▒▒▒▒  ▒▒▒▒▒     ▒▒▒▒▒\033[0m\n' \
        "$color"
}

### processMessage - Process the message text before formatting
processMessage() {
    local -n proc_msg=$1
    local -n proc_out=$2
    printf -v proc_out "${proc_msg[0]}" "${proc_msg[@]:1}"

    while [[ "$proc_out" == *$'\n' ]]; do
        proc_out="${proc_out%$'\n'}"
    done
}

### formatMessage - Format the message string for display
formatMessage() {
    if [[ ${#TITLE[@]} -gt 0 ]]; then
        processMessage TITLE TITLE_FORMATTED
    fi

    if [[ ${#MESSAGE_LN1[@]} -gt 0 ]]; then
        processMessage MESSAGE_LN1 MESSAGE_FORMATTED_LN1
    fi

    if [[ ${#MESSAGE_LN2[@]} -gt 0 ]]; then
        processMessage MESSAGE_LN2 MESSAGE_FORMATTED_LN2
    fi

    if [[ ${#MESSAGE_LN3[@]} -gt 0 ]]; then
        processMessage MESSAGE_LN3 MESSAGE_FORMATTED_LN3
    fi

    if [[ ${#MESSAGE_LN4[@]} -gt 0 ]]; then
        processMessage MESSAGE_LN4 MESSAGE_FORMATTED_LN4
    fi

    if [[ ${#MESSAGE_LN5[@]} -gt 0 ]]; then
        processMessage MESSAGE_LN5 MESSAGE_FORMATTED_LN5
    fi
}

### adjustMenuSize - Adjust menu format based on text size
adjustMenuSize() {
    SIZE_TITLE=${#TITLE_FORMATTED}
    SIZE_MESSAGE_LN1=${#MESSAGE_FORMATTED_LN1}
    SIZE_MESSAGE_LN2=${#MESSAGE_FORMATTED_LN2}
    SIZE_MESSAGE_LN3=${#MESSAGE_FORMATTED_LN3}
    SIZE_MESSAGE_LN4=${#MESSAGE_FORMATTED_LN4}
    SIZE_MESSAGE_LN5=${#MESSAGE_FORMATTED_LN5}

    SIZE_MESSAGE="$SIZE_MESSAGE_LN1"

    if [ "$SIZE_MESSAGE_LN2" -gt "$SIZE_MESSAGE" ]; then
        SIZE_MESSAGE="$SIZE_MESSAGE_LN2"
    fi

    if [ "$SIZE_MESSAGE_LN3" -gt "$SIZE_MESSAGE" ]; then
        SIZE_MESSAGE="$SIZE_MESSAGE_LN3"
    fi

    if [ "$SIZE_MESSAGE_LN4" -gt "$SIZE_MESSAGE" ]; then
        SIZE_MESSAGE="$SIZE_MESSAGE_LN4"
    fi

    if [ "$SIZE_MESSAGE_LN5" -gt "$SIZE_MESSAGE" ]; then
        SIZE_MESSAGE="$SIZE_MESSAGE_LN5"
    fi

    if [ "$SIZE_TITLE" -lt "$SIZE_MESSAGE" ]; then
        SIZE_DIALOG="$SIZE_MESSAGE"
    else
        SIZE_DIALOG="$SIZE_TITLE"
    fi

    SIZE_DIALOG=$((SIZE_DIALOG + 5))
}

### formatDialogMessage - Format the dialog message to 1 to 5 lines
formatDialogMessage() {
    if [ "$SIZE_MESSAGE_LN5" -gt 0 ]; then
        OUTPUT="\n${MESSAGE_FORMATTED_LN1}\n\n${MESSAGE_FORMATTED_LN2}\n\n${MESSAGE_FORMATTED_LN3}\n\n${MESSAGE_FORMATTED_LN4}\n\n${MESSAGE_FORMATTED_LN5}"
        SIZE_LINES="15"
    elif [ "$SIZE_MESSAGE_LN4" -gt 0 ]; then
        OUTPUT="\n${MESSAGE_FORMATTED_LN1}\n\n${MESSAGE_FORMATTED_LN2}\n\n${MESSAGE_FORMATTED_LN3}\n\n${MESSAGE_FORMATTED_LN4}"
        SIZE_LINES="13"
    elif [ "$SIZE_MESSAGE_LN3" -gt 0 ]; then
        OUTPUT="\n${MESSAGE_FORMATTED_LN1}\n\n${MESSAGE_FORMATTED_LN2}\n\n${MESSAGE_FORMATTED_LN3}"
        SIZE_LINES="11"
    elif [ "$SIZE_MESSAGE_LN2" -gt 0 ]; then
        OUTPUT="\n${MESSAGE_FORMATTED_LN1}\n\n${MESSAGE_FORMATTED_LN2}"
        SIZE_LINES="9"
    else
        OUTPUT="\n${MESSAGE_FORMATTED_LN1}"
        SIZE_LINES="7"
    fi
}

### yesNoDialog - Open a 'Yes/No' dialog
yesNoDialog() {
    if [ "${#TITLE[@]}" -eq 0 ]; then
        TITLE=("$CONFIRMATION")
    fi

    formatMessage
    adjustMenuSize
    formatDialogMessage
    dialog --yes-label "$YES" --no-label "$NO" --title "$TITLE_FORMATTED" \
        --yesno "$OUTPUT" "$SIZE_LINES" "$SIZE_DIALOG"
    resetDialogMessage

    return "$STATUS_MESSAGE"
}

### toggleYesNoDialog - Temporarily toggle Yes/No buttons, run yesNoDialog, then restore them
toggleYesNoDialog() {
    local yes_current
    local no_current
    local dialog_status

    yes_current="$YES"
    no_current="$NO"

    YES="$no_current"
    NO="$yes_current"

    yesNoDialog
    dialog_status="$?"

    YES="$yes_current"
    NO="$no_current"

    if [ "$dialog_status" -eq 255 ]; then
        dialog_status=0
    fi

    return "$dialog_status"
}

### showDialogMessage - Display a message in the dialog
showDialogMessage() {
    formatMessage
    adjustMenuSize
    formatDialogMessage
    dialog --ok-label "$EXIT" --title "$TITLE_FORMATTED" \
        --msgbox "$OUTPUT" "$SIZE_LINES" "$SIZE_DIALOG"
    resetDialogMessage
}

### resetDialogMessage - Clear the fields of the dialog
resetDialogMessage() {
    STATUS_MESSAGE="$?"
    TITLE=()
    MESSAGE_LN1=()
    MESSAGE_LN2=()
    MESSAGE_LN3=()
    MESSAGE_LN4=()
    MESSAGE_LN5=()
    TITLE_FORMATTED=""
    MESSAGE_FORMATTED_LN1=""
    MESSAGE_FORMATTED_LN2=""
    MESSAGE_FORMATTED_LN3=""
    MESSAGE_FORMATTED_LN4=""
    MESSAGE_FORMATTED_LN5=""
}

### messageWait - Display a message to wait
messageWait() {
    local sizetext
    local sizedialog
    local message

    # ARGUMENTS:
    message="$1"

    sizetext=${#message}
    sizedialog=$((sizetext + 4))
    dialog --title "$INFORMATION" \
        --infobox "\n$message" 5 "$sizedialog"
}

### showMessageActionDone - Display a message after completing an action (LN2,LN3,LN4)
showMessageActionDone() {
    TITLE=("$DONE")
    MESSAGE_LN1=("$ACTION_COMPLETED")
    showDialogMessage
}

### showMessageActionCanceled - Display a message when an action is canceled (LN2,LN3,LN4)
showMessageActionCanceled() {
    TITLE=("$CANCELED")
    MESSAGE_LN1=("$ACTION_CANCELED")
    showDialogMessage
}

### showMessageAttention - Display an attention message (LN1,LN2,LN3,LN4)
showMessageAttention() {
    TITLE=("$ATTENTION")
    showDialogMessage
}

# === CORES

### checkCoreConfig - Create the CORE configuration file if missing
checkCoreConfig() {
    local core

    # ARGUMENTS:
    core="$1"

    if [ ! -f "${GAMEPAD_DIR}/${core}/${core}.cfg" ]; then
        {
            echo "show_tips_edit_games=$FLAG_SHOW_TIPS"
            echo "show_tips_edit_layouts=$FLAG_SHOW_TIPS"
            echo "selected_SLOT=X"
        } >"${GAMEPAD_DIR}/${core}/${core}".cfg 2>>"$ERR_OUT"
    fi
}

### loadCoresNames - Load in CORES_NAMES the names of the added CORES (folders of the gamepad, without -stored)
loadCoresNames() {
    local core_path

    CORES_NAMES=()

    while IFS= read -r core_path; do
        if [ -z "$core_path" ] || [[ "$core_path" == *-stored ]]; then
            continue
        fi

        CORES_NAMES+=("${core_path##*/}")
    done < <(find "$GAMEPAD_DIR" -maxdepth 1 -type d ! -path "$GAMEPAD_DIR" 2>>"$ERR_OUT")
}

### generateCoresData - Generate LINES_MENU, and array LINES_CORES
generateCoresData() {
    local line

    messageWait "$PROCESSING_DIALOG"

    LINES_CORES=()
    loadCoresNames

    if ls -d "$GAMEPAD_DIR"/*/ >/dev/null 2>&1; then
        loadRenameEntries

        for line in "${CORES_NAMES[@]}"; do
            if [ -n "${RENAME_ENTRIES[$line]}" ]; then
                line="${RENAME_ENTRIES[$line]}"
            fi

            LINES_CORES+=("$line")
        done
    fi

    LINES_MENU=$((COUNTER_CORES + 9))

    if [ "$COUNTER_CORES" -eq 0 ]; then
        ((LINES_MENU++))
    fi
}

### counterCores - Count added CORES
counterCores() {
    if ! ls -d "$GAMEPAD_DIR"/*/ >/dev/null 2>&1; then
        COUNTER_CORES=0
        return
    fi

    if [ "$FLAG_COUNTER_CORES" = "ON" ]; then
        loadCoresNames
        COUNTER_CORES="${#CORES_NAMES[@]}"
        FLAG_COUNTER_CORES="OFF"
    fi
}

### loadRenameEntries - Read rename.cfg once into RENAME_ENTRIES (CORE -> DISPLAY; the first line of each CORE wins)
loadRenameEntries() {
    local line
    local key
    local value

    declare -gA RENAME_ENTRIES
    RENAME_ENTRIES=()

    if [ ! -f "${GAMEPAD_DIR}/rename.cfg" ]; then
        return
    fi

    while IFS= read -r line || [ -n "$line" ]; do
        key="${line%%@@*}"

        if [ -z "$key" ] || [ -n "${RENAME_ENTRIES[$key]+set}" ]; then
            continue
        fi

        value=""

        if [[ "$line" == *@@* ]]; then
            value="${line#*@@}"
            value="${value%%@@*}"
        fi

        RENAME_ENTRIES["$key"]="$value"
    done <"${GAMEPAD_DIR}/rename.cfg" 2>>"$ERR_OUT"
}

### renameCoreDisplayIfNeeded - Set CORE_DISPLAY based on rename.cfg (CORE@@DISPLAY); fallback to original CORE if not found
renameCoreDisplayIfNeeded() {
    local line
    local new_name

    # ARGUMENTS:
    line="$1"

    new_name=""
    loadRenameEntries

    if [ -n "$line" ]; then
        new_name="${RENAME_ENTRIES[$line]}"
    fi

    if [ -n "$new_name" ]; then
        CORE_DISPLAY="$new_name"
    else
        CORE_DISPLAY="$line"
    fi
}

# === SLOTS

### copySlotMapsToMister - Copy the .map files (v4, v3, v1, jk) of a SLOT to the MiSTer inputs folder
copySlotMapsToMister() {
    local slot
    local map_type
    local map_file

    # ARGUMENTS:
    slot="$1"

    for map_type in v4 v3 v1 jk; do
        if [ "$map_type" = "v1" ]; then
            map_file="${CORE}_advanced_input_${ID}_v1.map"
        else
            map_file="${CORE}_input_${ID}_${map_type}.map"
        fi

        if [ -f "${CORE_DIR}/SLOT_${slot}/${map_file}" ]; then
            cp "${CORE_DIR}/SLOT_${slot}/${map_file}" "$INPUT_MISTER"/ 2>>"$ERR_OUT"
        fi
    done
}

### isMapSavedInSlots - Check if a MiSTer .map file is saved, with the same content, in any SLOT of the CORE
isMapSavedInSlots() {
    local map_file
    local slot_map

    # ARGUMENTS:
    map_file="$1"

    for slot_map in "$CORE_DIR"/SLOT_*/"$map_file"; do
        if [ -f "$slot_map" ] && cmp -s "$slot_map" "${INPUT_MISTER}/${map_file}"; then
            return 0
        fi
    done

    return 1
}

### checkExtraMisterMaps - Ask whether to delete the MiSTer .map files that the loaded SLOT does not have
checkExtraMisterMaps() {
    local slot
    local map_group
    local map_type
    local map_file
    local extra_types
    local extra_files
    local flag_not_saved
    local dialog_status

    # ARGUMENTS:
    slot="$1"

    for map_group in "v4 v3" "v1 jk"; do
        extra_types=""
        extra_files=()
        flag_not_saved="OFF"

        for map_type in $map_group; do
            if [ "$map_type" = "v1" ]; then
                map_file="${CORE}_advanced_input_${ID}_v1.map"
            else
                map_file="${CORE}_input_${ID}_${map_type}.map"
            fi

            if [ -f "${INPUT_MISTER}/${map_file}" ] && [ ! -f "${CORE_DIR}/SLOT_${slot}/${map_file}" ]; then
                extra_types="${extra_types:+${extra_types}, }${map_type}"
                extra_files+=("${INPUT_MISTER}/${map_file}")

                if ! isMapSavedInSlots "$map_file"; then
                    flag_not_saved="ON"
                fi
            fi
        done

        if [ "${#extra_files[@]}" -eq 0 ]; then
            continue
        fi

        if [ "$map_group" = "v4 v3" ]; then
            MESSAGE_LN1=("$LOAD_SLOT_EXTRA_JOYSTICK" "$extra_types")
        else
            MESSAGE_LN1=("$LOAD_SLOT_EXTRA_REMAP" "$extra_types")
        fi

        MESSAGE_LN2=("$LOAD_SLOT_EXTRA_EXISTS")
        MESSAGE_LN3=("$LOAD_SLOT_EXTRA_QUESTION_1")
        MESSAGE_LN4=("$LOAD_SLOT_EXTRA_QUESTION_2")

        if [ "$flag_not_saved" = "ON" ]; then
            MESSAGE_LN5=("$LOAD_SLOT_EXTRA_NOT_SAVED")
        fi

        toggleYesNoDialog
        dialog_status="$?"

        if [ "$dialog_status" -eq 1 ]; then
            rm -f "${extra_files[@]}" 2>>"$ERR_OUT"
        fi
    done
}

### hasMapFile - Check if a directory contains at least one .map file
hasMapFile() {
    local directory
    local file

    # ARGUMENTS:
    directory="$1"

    for file in "$directory"/*.map "$directory"/.*.map; do
        if [ -f "$file" ]; then
            return 0
        fi
    done

    return 1
}

### countSlotFolders - Count the SLOT_* folders of CORE_DIR (COUNTER_SLOTS)
countSlotFolders() {
    local slot_folder

    COUNTER_SLOTS=0

    for slot_folder in "$CORE_DIR"/SLOT_*; do
        if [ -d "$slot_folder" ]; then
            COUNTER_SLOTS=$((COUNTER_SLOTS + 1))
        fi
    done
}

### checkCounterSlots - Verify COUNTER_SLOTS before opening CORE menu
checkCounterSlots() {
    if [ "$COUNTER_SLOTS" -eq 0 ]; then
        MESSAGE_LN1=("$SLOTS_NOT_FOUND")
        showMessageAttention

        STATE="MENU_CORE_MAIN"
        return 1
    fi
}

### checkCurrentSlotStatus - Verify if the CURRENT SLOT matches MiSTer's current config
checkCurrentSlotStatus() {
    local test_core_map
    local type

    if ! ls "$INPUT_MISTER"/"$CORE"_*input_"$ID"_*.map >/dev/null 2>&1; then
        CURRENT="NC"
        return
    fi

    if [ "$FLAG_SLOT_CURRENT_CHECK" = "OFF" ] || [ "$CURRENT" = "X" ]; then
        return
    fi

    FLAG_SLOT_CURRENT_CHECK="OFF"
    test_core_map=0

    for type in v4 v3 v1 jk; do
        if [ "$type" = "v1" ]; then
            EXTENSION="_advanced"
        else
            EXTENSION=""
        fi

        if [ -f "${INPUT_MISTER}/${CORE}${EXTENSION}_input_${ID}_${type}.map" ]; then
            test_core_map=1

            if [ -f "${CORE_DIR}/SLOT_${CURRENT}/${CORE}${EXTENSION}_input_${ID}_${type}.map" ]; then
                if ! cmp -s "${CORE_DIR}/SLOT_${CURRENT}/${CORE}${EXTENSION}_input_${ID}_${type}.map" "${INPUT_MISTER}/${CORE}${EXTENSION}_input_${ID}_${type}.map"; then
                    CURRENT="X"
                    break
                fi
            fi
        fi
    done

    if [ "$test_core_map" -eq 0 ]; then
        CURRENT="X"
    fi

    if [ "$CURRENT" = "X" ]; then
        setIniValue "${CORE_DIR}/${CORE}.cfg" selected_SLOT "$CURRENT"
    fi
}

### checkMapFiles - Set TYPE based on .map file search
checkMapFiles() {
    local category
    local slot
    local path
    local test_v4
    local test_v3
    local test_v1
    local test_jk

    # ARGUMENTS:
    category="$1"
    slot="$2"

    if [ "$category" = "SLOT" ]; then
        path="$CORE_DIR/SLOT_${slot}"
    else
        path="$INPUT_MISTER"
    fi

    TYPE=""
    test_v4=0
    test_v3=0
    test_v1=0
    test_jk=0

    if [ -f "${path}/${CORE}_input_${ID}_v4.map" ]; then
        test_v4=1
    fi

    if [ -f "${path}/${CORE}_input_${ID}_v3.map" ]; then
        test_v3=1
    fi

    if [ -f "${path}/${CORE}_advanced_input_${ID}_v1.map" ]; then
        test_v1=1
    fi

    if [ -f "${path}/${CORE}_input_${ID}_jk.map" ]; then
        test_jk=1
    fi

    case "${test_v4}${test_v3}${test_v1}${test_jk}" in
    1000) TYPE="v4" ;;
    0100) TYPE="v3" ;;
    1100) TYPE="v4_v3" ;;
    0010) TYPE="v1" ;;
    1010) TYPE="v4_v1" ;;
    0110) TYPE="v3_v1" ;;
    1110) TYPE="v4_v3_v1" ;;
    0001) TYPE="jk" ;;
    1001) TYPE="v4_jk" ;;
    0101) TYPE="v3_jk" ;;
    1101) TYPE="v4_v3_jk" ;;
    0011) TYPE="v1_jk" ;;
    1011) TYPE="v4_v1_jk" ;;
    0111) TYPE="v3_v1_jk" ;;
    1111) TYPE="v4_v3_v1_jk" ;;
    *)
        MESSAGE_LN1=("$SLOT_SAVE_NO_GAMEPAD_CONFIG_COL1")
        MESSAGE_LN2=("$SLOT_SAVE_NO_GAMEPAD_CONFIG_COL2")
        showMessageAttention

        STATE="MENU_CORE_MAIN"
        return 1
        ;;
    esac
}

### getSlotIndicator - Set an indicator if the specified SLOT is the CURRENT
getSlotIndicator() {
    local slot_counter

    # ARGUMENTS:
    slot_counter="$1"

    if [ "$slot_counter" = "$CURRENT" ]; then
        SLOT_INDICATOR="⇒"
    else
        SLOT_INDICATOR=" "
    fi
}

# === language and font

### setFontSize - Set font size
setFontSize() {
    local font_size_change
    local font_name

    # ARGUMENTS:
    font_size_change="$1"

    if [ -z "$font_size_change" ]; then
        font_size_change="$FONT_SIZE"
    fi

    font_name="${font_size_change}_FONT"

    setfont "${!font_name}" 2>>"$ERR_OUT"
}

# === exit

### cleanRamTmp - Remove the temporary directory kept in RAM
cleanRamTmp() {
    if [ "$GCM_TMP" != "$GCM_SDT" ] && [ -n "$GCM_TMP" ] && [ "$GCM_TMP" != "/" ] && [ -d "$GCM_TMP" ]; then
        rm -rf "$GCM_TMP" 2>>"$ERR_OUT"
    fi
}

### exitLoader - End the Loader and restore the terminal font
exitLoader() {
    local option

    # ARGUMENTS:
    option="$1"

    # RESET MAIN ARGUMENTS:
    STATE_ARG_1=""

    if [ "$option" != "NO_QUESTION" ]; then
        MESSAGE_LN1=("$EXIT_QUESTION")

        if ! yesNoDialog; then
            STATE="MENU_SELECT_GAMEPAD"
            return
        fi
    fi

    cleanRamTmp

    if [ "$CURRENT_FONT" != "$SMALL_FONT" ] || [ "$FONT_SIZE" = "LARGE" ] || [ "$FONT_SIZE" = "EXTRA_LARGE" ]; then
        setfont "$CURRENT_FONT" 2>>"$ERR_OUT"
    fi

    clear
    echo "finished... script gamepad_config_loader.sh v1.0 26.12.31" 2>>"$ERR_OUT"

    exit 0
}

# ============================================== #
# === LAUNCH_MAIN_APPLICATION - Start GCM Loader #
# ============================================== #

STATE="LOADER_INIT"
MAIN

# === END OF SCRIPT
