#!/bin/bash
#
# Script:      gamepad_config_manager.sh
#
# Name:        'GCM' - Gamepad Config Manager - for MiSTer FPGA
# Description: Manage MiSTer gamepads with CORE-specific configurations,
#              organizing multiple SLOTS per CORE.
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
# Started: 2025-10-01
# Version: 1.0 (2026-12-31)
#
# SCRIPT INDEX:                  starts at line:
#   PATHS_AND_CONFIGURATIONS_FILES   75
#     MAIN                           142
#   SCRIPT_INIT                      387
#   SCRIPT_INIT_FUNCTIONS            477
#     loading                        2280
#     generation                     2430
#     checking                       2596
#     font and language              2756
#     first run                      3109
#   MENU_FUNCTIONS                   3341
#     menuHome                       3344
#     menuGamepads                   4029
#     menuSettings                   5042
#     menuCoreMain                   5647
#   SECONDARY_FUNCTIONS              6919
#     generate                       6922
#     run and store                  7501
#     gamepad                        7581
#     verify                         7909
#     message and dialog             8018
#     backup                         8349
#     CORES                          8452
#     SLOTS                          8824
#     language                       9240
#     font                           9617
#     color theme                    9669
#     exit                           9758
#   LAUNCH_MAIN_APPLICATION          9804
#     END OF SCRIPT                  9810
#
# ========================================================= #

# shellcheck disable=SC2086,SC2115,SC1090,SC1091,SC2001,SC2153,SC2034,SC2059,SC2129,SC2154

ERR_OUT="/dev/null"
LANG_VERSION="13"

# Check if running on MiSTer
if [ ! -f "/media/fat/MiSTer" ]; then
    echo "Exiting. Use GCM only in MiSTer!" 2>/dev/null
    exit 1
fi

# ============================================================================= #
# === PATHS_AND_CONFIGURATIONS_FILES - Initialize paths and configuration files #
# ============================================================================= #

initPathsAndConfigs() {
    local required_dir

    # MiSTer system folders for configuration, CORES, and inputs
    MISTER_ROOT="/media/fat"                # Root directory for MiSTer system (mounted storage)
    INPUT_MISTER="/media/fat/config/inputs" # General directory for MiSTer input files
    GCM_DIR="/media/fat/Scripts/gcm"        # Directory for GCM input configuration files
    RAM_TMP="/tmp/gcm"                      # Temporary files kept in RAM (tmpfs), avoids writes to the SD card
    MISTER_CORES_FOLDERS="$MISTER_ROOT"     # Root directory for configured CORE folder

    # Directories and configuration files used by the GCM (Game Controller Manager)
    GCM_CFG="${GCM_DIR}/configs"                 # Directory for GCM configuration files
    GCM_TMP="$RAM_TMP"                           # Directory for temporary files used by GCM (RAM)
    GCM_SDT="${GCM_DIR}/tmp"                     # Directory for temporary files that must stay on the SD card
    GCM_DAT="${GCM_DIR}/data"                    # Directory for language text files
    GCM_GPD="${GCM_DIR}/gamepads"                # Directory for registered gamepads
    GCM_FNT="${GCM_DIR}/fonts"                   # Directory for fonts
    GCM_INI="${GCM_CFG}/gcm.ini"                 # Main configuration file for GCM settings
    GCM_LGI="${GCM_CFG}/list_gamepad_IDS.txt"    # List of gamepads IDs for GCM
    GCM_RGP="${GCM_CFG}/registered_gamepads.cfg" # Configuration file for registered gamepads
    GCM_SGP="${GCM_CFG}/selected_gamepad.cfg"    # Configuration file for the selected gamepad

    # Temporary files used during the script's execution
    TMP_FILE="${GCM_TMP}/file.temp"      # General temporary file for storing intermediate data
    TMP_SAFE="${GCM_SDT}/file.safe"      # Temporary file moved over a configuration file (same filesystem, atomic mv)
    TMP_MENU="${GCM_TMP}/file_menu.temp" # Temporary file used for dynamically generated menu content
    TMP_TAG="${GCM_TMP}/layout_tag.temp" # Temporary file for storing gamepad tag
    TMP_DIALOG="${GCM_TMP}/dialog.temp"  # Temporary file for editing lists and notes

    # Check for essential directories and gcm.ini
    if [ ! -d "$GCM_DIR" ]; then
        FIRST_RUN="ON" # Flag indicating First-run - open configuration menus
    else
        FIRST_RUN="OFF"
    fi

    for required_dir in "$GCM_CFG" "$GCM_TMP" "$GCM_SDT" "${GCM_DAT}/lang_files" "$GCM_GPD" "$GCM_FNT"; do
        if [ ! -d "$required_dir" ]; then
            mkdir -p "$required_dir" 2>>"$ERR_OUT"
        fi
    done

    # Generate default folders configuration
    if [ ! -f "${GCM_CFG}/folders.cfg" ]; then
        cat <<EOF >>"${GCM_CFG}/folders.cfg"
Computer
Console
Other
Selection
Unstable
Utility
EOF
    fi

    # Generate GCM.ini configuration file
    if [ ! -f "$GCM_INI" ]; then
        generateGCMIni START
    fi

    # string MENUS_WIDTH - Standard width used by most menus
    MENUS_WIDTH=69
}

# ============================= #
# === MAIN - Main state machine #
# ============================= #

MAIN() {
    clear

    while true; do
        watchMainLoop

        case "$STATE" in

        # -----------------------------
        # SCRIPT_INIT
        # -----------------------------
        SCRIPT_INIT)
            scriptInit
            ;;

        # -----------------------------
        # FIRST_RUN
        # -----------------------------
        FIRST_RUN)
            firstRun
            ;;

        # -----------------------------
        # MENU_HOME
        # -----------------------------
        MENU_HOME)
            menuHome
            ;;
        MENU_CORES_LIST)
            menuCoresList "$STATE_ARG_1"
            ;;
        MENU_ADD_CORE)
            menuAddCore
            ;;
        MENU_VIEW_NAMES)
            menuViewNames
            ;;
        MENU_RENAME_CORE)
            menuRenameCore
            ;;
        MENU_DELETE_CORE)
            menuDeleteCore
            ;;
        MENU_GAMEPADS)
            menuGamepads
            ;;
        MENU_SETTINGS)
            menuSettings
            ;;
        MENU_HELP)
            menuHelp
            ;;

        # -----------------------------
        # MENU_ADD_CORE
        # -----------------------------
        MENU_ADD_CORE_FROM_LIST)
            addCoreFromList
            ;;
        MENU_ADD_CORE_FROM_TYPE)
            addCoreFromType
            ;;
        CONFIGURE_EXPERT_MODE)
            configureExpertMode
            ;;
        VIEW_CORES_LIST)
            viewCoresList
            ;;

        # -----------------------------
        # MENU_RENAME_CORE
        # -----------------------------
        MENU_TYPE_NAME)
            menuTypeName
            ;;
        MENU_LIST_RENAMED)
            menuListRenamed
            ;;

        # -----------------------------
        # MENU_GAMEPAD
        # -----------------------------
        MENU_SELECT_GAMEPAD)
            menuSelectGamepad "$STATE_ARG_1"
            ;;
        MENU_LIST_GAMEPADS)
            menuListGamepads
            ;;
        MENU_RENAME_GAMEPAD)
            menuRenameGamepad
            ;;
        MENU_DELETE_GAMEPAD)
            menuDeleteGamepad
            ;;
        MENU_SELECT_EDIT_TAG)
            menuSelectEditTag "$STATE_ARG_1" "$STATE_ARG_2"
            ;;
        MENU_REGISTER_GAMEPAD)
            menuRegisterGamepad
            ;;
        MENU_CLONE_GAMEPAD)
            menuCloneGamepad
            ;;
        MENU_CONNECTED_GAMEPAD_LIST)
            menuConnectedGamepadsList
            ;;

        # -----------------------------
        # MENU_SETTINGS
        # -----------------------------
        MENU_THEME_COLOR)
            menuThemeColor
            ;;
        MENU_SELECTOR_COLOR)
            menuSelectorColor
            ;;
        MENU_LANGUAGE)
            menuLanguage
            ;;
        MENU_TEXT_CASE)
            menuTextCase
            ;;
        MENU_ACCENTS)
            menuAccents
            ;;
        MENU_FONT_SIZE)
            menuFontSize
            ;;
        MENU_TIPS)
            menuTips
            ;;
        MENU_ADVANCED_SETTINGS)
            menuAdvancedSettings
            ;;

        # -----------------------------
        # MENU_ADVANCED_SETTINGS
        # -----------------------------
        MENU_RESET)
            menuReset
            ;;
        MENU_BACKUP)
            menuBackup
            ;;
        MENU_UNINSTALL)
            menuUninstall
            ;;

        # -----------------------------
        # MENU_BACKUP
        # -----------------------------
        MENU_SAVE_BACKUP)
            menuSaveBackup
            ;;
        MENU_RESTORE_BACKUP)
            menuRestoreBackup
            ;;
        MENU_DELETE_BACKUP)
            menuDeleteBackup
            ;;

        # -----------------------------
        # MENU_CORE_MAIN
        # -----------------------------
        MENU_CORE_MAIN)
            menuCoreMain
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
        MENU_SAVE_SLOT)
            menuSaveSlot
            ;;
        MENU_EDIT_LAYOUT)
            menuEditLayout
            ;;
        MENU_EDIT_GAMES)
            menuEditGames
            ;;
        MENU_SLOT_TOOLS)
            menuSlotTools
            ;;
        MENU_CLEANUP)
            menuCleanup
            ;;
        MENU_SHOW_NOTES)
            menuShowNotes
            ;;

        # -----------------------------
        # MENU_SLOT_TOOLS
        # -----------------------------
        MENU_MOVE_SLOT)
            menuMoveSlot
            ;;
        MENU_SWITCH_SLOT)
            menuSwitchSlots
            ;;
        MENU_DELETE_SLOT)
            menuDeleteSlot
            ;;
        MENU_OVERWRITE_SLOT)
            menuOverwriteSlot
            ;;
        MENU_COPY_SLOT)
            menuCopySlot
            ;;

        # -----------------------------
        # MENU_CLEANUP
        # -----------------------------
        MENU_CLEAR_CORE)
            menuClearCore
            ;;
        MENU_DELETE_MAPS)
            menuDeleteMaps
            ;;

        # -----------------------------
        # EXIT_SCRIPT
        # -----------------------------
        EXIT_SCRIPT)
            exitScript "$STATE_ARG_1"
            ;;
        *)
            STATE="MENU_HOME"
            ;;

        esac
    done
}

# =================================== #
# === SCRIPT_INIT - Initialize script #
# ====================================#

scriptInit() {
    SLOGAN="GCM"

    # Initialization - Initialize paths, configuration, and dialog settings
    initPathsAndConfigs                 # Initialize paths and enable FIRST_RUN if GCM_DIR is missing
    initializeDialogSettingsDefinitions # Load strings used by generateDialogSettings
    loadDialogSettings                  # Load dialog settings
    generateDialogSettings              # Generate and apply dialog visual settings (load the theme color)
    messageInitializingGCM              # Display an initialization message
    initializeLanguageFileDefinitions   # Load strings used by generateLanguageFile
    initializeHelpFileDefinitions       # Load strings used by generateHelpFile
    initializeAlertFilesDefinitions     # Load strings used by generateAlertFiles
    initializeGamepadDefinitions        # Load strings used by generateGamepadFiles
    initializeGCMFontsDefinitions       # Load strings used by generateGCMFonts
    initializeGCMiSTerKunDefinitions    # Load strings used by generateGCMiSTerKun

    # Loading - Load other settings
    loadTipsFlags        # Load tips flags
    loadLanguageSettings # Load language settings
    loadFontSize         # Load font size
    loadGCMState         # Load initial GCM state
    loadDialogSettings   # Load dialog settings

    # Generating - Generate required files
    checkPreviousGCMState # Reset large font size if GCM starts after an improper shutdown
    validateDataFiles     # Remove corrupted or outdated generated files (they are generated again below)
    generateLanguageFile  # Generate language files if missing
    generateHelpFile      # Generate HELP file if missing
    generateAlertFiles    # Generate alert messages if missing
    generateGamepadFiles  # Generate gamepad files if missing
    generateGCMFonts      # Generate font files used by GCM
    generateGCMiSTerKun   # Generate font size test screen files

    # Checking - Check, validate, and repair settings
    checkAndFixGCMIni # Reset GCM settings if the GCM.ini file is corrupted

    # Font and Language - Apply font and language settings
    setFontSize              # Apply configured font size
    loadLanguageFile         # Load strings for the selected language
    loadGCMenus              # Load GCM menu arrays
    formatMenuMessages       # Format menu strings and tips messages
    checkAndRestoreLangFiles # Check and restore the lang_files folder
    restoreLanguageOptions   # Apply case and accents again if the language files were rebuilt

    # First Run - First-run setup
    if [ "$FIRST_RUN" = "ON" ]; then
        STATE="FIRST_RUN"
        return
    fi

    # Runtime - Initialize runtime flags
    FLAG_GAMEPAD_SHOW_MESSAGE="OFF" # Disable message after gamepad selection (ON / OFF)
    FLAG_COUNTER_CORES="ON"         # Count CORES on next CORE open (ON / OFF)
    FLAG_GENERATE_CORES_LIST="ON"   # Run generateCoresList to create the first list (ON / OFF)

    DISPLAY_MESSAGE_GAMEPAD="$SELECT_GAMEPAD_DEFAULT" # Default message in menuSelectGamepad

    # Gamepads - Count registered gamepads
    if ! countRegisteredGamepads; then # If 0, exit scriptInit and go to menuRegisterGamepad
        return
    fi

    # Menu - Open the appropriate menu
    # Check if exactly one gamepad is registered
    if [ "$COUNTER_GAMEPADS" -eq 1 ]; then
        # If no gamepad is selected, set the startup message and open menuSelectGamepad
        if [ -z "$ID" ]; then
            DISPLAY_MESSAGE_GAMEPAD="$SELECT_GAMEPAD_CHOOSE" # Startup message in menuSelectGamepad
        else
            STATE="MENU_HOME"
            return
        fi
    # If more than one gamepad is registered, open menuSelectGamepad
    else
        # If no gamepad is selected, set startup message in menuSelectGamepad
        if [ -n "$ID" ]; then
            DISPLAY_MESSAGE_GAMEPAD="$SELECT_GAMEPAD_CHOOSE"
        fi
    fi

    SHOW_MESSAGE_PLEASE_WAIT="OFF"
    STATE="MENU_SELECT_GAMEPAD"
    STATE_ARG_1=""
    return
}

# ============================================= #
# === SCRIPT_INIT_FUNCTIONS - Startup functions #
# ============================================= #

### initializeLanguageFileDefinitions - Load strings used by generateLanguageFile
initializeLanguageFileDefinitions() {
    # LANGUAGE_en base64
    LANGUAGE_en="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
GwAAAAA="

    # LANGUAGE_pt base64
    LANGUAGE_pt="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
UEsFBgAAAAABAAEAPQAAAEMcAAAAAA=="

    # LANGUAGE_es base64
    LANGUAGE_es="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
AABuHAAAAAA="
}

### initializeHelpFileDefinitions - Load strings used by generateHelpFile
initializeHelpFileDefinitions() {
    # HELP_FILE_en - base64
    HELP_FILE_en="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"

    # HELP_FILE_pt - base64
    HELP_FILE_pt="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"

    # HELP_FILE_es - base64
    HELP_FILE_es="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
AAAA"
}

### initializeAlertFilesDefinitions - Load strings used by generateAlertFiles
initializeAlertFilesDefinitions() {
    # ALERT_DELETE_MAPS_en - base64
    ALERT_DELETE_MAPS_en="CiBUaGlzIGlzIGFuIGFkdmFuY2VkIG1haW50ZW5hbmNlIGZ1bmN0aW9uIHRoYXQgY2FuIGRlbGV0
ZQpqb3lzdGljayBkZWZpbml0aW9ucyBvciBidXR0b24va2V5IHJlbWFwcGluZ3MgZm9yIGEKc2Vs
ZWN0ZWQgQ09SRS4KCiBUaGUgc2VsZWN0ZWQgLm1hcCBmaWxlIHR5cGUgZm9yIHRoZSBzZWxlY3Rl
ZCBDT1JFIHdpbGwKYmUgZGVsZXRlZCBmcm9tIHRoZSBNaVNUZXIgJ2NvbmZpZy9pbnB1dHMnIGZv
bGRlciBhbmQKZnJvbSB0aGUgc2F2ZWQgU0xPVFMgZm9yIGFsbCBHQU1FUEFEUyByZWdpc3RlcmVk
IGluIEdDTS4KCiBTTE9UUyB0aGF0IGNvbnRhaW4gb25seSB0aGUgc2VsZWN0ZWQgY29uZmlndXJh
dGlvbiB0eXBlCndpbGwgYWxzbyBiZSBkZWxldGVkLiBUaGUgcmVtYWluaW5nIFNMT1RTIHdpbGwg
YmUKYXV0b21hdGljYWxseSByZW9yZ2FuaXplZC4KCiBXQVJOSU5HOiBUaGUgTEFZT1VUIGFuZCBH
QU1FIGNvbmZpZ3VyYXRpb25zIG9mIGRlbGV0ZWQKU0xPVFMgY2Fubm90IGJlIHJlY292ZXJlZC4K
CiBUaGUgQ09SRSB3aWxsIHJlbWFpbiBpbiB0aGUgbGlzdCBldmVuIGlmIGFsbCBvZiBpdHMKU0xP
VFMgYXJlIGRlbGV0ZWQuIEFmdGVyIHRoZSBjbGVhbnVwIHByb2Nlc3MsIHlvdSBjYW4KcmVjcmVh
dGUsIG1vZGlmeSwgb3Igc2F2ZSBuZXcgU0xPVFMgZm9yIEdBTUVQQURTIGFuZApDT1JFUy4KCg=="

    # ALERT_DELETE_MAPS_pt - base64
    ALERT_DELETE_MAPS_pt="CiBFc3RhIMOpIHVtYSBmdW7Dp8OjbyBkZSBtYW51dGVuw6fDo28gYXZhbsOnYWRhIHF1ZSBwb2Rl
IGFwYWdhcgpkZWZpbmnDp8O1ZXMgZGUgam95c3RpY2sgb3UgcmVtYXBlYW1lbnRvcyBkZSBib3TD
tWVzL3RlY2xhcwpwYXJhIHVtIENPUkUgZXNjb2xoaWRvLgoKIE8gdGlwbyBkZSBhcnF1aXZvIC5t
YXAgc2VsZWNpb25hZG8gcGFyYSBvIENPUkUgZXNjb2xoaWRvCnNlcsOhIGFwYWdhZG8gZGEgcGFz
dGEgJ2NvbmZpZy9pbnB1dHMnIGRvIE1pU1RlciBlIGRvcwpTTE9UUyBzYWx2b3MgcGFyYSB0b2Rv
cyBvcyBHQU1FUEFEUyBjYWRhc3RyYWRvcyBubyBHQ00uCgogT3MgU0xPVFMgcXVlIHBvc3N1w61y
ZW0gYXBlbmFzIG8gdGlwbyBkZSBjb25maWd1cmHDp8OjbwpzZWxlY2lvbmFkbyB0YW1iw6ltIHNl
csOjbyBleGNsdcOtZG9zLiBPcyBTTE9UUyByZXN0YW50ZXMKc2Vyw6NvIHJlb3JnYW5pemFkb3Mg
YXV0b21hdGljYW1lbnRlLgoKIEFURU7Dh8ODTzogYXMgY29uZmlndXJhw6fDtWVzIGRlIExBWU9V
VFMgZSBHQU1FUyBkb3MgU0xPVFMKZWxpbWluYWRvcyBuw6NvIHBvZGVyw6NvIHNlciByZWN1cGVy
YWRhcy4KCiBPIENPUkUgcGVybWFuZWNlcsOhIG5hIGxpc3RhIG1lc21vIHF1ZSB0b2RvcyBvcyBz
ZXVzClNMT1RTIHNlamFtIGVsaW1pbmFkb3MuIEFww7NzIG8gcHJvY2Vzc28gZGUgbGltcGV6YQp2
b2PDqiBwb2RlcsOhIHJlY3JpYXIsIGFsdGVyYXIgb3Ugc2FsdmFyIG5vdm9zIFNMT1RTCnBhcmEg
b3MgR0FNRVBBRFMgZSBDT1JFUy4K"

    # ALERT_DELETE_MAPS_es - base64
    ALERT_DELETE_MAPS_es="CkVzdGEgZnVuY2nDs24gZGUgbWFudGVuaW1pZW50byBhdmFuemFkbyBwZXJtaXRlIGVsaW1pbmFy
CmRlZmluaWNpb25lcyBkZSBqb3lzdGljayBvIHJlYXNpZ25hY2lvbmVzIGRlCmJvdG9uZXMvdGVj
bGFzIHBhcmEgdW4gQ09SRSBzZWxlY2Npb25hZG8uCgpFbCB0aXBvIGRlIGFyY2hpdm8gLm1hcCBz
ZWxlY2Npb25hZG8gcGFyYSBlbCBDT1JFIGVsZWdpZG8Kc2UgZWxpbWluYXLDoSBkZSAnY29uZmln
L2lucHV0cycgZGUgTWlTVGVyIHkgZGUgbG9zIFNMT1RTCmd1YXJkYWRvcyBwYXJhIHRvZG9zIGxv
cyBHQU1FUEFEUyByZWdpc3RyYWRvcyBlbiBHQ00uCgpMb3MgU0xPVFMgcXVlIHNvbG8gY29udGVu
Z2FuIGVzZSB0aXBvIGRlIGNvbmZpZ3VyYWNpw7NuCnRhbWJpw6luIHNlIGVsaW1pbmFyw6FuLiBM
b3MgZGVtw6FzIHNlIHJlb3JnYW5pemFyw6FuCmF1dG9tw6F0aWNhbWVudGUuCgpBVEVOQ0nDk046
IE5vIHNlIHBvZHLDoW4gcmVjdXBlcmFyIGxvcyBMQVlPVVRTIHkgR0FNRVMKZGUgbG9zIFNMT1RT
IGVsaW1pbmFkb3MuCgpFbCBDT1JFIHBlcm1hbmVjZXLDoSBlbiBsYSBsaXN0YSBhdW5xdWUgdG9k
b3Mgc3VzIFNMT1RTCnNlYW4gZWxpbWluYWRvcy4gRGVzcHXDqXMgZGVsIHByb2Nlc28gZGUgbGlt
cGllemEsCnBvZHLDoSBjcmVhciwgbW9kaWZpY2FyIG8gZ3VhcmRhciBudWV2b3MgU0xPVFMKcGFy
YSBsb3MgR0FNRVBBRFMgeSBDT1JFUy4K"

    # ALERT_NO_MAPS_en - base64
    ALERT_NO_MAPS_en="Ck5vIGNvbmZpZ3VyYXRpb25zIGZvdW5kIGZvciB0aGlzIGdhbWVwYWQgb24gYW55IGNvcmUgaW4g
TWlTVGVyLiBPcGVuCmEgY29yZSwgYWNjZXNzICJEZWZpbmUgJ0NPUkVOQU1FJyBidXR0b25zIiBh
bmQvb3IgIkJ1dHRvbi9LZXkgcmVtYXAiLApjb25maWd1cmUgdGhlIGdhbWVwYWQsIGFuZCB0cnkg
YWdhaW4uIE9ubHkgY29yZXMgd2l0aCAiQnV0dG9ucyIgYW5kL29yCiJCdXR0b24vS2V5IHJlbWFw
cGluZyIgY29uZmlndXJhdGlvbnMgYXBwZWFyIGluIHRoaXMgbGlzdC4K"

    # ALERT_NO_MAPS_pt - base64
    ALERT_NO_MAPS_pt="Ck5lbmh1bWEgY29uZmlndXJhw6fDo28gZW5jb250cmFkYSBwYXJhIGVzdGUgZ2FtZXBhZCBlbSBu
ZW5odW0gY29yZQpkbyBNaVNUZXIuIEFicmEgdW0gY29yZSwgYWNlc3NlICJEZWZpbmUgJ05PTUVE
T0NPUkUnIGJ1dHRvbnMiIGUvb3UKIkJ1dHRvbi9LZXkgcmVtYXAiLCBjb25maWd1cmUgbyBnYW1l
cGFkIGUgdGVudGUgbm92YW1lbnRlLiBBcGVuYXMKY29yZXMgY29tIGNvbmZpZ3VyYcOnw7VlcyBk
ZSAiQm90w7VlcyIgZS9vdSAiUmVtYXBlYW1lbnRvIGRlCkJvdMO1ZXMvVGVjbGFzIiBhcGFyZWNl
bSBuZXN0YSBsaXN0YS4K"

    # ALERT_NO_MAPS_es - base64
    ALERT_NO_MAPS_es="Ck5vIHNlIGVuY29udHLDsyBuaW5ndW5hIGNvbmZpZ3VyYWNpw7NuIHBhcmEgZXN0ZSBHQU1FUEFE
IGVuIG5pbmfDum4KQ09SRSBkZSBNaVNUZXIuIEFicmEgdW4gQ09SRSwgYWNjZWRhIGEgIkRlZmlu
ZSAnTk9NRURPQ09SRScgYnV0dG9ucyIKeS9vICJCdXR0b24vS2V5IHJlbWFwIiwgY29uZmlndXJl
IGVsIEdBTUVQQUQgZSBpbnTDqW50ZWxvIG51ZXZhbWVudGUuClNvbG8gbG9zIENPUkVTIGNvbiBj
b25maWd1cmFjaW9uZXMgZGUgIkJvdG9uZXMiIHkvbyAiUmVhc2lnbmFjacOzbiBkZQpib3RvbmVz
L3RlY2xhcyIgYXBhcmVjZW4gZW4gZXN0YSBsaXN0YS4K"

    # NO_GAMEPAD_en - base64
    NO_GAMEPAD_en="Ck5vIHJlZ2lzdGVyZWQgZ2FtZXBhZCB3YXMgZm91bmQhCgpUbyB1c2UgdGhpcyBzY3JpcHQsIGEg
Z2FtZXBhZCBtdXN0IGJlIHJlZ2lzdGVyZWQuIFRvIGRvIHRoaXMsCnRoZSBnYW1lcGFkIG11c3Qg
Zmlyc3QgYmUgY29uZmlndXJlZCBpbiB0aGUgTWlTVGVyIG1lbnUgYW5kL29yCkNPUkUgbWVudSB1
bmRlciAnRGVmaW5lIEJ1dHRvbnMnIGFuZC9vciAnQnV0dG9uL0tleSBSZW1hcCcuCgpJbiBhZGRp
dGlvbiwgZG8gbm90IGZvcmdldCB0byBhY2Nlc3MgdGhlICdIZWxwJyBtZW51IGZvcgppbXBvcnRh
bnQgaW5mb3JtYXRpb24gb24gaG93IHRvIGNvbmZpZ3VyZSBhbmQgdXNlIHRoaXMgc2NyaXB0LgoK
Q2xpY2sgJ0V4aXQnIHRvIGNvbnRpbnVlLgo="

    # NO_GAMEPAD_pt - base64
    NO_GAMEPAD_pt="Ck5lbmh1bSBnYW1lcGFkIHJlZ2lzdHJhZG8gZm9pIGVuY29udHJhZG8hCgpQYXJhIHV0aWxpemFy
IGVzdGUgc2NyaXB0LCDDqSBuZWNlc3PDoXJpbyByZWdpc3RyYXIgdW0gZ2FtZXBhZC4gUGFyYQpp
c3NvLCBvIGdhbWVwYWQgZGV2ZSBwcmltZWlybyBzZXIgY29uZmlndXJhZG8gbm8gbWVudSBkbyBN
aVNUZXIKZS9vdSBubyBtZW51IGRvIENPUkUsIGVtICdEZWZpbmUgQnV0dG9ucycgZS9vdSAnQnV0
dG9uL0tleSBSZW1hcCcuCgpBbMOpbSBkaXNzbywgbsOjbyBzZSBlc3F1ZcOnYSBkZSBhY2Vzc2Fy
IG8gbWVudSAnSGVscCcgcGFyYSBvYnRlcgppbmZvcm1hw6fDtWVzIGltcG9ydGFudGVzIHNvYnJl
IGNvbW8gY29uZmlndXJhciBlIHVzYXIgZXN0ZSBzY3JpcHQuCgpDbGlxdWUgZW0gJ1NhaXInIHBh
cmEgY29udGludWFyLgo="

    # NO_GAMEPAD_es - base64
    NO_GAMEPAD_es="CsKhTm8gc2UgZW5jb250csOzIG5pbmfDum4gR0FNRVBBRCByZWdpc3RyYWRvIQoKUGFyYSB1dGls
aXphciBlc3RlIHNjcmlwdCwgZXMgbmVjZXNhcmlvIHJlZ2lzdHJhciB1biBHQU1FUEFELiBQYXJh
CmVsbG8sIGVsIEdBTUVQQUQgZGViZSBjb25maWd1cmFyc2UgcHJpbWVybyBlbiBlbCBtZW7DuiBk
ZSBNaVNUZXIKeS9vIGVuIGVsIG1lbsO6IGRlbCBDT1JFLCBlbiAnRGVmaW5lIEJ1dHRvbnMnIHkv
byAnQnV0dG9uL0tleSBSZW1hcCcuCgpBZGVtw6FzLCBubyBvbHZpZGUgYWNjZWRlciBhbCBtZW7D
uiAnSGVscCcgcGFyYSBvYnRlbmVyCmluZm9ybWFjacOzbiBpbXBvcnRhbnRlIHNvYnJlIGPDs21v
IGNvbmZpZ3VyYXIgeSB1dGlsaXphciBlc3RlIHNjcmlwdC4KCkhhZ2EgY2xpYyBlbiAnU2FsaXIn
IHBhcmEgY29udGludWFyLgoK"
}

### initializeGamepadDefinitions - Load strings used by generateGamepadFiles
initializeGamepadDefinitions() {
    # LIST CONTROLLER IDS - base64
    LIST_GAMEPAD_IDS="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"

    # Initialize gamepad layout tags
    LAYOUT_TAGS[1]="← ↓ ↑ → A B X Y L1 R1 L2 R2 L3 R3 B1 ST SL"
    LAYOUT_TAGS[2]="← ↓ ↑ → A B X Y L1 R1 L2 R2  ← ↓ ↑ → ST SL"
    LAYOUT_TAGS[3]="← ↓ ↑ → U D L R  A B X Y L1 R1 L2 R2 ST SL"
    LAYOUT_TAGS[4]="← ↓ ↑ → ■ ✖ ● ▲ L1 R1 L2 R2 L3 R3 B1 ST SL"
    LAYOUT_TAGS[5]="← ↓ ↑ → ■ ✖ ● ▲ L1 R1 L2 R2  ← ↓ ↑ → ST SL"
    LAYOUT_TAGS[6]="← ↓ ↑ → U D L R  ■ ✖ ● ▲ L1 R1 L2 R2 ST SL"
    LAYOUT_TAGS[7]="← ↓ ↑ → A B L R Z Z2 L3 C:← ↓ ↑ → B1 ST SL"
    LAYOUT_TAGS[8]="← ↓ ↑ →  A B C  X Y Z  L1 R1  B1 B2  ST SL"
    LAYOUT_TAGS[9]="← ↓ ↑ →  A B C D  X Y Z W  B1 B2 B3  ST SL"
}

### initializeGCMFontsDefinitions - Load strings used by generateGCMFonts
initializeGCMFontsDefinitions() {
    # GCM Fonts - base64
    GCM_TerminusBold16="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
AAAAAA=="

    GCM_TerminusBold22x11="UEsDBBQAAAAAADB791xOqGJnWBUAAFgVAAAcAAAAR0NNLVRlcm1pbnVzQm9sZDIyeDExLnBzZi5n
eh+LCAidXGJqAv9HQ00tVGVybWludXNCb2xkMjJ4MTEucHNmAKVcaXDcRnYGVy5pq0KL9p+UXHaJ
zn1tEiqMZTl2PMydbJw7m/sgo0ROYtlrrZO1E3k9LYripYscALxESRR1UKLu+5awA8B2lWgaM/yT
lLPe8av83KoktT+yVXH5S2MwmMHRjelZ9StwBsPXD92vX79+7/VrfOXqFwc1Xp7mV5v/5XOa9gX+
8b38+h4tWiyrj+W0PhaC/92ytFTJsV7L6v2Ig1WFb/YuVz97rRxL4+YtVP6TA6pQqfxP9TMvwG2P
gOg+XXqtbdbzrFNbq3Vqz7NtvBEirPVajsP6Kp1XGSwfXmX+XU4Tt8Gvka9hynGD4j/b76UPuWpb
4mUD80FrseS0Hnao53LPhSpc7jnU08NyGbj3OM7lnns9d3qu8U8xbofVZq3qWd3T3vOitln7Ogth
s/aigKY/9mHxZcHnAazkWORa6Nl6rVtbxfmzikM3v2te/Kctcf77o/dtyx+VV9lSog2rtNVS+Wi9
rK5Ce6QFwVOjshi0J/3M7hQ0fk2WvLUUgbet9gjEMTu5BHVpXVXuBbK0gT3BOrQ21sa/dca49VSk
lesVuJvsW9izPGuOK5+bIhwZz8LyOT6ObdUZ18ZW+SoqozzGudGr+bi9/NtjGZi9Mchb2fx4nPO3
1/K1U6+1gT0uwHhLW+J92NTTbn3AtvtyYj1hdVtbrJesDkvzoVbWcazVtbGrKUkOeavx/WFkVDwC
6bGIy2HzEmLDSn9LtyCYi0ucI1v590eZL7nBXE22Yxv7d/aR9kZtZrVz7qzTutlGzrfNKTnzNZMP
G7ksv6BtsWyrpqOsFy0xD9TKqsizQ2ivjtKqFG4wequreiqEoO3rJNT7WHdVun396M/TPtZ89AJd
2t6C7grx12Vi5a3vVqKSxdcwjb4HvOuqzr3eFG4o6X3WZj6uW623rNerch7XUKGOXcu5tLGma6OQ
s2R0+YypaoZgFLqEsznA1aqYvn6szkhJGzR/LbRWc5ldZ3XV56cWm8UNjtY1SISqmG4n66rj9kXm
vgg3X+9XnM+isWjwwafU0CrCNsS0TpfVWetXm9SCiD8zWypFuGmZjI+Vr6fX1WZbG2suuXIZjlOK
P0XGh1ByVkdWeLG98x7XYP9WgyV+Z3GqWTKZ1Oppvd6Qgj4WlQj/Tko3umrJZCcmXQ0Q0c1HKOab
rIhy3N4m7X05U9ajbcwn2pwei3YJpOV3TcWXgigEvovIvgz4s1nbwlestzhs5d821/iYbTlk84z1
WNYn1retj7nMJIuMD69zDbnVXwG5xpTxIS5nTXRJQraUxi0Bz3K6Vf2WQTfKNQnd6hztbKJ/G6tf
c3tS1Nbmchbayk9qT/L1Zm3KL/P93Wjx7fCP+Sh+wr+zHhHdKDX/078XjVvgMfky6Evh+sy+5eu6
Oa4vxevbOgl0Ci3frqquDO2cwJ7xZ0ia7ioJxOk+Uu33BvZw1mtSx4e2cuslV5OxXH3Mc9J5nNSX
Ij2ZluNAA4vthwA669ZDZLXNpmuFOpbjpsZiTW1e5FnzeVGnK2pDYr2X8UEkv+EKuT5ln6XbG+hc
3m7WloJg/jV41xUC52g3t/9e4LCx6tV2WelYwWoJdErtB2gfsCUrDlLpU+CDTF8K5UFCN6qLVcdN
ZIO+bPlr1uuZej0an/P/n6trYHmsLS1na+S2V4JfWbIe1cGhzpSVhv4NIc+y6PoU19Z1UW9r7ZXY
wXkF/2IVa9jnmyIc45qVqcRAZPN4U00/V3U0a0i6/xR52RTYD0zu7bYSf8iyPZMxsTCiqSIPyZZk
6b5gRNX0etgGFdxwhVHBDVb2tUq4WetFkmdh31T4EPZNBTcZaVKhq6LXw/aq4IZtyMZN9ipLJsNR
UMENJUzmuch9ye0siLfmq1EsDtab6f2Lyhbt3Rqg8q7WgPcqMp6prBdibohxxdFEMW7YBpW5GdJV
wc2c83WdKuuVqL0yitlrbDzyGIyaKOYYtCGInHdp70Rsjy4rKRFxez1cE4O/yfId/sRQApa0/9Ns
7UPL1nz4eopnawL5kqyzftvfSkmxit4J1im1uSleCcT8DXFV5OE59ip7uakd9ZS10equj3EznzdX
tSZz4e4jrye3A6L7lH1V2csztQhne8PLamLLRXWKkj8jsd1C6/d17b97QtvXb8OzbKv1Us3q6LBS
uFpXDVu+zyDqm5rPwClyyluqUriFy/0TrF2qJxsYjVqNsjjXyvWlHtVLrE3Fa0D7Q8KnHES/h/Kr
0oZQm6qsQ2HfVHBDPamCG8RG5RG0nGC2q+A2LLPmuA3LTDWGF9Uhn0p9dNkq2NwnC4psjEXQUemo
qO28tWv+fqFqxMLHbaUN7YozWtYGWXtFv8tWChF/ZZaOCFc8h1TGLenpSW3vSnLfqZKgG8iOWhwx
4IMarszaktNtJTaYFbtKrkshl1Xsh42cH1t9a0HBJpCNXta4dfZuiI3HNvbN1mwNxdhVnA9hrMlv
aZ/SnkS9Rmb8LBwbFX0mW1tUi2zOo6IOzeJonZk+znsRH2cL/4/U2qlF2j6s+0551sp+QNI/zopd
JXFfrO4/+LA5JhPb2Jcz9756m+xnxfdlZTZtoJPEvZPJWVBDJS4njl35s+kdKy7rvt5Jei5ZOTk1
rykGgeeUbmm+hT2JtFYPIn7bLRkfVGJtSTkTRwVD/atSQk3WahGvW9l7GslP1SwQWGmvQbzbLaId
/X98vz2f6Zt+dxD3X8X+SNCfZlkum6zXqnHM8FOUN9itmDEoyltbr5hjk9XONqvNSu8y+5l4j7I1
LBn/zdUz9ZrlfgZ9C8ctp7rzxZKgYHtaWblR4qwITRPvDT1cxqUoZ8T3LANoXj/E7H6INshoyHff
ZHmOcdzwTq2I96je0D7SPta+Gsu5+pr1Zu//9n7Dys5vi898WWlgRPWJbO3+TGv8Fa9vnz3d3dtd
4RcHeV+j9pnankRYQ8WmzcrJCbKr2ioq+8cN3JQ/1DQnJ1FDsn+csB8U6KYtjiy64syguC9dw21l
D9viHrEibla+kWwsRPsXwW7bGha1HFRj/Ekui/dFwrwxlVwfedRVtNfhP10thyhs6Xrl/e4wlv2C
timMFNYgba+HVNewNbW8SxHduM+rkptU33XJjP/W+NAC3SwpjqxCvf560UpMQVZD5KMns/aycp7C
Gtn78+leNaMb1simm9Y4zXyRetRPwRfJytFKn5OQ5xOEGdSNXskpN0p3zW5TyVMI9wvV95JkNeL6
LJQadbqyGnG6jT1LVT8rWkPuO4U8VKcbraGWXy3L7xPbhWI5i+Nm5wLGbcXsvJVQ0kI5UykbWPPY
sYqH0HpprG+h1KiUVOy1qf2QqCGxH8K+qdNN1JDQjT5dLS5Xr6EUl1OnG/o42XTTMV15vvIa7VG2
zmolt87/zT9fpJIHHVrd2XRXsdVWe286E1qeB12vkZmzl5aaZmtLfZcoc20J6avrVFmNuE4Nn57M
6pXn9MZryPLPolhqsbbMHIyE/LaSOx4+rVmeY461dkYhrNPMz8qx1s4SJNsitsEbK5CqbZ/UVFk5
T9lnFKLr0CpF/RDySv2MQlhHKRafQTeIBnQo5ek21paG3pGffYivx9l5unHcbB8njpud05ugm+kz
iG0NsZ5s4OZYa2cqNEkdlfMXcdte3F6xbR98WrVnt3L2QZPUEfnoWXSTspOVT9vw51vJfwh35Gte
a1WyGrAhFpUT5fcpnUuq/u8dLTuP/wU+TsEO1oe+Tu2tg/UhS+fBLNVxP22CK+ubDyK/u/m5pPge
dvKcZdLv9vsqyy0X5T/L5MHXrsnTM3kmtnhEZyo6qucr0+BbQVW1nIqGhvtS8f0q8RirnfX8bniW
jdusb5alsqeYZSM+7LjxepXk9JCeNRDkrCXtixC2CmKvGbipNlS0ivJ5nNAO+g6n9W4ElvgvreRK
yGVHC/PppLLzXkQGP4317r20rRGxG3z+Rs8Xp3Al54SzziXla3j5Or4851GkLaU7nFzy+2IAof3Z
GOv4/JTvUgVc7mh5v1ueg9yptXYOReWskXw+y8+WiOz2Zn1Tef9D3lLdaxbHTZrkTCd2/ttVx6Ii
EyGVs0syPbE140yFii4Jy+scoivtBibfR01qFJEuicfZ1eiGOqUj650DCZ3yaYYuqc+hiC8WapMk
TitnQDJjCtU1Zo2S5dUkWyK0uzL5ENheEbtLYEfFba+I3SXAVYuXxHdzVPRDq+ckOrXWzp41sbmq
9VrMY5LWEfDV+uDpD57+lvWtaqbaf2jfqCxpH1SWYjne6TXlM/VcqlSN7LUqPnpBVDqL7jv1bLBw
TBXsSakuEeCncLNsT5keFq2FSdwMP0DaXoH8Cu2+PvaK9lqd7mvaK5L3HjToPsOerdN9VntGMC8q
VkX5fQp1XW1tazrfMt4VIeHDI9XZ0ll9E1vwLjbRszdXNmsh5LXNMZCVsE4+Azfr7GST97nEfFMZ
bvgONlHWcJRnkvcTZK7dibO0rfgMrdgEUrpbOGzkeKurkG0/JPFFuL0ZJ92ldEV6J6bRVc+hxGtk
x1PDlaKVnIZ4Bk3zuGd9HVDK2/bPVEVrJHGjsSUV/1gtHtXKmcHsGs3ehaTKhwh/m/JBxUfP5EPq
7KSYsoiu2plM0Y50Nt3MPex6nVAXir10kV0dzVpuZoOHvk0HW6s9xT1f/+/b2fuvfLzC/eu8JbdI
uJcX2Q/vrb+dqkOsH3hvO7VutqUq7Vut5/id6F1TT2ZAayWY943o+Wq+uj2inM/4uPa42mMimvyx
IB7X5H2Kn/fzUzmPK7xtOc7DzwuxHqm9i3W7pcqHR3gPoYG1WWCo9lZU0tS21978KuON/zZH/92z
lerbZsXvcxS1V043fK9mmI8cWJ2+LMtza6M1Quws3zS5yqtFS7L0WfhGwujOYrS9xWOgqVv8uo3i
CdDk8H/dv0uzE6Dpo/yaA7F5mtyP4kkUT6F4jv/Wzy+G4vkHIyhe5hXvoHgFxRugQZNj87trKC6g
eJP/cJJf4zRxhX/oNHGHJu7xbwWauEYTPv4YTTKa5PSGD/M7A8V7sBmeLs4RY8R2EOsntpPYALFd
xAaJDREbJjZCbJTYeXwfvh8/gB/ED+GH8SP4UfwYfpxGD+AnaNTEF/CTxArEdBouFM8SGyM2TqMT
+CkanaapMfw0jU6ReRFdpC9iA43P4Wdo/Ai6aXweP0vjR/EMjR/DRho/jmdp/AQ20fgCnqPxk/g5
PI8X8PM0OosXkUMPfsEbWx6nwjX8oldYLlDhOn7JO0KFG/hlKtzEr3jmskmFW/hVKtzGr1HhDn7d
O7g8SYW7+A1vcHmaCvfwRW+YCvfxm97M8gwNLJLO8BLpO/Bb3uzyLOn9+O3lg6TvxO94h5YPkz6A
3/Xmlo+Qvgu/R/ogfp/0IfyBt4v0YfyhN798jPQRfIn0UfwR6bvxx6TvwZ94x5cXSN9L5mX8afkc
6fvwZ8sTpO/Hn+MvyLyEv8Rf4a/Riz7vAulj+BvSx7G5tIP0Av6WdB1/510l3cAW0k28TPoE/p70
SfxDidOYwj+Wpkifxiukz2Ar6QfwKumzeI30g/iyd4/0Q3i9xEg/jG2kz+ErpB/BGyXzDdLn8U+k
H8U/k34MXyX9OE2N403ST+CtEu/OAk0VaHaSZqfo3F38S2kn6Sfxr6Sfwna8ja/hHdg7YA/BvgP7
FOx52Mdgz8E+DnsB9iLs06Vx2Cdhny9Nwj4H+wzsAdi7aOA07BHYJ2APwr4C+xrsS7Bvw74J+z7s
CdizKM6jeBTF46D+BbxbgH0E9lnYl2Hfgn0R9jiKiyjeQvE+aM8YimdQvIsiF/8jKJ6mEf6/2zRy
GjQxzi9enYu50U/GTjLvk3mXzNtkXifzJplXydxH5n4yBskYImOUjN1k8krGMTJOk7FIxikyTpKx
QMYJMo6TeYTMeTKPwt4Jexj2KOzdHufDHth7Ye+Dvd/jLBlzxmAXOJUxMnQyCmSMk2mSOUHmJJl8
HhsGGZNkTJDBf+WTYZrMGTIv8H9cIeM2GbfIuEnGDTKuk3GNDN7KBTJPknmKY5wh4zIZl8i4SMYF
Ms6TcY6Ms2QeI5O3j6sRY5aMo2TMk3GEjDkyDpNxiIyDZB4i8zCZXK0YjIwdZN4j8w6Zt8i8RuYN
MvmjB8jYRcYwGSNk7iGTS+wYx+ZInCujZPJfh8kcInOQzF1kDpDJOdpPJqfFKd4n4x4ZnLuLZJ4m
k4+3DtuAbcLmEjAFexr2DOwDsA/CPgSbM/EC7Kuwb8C+C/senENwDsPx2TBFxgEyZsjgnDlA5iyZ
vP3n+T/2kMFHax8ZvG0FMnUyDTLP8lEehnMRbgGuDvcQ3MOwD2NZ93R8yODOweWScXX5DtwbWD7h
HYN7F8unaOAEXK4Whw/hwSAezPJvnMMjHPUi/+DSN8IV9B7OsD1c/q7z22EUeeuGp1Hkd8MzoB33
UbzEnz5HE3xYmUHM18NT/JrmF0dgnCg7yK9D/PI1+hF+8UFinA7jappx9d9/BjQwD6d/ZQzOzpVx
OANwdsEZhDMEZw+cvXD2wdkPh/9rCs40nBk4B+DchHMLzl049+DugNsPdyfcAbhDcIfhjsEdh2vA
NeFOwZ2GOwP3ANx5uEfhchYch3sO7nm4F+By3t2Eewvubbh38P4U3p/G+zN4/wAeDOHBFB5M4wH/
fhAOZ/QInFE4u+HMwuG/zME5AucYnONwTsBZgHMFzlW4s3APwj0D9yzcK3D5L9fgXscnNxm/dsBh
cPjfAhwdzgScSTicCUfhLMI5DeccnPNwrsG5Duc2HD50u+AOwt0Ddy/cCbiTcBfhnoZ7Ce5leAxe
P7yd8AbgjcAbhbcb3h54e+Htg7cf3jg8A94EvEl4U/Cm4R3A8px3GN5ReCfgLcA7Ce8UvEV4p+Gd
gXcW3jl45+FdhHcJHn/IFXjX4F2HdwPeTXi34N2GdwfeXXj3UepHaQClQZSGUBpGaQSlUZR2o7QH
pb0o7UNpP0pjKBVQ0lEyUJpGaQalAyjNonQQpUMoHUZ5DGWugAYmUC6grKNsoGyizG8nUZ5CeRrl
GZQPoDyL8kGU51A+gvI8ykdp4hLKx1A+jvIiyqdRPo8y/+UyytdQvo7yDZRvonwL5dtYKWBFx8oE
ViaxMoWVaazMY+UoVk5gZQErJ7FyCivnsHIeKxewchErl7ByGSs3sMIltp8L+giX5OFhfu3iEszt
FTbJLz4PGLdJBq+ChrjaGOK9GOJKcEjnl8EvE7zCAr+4ZTK8yCdVP/4fukn8SSFhAABQSwECPwMU
AAAAAAAwe/dcTqhiZ1gVAABYFQAAHAAAAAAAAAAAAAAAtIEAAAAAR0NNLVRlcm1pbnVzQm9sZDIy
eDExLnBzZi5nelBLBQYAAAAAAQABAEoAAACSFQAAAAA="

    GCM_TerminusBold28x14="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
AAEAAQBKAAAALRgAAAAA"

    GCM_TerminusBold32x16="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"

    # Fonts used by GCM and current terminal font
    SMALL_FONT="${GCM_FNT}/GCM-TerminusBold16.psf.gz"                         # small font
    MEDIUM_FONT="${GCM_FNT}/GCM-TerminusBold22x11.psf.gz"                     # medium font
    LARGE_FONT="${GCM_FNT}/GCM-TerminusBold28x14.psf.gz"                      # large font
    EXTRA_LARGE_FONT="${GCM_FNT}/GCM-TerminusBold32x16.psf.gz"                # extra large font
    CURRENT_FONT=$(setfont -v 2>&1 | grep -o '/usr/share/consolefonts/[^ ]*') # current font
}

### initializeGCMiSTerKunDefinitions - Load strings used by generateGCMiSTerKun
initializeGCMiSTerKunDefinitions() {
    # MiSTer Kun ASCII image - base64
    MiSTer_Kun_logo="V1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dX
V1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dX
V1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dX
V1dXV1dXYy47WFdXV1dXV1dXV1dXWDsuY1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dX
V1dXV1dXV1dXV1dXV1dXV1dXV1dXV04nLjosIGxXV1dXV1dXV1dsICw7Li5OV1dXV1dXV1dXV1dX
V1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dYZC4sYzsubCwuOzs7Ozs7Oy4s
by47Oiwub1hXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dXV3gg
bDBOV1dXV1dYWFhYWFhYWFhXV1dXV04wbCBkV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dX
V1dXV1dXV1dXV1dXV1dXTS4nV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXVywuTVdXV1dXV1dXV1dX
V1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dXTS4nV1dXV1dXV1dXV3gwV0t4TldXV1dX
V1dXVywuTVdXV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dXTS4nYzs6
OjsnJyc6Oi4gJyAuOjonJyc7Ojo7YywuTVdXV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dX
V1dXV1dXV1dXV1dObCA6Yy5XTU5sO29NTWsgYyB4TU1vO2NOTU0nOmMgbFhXV1dXV1dXV1dXV1dX
V1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV0sgOlhXTmwnbzBOTktrbDsuLi4sbGtLTk5LZCdj
TldYYyAwV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV2MgTldXV1dOT29j
OycuO2RjJ2NkOyAnO2Nva05XV1dXVyA6V1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dX
V1dXV1dXV0suO0tXV1dXV1dXb2tra2w6Yzpja2t4bFdXV1dXV1dLOiBLV1dXV1dXV1dXV1dXV1dX
V1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dObyA7V1dXV1dXV09XV1dXV1dXV1cwV1dXV1dXVzog
b05XV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dXVy4nV1dXV1dXV1dX
V1dXV1dXV1dXV1dXV1dXVywuV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dX
V1dXV1cwIDtrV1dXV1dXV1dXVzBkb2RPTldXV1dXV1dXV2s6IE9XV1dXV1dXV1dXV1dXV1dXV1dX
V1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dvIGtOTk5OTk5OTk4wLidka3gnLjBOTk5OTk5OTk5PIGxX
V1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dXV1dXazosLCwsLCwsLCwsOldX
V1dXOiwsLCwsLCwsLCw6a1dXV1dXV1dXV1dXV1dXV1dXV1dXV1cKV1dXV1dXV1dXV1dXV1dXV1dX
V1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1cK
V1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dX
V1dXV1dXV1dXV1dXV1dXV1cKfD09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09
PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PXwK"

    # MiSTer Kun text files - base64
    MiSTer_Kun_en="ICAgICAgICAgSWYgeW91IGNhbiBzZWUgdGhpcyBlbnRpcmUgd2luZG93IGNsZWFybHksIHRoZSBm
b250IHNpemUKICAgICAgICBpcyBjb3JyZWN0LiBJZiB5b3UgY2Fubm90IHNlZSB0aGUgZW50aXJl
IHdpbmRvdywgc2VsZWN0CiAgICAgICAgYSBzbWFsbGVyIGZvbnQgc2l6ZSBvbiB0aGUgc2VsZWN0
aW9uIHNjcmVlbi4K"

    MiSTer_Kun_pt="ICAgICAgICBTZSB2b2PDqiBlc3TDoSB2ZW5kbyBlc3RhIGphbmVsYSBwZXJmZWl0YW1lbnRlLCBv
IHRhbWFuaG8gZGEKICAgICAgIGZvbnRlIGVzdMOhIGNvcnJldG8uIENhc28gbsOjbyB2ZWphIHRv
ZGEgYSBqYW5lbGEsIHNlbGVjaW9uZQogICAgICAgdW0gdGFtYW5obyBkZSBmb250ZSBtZW5vciBu
YSB0ZWxhIGRlIHNlbGXDp8Ojby4K"

    MiSTer_Kun_es="ICAgICAgICAgU2kgcHVlZGUgdmVyIGVzdGEgdmVudGFuYSBjb3JyZWN0YW1lbnRlLCBlbCB0YW1h
w7FvIGRlIGxhCiAgICAgIGZ1ZW50ZSBlcyBhZGVjdWFkby4gU2kgbm8gcHVlZGUgdmVyIHRvZGEg
bGEgdmVudGFuYSwgc2VsZWNjaW9uZQogICAgICAgICB1biB0YW1hw7FvIGRlIGZ1ZW50ZSBtZW5v
ciBlbiBsYSBwYW50YWxsYSBkZSBzZWxlY2Npw7NuLgo="

    MiSTer_Kun_in_use_en="ICAgICAgICAgICAgICAgICBUaGUgc2VsZWN0ZWQgZm9udCBzaXplIGlzIGFscmVhZHkgaW4gdXNl
LgogICAgICAgICAgICAgICAgTm8gY2hhbmdlcyBhcmUgbmVjZXNzYXJ5LgpXV1dXV1dXV1dXV1dX
V1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dX
V1dXVwo="

    MiSTer_Kun_in_use_pt="ICAgICAgICAgICAgICBPIHRhbWFuaG8gZGUgZm9udGUgc2VsZWNpb25hZG8gasOhIGVzdMOhIGVt
IHVzby4KICAgICAgICAgICAgIE5lbmh1bWEgYWx0ZXJhw6fDo28gw6kgbmVjZXNzw6FyaWEuCldX
V1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dX
V1dXV1dXV1dXV1dXV1dXCg=="

    MiSTer_Kun_in_use_es="ICAgICAgICAgICAgIEVsIHRhbWHDsW8gZGUgZnVlbnRlIHNlbGVjY2lvbmFkbyB5YSBlc3TDoSBl
biB1c28uCiAgICAgICAgICAgIE5vIGVzIG5lY2VzYXJpbyByZWFsaXphciBuaW5nw7puIGNhbWJp
by4KV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dXV1dX
V1dXV1dXV1dXV1dXV1dXV1dXV1cK"
}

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

### readFirstLine - Read the first line of a file into a variable, cut to N characters (same result as sed '1s/^\(.\{N\}\).*/\1/' + sed '2,$d' + $(cat FILE))
readFirstLine() {
    local file
    local max_chars
    local first_line

    # ARGUMENTS:
    file="$1"
    max_chars="$2"

    local -n line_target="$3"

    first_line=""
    IFS= read -r first_line <"$file" 2>>"$ERR_OUT"

    line_target="${first_line:0:max_chars}"
}

### saveFirstLine - Save only the first line of a file in another file, with " and ` replaced by ' and cut to N characters (same result as sed + cp + sed '1s/...' + sed '2,$d')
saveFirstLine() {
    local source_file
    local dest_file
    local max_chars
    local first_line
    local has_newline
    local single_quote

    # ARGUMENTS:
    source_file="$1"
    dest_file="$2"
    max_chars="$3"

    single_quote="'"
    first_line=""
    has_newline="ON"

    if ! IFS= read -r first_line <"$source_file" 2>>"$ERR_OUT"; then
        has_newline="OFF"
    fi

    first_line="${first_line//\"/$single_quote}"
    first_line="${first_line//\`/$single_quote}"
    first_line="${first_line:0:max_chars}"

    if [ "$has_newline" = "ON" ]; then
        printf '%s\n' "$first_line" >"$dest_file" 2>>"$ERR_OUT"
    elif [ -n "$first_line" ]; then
        printf '%s' "$first_line" >"$dest_file" 2>>"$ERR_OUT"
    else
        : >"$dest_file" 2>>"$ERR_OUT"
    fi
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

### loadTipsFlags - Load tips flags
loadTipsFlags() {
    # TIPS next to the menus flag (ENABLE / DISABLE)
    FLAG_SHOW_TIPS=$(readIniValue tips)

    # HELP menu hint flag (ENABLE / DISABLE)
    FLAG_SHOW_TIP_HELP=$(readIniValue tip_help)
}

### loadLanguageSettings - Load language settings
loadLanguageSettings() {
    # language settings
    LANGUAGE=$(readIniValue language)
    CASE=$(readIniValue case)
    MENU_ACCENTS=$(readIniValue accents)
}

### loadFontSize - Load font size (SMALL, MEDIUM, LARGE or extra large)
loadFontSize() {
    FONT_SIZE=$(readIniValue font_size)
}

### loadGCMState - Load initial GCM state - if 'stop' indicates an error on shutdown
loadGCMState() {
    GCM_STATE=$(readIniValue gcm_state)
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

# === generation

### generateGCMIni - Generate gcm.ini configuration file
generateGCMIni() {
    local ini_state

    # ARGUMENTS:
    ini_state="$1"

    cat <<EOF >>"$GCM_INI"
initializing_gcm_color=37
dialogrc_theme_color=DEFAULT
dialogrc_selector_color=1
language=en
case=NORMAL
accents=OFF
font_size=SMALL
tips=ON
tip_help=ON
gcm_state=$ini_state
EOF
}

### decodeBase64ToFile - Decode a base64 variable into a file
decodeBase64ToFile() {
    local variable_name
    local file

    # ARGUMENTS:
    variable_name="$1"
    file="$2"

    echo "${!variable_name}" | base64 --decode >"$file" 2>>"$ERR_OUT"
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

### generateLanguageFile - Generate language and menu message file
generateLanguageFile() {
    local lang_base64

    # Extract LANGUAGE file
    if [ ! -f "${GCM_DAT}/LANGUAGE.txt" ]; then
        lang_base64="LANGUAGE_${LANGUAGE}"
        extractBase64Zip "$lang_base64" "${GCM_DAT}/LANGUAGE_${LANGUAGE}.zip" "$GCM_DAT"
        mv "${GCM_DAT}/LANGUAGE_${LANGUAGE}.txt" "${GCM_DAT}/LANGUAGE.txt" 2>>"$ERR_OUT"
    fi
}

### generateHelpFile - Generate HELP file
generateHelpFile() {
    local flag_generate
    local help_base64

    if [ ! -f "${GCM_DAT}/HELP.txt" ]; then
        flag_generate="ON"
        help_base64="HELP_FILE_${LANGUAGE}"
        extractBase64Zip "$help_base64" "${GCM_DAT}/HELP_${LANGUAGE}.zip" "$GCM_DAT"
        mv "${GCM_DAT}/HELP_${LANGUAGE}.txt" "${GCM_DAT}/HELP.txt" 2>>"$ERR_OUT"
        generateTextFromOption "${GCM_DAT}/HELP.txt"
    fi
}

### generateAlertFiles - Generate alert messages
generateAlertFiles() {
    local alert_file
    local file_base64

    for alert_file in NO_GAMEPAD ALERT_NO_MAPS ALERT_DELETE_MAPS; do
        if [ ! -f "${GCM_DAT}/${alert_file}.txt" ]; then
            file_base64="${alert_file}_${LANGUAGE}"
            decodeBase64ToFile "$file_base64" "${GCM_DAT}/${alert_file}.txt"
            generateTextFromOption "${GCM_DAT}/${alert_file}.txt"
        fi
    done
}

### generateGamepadFiles - Generate gamepad IDS, configuration files and set layout tags
generateGamepadFiles() {
    if [ ! -f "$GCM_LGI" ]; then
        extractBase64Zip LIST_GAMEPAD_IDS "${GCM_LGI}.zip" "$GCM_CFG"
    fi

    # Generate gamepad config files
    if [ ! -f "$GCM_RGP" ]; then
        touch "$GCM_RGP" 2>>"$ERR_OUT"
    fi

    if [ ! -f "$GCM_SGP" ]; then
        {
            echo "ID=\"\""
            echo "MODEL=\"$NO_GAMEPAD\""
        } >"$GCM_SGP" 2>>"$ERR_OUT"
    fi
}

### generateGCMFonts - Generate font files used by GCM
generateGCMFonts() {
    local gcm_lang
    local gcm_font

    for gcm_lang in GCM_TerminusBold16 GCM_TerminusBold22x11 GCM_TerminusBold28x14 GCM_TerminusBold32x16; do
        gcm_font="${gcm_lang//_/-}"

        if [ ! -f "${GCM_FNT}/${gcm_font}.psf.gz" ]; then
            extractBase64Zip "$gcm_lang" "${GCM_FNT}/${gcm_lang}.zip" "$GCM_FNT"
        fi
    done
}

### generateGCMiSTerKun - Generate font size test screen files
generateGCMiSTerKun() {
    local mister_kun_base64

    if [ ! -f "${GCM_DAT}/MiSTer_Kun_logo.txt" ]; then
        decodeBase64ToFile MiSTer_Kun_logo "${GCM_DAT}/MiSTer_Kun_logo.txt"
    fi

    if [ ! -f "${GCM_DAT}/MiSTer_Kun_message.txt" ]; then
        mister_kun_base64="MiSTer_Kun_${LANGUAGE}"
        decodeBase64ToFile "$mister_kun_base64" "${GCM_DAT}/MiSTer_Kun_message.txt"
    fi

    if [ ! -f "${GCM_DAT}/MiSTer_Kun_message_in_use.txt" ]; then
        mister_kun_base64="MiSTer_Kun_in_use_${LANGUAGE}"
        decodeBase64ToFile "$mister_kun_base64" "${GCM_DAT}/MiSTer_Kun_message_in_use.txt"
    fi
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

# === checking

### checkAndFixGCMIni - Check and restore integrity of gcm.ini
checkAndFixGCMIni() {
    if [ -z "$INIT_COLOR" ] || [ -z "$THEME_COLOR" ] || [ -z "$SELECTOR_COLOR" ] || [ -z "$LANGUAGE" ] || [ -z "$CASE" ] ||
        [ -z "$MENU_ACCENTS" ] || [ -z "$FONT_SIZE" ] || [ -z "$FLAG_SHOW_TIPS" ] ||
        [ -z "$FLAG_SHOW_TIP_HELP" ] || [ -z "$GCM_STATE" ]; then

        if [ -f "$GCM_INI" ]; then
            rm -f "$GCM_INI" 2>>"$ERR_OUT"
        fi

        generateGCMIni STOP

        INIT_COLOR=37
        THEME_COLOR="BLUE"
        SELECTOR_COLOR="1"
        LANGUAGE="en"
        CASE="NORMAL"
        MENU_ACCENTS="OFF"
        FONT_SIZE="SMALL"
        FLAG_SHOW_TIPS="ON"
        FLAG_SHOW_TIP_HELP="ON"
        GCM_STATE="STOP"
        EXTENSION=""
    fi
}

### checkAndRestoreLangFiles - Check and restore the lang_files folder
checkAndRestoreLangFiles() {
    local language_file

    for language_file in ALERT_DELETE_MAPS ALERT_NO_MAPS HELP LANGUAGE MENUS_COL1 MENUS_COL2 MENUS_ONLY_COL1 \
        MiSTer_Kun_message MiSTer_Kun_message_in_use NO_GAMEPAD; do
        if [ ! -f "${GCM_DAT}/lang_files/${language_file}.txt" ]; then
            cp "${GCM_DAT}/${language_file}.txt" "${GCM_DAT}/lang_files/${language_file}.txt" 2>>"$ERR_OUT"
        fi
    done
}

### checkPreviousGCMState - Detect an improper shutdown, enable the deep check and reset a large font size
checkPreviousGCMState() {
    if [ "$GCM_STATE" = "RUN" ]; then
        DEEP_CHECK="ON"

        if [ "$FONT_SIZE" != "SMALL" ]; then
            FONT_SIZE="SMALL"
            setIniValue "$GCM_INI" font_size "SMALL"
        fi
    else
        DEEP_CHECK="OFF"
        setIniValue "$GCM_INI" gcm_state "RUN"
    fi
}

### isSourceFileValid - Check that a file is not empty and, in deep check mode, has valid shell syntax
isSourceFileValid() {
    local file

    # ARGUMENTS:
    file="$1"

    if [ ! -s "$file" ]; then
        return 1
    fi

    if [ "$DEEP_CHECK" = "ON" ]; then
        if ! bash -n "$file" 2>>"$ERR_OUT"; then
            return 1
        fi
    fi

    return 0
}

### validateDataFiles - Remove corrupted or outdated generated files so they are generated again
validateDataFiles() {
    local file
    local last_line
    local expected_marker
    local flag_language
    local flag_menus
    local data_file

    flag_language="OFF"
    flag_menus="OFF"
    expected_marker="GCM_LANG_VERSION=\"${LANG_VERSION}\""

    for file in "${GCM_DAT}/LANGUAGE.txt" "${GCM_DAT}/lang_files/LANGUAGE.txt"; do
        if [ -e "$file" ]; then
            if ! isSourceFileValid "$file"; then
                flag_language="ON"
            else
                last_line=$(tail -n 1 "$file" 2>>"$ERR_OUT")

                if [ "$last_line" != "$expected_marker" ]; then
                    flag_language="ON"
                fi
            fi
        fi
    done

    for file in "${GCM_DAT}/MENUS_COL1.txt" "${GCM_DAT}/MENUS_COL2.txt" "${GCM_DAT}/MENUS_ONLY_COL1.txt"; do
        if [ -e "$file" ]; then
            if ! isSourceFileValid "$file"; then
                flag_menus="ON"
            fi
        fi
    done

    if [ "$flag_language" = "ON" ]; then
        deleteLanguageAndMenuFiles
        FLAG_LANGUAGE_REBUILT="ON"
    elif [ "$flag_menus" = "ON" ]; then
        rm -f "${GCM_DAT}/MENUS_COL1.txt" "${GCM_DAT}/MENUS_COL2.txt" "${GCM_DAT}/MENUS_ONLY_COL1.txt" 2>>"$ERR_OUT"
    fi

    for data_file in ALERT_DELETE_MAPS ALERT_NO_MAPS HELP NO_GAMEPAD MiSTer_Kun_message MiSTer_Kun_message_in_use MiSTer_Kun_logo; do
        for file in "${GCM_DAT}/${data_file}.txt" "${GCM_DAT}/lang_files/${data_file}.txt"; do
            if [ -e "$file" ] && [ ! -s "$file" ]; then
                rm -f "$file" 2>>"$ERR_OUT"
            fi
        done
    done

    for file in "${GCM_FNT}"/*.psf.gz; do
        if [ -e "$file" ] && [ ! -s "$file" ]; then
            rm -f "$file" 2>>"$ERR_OUT"
        fi
    done

    if [ -e "$GCM_SGP" ] && ! isSourceFileValid "$GCM_SGP"; then
        rm -f "$GCM_SGP" 2>>"$ERR_OUT"
    fi
}

### watchMainLoop - Detect a state loop (too many iterations in one second), repair the language files and restart
watchMainLoop() {
    if [ "$SECONDS" != "$WATCH_SECOND" ]; then
        WATCH_SECOND="$SECONDS"
        WATCH_COUNT=0
    fi

    WATCH_COUNT=$((WATCH_COUNT + 1))

    if [ "$WATCH_COUNT" -lt 400 ]; then
        return
    fi

    WATCH_COUNT=0
    WATCH_REPAIRS=$((WATCH_REPAIRS + 1))

    if [ "$WATCH_REPAIRS" -gt 2 ]; then
        STATE="EXIT_SCRIPT"
        return
    fi

    deleteLanguageAndMenuFiles
    STATE="SCRIPT_INIT"
}
# === font and language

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

### loadLanguageFile - Load the selected language
loadLanguageFile() {
    source "${GCM_DAT}/LANGUAGE.txt"
}

### loadGCMenus - Load GCM menu arrays
loadGCMenus() {
    # MENU GENERIC
    MENU_GENERIC_COL1=(EXIT_MENU "")

    # MENU_HOME
    MENU_HOME_COL1=(HOME_EXIT_COL1 "" HOME_CORES_LIST_COL1 "" HOME_ADD_COL1 HOME_VIEW_NAMES_COL1
        HOME_RENAME_CORE_COL1 HOME_DELETE_COL1 "" HOME_GAMEPADS_COL1 "" HOME_SETTINGS_COL1 ""
        HOME_HELP_COL1 "")

    MENU_HOME_COL2=(HOME_EXIT_COL2 "" HOME_CORES_LIST_COL2 "" HOME_ADD_COL2 HOME_VIEW_NAMES_COL2 HOME_RENAME_CORE_COL2
        HOME_DELETE_COL2 "" HOME_GAMEPADS_COL2 "" HOME_SETTINGS_COL2 "" HOME_HELP_COL2 "")

    MENU_HOME_KEYS=("X" "-" "L" "-" "A" "V" "N" "E" "-" "G" "-" "C" "-" "H" "--")

    MENU_HOME_STATES=("EXIT_SCRIPT" "MENU_HOME" "MENU_CORES_LIST" "MENU_HOME" "MENU_ADD_CORE" "MENU_VIEW_NAMES"
        "MENU_RENAME_CORE" "MENU_DELETE_CORE" "MENU_HOME" "MENU_GAMEPADS" "MENU_HOME" "MENU_SETTINGS"
        "MENU_HOME" "MENU_HELP" "MENU_HOME")

    # MENU_CORES_LIST
    MENU_CORES_LIST_COL1=(LIST_CORES_EXIT "")

    MENU_CORES_LIST_KEYS=("X" "-")

    MENU_CORES_LIST_STATES=("EXIT_MENU" "MENU_CORES_LIST")

    # MENU_ADD_CORE
    MENU_ADD_CORE_COL1=(ADD_CORE_EXIT_COL1 "" ADD_CORE_FROM_LIST_COL1 "" ADD_CORE_FROM_TYPE_COL1
        ADD_CORE_FOLDERS_COL1 ADD_CORE_LIST_COL1)

    MENU_ADD_CORE_COL2=(ADD_CORE_EXIT_COL2 "" ADD_CORE_FROM_LIST_COL2 "" ADD_CORE_FROM_TYPE_COL2
        ADD_CORE_FOLDERS_COL2 ADD_CORE_LIST_COL2)

    MENU_ADD_CORE_KEYS=("X" "-" "L" "-" "T" "F" "V")

    MENU_ADD_CORE_STATES=("MENU_HOME" "MENU_ADD_CORE" "MENU_ADD_CORE_FROM_LIST" "MENU_ADD_CORE" "MENU_ADD_CORE_FROM_TYPE"
        "CONFIGURE_EXPERT_MODE" "VIEW_CORES_LIST")

    # MENU_RENAME_CORE
    MENU_RENAME_CORE_COL1=(RENAME_CORE_EXIT_COL1 "" RENAME_CORE_TYPE_COL1 RENAME_CORE_LIST_COL1)

    MENU_RENAME_CORE_COL2=(RENAME_CORE_EXIT_COL2 "" RENAME_CORE_TYPE_COL2 RENAME_CORE_LIST_COL2)

    MENU_RENAME_CORE_KEYS=("X" "-" "T" "L")

    MENU_RENAME_CORE_STATES=("MENU_HOME" "MENU_RENAME_CORE" "MENU_TYPE_NAME" "MENU_LIST_RENAMED")

    # MENU DELETE_GAMEPAD
    MENU_DELETE_GAMEPAD_COL1=(EXIT_MENU "")

    MENU_DELETE_GAMEPAD_KEYS=("X" "-")

    MENU_DELETE_GAMEPAD_STATES=("EXIT_MENU" "MENU_DELETE_GAMEPAD")

    # MENU REGISTER_GAMEPAD
    MENU_REGISTER_GAMEPAD_COL1=(EXIT_MENU "")

    MENU_REGISTER_GAMEPAD_KEYS=("X" "-")

    MENU_REGISTER_GAMEPAD_STATES=("EXIT_MENU" "MENU_REGISTER_GAMEPAD")

    # MENU_TYPE_NAME
    MENU_TYPE_NAME_COL1=(MENU_TYPE_NAME_EXIT "")

    MENU_TYPE_NAME_KEYS=("X" "-")

    MENU_TYPE_NAME_STATES=("EXIT_MENU" "MENU_TYPE_NAME")

    # MENU_DELETE_CORE
    MENU_DELETE_CORE_COL1=(DELETE_CORE_EXIT "")

    MENU_DELETE_CORE_KEYS=("X" "-")

    MENU_DELETE_CORE_STATES=("EXIT_MENU" "MENU_DELETE_CORE")

    # MENU_GAMEPADS
    MENU_GAMEPADS_COL1=(GAMEPADS_RETURN_COL1 "" GAMEPADS_SELECT_GAMEPAD_COL1 "" GAMEPADS_LIST_COL1
        GAMEPADS_RENAME_COL1 GAMEPADS_DELETE_COL1 GAMEPADS_TAG_COL1 GAMEPADS_REGISTER_COL1 ""
        GAMEPADS_MENU_CLONE_COL1 GAMEPAD_SHOW_CONNECTED_COL1)

    MENU_GAMEPADS_COL2=(GAMEPADS_RETURN_COL2 "" GAMEPADS_SELECT_GAMEPAD_COL2 "" GAMEPADS_LIST_COL2
        GAMEPADS_RENAME_COL2 GAMEPADS_DELETE_COL2 GAMEPADS_TAG_COL2 GAMEPADS_REGISTER_COL2 ""
        GAMEPADS_MENU_CLONE_COL2 GAMEPAD_SHOW_CONNECTED_COL2)

    MENU_GAMEPADS_KEYS=("X" "-" "S" "-" "L" "N" "D" "T" "R" "-" "C" "I")

    MENU_GAMEPADS_STATES=("MENU_HOME" "MENU_GAMEPADS" "MENU_SELECT_GAMEPAD/SHOW_CANCELL_BUTTON" "MENU_GAMEPADS"
        "MENU_LIST_GAMEPADS" "MENU_RENAME_GAMEPAD" "MENU_DELETE_GAMEPAD" "MENU_SELECT_EDIT_TAG/ID/CHANGE_TAG"
        "MENU_REGISTER_GAMEPAD" "MENU_GAMEPADS" "MENU_CLONE_GAMEPAD" "MENU_CONNECTED_GAMEPAD_LIST")

    # MENU RENAME_GAMEPAD
    MENU_RENAME_GAMEPAD_COL1=(EXIT_MENU "")

    MENU_RENAME_GAMEPAD_KEYS=("X" "-")

    MENU_RENAME_GAMEPAD_STATES=("EXIT_MENU" "MENU_RENAME_GAMEPAD")

    # MENU CLONE_GAMEPAD
    MENU_CLONE_GAMEPAD_COL1=(EXIT_MENU "")

    MENU_CLONE_GAMEPAD_KEYS=("X" "-")

    MENU_CLONE_GAMEPAD_STATES=("EXIT_MENU" "MENU_CLONE_GAMEPAD")

    # MENU_SETTINGS
    MENU_SETTINGS_COL1=(SETTINGS_RETURN_COL1 "" SETTINGS_THEME_COLOR_COL1 SETTINGS_SELECTOR_COLOR_COL1 ""
        SETTINGS_LANGUAGE_COL1 SETTINGS_CASE_COL1 SETTINGS_ACCENTS_COL1 SETTINGS_FONTSIZE_COL1 ""
        SETTINGS_TIPS_COL1 "" SETTINGS_ADVANCED_COL1)

    MENU_SETTINGS_COL2=(SETTINGS_RETURN_COL2 "" SETTINGS_THEME_COLOR_COL2 SETTINGS_SELECTOR_COLOR_COL2 ""
        SETTINGS_LANGUAGE_COL2 SETTINGS_CASE_COL2 SETTINGS_ACCENTS_COL2 SETTINGS_FONTSIZE_COL2 ""
        SETTINGS_TIPS_COL2 "" SETTINGS_ADVANCED_COL2)

    MENU_SETTINGS_KEYS=("X" "-" "C" "O" "-" "L" "F" "A" "S" "-" "T" "-" "D")

    MENU_SETTINGS_STATES=("MENU_HOME" "MENU_SETTINGS" "MENU_THEME_COLOR" "MENU_SELECTOR_COLOR" "MENU_SETTINGS"
        "MENU_LANGUAGE" "MENU_TEXT_CASE" "MENU_ACCENTS" "MENU_FONT_SIZE" "MENU_SETTINGS" "MENU_TIPS"
        "MENU_SETTINGS" "MENU_ADVANCED_SETTINGS")

    # MENU_THEME_COLOR
    MENU_THEME_COLOR_COL1=(EXIT_MENU_THEME_COLOR "" COLOR_BLUE COLOR_CYAN COLOR_GREEN COLOR_YELLOW
        COLOR_MAGENTA COLOR_RED COLOR_BLACK_WHITE "" COLOR_NEON_BLUE COLOR_NEON_CYAN
        COLOR_NEON_GREEN COLOR_NEON_YELLOW COLOR_NEON_MAGENTA COLOR_NEON_RED
        COLOR_NEON_WHITE "" COLOR_DEFAULT)

    MENU_THEME_COLOR_KEYS=("X" "-" "B" "C" "G" "Y" "M" "R" "W" "-" "L" "A" "E" "O" "N" "D" "H" "-" "F")

    MENU_THEME_COLOR_STATES=(EXIT_MENU MENU_THEME_COLOR BLUE/34 CYAN/36 GREEN/32 YELLOW/33 MAGENTA/35 RED/31
        BLACK_WHITE/37 MENU_THEME_COLOR NEON_BLUE/94 NEON_CYAN/96 NEON_GREEN/92 NEON_YELLOW/93 NEON_MAGENTA/95
        NEON_RED/91 NEON_WHITE/97 MENU_THEME_COLOR DEFAULT/37)

    # MENU_SELECTOR_COLOR
    MENU_SELECTOR_COLOR_COL1=(EXIT_MENU_SELECTOR_COLOR "" COLOR_STYLE_1 COLOR_STYLE_2 COLOR_STYLE_3
        COLOR_STYLE_4 COLOR_STYLE_5 COLOR_STYLE_6)

    MENU_SELECTOR_COLOR_KEYS=("X" "-" "1" "2" "3" "4" "5" "6")

    MENU_SELECTOR_COLOR_STATES=("EXIT_MENU" "MENU_SELECTOR_COLOR" "1" "2" "3" "4" "5" "6")

    # MENU_LANGUAGE
    MENU_LANGUAGE_COL1=(EXIT_MENU_LANGUAGE "" EN PT ES)

    MENU_LANGUAGE_KEYS=("X" "-" "E" "P" "S")

    MENU_LANGUAGE_STATES=("EXIT_MENU" "MENU_LANGUAGE" "en" "pt" "es")

    # MENU_TEXT_CASE
    MENU_TEXT_CASE_COL1=(EXIT_MENU_TEXT_CASE "" TEXT_NORMAL TEXT_UPPERCASE)

    MENU_TEXT_CASE_KEYS=("X" "-" "N" "U")

    MENU_TEXT_CASE_STATES=("EXIT_MENU" "MENU_TEXT_CASE" "NORMAL" "UPPERCASE")

    # MENU_FONT_SIZE
    MENU_FONT_SIZE_COL1=(EXIT_MENU_FONT_SIZE "" FONT_SIZE_SMALL FONT_SIZE_MEDIUM FONT_SIZE_LARGE
        FONT_SIZE_EXTRA_LARGE)

    MENU_FONT_SIZE_KEYS=("X" "-" "S" "M" "B" "H")

    MENU_FONT_SIZE_STATES=("EXIT_MENU" "MENU_FONT_SIZE" "SMALL" "MEDIUM" "LARGE" "EXTRA_LARGE")

    # MENU_TIPS
    MENU_TIPS_COL1=(EXIT_MENU_TIPS "" ACTIVE_TIPS DEACTIVE_TIPS "")

    MENU_TIPS_KEYS=("X" "-" "A" "D" "-")

    MENU_TIPS_STATES=("EXIT_MENU" "MENU_TIPS" "ON" "OFF" "MENU_TIPS")

    # MENU_ADVANCED_SETTINGS
    MENU_ADVANCED_SETTINGS_COL1=(ADVANCED_SETTINGS_RETURN_COL1 "" ADVANCED_SETTINGS_RESET_COL1 ADVANCED_SETTINGS_BACKUP_COL1 "" ADVANCED_SETTINGS_UNINSTALL_COL1)

    MENU_ADVANCED_SETTINGS_COL2=(ADVANCED_SETTINGS_RETURN_COL2 "" ADVANCED_SETTINGS_RESET_COL2 ADVANCED_SETTINGS_BACKUP_COL2 "" ADVANCED_SETTINGS_UNINSTALL_COL2)

    MENU_ADVANCED_SETTINGS_KEYS=("X" "-" "R" "B" "-" "U")

    MENU_ADVANCED_SETTINGS_STATES=("MENU_SETTINGS" "MENU_ADVANCED_SETTINGS" "MENU_RESET" "MENU_BACKUP" "MENU_ADVANCED_SETTINGS" "MENU_UNINSTALL")

    # MENU_BACKUP
    MENU_BACKUP_COL1=(BACKUP_EXIT_COL1 "" BACKUP_SAVE_COL1 BACKUP_RESTORE_COL1 BACKUP_DELETE_COL1)

    MENU_BACKUP_COL2=(BACKUP_EXIT_COL2 "" BACKUP_SAVE_COL2 BACKUP_RESTORE_COL2 BACKUP_DELETE_COL2)

    MENU_BACKUP_KEYS=("X" "-" "S" "R" "D")

    MENU_BACKUP_STATES=("MENU_ADVANCED_SETTINGS" "MENU_BACKUP" "MENU_SAVE_BACKUP" "MENU_RESTORE_BACKUP"
        "MENU_DELETE_BACKUP")

    # MENU RESTORE_BACKUP
    MENU_RESTORE_BACKUP_COL1=(EXIT_MENU "")

    MENU_RESTORE_BACKUP_KEYS=("X" "-")

    MENU_RESTORE_BACKUP_STATES=("EXIT_MENU" "MENU_RESTORE_BACKUP")

    # MENU DELETE_BACKUP
    MENU_DELETE_BACKUP_COL1=(EXIT_MENU "")

    MENU_DELETE_BACKUP_KEYS=("X" "-")

    MENU_DELETE_BACKUP_STATES=("EXIT_MENU" "MENU_DELETE_BACKUP")

    # MENU_CORE_MAIN
    MENU_CORE_MAIN_COL1=(CORE_EXIT_COL1 "" CORE_LOAD_COL1 CORE_LOAD_GAME_COL1 CORE_VIEW_LAYOUTS_COL1 CORE_VIEW_GAMES_COL1
        "" CORE_SAVE_COL1 CORE_EDIT_LAYOUT_COL1 CORE_EDIT_GAMES_COL1 "" CORE_TOOLS_COL1 CORE_CLEANUP_COL1 CORE_NOTES_COL1 "")

    MENU_CORE_MAIN_COL2=(CORE_EXIT_COL2 "" CORE_LOAD_COL2 CORE_LOAD_GAME_COL2 CORE_VIEW_LAYOUTS_COL2 CORE_VIEW_GAMES_COL2
        "" CORE_SAVE_COL2 CORE_EDIT_LAYOUT_COL2 CORE_EDIT_GAMES_COL2 "" CORE_TOOLS_COL2 CORE_CLEANUP_COL2 CORE_NOTES_COL2 "")

    MENU_CORE_MAIN_KEYS=("X" "-" "L" "E" "V" "G" "-" "S" "Y" "A" "-" "T" "C" "N" "--")

    MENU_CORE_MAIN_STATES=("MENU_HOME" "MENU_CORE_MAIN" "MENU_LOAD_SLOT" "MENU_LOAD_GAME" "MENU_SHOW_LAYOUTS" "MENU_SHOW_GAMES"
        "MENU_CORE_MAIN" "MENU_SAVE_SLOT" "MENU_EDIT_LAYOUT" "MENU_EDIT_GAMES" "MENU_CORE_MAIN" "MENU_SLOT_TOOLS" "MENU_CLEANUP"
        "MENU_SHOW_NOTES" "MENU_CORE_MAIN")

    # MENU_SLOT_TOOLS
    MENU_SLOT_TOOLS_COL1=(SLOT_TOOLS_EXIT_COL1 "" SLOT_TOOLS_MOVE_COL1 SLOT_TOOLS_SWITCH_COL1 SLOT_TOOLS_DELETE_COL1 SLOT_TOOLS_OVERWRITE_COL1 SLOT_TOOLS_COPY_COL1)

    MENU_SLOT_TOOLS_COL2=(SLOT_TOOLS_EXIT_COL2 "" SLOT_TOOLS_MOVE_COL2 SLOT_TOOLS_SWITCH_COL2 SLOT_TOOLS_DELETE_COL2 SLOT_TOOLS_OVERWRITE_COL2 SLOT_TOOLS_COPY_COL2)

    MENU_SLOT_TOOLS_KEYS=("X" "-" "M" "S" "D" "O" "C")

    MENU_SLOT_TOOLS_STATES=("MENU_CORE_MAIN" "MENU_SLOT_TOOLS" "MENU_MOVE_SLOT" "MENU_SWITCH_SLOT" "MENU_DELETE_SLOT" "MENU_OVERWRITE_SLOT" "MENU_COPY_SLOT")

    # MENU_CLEANUP
    MENU_CLEANUP_COL1=("CLEANUP_EXIT_COL1" "" "CLEANUP_CLEAR_CORE_COL1" "CLEANUP_DELETE_MAPS_COL1")

    MENU_CLEANUP_COL2=("CLEANUP_EXIT_COL2" "" "CLEANUP_CLEAR_CORE_COL2" "CLEANUP_DELETE_MAPS_COL2")

    MENU_CLEANUP_KEYS=("X" "-" "C" "D")

    MENU_CLEANUP_STATES=("MENU_CORE_MAIN" "MENU_CLEANUP" "MENU_CLEAR_CORE" "MENU_DELETE_MAPS")

    # MENU_DELETE_MAPS
    MENU_DELETE_MAPS_COL1=(MENU_DELETE_MAPS_EXIT_COL1 "" MENU_DELETE_MAPS_V4_V3_COL1 MENU_DELETE_MAPS_V1_JK_COL1)

    MENU_DELETE_MAPS_COL2=(MENU_DELETE_MAPS_EXIT_COL2 "" MENU_DELETE_MAPS_V4_V3_COL2 MENU_DELETE_MAPS_V1_JK_COL2)

    MENU_DELETE_MAPS_KEYS=("X" "-" "V" "J")

    MENU_DELETE_MAPS_STATES=("EXIT_MENU" "MENU_DELETE_MAPS" "v4 v3" "v1 jk")

    # MENU_SHOW_NOTES
    MENU_SHOW_NOTES_COL1=(SHOW_NOTES_EXIT_COL1 "" SHOW_NOTES_READ_COL1 SHOW_NOTES_EDIT_COL1)

    MENU_SHOW_NOTES_COL2=(SHOW_NOTES_EXIT_COL2 "" SHOW_NOTES_READ_COL2 SHOW_NOTES_EDIT_COL2)

    MENU_SHOW_NOTES_KEYS=("X" "-" "R" "E")

    MENU_SHOW_NOTES_STATES=("EXIT_MENU" "MENU_SHOW_NOTES" "MENU_SHOW_NOTES_READ" "MENU_SHOW_NOTES_EDIT")
}

### loadGCMenusFirstRun - Load arrays for GCM first-run menus
loadGCMenusFirstRun() {
    # MENU LANGUAGE_FIRST_RUN
    MENU_LANGUAGE_FIRST_RUN_COL1=(EN PT ES)

    MENU_LANGUAGE_FIRST_RUN_KEYS=("E" "P" "S")

    MENU_LANGUAGE_FIRST_RUN_STATES=("en" "pt" "es")

    # MENU TEXT_CASE_FIRST_RUN
    MENU_TEXT_CASE_FIRST_RUN_COL1=(TEXT_NORMAL TEXT_UPPERCASE)

    MENU_TEXT_CASE_FIRST_RUN_KEYS=("N" "U")

    MENU_TEXT_CASE_FIRST_RUN_STATES=("NORMAL" "UPPERCASE")

    # MENU FONT_SIZE_FIRST_RUN
    MENU_FONT_SIZE_FIRST_RUN_COL1=(FIRST_RUN_EXIT_FONT_SIZE "" FONT_SIZE_SMALL FONT_SIZE_MEDIUM FONT_SIZE_LARGE FONT_SIZE_EXTRA_LARGE)

    MENU_FONT_SIZE_FIRST_RUN_KEYS=("X" "-" "S" "M" "B" "H")

    MENU_FONT_SIZE_FIRST_RUN_STATES=("EXIT_MENU" "MENU_FONT_SIZE" "SMALL" "MEDIUM" "LARGE" "EXTRA_LARGE")

    # MENU THEME_COLOR_FIRST_RUN
    MENU_THEME_COLOR_FIRST_RUN_COL1=(FIRST_RUN_EXIT_THEME_COLOR "" COLOR_BLUE COLOR_CYAN COLOR_GREEN COLOR_YELLOW COLOR_MAGENTA
        COLOR_RED COLOR_BLACK_WHITE "" COLOR_NEON_BLUE COLOR_NEON_CYAN COLOR_NEON_GREEN COLOR_NEON_YELLOW
        COLOR_NEON_MAGENTA COLOR_NEON_RED COLOR_NEON_WHITE "" COLOR_DEFAULT)

    MENU_THEME_COLOR_FIRST_RUN_KEYS=("X" "-" "B" "C" "G" "Y" "M" "R" "W" "-" "L" "A" "E" "O" "N" "D" "H" "-" "F")

    MENU_THEME_COLOR_FIRST_RUN_STATES=(EXIT_MENU MENU_THEME_COLOR BLUE/34 CYAN/36 GREEN/32 YELLOW/33 MAGENTA/35 RED/31 BLACK_WHITE/37
        MENU_THEME_COLOR NEON_BLUE/94 NEON_CYAN/96 NEON_GREEN/92 NEON_YELLOW/93 NEON_MAGENTA/95 NEON_RED/91 NEON_WHITE/97 MENU_THEME_COLOR
        DEFAULT/37)

    # MENU SELECTOR_COLOR_FIRST_RUN
    MENU_SELECTOR_COLOR_FIRST_RUN_COL1=(FIRST_RUN_EXIT_SELECTOR_COLOR "" COLOR_STYLE_1 COLOR_STYLE_2 COLOR_STYLE_3
        COLOR_STYLE_4 COLOR_STYLE_5 COLOR_STYLE_6)

    MENU_SELECTOR_COLOR_FIRST_RUN_KEYS=("X" "-" "1" "2" "3" "4" "5" "6")

    MENU_SELECTOR_COLOR_FIRST_RUN_STATES=("EXIT_MENU" "MENU_SELECTOR_COLOR" "1" "2" "3" "4" "5" "6")

    # MENU TIPS_FIRST_RUN
    MENU_TIPS_FIRST_RUN_COL1=(ACTIVE_TIPS DEACTIVE_TIPS)

    MENU_TIPS_FIRST_RUN_KEYS=("A" "D")

    MENU_TIPS_FIRST_RUN_STATES=("ON" "OFF")
}

### formatMenuMessages - Format menu strings and tips messages
formatMenuMessages() {
    local menu_item
    local menu_col2_variable

    # Process Menus arrays
    MENU_CORES_LIST=(MENU_GENERIC MENU_HOME MENU_CORES_LIST MENU_ADD_CORE MENU_TYPE_NAME MENU_RENAME_CORE
        MENU_DELETE_CORE MENU_GAMEPADS MENU_SETTINGS MENU_THEME_COLOR MENU_SELECTOR_COLOR MENU_LANGUAGE
        MENU_TEXT_CASE MENU_FONT_SIZE MENU_TIPS MENU_ADVANCED_SETTINGS MENU_BACKUP MENU_ADVANCED_TOOLS
        MENU_CORE_MAIN MENU_SLOT_TOOLS MENU_CLEANUP MENU_DELETE_MAPS MENU_SHOW_NOTES)

    if [ ! -f "${GCM_DAT}/MENUS_COL1.txt" ] || [ ! -f "${GCM_DAT}/MENUS_COL2.txt" ] ||
        [ ! -f "${GCM_DAT}/MENUS_ONLY_COL1.txt" ]; then
        for menu_item in "${MENU_CORES_LIST[@]}"; do
            addMenuSpaces "$menu_item"
        done
    fi

    source "${GCM_DAT}/MENUS_COL1.txt"
    source "${GCM_DAT}/MENUS_COL2.txt"
    source "${GCM_DAT}/MENUS_ONLY_COL1.txt"

    for menu_col2_variable in HOME_HELP_COL2 HOME_EXIT_COL2 HOME_GAMEPADS_COL2 GAMEPADS_REGISTER_COL2 GAMEPADS_RETURN_COL2 GAMEPAD_EXIT_COL2 HOME_ADD_COL2 CORE_SAVE_COL2 CORE_EDIT_LAYOUT_COL2 CORE_EDIT_GAMES_COL2; do
        printf -v "${menu_col2_variable}_DEFAULT" '%s' "${!menu_col2_variable}"
        printf -v "${menu_col2_variable}_TIPS" '%s' "${!menu_col2_variable}${INDICATOR}"
    done
}

# === first run

### firstRun - Script executed on first launch to select language and visual help option
firstRun() {
    local restore_zip
    local restore_file
    local backup_file_found
    local backup_type
    local flag_backup_canceled

    flag_backup_canceled=0

    COUNTER_GAMEPADS=0
    GENERATE_FILES="OFF"
    MODEL_CUT="First Run"

    loadGCMenusFirstRun

    # Set initial tips flags
    setFlags() {
        setIniValue "$GCM_INI" tips "$TIPS_STATUS"
        setIniValue "$GCM_INI" tip_help "$TIPS_STATUS"
        FLAG_SHOW_TIPS="$TIPS_STATUS"
    }

    # Set language
    generateHeader "$LANGUAGE_MENU" 10 35 3

    SEPARATOR_MENU_EQUAL="$MENU_LANGUAGE_SEPARATOR_EQUAL"

    generateMenu MENU_LANGUAGE_FIRST_RUN

    runDialog

    processMenuChoice MENU_LANGUAGE_FIRST_RUN

    if [ "$STATE" != "$LANGUAGE" ]; then
        setIniValue "$GCM_INI" language "$STATE"

        if [ "$STATE" = "en" ]; then
            setIniValue "$GCM_INI" accents "OFF"
        else
            setIniValue "$GCM_INI" accents "ON"
        fi

        updateLanguageFirstRun
    fi

    generateFilesFirstRun

    cp "${GCM_DAT}"/*.txt "${GCM_DAT}"/lang_files/ 2>>"$ERR_OUT"

    # Set text case
    generateHeader "$TEXT_CASE_MENU" 9 "$MENUS_WIDTH" 2

    SEPARATOR_MENU_EQUAL="$MENU_TEXT_CASE_SEPARATOR_EQUAL"

    generateMenu MENU_TEXT_CASE_FIRST_RUN

    runDialog

    processMenuChoice MENU_TEXT_CASE_FIRST_RUN

    if [ "$STATE" != "$CASE" ]; then
        setIniValue "$GCM_INI" case "$STATE"

        applyLanguageOptions
    fi

    if [ "$LANGUAGE" = "pt" ] || [ "$LANGUAGE" = "es" ]; then
        MESSAGE_LN1=("$TEXT_QUESTION_ACCENTS")

        if ! yesNoDialog; then
            setIniValue "$GCM_INI" accents "OFF"

            applyLanguageOptions
        fi
    fi

    # Set font size
    generateHeader "$FONT_SIZE_MENU" 13 "$MENUS_WIDTH" 6

    SEPARATOR_MENU_EQUAL="$MENU_FONT_SIZE_SEPARATOR_EQUAL"

    generateMenu MENU_FONT_SIZE_FIRST_RUN

    while true; do
        runDialog

        processMenuChoice MENU_FONT_SIZE_FIRST_RUN

        if [ "$STATE" = "EXIT_MENU" ]; then
            break
        elif [ "$STATE" = "$FONT_SIZE" ]; then
            testFontSizeScreen IN_USE
            continue
        elif [ "$STATE" != "$FONT_SIZE" ]; then
            setFontSize "$STATE"
            testFontSizeScreen
            confirmFontSize "$STATE"

            continue
        fi
    done

    # set theme color
    generateHeader "$THEME_COLOR_MENU" 26 "$MENUS_WIDTH" 19

    SEPARATOR_MENU_EQUAL="$MENU_THEME_COLOR_SEPARATOR_EQUAL"

    generateMenu MENU_THEME_COLOR_FIRST_RUN

    while true; do
        runDialog

        processMenuChoice MENU_THEME_COLOR_FIRST_RUN

        if [ "$STATE" = "EXIT_MENU" ]; then
            break
        elif [ "$STATE" = "MENU_THEME_COLOR" ]; then
            continue
        elif [ "$STATE" != "MENU_THEME_COLOR" ]; then
            applySelectedColorTheme "$STATE" "$STATE_ARG_1"
        fi

        continue
    done

    # set selector color
    if [ "$THEME_COLOR" != "DEFAULT" ]; then
        generateHeader "$SELECTOR_COLOR_MENU" 15 "$MENUS_WIDTH" 8

        SEPARATOR_MENU_EQUAL="$MENU_SELECTOR_COLOR_SEPARATOR_EQUAL"

        generateMenu MENU_SELECTOR_COLOR_FIRST_RUN

        while true; do
            runDialog

            processMenuChoice MENU_SELECTOR_COLOR_FIRST_RUN

            if [ "$STATE" = "EXIT_MENU" ]; then
                break
            elif [ "$STATE" = "MENU_SELECTOR_COLOR" ]; then
                continue
            elif [ "$STATE" != "MENU_SELECTOR_COLOR" ]; then
                applySelectedColorStyle "$STATE"
            fi

            continue
        done
    fi

    # set tips in menus
    TIPS_MENU="\n${FIRST_RUN_TIPS_1}\n${FIRST_RUN_TIPS_2}"
    generateHeader "$TIPS_MENU" 11 35 2

    SEPARATOR_MENU_EQUAL="$MENU_TIPS_SEPARATOR_EQUAL"

    generateMenu MENU_TIPS_FIRST_RUN

    runDialog

    processMenuChoice MENU_TIPS_FIRST_RUN

    if [ "$STATE" = "ON" ]; then
        TIPS_STATUS="ON"
    else
        TIPS_STATUS="OFF"
    fi

    setFlags

    # Ask to restore if backup file exists
    restore_zip=$(find "$MISTER_ROOT" -maxdepth 1 \( -name "*gcm.zip" -o -name "*gcm_full.zip" \) -print -quit)
    restore_file="${restore_zip##*/}"

    if [ -n "$restore_file" ]; then
        backup_file_found=1

        MESSAGE_LN1=("$FIRST_RUN_RESTORE_1")

        if ! toggleYesNoDialog; then
            if [[ "$restore_zip" == *full.zip ]]; then
                MESSAGE_LN1=("$FIRST_RUN_RESTORE_2")

                if ! toggleYesNoDialog; then
                    backup_type="FULL"
                else
                    flag_backup_canceled=1
                fi
            else
                backup_type="GCM"
            fi
        else
            flag_backup_canceled=1
        fi

        if [ "$flag_backup_canceled" -eq 1 ]; then
            MESSAGE_LN2=("$RESTORE_BACKUP_CANCELED")
            showMessageActionCanceled
        else
            if restoreBackupFiles "$restore_zip" "$backup_type"; then
                MESSAGE_LN2=("$RESTORE_BACKUP_COMPLETED_1" "$restore_file")
                MESSAGE_LN3=("$RESTORE_BACKUP_COMPLETED_2")
                showMessageActionDone
            else
                MESSAGE_LN2=("$RESTORE_BACKUP_ERROR")
                showMessageActionCanceled
            fi
        fi
    fi

    # Ask to read the help
    MESSAGE_LN1=("$FIRST_RUN_READ_HELP")

    if yesNoDialog; then
        if [ -f "${GCM_DAT}/HELP.txt" ]; then
            setIniValue "$GCM_INI" tip_help "OFF"
            FLAG_SHOW_TIP_HELP="OFF" # Disable FLAG_SHOW_TIP_HELP (ON / OFF)

            dialog --exit-label "$EXIT" --title "$SLOGAN" --textbox "${GCM_DAT}/HELP.txt" 26 72
        fi
    fi

    MODEL_CUT=""

    STATE="SCRIPT_INIT"
    return
}

# =============================================== #
# === MENU_FUNCTIONS - Functions for script menus #
# =============================================== #

# === menuHome - Main menu for all other menus
menuHome() {
    local lines_value
    local message_dialog

    messageWait "$PROCESSING_DIALOG"

    MENU_CORE_OPEN="OFF"           # Disable ID information in menus
    FLAG_SLOT_CURRENT_CHECK="ON"   # Check CURRENT on first CORE open
    FLAG_COUNTER_SLOTS="ON"        # Enable slot count in countSlots (ON / OFF)
    FLAG_GAMEPAD_SHOW_MESSAGE="ON" # Enable message after gamepad selection (ON / OFF)
    GAMEPAD_DIR="${GCM_GPD}/${ID}" # Gamepad directory path

    verifyGamepadDir
    counterCores
    verifyTipsFlagsHome

    lines_value=23

    if [ "$SHOW_TIPS_MESSAGE_HOME" = "ON" ] && [ "$FLAG_SHOW_TIPS" = "ON" ]; then
        ((lines_value++))
    fi

    generateHeader "$HOME_MENU" "$lines_value" "$MENUS_WIDTH" 16

    SEPARATOR_MENU_EQUAL="$MENU_HOME_SEPARATOR_EQUAL"
    SEPARATOR_MENU_UNDERLINE="$MENU_HOME_SEPARATOR_UNDERLINE"

    generateMenu MENU_HOME

    message_dialog="GAMEPADS:$COUNTER_GAMEPADS / CORES:$COUNTER_CORES"
    calculateFooterSpaces "$message_dialog"

    DIALOG_ARGS+=("-" "${MENU_LEFT_SPACES}${message_dialog}${MENU_RIGHT_SPACES}")

    if [ "$SHOW_TIPS_MESSAGE_HOME" = "ON" ]; then
        message_dialog="${TIP_FOOTER_HOME}: ${FOOTER_MESSAGE_HOME}"
        calculateFooterSpaces "$message_dialog"

        DIALOG_ARGS+=("-" "${MENU_LEFT_SPACES}${message_dialog}${MENU_RIGHT_SPACES}")
    fi

    while true; do
        runDialog CORE_CHOICE

        processMenuChoice MENU_HOME

        if [ "$STATE" = "MENU_HOME" ]; then
            continue
        fi

        break
    done

    return
}

### menuCoresList - List all CORES added to the script
menuCoresList() {
    local return_option
    local decrease_value
    local message_dialog
    local refresh_data
    local size_window
    local total_lines

    # ARGUMENTS:
    return_option="$1"

    # RESET MAIN ARGUMENTS:
    STATE_ARG_1=""

    refresh_data="ON"

    if ! checkGamepads; then
        return 1
    fi

    if ! checkCounterCores; then
        return 1
    fi

    if [ "$return_option" = "DELETE_MAPS" ]; then
        decrease_value=2
        message_dialog="$MENU_DELETE_MAPS_CHOOSE_CORE"
    else
        decrease_value=0
        message_dialog="$LIST_CORES_MENU"
    fi

    while true; do
        if [ "$refresh_data" = "ON" ]; then
            generateCoresData
            refresh_data="OFF"
        else
            loadCoresNames
        fi

        size_window=$((LINES_MENU - 7))
        total_lines=$((LINES_MENU - decrease_value))

        SEPARATOR_MENU_EQUAL="$MENU_CORES_LIST_SEPARATOR_EQUAL"

        generateHeader "$message_dialog" "$total_lines" "$MENUS_WIDTH" "$size_window"

        if [ "$return_option" != "DELETE_MAPS" ]; then
            generateMenu MENU_CORES_LIST
        fi

        generateMenuLines LINES_CORES COUNTER_CORES

        runDialog CORE_CHOICE

        if [ "$return_option" = "DELETE_MAPS" ]; then
            if [ -z "$CORE" ]; then
                continue
            fi

            return
        fi

        processMenuChoice MENU_CORES_LIST

        if [ "$STATE" = "EXIT_MENU" ]; then
            STATE="MENU_HOME"
            return
        elif [ "$STATE" = "MENU_CORES_LIST" ]; then
            STATE_ARG_1=""
            continue
        fi

        break
    done

    if [ -z "$CORE" ]; then
        STATE="MENU_HOME"
        return
    fi

    STATE="MENU_CORE_MAIN"
    return
}

### menuAddCore - Add a new CORE
menuAddCore() {
    if ! checkGamepads; then
        return
    fi

    prepareMenu MENU_ADD_CORE "$ADD_CORE_SELECTION" 14 "$MENUS_WIDTH" 7

    runDialog

    processMenuChoice MENU_ADD_CORE

    return
}

### addCoreFromList - Add cores from the list of pre-configured gamepad configurations
addCoreFromList() {
    local total_lines
    local core
    local configured_cores

    messageWait "$PROCESSING_DIALOG"

    total_lines=0
    configured_cores=()

    while read -r core; do
        ((total_lines++))

        if [ ! -d "${GAMEPAD_DIR}/${core}" ]; then
            configured_cores+=("$core")
        fi
    done < <(find "$INPUT_MISTER" -maxdepth 1 -type f -name "*_input_${ID}*.map" \
        -printf "%f\n" 2>>"$ERR_OUT" |
        sed "s/_\(advanced_\)\?input_${ID}.*//" |
        sort -u)

    if [ "$total_lines" -eq 0 ]; then
        alertMiSTerNoMaps
        STATE="MENU_ADD_CORE"
        return
    fi

    PARAM_3="${#configured_cores[@]}"

    if [ "$PARAM_3" -eq 0 ]; then
        MESSAGE_LN1=("$ADD_ALL_ADDED")
        showMessageAttention

        STATE="MENU_ADD_CORE"
        return
    fi

    LINES_MENU=$((PARAM_3 + 7))
    adjustLinesMenuSize

    generateHeader "$ADD_CONFIGURED" "$LINES_MENU" "$MENUS_WIDTH" "$PARAM_3" SHOW_CANCELL_BUTTON

    LINES_ARRAY=("${configured_cores[@]}")
    COUNTER_LINES="$PARAM_3"

    generateMenuLines LINES_ARRAY COUNTER_LINES CUT_OUTPUT

    if ! runDialog; then
        MESSAGE_LN2=("$ADD_CANCELED")
        showMessageActionCanceled
    else
        CORE_CHOICE="${LINES_ARRAY[((CHOICE - 1))]}"
        addCoreChoice
    fi

    STATE="MENU_ADD_CORE"
    return
}

### addCoreFromType - Add CORES by typing their name
addCoreFromType() {
    while true; do
        TITLE=("$ADD_CORE")
        MESSAGE_LN1=("$INSERT_CORE_NAME")

        if ! inputDialog; then
            MESSAGE_LN2=("$ADD_CANCELED")
            showMessageActionCanceled

            STATE="MENU_ADD_CORE"
            return
        fi

        CORE_CHOICE="$TMP_INPUT"

        if [ -z "$CORE_CHOICE" ]; then
            MESSAGE_LN1=("$MSG_BLANK")
            showMessageAttention

            continue
        fi

        break
    done

    messageWait "$PROCESSING_DIALOG"

    STATE="MENU_ADD_CORE"

    if checkTypedCore; then
        addCoreChoice
    fi

    return
}

### configureExpertMode - Configure folders used to search for CORES in Expert Mode
configureExpertMode() {
    local lines
    local item
    local window
    local dir
    local folders

    lines=7
    window=0
    folders=()

    for dir in "$MISTER_CORES_FOLDERS"/_*; do
        if [ -d "$dir" ]; then
            addExpertModeFolder "$dir" folders lines window
        fi
    done

    if [ "$window" -gt 19 ]; then
        window=19
        lines=26
    fi

    DIALOG=$(
        dialog --stdout \
            --separate-output \
            --title "$CONFIGURE_EXPERT_MODE_TITLE" \
            --checklist "$CONFIGURE_EXPERT_MODE_CHECKLIST" \
            $lines "$MENUS_WIDTH" $window \
            "${folders[@]}"
    )

    if [ -z "$DIALOG" ]; then
        STATE="MENU_ADD_CORE"
        return
    fi

    echo -n "" >"${GCM_CFG}/folders_tmp.cfg" 2>>"$ERR_OUT"

    while IFS= read -r item; do
        echo "$item" >>"${GCM_CFG}/folders_tmp.cfg" 2>>"$ERR_OUT"
    done <<<"$DIALOG"

    if grep -Fqx "Arcade" "${GCM_CFG}/folders_tmp.cfg" ||
        grep -Fqx "#Insert-Coin" "${GCM_CFG}/folders_tmp.cfg"; then

        MESSAGE_LN1=("$CONFIGURE_EXPERT_ALERT_ARCADE_1")
        MESSAGE_LN2=("$CONFIGURE_EXPERT_ALERT_ARCADE_2")
        showMessageAttention

        STATE="CONFIGURE_EXPERT_MODE"
        return
    fi

    mv "${GCM_CFG}/folders_tmp.cfg" "${GCM_CFG}/folders.cfg"
    FLAG_GENERATE_CORES_LIST="ON"

    STATE="MENU_ADD_CORE"
    return
}

### viewCoresList - Show list of cores from configured folders
viewCoresList() {
    generateCoresList

    dialog --exit-label "$EXIT" --title "$VIEW_CORES_LIST" --textbox "${GCM_TMP}/cores_list" 28 51

    STATE="MENU_ADD_CORE"
    return
}

### menuRenameCore - Rename added CORES with custom names
menuRenameCore() {
    if ! checkGamepads; then
        return
    fi

    if ! checkCounterCores; then
        return
    fi

    SEPARATOR_MENU_EQUAL="$MENU_RENAME_CORE_SEPARATOR_EQUAL"

    generateHeader "$RENAME_CORE_MESSAGE" 11 "$MENUS_WIDTH" 4

    generateMenu MENU_RENAME_CORE

    runDialog

    processMenuChoice MENU_RENAME_CORE

    return
}

### menuTypeName - Show a list of installed CORES to rename
menuTypeName() {
    local new_name_choice

    if ! checkGamepads; then
        return
    fi

    if ! checkCounterCores; then
        return
    fi

    generateCoresData

    PARAM_3=$((LINES_MENU - 7))
    generateHeader "$TYPE_CORE_MENU" NULL 60 "$PARAM_3"

    SEPARATOR_MENU_EQUAL="$MENU_TYPE_NAME_SEPARATOR_EQUAL"

    generateMenu MENU_TYPE_NAME

    generateMenuLines LINES_CORES COUNTER_CORES
    runDialog CORE_CHOICE

    processMenuChoice MENU_TYPE_NAME

    if [ "$STATE" = "EXIT_MENU" ]; then
        STATE="MENU_HOME"
        return
    elif [ "$STATE" = "MENU_TYPE_NAME" ]; then
        STATE="MENU_TYPE_NAME"
        return
    else
        renameCoreDisplayIfNeeded "$CORE"

        inputCoreName() {
            while true; do
                TITLE=("$TYPE_CORE_RENAME")
                MESSAGE_LN1=("$TYPE_CORE_INPUT" "$CORE_DISPLAY")
                MESSAGE_LN2=("$TYPE_CORE_MAXIMUM")

                if ! inputDialog "$RENAME"; then
                    showMessageActionCanceled

                    return 1
                fi

                sanitizeInputText
                new_name_choice="${TMP_INPUT//\"/}"

                if [ -z "$new_name_choice" ]; then
                    MESSAGE_LN1=("$MSG_BLANK")
                    showMessageAttention

                    continue

                elif [ "$new_name_choice" = "reset" ]; then
                    if [ "$CORE" != "$CORE_DISPLAY" ]; then
                        sed -i "/^${CORE}@@/d" "$GAMEPAD_DIR/rename.cfg" 2>>"$ERR_OUT"

                        MESSAGE_LN2=("$TYPE_CORE_RESTORED" "$CORE_DISPLAY")
                        MESSAGE_LN3=("$CORE")
                        showMessageActionDone
                    else
                        MESSAGE_LN1=("$TYPE_CORE_NO_RESET")
                        showMessageAttention
                    fi

                    return 1

                elif [ "$CORE_DISPLAY" = "$new_name_choice" ]; then
                    MESSAGE_LN1=("$TYPE_CORE_SAME_NAME")
                    showMessageAttention

                    continue
                fi

                new_name_choice="${new_name_choice:0:25}"

                if [[ "$new_name_choice" == *@@* ]]; then
                    MESSAGE_LN1=("$TYPE_CORE_INVALID_CHARS_COL1")
                    MESSAGE_LN2=("$TYPE_CORE_INVALID_CHARS_COL2")
                    showMessageAttention

                    continue
                fi

                break
            done
        }

        if ! inputCoreName; then
            STATE="MENU_RENAME_CORE"
            return
        fi

        MESSAGE_LN1=("$ACTION: $TYPE_CORE_ACTION")
        MESSAGE_LN2=("$TYPE_CORE_CURRENT_NAME: '$CORE_DISPLAY'")
        MESSAGE_LN3=("$TYPE_CORE_NEW_NAME: '$new_name_choice'")
        MESSAGE_LN4=("$MESSAGE_CONFIRMATION")

        if ! yesNoDialog; then
            showMessageActionCanceled

            STATE="MENU_TYPE_NAME"
            return
        fi

        if grep -q "^${CORE}@@" "$GAMEPAD_DIR/rename.cfg"; then
            replaceRenameEntry "$CORE" "$new_name_choice"
        else
            printf '%s@@%s\n' "$CORE" "$new_name_choice" >>"$GAMEPAD_DIR/rename.cfg"
        fi

        sort "$GAMEPAD_DIR/rename.cfg" >"$TMP_SAFE"
        mv "$TMP_SAFE" "$GAMEPAD_DIR/rename.cfg" 2>>"$ERR_OUT"

        MESSAGE_LN2=("CORE: '$CORE_DISPLAY'")
        MESSAGE_LN3=("$TYPE_CORE_NEW_NAME: '$new_name_choice'")
        showMessageActionDone
    fi

    STATE="MENU_RENAME_CORE"
    return
}

### menuViewNames - Display list of cores from MiSTer (names.txt - Fix .mgl names)
menuViewNames() {
    local show_title
    local open_file
    local full_paths
    local check_cores
    local mem_msg
    local line
    local first_col
    local second_col
    local setname_found
    local dir
    local filepath
    local len
    local pad

    if [ ! -f "${MISTER_ROOT}/names.txt" ]; then
        MESSAGE_LN1=("$VIEW_NAMES_MISSING_1")
        MESSAGE_LN2=("$VIEW_NAMES_MISSING_2")
        showMessageInformation

        STATE="MENU_HOME"
        return
    else
        messageWait "$PROCESSING_DIALOG"

        cp "${MISTER_ROOT}/names.txt" "$TMP_FILE" 2>>"$ERR_OUT"
        full_paths=()

        for dir in "$MISTER_CORES_FOLDERS"/_*; do
            [[ -d "$dir" ]] || continue

            full_paths+=("$dir")
        done

        check_cores=("${full_paths[@]}")
        mem_msg="$VIEW_NAMES_CORES|$VIEW_NAMES_FILE"
        echo "$mem_msg" >"${TMP_FILE}.2"

        while IFS= read -r line; do
            first_col="${line%%:*}"
            second_col="${line:20}"
            setname_found=""

            for dir in "${check_cores[@]}"; do
                filepath="${dir}/${first_col}.mgl"

                if [ -f "$filepath" ]; then
                    setname_found=$(sed -n 's/.*<setname>\(.*\)<\/setname>.*/\1/p' "$filepath" 2>>"$ERR_OUT")
                    break
                fi
            done

            if [ -n "$setname_found" ]; then
                first_col="$setname_found"
                len=${#first_col}
                pad=$((20 - len - 1))
                printf "%s:%*s%s\n" "$first_col" "$pad" "" "$second_col"
            else
                echo "$line"
            fi
        done <"$TMP_FILE" >>"${TMP_FILE}.2"

        mv "${TMP_FILE}.2" "${GCM_TMP}/cores_list_names" 2>>"$ERR_OUT"
        rm -f "${TMP_FILE}" 2>>"$ERR_OUT"
        open_file="${GCM_TMP}/cores_list_names"
        show_title="$VIEW_NAMES_MENU"
    fi

    dialog --exit-label "$EXIT" --title "$show_title" --textbox "$open_file" 28 51
    rm -f "${GCM_TMP}/cores_list_names" 2>>"$ERR_OUT"

    STATE="MENU_HOME"
    return
}

### menuListRenamed - Display all renamed CORES in 2 columns
menuListRenamed() {
    local rename_file
    local tmp_file
    local original
    local line
    local display_core

    if ! checkGamepads; then
        return
    fi

    if ! checkCounterCores; then
        return
    fi

    rename_file="$GAMEPAD_DIR/rename.cfg"
    tmp_file="$TMP_FILE"

    if [ ! -s "$rename_file" ]; then
        MESSAGE_LN1=("$LIST_RENAMED_EMPTY")
        showMessageAttention

        STATE="MENU_RENAME_CORE"
        return
    fi

    while IFS= read -r line; do
        if [[ "$line" == *@@* ]]; then
            original="${line%%@@*}"
            display_core="${line#*@@}"
            printf "%-20s %s\n" "$original" "$display_core" >>"$tmp_file"
        fi
    done <"$rename_file"

    {
        echo "$LIST_RENAMED_HEADER"
        echo " "
        cat "${tmp_file}"
    } >"${tmp_file}.2" 2>>"$ERR_OUT"

    mv "${tmp_file}.2" "$tmp_file" 2>>"$ERR_OUT"
    dialog --exit-label "$EXIT" --title "$LIST_RENAMED_MENU" --textbox "$tmp_file" 28 51
    rm -f "$tmp_file" 2>>"$ERR_OUT"

    STATE="MENU_RENAME_CORE"
    return
}

### menuDeleteCore - Delete an existing CORE
menuDeleteCore() {
    if ! checkGamepads; then
        return
    fi

    if ! checkCounterCores; then
        return
    fi

    generateCoresData

    PARAM_3=$((LINES_MENU - 7))
    generateHeader "$DELETE_CORE_MENU" NULL 60 "$PARAM_3"

    SEPARATOR_MENU_EQUAL="$MENU_DELETE_CORE_SEPARATOR_EQUAL"

    generateMenu MENU_DELETE_CORE

    generateMenuLines LINES_CORES COUNTER_CORES
    runDialog CORE_CHOICE

    processMenuChoice MENU_DELETE_CORE
    if [ "$STATE" = "EXIT_MENU" ]; then
        STATE="MENU_HOME"
        return
    elif [ "$STATE" = "MENU_DELETE_CORE" ]; then
        STATE="MENU_DELETE_CORE"
        return
    else
        CORE_DIR="${GAMEPAD_DIR}/${CORE}"
        CORE_DISPLAY=$(renameCoreIfNeeded "$CORE")

        MESSAGE_LN1=("$ACTION: $DELETE_CORE_ACTION CORE")
        MESSAGE_LN2=("CORE: '$CORE_DISPLAY'")
        MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

        if ! toggleYesNoDialog; then
            MESSAGE_LN1=("$DELETE_CORE_SAVE_FILES")
            MESSAGE_LN2=("'$CORE_DISPLAY'?")

            if yesNoDialog || [ "$STATUS_MESSAGE" -eq 255 ]; then
                mv "$CORE_DIR" "${CORE_DIR}-stored" 2>>"$ERR_OUT"
                MESSAGE_LN3=("$DELETE_CORE_FILES_KEPT")
            else
                if [ -z "$CORE_DIR" ] || [ "$CORE_DIR" == "/" ]; then
                    STATE="MENU_HOME"
                    return
                fi

                sed -i "/^${CORE}@@/d" "${GAMEPAD_DIR}/rename.cfg" 2>>"$ERR_OUT"
                rm -rf "$CORE_DIR" 2>>"$ERR_OUT"
                MESSAGE_LN3=("$DELETE_CORE_FILES_DELETED")
            fi

            MESSAGE_LN2=("$DELETE_CORE_COMPLETED" "$CORE_DISPLAY")
            showMessageActionDone
        else
            showMessageActionCanceled

            STATE="MENU_HOME"
            return
        fi

        ((COUNTER_CORES--))

        STATE="MENU_HOME"
    fi

    return
}

### menuHelp - Show the script's help and usage instructions
menuHelp() {
    setIniValue "$GCM_INI" tip_help "OFF"
    FLAG_SHOW_TIP_HELP="OFF" # Disable FLAG_SHOW_TIP_HELP (ON / OFF)

    if [ -f "${GCM_DAT}/HELP.txt" ]; then
        dialog --exit-label "$EXIT" --title "$SLOGAN" --textbox "${GCM_DAT}/HELP.txt" 28 78
    fi

    STATE="MENU_HOME"
    return
}

# === menuGamepads - Manage gamepads
menuGamepads() {
    local lines_value
    local message_dialog

    if [ -z "$COUNTER_CORES" ]; then
        COUNTER_CORES=-1 # Disable tips flags - no selected gamepad
    fi

    verifyTipsFlagsHome

    lines_value=19

    if [ "$MESSAGE_GAMEPADS" = "ON" ]; then
        lines_value=$((lines_value + 2))
    fi

    generateHeader "$GAMEPADS_MENU" "$lines_value" "$MENUS_WIDTH" 11

    SEPARATOR_MENU_EQUAL="$MENU_GAMEPADS_SEPARATOR_EQUAL"
    SEPARATOR_MENU_UNDERLINE="$MENU_GAMEPADS_SEPARATOR_UNDERLINE"

    generateMenu MENU_GAMEPADS

    TIP_FOOTER_GAMEPADS="TIPS"

    if [ "$MESSAGE_GAMEPADS" = "ON" ]; then
        message_dialog="$TIP_FOOTER_GAMEPADS: $FOOTER_MESSAGE_GAMEPADS"
        calculateFooterSpaces "$message_dialog"

        DIALOG_ARGS+=("-" "$SEPARATOR_MENU_UNDERLINE")
        DIALOG_ARGS+=("-" "${MENU_LEFT_SPACES}${message_dialog}${MENU_RIGHT_SPACES}")
    fi

    runDialog

    processMenuChoice MENU_GAMEPADS
}

### menuSelectGamepad - Select default gamepad
menuSelectGamepad() {
    local additional_option
    local test_id

    # ARGUMENTS:
    additional_option="$1"

    # RESET MAIN ARGUMENTS:
    STATE_ARG_1=""

    if ! checkRegisteredGamepads; then
        return
    fi

    test_id="$ID"

    if [ "$COUNTER_GAMEPADS" -eq 0 ]; then
        STATE="MENU_GAMEPADS"
        return
    fi

    if [ "$COUNTER_GAMEPADS" -eq 1 ] && [ -n "$ID" ]; then
        MESSAGE_LN1=("$SELECT_GAMEPAD_ONLY_ONE")
        MESSAGE_LN2=("$MODEL_CUT - $ID")
        showMessageAttention

        STATE="MENU_GAMEPADS"
        return
    fi

    if ! prepareGamepadMenu "$DISPLAY_MESSAGE_GAMEPAD"; then
        return
    fi

    DISPLAY_MESSAGE_GAMEPAD="$SELECT_GAMEPAD_DEFAULT" # Reset to default message

    generateHeader "$MESSAGE_MENU" "$additional_option"

    generateMenuLines LINES_ARRAY COUNTER_LINES CUT_OUTPUT GAMEPAD

    ID_CHOICE=""
    MODEL_CHOICE=""

    if ! runDialogRegisteredGamepads LOAD_GAMEPAD; then
        return
    fi

    if [ -z "$ID_CHOICE" ]; then
        STATE="MENU_SELECT_GAMEPAD"
        STATE_ARG_1="$additional_option"
        return
    fi

    recordGamepadData
    importSelectedGamepadData

    if [ "$FLAG_GAMEPAD_SHOW_MESSAGE" = "ON" ] &&
        { { [ "$CHOICE" -eq 1 ] && [ -z "$test_id" ]; } || [ "$CHOICE" -gt 1 ]; }; then

        MESSAGE_LN1=("$SELECT_GAMEPAD_NEW")
        MESSAGE_LN2=("$MODEL_CHOICE - $ID_CHOICE")
        showMessageInformation
    fi

    FLAG_GAMEPAD_SHOW_MESSAGE="ON"
    FLAG_COUNTER_CORES="ON"
    STATE="MENU_HOME"
    return
}

### menuListGamepads - Display registered gamepads
menuListGamepads() {
    local return_mode
    local line
    local id
    local indicator
    local arrow_indicator
    local blank_indicator
    local list_lines

    # ARGUMENTS:
    return_mode="$1"

    if ! checkRegisteredGamepads; then
        return
    fi

    arrow_indicator="⇒ "
    blank_indicator="  "

    LINES_MENU=$((COUNTER_GAMEPADS + 8))
    adjustLinesMenuSize

    list_lines=()
    loadConnectedInputs

    while IFS= read -r line; do
        [ -n "$line" ] || continue

        id="${line:0:9}"

        if isGamepadConnected "$id"; then
            indicator="$arrow_indicator"
        else
            indicator="$blank_indicator"
        fi

        list_lines+=("${indicator}${line}")
    done <"$GCM_RGP"

    {
        echo ""
        echo "  -- ID: --   --- MODEL: ---"
        echo ""

        if [ "${#list_lines[@]}" -gt 0 ]; then
            printf '%s\n' "${list_lines[@]}"
        fi
    } >"$TMP_MENU" 2>>"$ERR_OUT"

    dialog --exit-label "$EXIT" --title "${SLOGAN} - ${MODEL_CUT}" --textbox "$TMP_MENU" "$LINES_MENU" 72

    rm -f "$TMP_MENU" 2>>"$ERR_OUT"

    if [ "$return_mode" != "RETURN" ]; then
        STATE="MENU_GAMEPADS"
        return 1
    fi
}

### selectGamepadAction - Select a registered gamepad and confirm the RENAME or DELETE action
selectGamepadAction() {
    local action
    local toggle_dialog
    local menu_variable
    local action_variable
    local menu_name
    local i
    local gamepad_choice

    # ARGUMENTS:
    action="$1"
    toggle_dialog="$2"

    menu_variable="${action}_GAMEPAD_MENU"
    action_variable="${action}_GAMEPAD_ACTION"
    menu_name="MENU_${action}_GAMEPAD"

    local -n menu_keys="${menu_name}_KEYS"
    local -n menu_states="${menu_name}_STATES"

    if ! checkRegisteredGamepads; then
        return 1
    fi

    if ! prepareGamepadMenu "${!menu_variable}" ADD_LINES; then
        return 1
    fi

    generateHeader "$MESSAGE_MENU"

    SEPARATOR_MENU_EQUAL="$MENU_GENERIC_SEPARATOR_EQUAL"

    generateMenu "$menu_name"

    generateMenuLines LINES_ARRAY COUNTER_LINES CUT_OUTPUT GAMEPAD

    while true; do
        if ! runDialogRegisteredGamepads; then
            return 1
        fi

        processMenuChoice "$menu_name"

        for ((i = 0; i < ${#menu_keys[@]}; i++)); do
            if [ "$CHOICE" = "${menu_keys[$i]}" ]; then
                STATE="${menu_states[$i]}"
                break
            fi
        done

        if [ "$STATE" = "EXIT_MENU" ]; then
            STATE="MENU_GAMEPADS"
            return 1
        elif [ "$STATE" = "$menu_name" ]; then
            continue
        else
            break
        fi
    done

    gamepad_choice=${LINES_ARRAY[$((CHOICE - 1))]}
    ID_CHOICE="${gamepad_choice:0:9}"
    MODEL_CHOICE="${gamepad_choice:12}"

    if [ -z "$ID_CHOICE" ]; then
        STATE="MENU_GAMEPADS"
        return 1
    fi

    MESSAGE_LN1=("$ACTION: ${!action_variable} gamepad")
    MESSAGE_LN2=("$SELECTED_ITEM: $ID_CHOICE - $MODEL_CHOICE")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if [ "$toggle_dialog" = "TOGGLE" ]; then
        if toggleYesNoDialog; then
            showMessageActionCanceled

            STATE="MENU_GAMEPADS"
            return 1
        fi
    else
        if ! yesNoDialog; then
            showMessageActionCanceled

            STATE="MENU_GAMEPADS"
            return 1
        fi
    fi

    return 0
}

### menuRenameGamepad - Rename a registered gamepad
menuRenameGamepad() {
    local new_name_choice
    local replace_string_1
    local id_choice_list
    local replace_string_2

    if ! selectGamepadAction RENAME; then
        return
    fi

    inputGamepadName() {
        while true; do
            TITLE=("$RENAME_GAMEPAD_TITLE")
            MESSAGE_LN1=("$RENAME_GAMEPAD_INPUT_1")
            MESSAGE_LN2=("$RENAME_GAMEPAD_INPUT_2" "$MODEL_CHOICE")

            if ! inputDialog "$RENAME"; then
                showMessageActionCanceled

                STATE="MENU_GAMEPADS"
                return 1
            fi

            if [ -z "$TMP_INPUT" ]; then
                MESSAGE_LN1=("$MSG_BLANK")
                showMessageAttention

                continue
            fi

            break
        done

        return
    }

    if ! inputGamepadName; then
        return
    fi

    sanitizeInputText
    new_name_choice="${TMP_INPUT//\"/}"

    MESSAGE_LN1=("$ACTION: $RENAME_GAMEPAD_ACTION gamepad")
    MESSAGE_LN2=("$RENAME_GAMEPAD_CURRENT_NAME: '$MODEL_CHOICE'")
    MESSAGE_LN3=("$RENAME_GAMEPAD_NEW_NAME: '$new_name_choice'")
    MESSAGE_LN4=("$MESSAGE_CONFIRMATION")

    if ! yesNoDialog; then
        showMessageActionCanceled

        STATE="MENU_GAMEPADS"
        return
    fi

    printf -v replace_string_1 "%s - %s" "$ID_CHOICE" "$new_name_choice"
    id_choice_list=${ID_CHOICE/_/:}
    printf -v replace_string_2 "(\"%s\" \"%s\")" "$id_choice_list" "$new_name_choice"
    sed -i "/^$ID_CHOICE /c\\$replace_string_1" "$GCM_RGP" 2>>"$ERR_OUT"
    sed -i "/^(\"$id_choice_list\"/c\\$replace_string_2" "$GCM_LGI" 2>>"$ERR_OUT"
    organizeGamepadIds

    if [ "$CHOICE" = "1" ]; then
        {
            echo "ID=\"$ID_CHOICE\""
            echo "MODEL=\"$new_name_choice\""
        } >"$GCM_SGP" 2>>"$ERR_OUT"
    fi

    importSelectedGamepadData

    MESSAGE_LN2=("$RENAME_GAMEPAD_COMPLETED_1" "$MODEL_CHOICE")
    MESSAGE_LN3=("$RENAME_GAMEPAD_COMPLETED_2" "$new_name_choice")
    showMessageActionDone

    showUpdateList "$COUNTER_GAMEPADS"

    return
}

### menuDeleteGamepad - Delete a registered gamepad
menuDeleteGamepad() {
    local gamepad_choice
    local delete_files
    local current_id

    if ! selectGamepadAction DELETE TOGGLE; then
        return
    fi

    gamepad_choice=${LINES_ARRAY[$((CHOICE - 1))]}

    MESSAGE_LN1=("$DELETE_GAMEPAD_SAVE_FILES")
    MESSAGE_LN2=("'$gamepad_choice'?")

    if ! yesNoDialog && [ "$STATUS_MESSAGE" -ne 255 ]; then
        delete_files=1
    else
        delete_files=0
    fi

    messageWait "$PROCESSING_DIALOG"

    source "$GCM_SGP"
    current_id="$ID"
    sed -i "/^$ID_CHOICE /d" "$GCM_RGP" 2>>"$ERR_OUT"

    if [ "$current_id" = "$ID_CHOICE" ]; then
        ID=""
        if grep -q "_" "$GCM_RGP"; then
            MODEL="$SELECT_A_GAMEPAD"
        else
            MODEL="$NO_GAMEPAD"
        fi
    fi

    {
        echo "ID=\"$ID\""
        echo "MODEL=\"$MODEL\""
    } >"$GCM_SGP" 2>>"$ERR_OUT"

    importSelectedGamepadData

    MESSAGE_LN2=("$DELETE_GAMEPAD_COMPLETED" "$gamepad_choice")

    if [ "$delete_files" -eq 1 ]; then
        if [ -z "$GCM_DIR" ] || [ "$GCM_DIR" == "/" ] || [ -z "$ID_CHOICE" ]; then
            STATE="MENU_GAMEPADS"
            return
        fi

        rm -rf "${GCM_GPD}/${ID_CHOICE}" 2>>"$ERR_OUT"

        MESSAGE_LN3=("$DELETE_GAMEPAD_DELETED")
        showMessageActionDone
    else
        if [ -z "$ID_CHOICE" ]; then
            STATE="MENU_GAMEPADS"
            return
        fi

        mv "${GCM_GPD}/${ID_CHOICE}" "${GCM_GPD}/${ID_CHOICE}-stored" 2>>"$ERR_OUT"

        MESSAGE_LN3=("$DELETE_CORE_FILES_KEPT")
        showMessageActionDone

        MESSAGE_LN1=("$DELETE_GAMEPAD_INFO")
        showMessageInformation
    fi

    ((COUNTER_GAMEPADS--))
    showUpdateList "$COUNTER_GAMEPADS"

    return
}

### menuSelectEditTag - Select or edit gamepad layout tag
menuSelectEditTag() {
    local spaces_block_width
    local spaces_block
    local id_gamepad
    local option
    local lines_menu
    local param_3
    local i
    local layout_tag
    local layout_tag_output
    local layout_name
    local layout_name_output
    local total_spaces
    local left_spaces
    local right_spaces
    local current_tag
    local select_tag_dialog
    local size
    local spaces
    local string_spaces
    local title_formatted

    # ARGUMENTS:
    id_gamepad="$1"
    option="$2"

    # RESET MAIN ARGUMENTS:
    STATE_ARG_1=""
    STATE_ARG_2=""

    if [ "$option" != "NEW" ] && ! checkRegisteredGamepads; then
        return
    fi

    spaces_block_width=60
    printf -v spaces_block '%*s' "$spaces_block_width" ''

    if [ "$id_gamepad" = "ID" ]; then
        id_gamepad="$ID"
    fi

    if [ "$option" = "CHANGE_TAG" ] && [ -z "$id_gamepad" ]; then
        MESSAGE_LN1=("$SELECT_TAG_NO_GAMEPAD")
        showMessageAttention

        STATE="MENU_GAMEPADS"
        return
    fi

    if [ "$option" = "CHANGE_TAG" ]; then
        lines_menu=28
        param_3=21
    else
        lines_menu=26
        param_3=19
    fi

    while true; do
        printf -v title_formatted "%s" "$SELECT_GAMEPAD_TAG $MODEL_CUT"

        DIALOG_ARGS=(--ok-label "$OK" --cancel-label "$CANCEL" --clear --no-tags --stdout
            --title "$title_formatted" --menu " ${SELECT_TAG_MESSAGE}" "$lines_menu" 67 "$param_3")

        for ((i = 1; i <= 9; i++)); do
            layout_tag="LAYOUT_TAGS[$i]"
            layout_tag_output="${!layout_tag}"
            layout_name="LAYOUT_NAMES[$i]"
            layout_name_output="${!layout_name}"

            if [ "${#layout_name_output}" -lt 11 ]; then
                total_spaces=$((11 - ${#layout_name_output}))
                left_spaces=$((total_spaces / 2))
                right_spaces=$((total_spaces - left_spaces))

                printf -v layout_name_output "%*s%s%*s" \
                    "$left_spaces" "" \
                    "$layout_name_output" \
                    "$right_spaces" ""
            fi

            DIALOG_ARGS+=("$i" "[$layout_name_output]  $i) $layout_tag_output")
            DIALOG_ARGS+=("-" "$spaces_block")
        done

        DIALOG_ARGS+=("10" "              10) $SELECT_TAG_CUSTOM")

        if [ "$option" = "CHANGE_TAG" ]; then
            DIALOG_ARGS+=("-" "$spaces_block")
            DIALOG_ARGS+=("11" "              11) $SELECT_TAG_EDIT_CURRENT")
        fi

        executeDialogArgs

        if [ "$STATUS_MESSAGE" -eq 1 ]; then
            STATE="MENU_GAMEPADS"
            return 1
        fi

        if [ "$CHOICE" = "-" ]; then
            continue
        fi

        if [ "$CHOICE" = "11" ]; then
            readFileContent "${GCM_GPD}/${id_gamepad}/gamepad_tag.txt" current_tag
        else
            current_tag="← ↓ ↑ →     ■ ✖ ● ▲    ← ↓ ↑ →     ■ ✖ ● ▲"
        fi

        if [ "$CHOICE" -ge 10 ]; then
            {
                echo "$current_tag"
                echo "|------------ 42 $SELECT_TAG_LINE_1 -------------|"
                echo ""
            } >"$TMP_TAG"

            if [ "$CHOICE" -eq 10 ]; then
                {
                    SELECT_TAG_EDIT="$SELECT_TAG_EDIT_MENU_CUSTOM"
                    echo "$SELECT_TAG_LINE_2"
                    echo "$SELECT_TAG_LINE_3"
                    echo ""
                } >>"$TMP_TAG"
            else
                SELECT_TAG_EDIT="$SELECT_TAG_EDIT_MENU_CURRENT"
            fi

            {
                echo "$SELECT_TAG_LINE_4"
                echo "$SELECT_TAG_LINE_5"
            } >>"$TMP_TAG"
            if dialog --ok-label "$OK" --cancel-label "$RESET" --title "$SELECT_TAG_EDIT" --editbox "$TMP_TAG" 20 48 \
                2>"${TMP_TAG}.2"; then
                readFirstLine "${TMP_TAG}.2" 42 LAYOUT_TAG
                rm -f "$TMP_TAG" "${TMP_TAG}.2" 2>>"$ERR_OUT"
                select_tag_dialog="$SELECT_TAG_QUESTION_CUSTOM"
            else
                continue
            fi
        else
            select_tag_dialog="$SELECT_TAG_QUESTION"
            LAYOUT_TAG="${LAYOUT_TAGS[$CHOICE]}"
        fi

        size=${#LAYOUT_TAG}

        if [ "$size" -lt 42 ]; then
            spaces=$((42 - size))
            printf -v string_spaces "%${spaces}s" ""
            LAYOUT_TAG="${LAYOUT_TAG}${string_spaces}"
        fi

        MESSAGE_LN1=("$select_tag_dialog")
        MESSAGE_LN2=("'%s'" "$LAYOUT_TAG")

        if ! yesNoDialog; then
            continue
        fi

        echo "$LAYOUT_TAG" >"${GCM_GPD}/${id_gamepad}/gamepad_tag.txt" 2>>"$ERR_OUT"

        if [ "$option" = "CHANGE_TAG" ]; then
            MESSAGE_LN1=("$SELECT_TAG_EDIT_SUCCESSFULLY")
            showMessageInformation
            STATE="MENU_GAMEPADS"
        fi

        return
    done
}

### menuRegisterGamepad - Register a new gamepad
menuRegisterGamepad() {
    local found_gamepads
    local joystick
    local id
    local ids_list
    local model
    local model_text
    local indice
    local print_indice
    local i
    local line_length
    local max_length
    local separator_length
    local output
    local search
    local name
    local spaces
    local output_spaces
    local new_gamepad_id
    local id_choice_list
    local process
    local indicator
    local found_ids
    local -A seen_ids

    process="ON"

    if [ -z "$(ls "${INPUT_MISTER}"/input*.map 2>>"$ERR_OUT")" ]; then
        MESSAGE_LN1=("$REGISTER_GAMEPAD_NO")
        showMessageAttention

        NO_MISTER_GAMEPAD="ON"
        STATE="EXIT_SCRIPT"
        STATE_ARG_1="NO_GAMEPAD"
        return
    fi

    messageWait "$PROCESSING_DIALOG"

    found_ids=()
    if ! cd "$INPUT_MISTER" 2>>"$ERR_OUT"; then
        STATE="MENU_GAMEPADS"
        return
    fi

    for joystick in *.map; do
        id=""

        if [[ "$joystick" =~ ^input_([a-f0-9]{4}_[a-f0-9]{4}).*\.map ]]; then
            id="${BASH_REMATCH[1]}"
        fi

        if [ -n "$id" ] && [ -z "${seen_ids[$id]}" ]; then
            if ! grep -q "^$id " "$GCM_RGP"; then
                seen_ids[$id]=1
                found_ids+=("$id")
            fi
        fi
    done

    found_gamepads=${#found_ids[@]}

    if [ "$found_gamepads" -eq 0 ]; then
        MESSAGE_LN1=("$REGISTER_GAMEPAD_ALL_DONE")
        showMessageInformation

        STATE="MENU_GAMEPADS"
        return
    fi

    LINES_ARRAY=("${found_ids[@]}")
    COUNTER_LINES="$found_gamepads"

    PARAM_3=$((COUNTER_LINES + 2))
    generateHeader "$REGISTER_GAMEPAD_MENU" 9 "$MENUS_WIDTH" "$PARAM_3" INCREASE

    SEPARATOR_MENU_EQUAL="$MENU_GENERIC_SEPARATOR_EQUAL"

    generateMenu MENU_REGISTER_GAMEPAD

    ids_list="$GCM_LGI"
    model=()
    indice=()
    print_indice=()

    max_length=0

    loadConnectedInputs

    for ((i = 1; i < $((COUNTER_LINES + 1)); i++)); do
        output=${LINES_ARRAY[$((i - 1))]}
        search=${output/_/:}
        name=$(grep -m 1 "^(\"${search}\"" "$ids_list" 2>>"$ERR_OUT")

        if [ -n "$name" ]; then
            extractModelName "$name" model_text
            model+=("$model_text")
        else
            model+=("")
        fi

        indice+=("$output - ${model[$((i - 1))]}")

        id="${output:0:9}"

        if isGamepadConnected "$id"; then
            indicator="⇒ "
        else
            indicator="  "
        fi

        print_indice+=("${indicator}${indice[$((i - 1))]}")

        line_length="${#print_indice[$((i - 1))]}"

        if [ "$line_length" -gt "$max_length" ]; then
            max_length="$line_length"
        fi
    done

    separator_length="$max_length"

    for ((i = 1; i < $((COUNTER_LINES + 1)); i++)); do
        output="${print_indice[$((i - 1))]}"
        line_length="${#output}"
        spaces=$((separator_length - line_length))

        if [ "$spaces" -gt 0 ]; then
            printf -v output_spaces "%*s" "$spaces" ""
            output="${output}${output_spaces}"
        fi

        DIALOG_ARGS+=("$i" "$output")
    done

    while true; do
        if ! runDialog; then
            STATE="MENU_GAMEPADS"
            return
        fi

        processMenuChoice MENU_REGISTER_GAMEPAD

        if [ "$STATE" = "EXIT_MENU" ]; then
            STATE="MENU_GAMEPADS"
            return
        elif [ "$STATE" = "MENU_REGISTER_GAMEPAD" ]; then
            STATE="MENU_REGISTER_GAMEPAD"
            continue
        else
            break
        fi
    done

    ID_CHOICE=""

    if [[ "$CHOICE" =~ ^[0-9]+$ ]] && [ "$CHOICE" -ge 1 ]; then
        ID_CHOICE="${found_ids[$((CHOICE - 1))]}"
    fi

    MESSAGE_LN1=("$ACTION: $REGISTER_GAMEPAD_ACTION gamepad")
    MESSAGE_LN2=("$SELECTED_ITEM: ${indice[$CHOICE - 1]}")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if ! yesNoDialog; then
        showMessageActionCanceled

        STATE="MENU_GAMEPADS"
        return
    fi

    if [ -z "${model[$((CHOICE - 1))]}" ]; then
        new_gamepad_id=1

        inputModel() {
            while true; do
                TITLE=("$INFORMATION")
                MESSAGE_LN1=("$REGISTER_GAMEPAD_NO_MODEL")
                MESSAGE_LN2=("$REGISTER_GAMEPAD_INPUT")

                if ! inputDialog; then
                    STATE="MENU_GAMEPADS"
                    return 1
                fi

                if [ -z "$TMP_INPUT" ]; then
                    MESSAGE_LN1=("$REGISTER_GAMEPAD_EMPTY")
                    showMessageAttention

                    continue
                fi

                sanitizeInputText
                MODEL_CHOICE="$TMP_INPUT"
                break
            done

            return
        }

        while true; do
            if ! inputModel; then
                showMessageActionCanceled
                return
            fi

            MESSAGE_LN1=("$YOU_TYPED" "$MODEL_CHOICE")
            MESSAGE_LN2=("$REGISTER_GAMEPAD_ACCEPT_NAME")

            if yesNoDialog; then
                break
            fi
        done
    else
        new_gamepad_id=0
        MODEL_CHOICE=${model[$CHOICE - 1]}
    fi

    id_choice_list=${ID_CHOICE/_/:}

    if [ -d "${GCM_GPD}/${ID_CHOICE}-stored" ]; then
        mv "${GCM_GPD}/${ID_CHOICE}-stored" "${GCM_GPD}/${ID_CHOICE}" 2>>"$ERR_OUT"

        MESSAGE_LN1=("$REGISTER_GAMEPAD_RESTORE_1")
        MESSAGE_LN2=("$REGISTER_GAMEPAD_RESTORE_2")
        showMessageInformation
    else
        mkdir "${GCM_GPD}/${ID_CHOICE}" 2>>"$ERR_OUT"
        touch "${GCM_GPD}/${ID_CHOICE}/rename.cfg" 2>>"$ERR_OUT"
        touch "${GCM_GPD}/${ID_CHOICE}/gamepad_tag.txt"

        if ! menuSelectEditTag "$ID_CHOICE" NEW; then
            rm -rf "${GCM_GPD}/${ID_CHOICE}" 2>>"$ERR_OUT"
            showMessageActionCanceled
            STATE="MENU_GAMEPADS"
            return
        fi
    fi

    messageWait "$PROCESSING_DIALOG"

    echo "$ID_CHOICE - $MODEL_CHOICE" >>"$GCM_RGP" 2>>"$ERR_OUT"

    if [ "$new_gamepad_id" -eq 1 ]; then
        echo "(\"$id_choice_list\" \"$MODEL_CHOICE\")" >>"$GCM_LGI" 2>>"$ERR_OUT"
    fi

    # New gamepad register
    recordGamepadData

    if [ "$new_gamepad_id" -eq 1 ]; then
        organizeGamepadIds
    fi

    MESSAGE_LN2=("$REGISTER_GAMEPAD_COMPLETED" "$MODEL_CHOICE")
    importSelectedGamepadData

    showMessageActionDone

    ((COUNTER_GAMEPADS++))
    FLAG_COUNTER_CORES="ON"
    showUpdateList SHOWLIST

    return
}

### menuCloneGamepad - Copy all settings from one gamepad to another
menuCloneGamepad() {
    local gamepads_registereds
    local output
    local i
    local gamepad_choice_1
    local id_choice_1
    local gamepad_choice_2
    local id_choice_2
    local cores_dir
    local slots_dir
    local cores_map
    local name
    local rename

    if ! checkRegisteredGamepads; then
        return
    fi

    if [ "$COUNTER_GAMEPADS" -lt 2 ]; then
        MESSAGE_LN1=("$CLONE_GAMEPAD_ONLY_ONE")
        showMessageAttention

        STATE="MENU_GAMEPADS"
        return
    fi

    if ! prepareGamepadMenu "$CLONE_GAMEPAD_SELECT" ADD_LINES; then
        return
    fi

    generateHeader "$MESSAGE_MENU"

    SEPARATOR_MENU_EQUAL="$MENU_GENERIC_SEPARATOR_EQUAL"

    generateMenu MENU_CLONE_GAMEPAD

    generateLinesArray "$GCM_RGP"
    gamepads_registereds=()

    for ((i = 1; i < $((COUNTER_LINES + 1)); i++)); do
        output=${LINES_ARRAY[$((i - 1))]}
        gamepads_registereds+=("$i" "$output")
    done

    DIALOG_ARGS+=("${gamepads_registereds[@]}")
    while true; do
        runDialog

        processMenuChoice MENU_CLONE_GAMEPAD

        if [ "$STATE" = "EXIT_MENU" ]; then
            STATE="MENU_GAMEPADS"
            return
        elif [ "$STATE" = "MENU_CLONE_GAMEPAD" ]; then
            continue
        else
            break
        fi
    done

    gamepad_choice_1=${LINES_ARRAY[$((CHOICE - 1))]}
    id_choice_1="${gamepad_choice_1:0:9}"

    selectSecondGamepad() {
        while true; do
            prepareGamepadMenu "$CLONE_GAMEPAD_DESTINY"

            generateHeader "$MESSAGE_MENU" SHOW_CANCELL_BUTTON

            for ((i = 1; i < ${#gamepads_registereds[@]}; i += 2)); do
                if [ "${gamepads_registereds[$i]}" = "${LINES_ARRAY[$((CHOICE - 1))]}" ]; then
                    DIALOG_ARGS+=("${gamepads_registereds[$((i - 1))]}" " <<< $CLONE_GAMEPAD_SELECTED >>>")
                else
                    DIALOG_ARGS+=("${gamepads_registereds[$((i - 1))]}" "${gamepads_registereds[$i]}")
                fi
            done

            if ! runDialog; then
                STATE="MENU_GAMEPADS"
                return 1
            fi

            gamepad_choice_2=${LINES_ARRAY[$((CHOICE - 1))]}
            id_choice_2="${gamepad_choice_2:0:9}"

            if [ "$gamepad_choice_2" = "$gamepad_choice_1" ]; then
                continue
            fi

            break
        done

        return
    }

    if ! selectSecondGamepad; then
        return
    fi

    MESSAGE_LN1=("$ACTION: $CLONE_GAMEPAD_ACTION gamepad")
    MESSAGE_LN2=("$SELECTED_ITEM: $gamepad_choice_1")
    MESSAGE_LN3=("$CLONE_GAMEPAD_TO: $gamepad_choice_2")
    MESSAGE_LN4=("$MESSAGE_CONFIRMATION")

    if toggleYesNoDialog; then
        showMessageActionCanceled

        STATE="MENU_GAMEPADS"
        return
    fi

    if ls -d "${GCM_GPD}/${id_choice_2}" >/dev/null 2>&1; then
        MESSAGE_LN1=("$CLONE_GAMEPAD_REPLACED_1" "$gamepad_choice_2")
        MESSAGE_LN2=("$CLONE_GAMEPAD_REPLACED_2")

        if toggleYesNoDialog; then
            showMessageActionCanceled

            STATE="MENU_GAMEPADS"
            return
        else
            if [ -n "$id_choice_2" ] && [ -d "${GCM_GPD}/${id_choice_2}" ]; then
                rm -rf "${GCM_GPD}/${id_choice_2}"/* 2>>"$ERR_OUT"
            else
                STATE="MENU_GAMEPADS"
                return
            fi
        fi
    else
        mkdir "${GCM_GPD}/${id_choice_2}" 2>>"$ERR_OUT"
    fi

    cp -R -f "${GCM_GPD}/${id_choice_1}"/* "${GCM_GPD}/${id_choice_2}"/ 2>>"$ERR_OUT"

    for cores_dir in "${GCM_GPD}/${id_choice_2}"/*/; do
        cores_dir="${cores_dir%/}"
        for slots_dir in "${cores_dir}"/*/; do
            slots_dir="${slots_dir%/}"
            for cores_map in "${slots_dir}"/*.map; do
                name="${cores_map##*/}"
                rename="${name/"$id_choice_1"/"$id_choice_2"}"
                mv "${slots_dir}/${name}" "${slots_dir}/${rename}" 2>>"$ERR_OUT"
            done
        done
    done

    MESSAGE_LN2=("$CLONE_GAMEPAD_COMPLETED_1" "$gamepad_choice_1")
    MESSAGE_LN3=("$CLONE_GAMEPAD_COMPLETED_2" "$gamepad_choice_2")
    showMessageActionDone

    STATE="MENU_GAMEPADS"
    return
}

# === menuSettings - General configuration menu including backup and uninstall functions
menuSettings() {
    prepareMenu MENU_SETTINGS "$SETTINGS_MENU" 20 "$MENUS_WIDTH" 11

    while true; do
        runDialog

        processMenuChoice MENU_SETTINGS

        if [ "$STATE" = "MENU_SETTINGS" ]; then
            continue
        fi

        break
    done
}

### menuThemeColor - Adjust Color Theme
menuThemeColor() {
    prepareMenu MENU_THEME_COLOR "$THEME_COLOR_MENU" 26 "$MENUS_WIDTH" 19

    while true; do
        runDialog

        processMenuChoice MENU_THEME_COLOR

        if [ "$STATE" = "EXIT_MENU" ]; then
            break
        elif [ "$STATE" = "MENU_THEME_COLOR" ]; then
            continue
        elif [ "$STATE" != "MENU_THEME_COLOR" ]; then
            applySelectedColorTheme "$STATE" "$STATE_ARG_1"
        fi

        continue
    done

    STATE="MENU_SETTINGS"
    return
}

### menuSelectorColor - Select color style
menuSelectorColor() {
    if [ "$THEME_COLOR" = "DEFAULT" ]; then
        MESSAGE_LN1=("$COLOR_STYLE_DEFAULT_MESSAGE")
        showMessageInformation

        STATE="MENU_SETTINGS"
        return
    fi

    prepareMenu MENU_SELECTOR_COLOR "$SELECTOR_COLOR_MENU" 15 "$MENUS_WIDTH" 8

    while true; do
        runDialog

        processMenuChoice MENU_SELECTOR_COLOR

        if [ "$STATE" = "EXIT_MENU" ]; then
            break
        elif [ "$STATE" = "MENU_SELECTOR_COLOR" ]; then
            continue
        elif [ "$STATE" != "MENU_SELECTOR_COLOR" ]; then
            applySelectedColorStyle "$STATE"
        fi

        continue
    done

    STATE="MENU_SETTINGS"
    return
}

### menuLanguage - Select language (en for English, pt for Portuguese, es for Spanish)
menuLanguage() {
    prepareMenu MENU_LANGUAGE "$LANGUAGE_MENU" 12 "$MENUS_WIDTH" 5

    while true; do
        runDialog

        processMenuChoice MENU_LANGUAGE

        if [ "$STATE" = "EXIT_MENU" ]; then
            STATE="MENU_SETTINGS"
            return
        elif [ "$STATE" = "MENU_LANGUAGE" ]; then
            continue
        elif [ "$STATE" != "$LANGUAGE" ]; then
            setIniValue "$GCM_INI" language "$STATE"

            if [ "$STATE" = "en" ] && [ "$MENU_ACCENTS" = "ON" ]; then
                setIniValue "$GCM_INI" accents "OFF"
            elif { [ "$STATE" = "pt" ] || [ "$STATE" = "es" ]; } &&
                [ "$MENU_ACCENTS" = "OFF" ]; then
                setIniValue "$GCM_INI" accents "ON"
            fi

            setIniValue "$GCM_INI" case "NORMAL"

            updateLanguage

            cp "${GCM_DAT}"/*.txt "${GCM_DAT}"/lang_files/ 2>>"$ERR_OUT"

            STATE="MENU_LANGUAGE"
            return
        fi
    done

    STATE="MENU_SETTINGS"
    return
}

### menuTextCase - Select text case for menus
menuTextCase() {
    prepareMenu MENU_TEXT_CASE "$TEXT_CASE_MENU" 11 "$MENUS_WIDTH" 4

    while true; do
        runDialog

        processMenuChoice MENU_TEXT_CASE

        if [ "$STATE" = "EXIT_MENU" ]; then
            break
        elif [ "$STATE" = "$CASE" ] || [ "$STATE" = "MENU_TEXT_CASE" ]; then
            continue
        elif [ "$STATE" != "$CASE" ]; then
            setIniValue "$GCM_INI" case "$STATE"

            applyLanguageOptions

            STATE="MENU_TEXT_CASE"
            return
        fi
    done

    STATE="MENU_SETTINGS"
    return
}

### menuAccents - Enable or disable text accents for pt and es languages
menuAccents() {
    if [ "$LANGUAGE" = "en" ]; then
        MESSAGE_LN1=("$MENU_ACCENTS_NOT_AVAILABLE_1")
        MESSAGE_LN2=("$MENU_ACCENTS_NOT_AVAILABLE_2")
        showMessageInformation
    else
        MESSAGE_LN1=("$TEXT_QUESTION_ACCENTS")
        toggleYesNoDialog

        if { [ "$MENU_ACCENTS" = "OFF" ] && [ "$STATUS_MESSAGE" -eq 1 ]; } ||
            { [ "$MENU_ACCENTS" = "ON" ] && [ "$STATUS_MESSAGE" -eq 0 ]; }; then

            if [ "$STATUS_MESSAGE" -eq 1 ]; then
                setIniValue "$GCM_INI" accents "ON"
            else
                setIniValue "$GCM_INI" accents "OFF"
            fi

            applyLanguageOptions
        fi
    fi

    STATE="MENU_SETTINGS"
    return
}

### menuFontSize - Set font size in menus
menuFontSize() {
    prepareMenu MENU_FONT_SIZE "$FONT_SIZE_MENU" 13 "$MENUS_WIDTH" 6

    while true; do
        runDialog

        processMenuChoice MENU_FONT_SIZE

        if [ "$STATE" = "EXIT_MENU" ]; then
            break
        elif [ "$STATE" = "$FONT_SIZE" ]; then
            testFontSizeScreen IN_USE
            continue
        elif [ "$STATE" != "$FONT_SIZE" ]; then
            setFontSize "$STATE"
            testFontSizeScreen
            confirmFontSize "$STATE"

            STATE="MENU_FONT_SIZE"
            return
        fi
    done

    STATE="MENU_SETTINGS"
    return
}

### menuTips - Enable/Disable Tips
menuTips() {
    local tips_display_state

    if [ "$FLAG_SHOW_TIPS" = "ON" ]; then
        tips_display_state="On"
    else
        tips_display_state="Off"
    fi

    tipsConfigCommand() {
        setIniValue "$GCM_INI" tips "$FLAG_SHOW_TIPS"
        setIniValue "$GCM_INI" tip_help "$FLAG_SHOW_TIPS"

        MESSAGE_LN2=("$TIPS_MESSAGE")
        showMessageActionDone
    }

    prepareMenu MENU_TIPS "$TIPS_MENU" 13 "$MENUS_WIDTH" 6

    DIALOG_ARGS+=("-" "Status: $tips_display_state")

    while true; do
        runDialog

        processMenuChoice MENU_TIPS

        if [ "$STATE" = "EXIT_MENU" ]; then
            break
        elif [ "$STATE" = "MENU_TIPS" ]; then
            continue
        elif [ "$STATE" != "$FLAG_SHOW_TIPS" ]; then
            FLAG_SHOW_TIPS="$STATE"

            if [ "$STATE" = "ON" ]; then
                TIPS_MESSAGE="$TIPS_ENABLED"
            else
                TIPS_MESSAGE="$TIPS_DISABLED"
            fi

            tipsConfigCommand

            STATE="MENU_TIPS"
            return
        fi

        continue
    done

    STATE="MENU_SETTINGS"
    return
}

### menuAdvancedSettings - Display the advanced settings menu
menuAdvancedSettings() {
    prepareMenu MENU_ADVANCED_SETTINGS "$ADVANCED_SETTINGS_MENU" 13 "$MENUS_WIDTH" 6

    runDialog

    processMenuChoice MENU_ADVANCED_SETTINGS
}

### menuReset - Reset configuration to default, but save gamepad-* folders
menuReset() {
    local gamepad_folder
    local directory

    MESSAGE_LN1=("$ACTION: $RESET_ACTION")
    MESSAGE_LN2=("$RESET_ACTION_2")
    MESSAGE_LN3=("$RESTORE_SETTINGS_CONFIRM")

    if toggleYesNoDialog; then
        showMessageActionCanceled

        STATE="MENU_ADVANCED_SETTINGS"
        return
    else
        MESSAGE_LN1=("$RESET_INFO_1")
        MESSAGE_LN2=("$RESET_INFO_2")
        showMessageAttention

        TITLE=("$RESET_TITLE")
        MESSAGE_LN1=("$RESTORE_SETTINGS_CONFIRM")

        if toggleYesNoDialog; then
            showMessageActionCanceled

            STATE="MENU_ADVANCED_SETTINGS"
            return
        else
            for gamepad_folder in "${GCM_DIR}"/gamepads/*; do
                if [[ -d "$gamepad_folder" && "$gamepad_folder" != *-stored ]]; then
                    mv "$gamepad_folder" "${gamepad_folder}-stored" 2>>"$ERR_OUT"
                fi
            done

            for directory in "$GCM_CFG" "$GCM_TMP" "$GCM_SDT" "$GCM_DAT"; do
                if [ -d "$directory" ] && [ "$directory" != "/" ]; then
                    rm -f "$directory"/* 2>>"$ERR_OUT"
                fi
            done

            MESSAGE_LN1=("$RESET_DONE_1")
            MESSAGE_LN2=("$RESET_DONE_2")
            showMessageAttention

            FIRST_RUN="ON"
            STATE="SCRIPT_INIT"
            return
        fi
    fi
}

### menuBackup - Backup menu functions
menuBackup() {
    prepareMenu MENU_BACKUP "$BACKUP_MENU" 12 "$MENUS_WIDTH" 5

    runDialog

    processMenuChoice MENU_BACKUP

    return
}

### menuSaveBackup - Backup save function
menuSaveBackup() {
    local add_mister_files
    local xtra_tag
    local bkp_dir
    local current_date

    add_mister_files=0
    xtra_tag=""

    MESSAGE_LN1=("$ACTION: $SAVE_BACKUP_ACTION")
    MESSAGE_LN2=("$SAVE_BACKUP_QUESTION")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if toggleYesNoDialog; then
        showMessageActionCanceled

        STATE="MENU_BACKUP"
        return
    else
        MESSAGE_LN1=("$SAVE_BACKUP_QUESTION_FILES_1")
        MESSAGE_LN2=("$SAVE_BACKUP_QUESTION_FILES_2")

        if ! toggleYesNoDialog; then
            add_mister_files=1
            xtra_tag="_full"

            MESSAGE_LN1=("$SAVE_BACKUP_INFO_1")
            MESSAGE_LN2=("$SAVE_BACKUP_INFO_2")
            showMessageInformation
        fi

        if [ -z "$GCM_SDT" ] || [ "$GCM_SDT" = "/" ]; then
            STATE="MENU_HOME"
            return
        else
            bkp_dir="${GCM_SDT}/Backup-GCM-MiSTer"
            current_date=$(date +"%y_%m_%d-%H_%M")
            mkdir -p "${bkp_dir}/Backup-GCM-MiSTer-${current_date}" 2>>"$ERR_OUT"

            if [ "$add_mister_files" -eq 1 ]; then
                cp "${INPUT_MISTER}"/*.map "${bkp_dir}/Backup-GCM-MiSTer-${current_date}" 2>>"$ERR_OUT"
            fi

            cp -R -f "$GCM_CFG" "${bkp_dir}/Backup-GCM-MiSTer-${current_date}" 2>>"$ERR_OUT"
            cp -R -f "$GCM_DAT" "${bkp_dir}/Backup-GCM-MiSTer-${current_date}" 2>>"$ERR_OUT"
            cp -R -f "${GCM_DIR}"/gamepads "${bkp_dir}/Backup-GCM-MiSTer-${current_date}" 2>>"$ERR_OUT"

            if [ ! -d "$bkp_dir" ]; then
                STATE="MENU_BACKUP"
                return
            fi

            (cd "$bkp_dir" && zip -r "${GCM_DIR}/Backup-MiSTer-${current_date}-gcm${xtra_tag}.zip" "Backup-GCM-MiSTer-${current_date}"/* >/dev/null 2>&1)
            mv "${GCM_DIR}/Backup-MiSTer-${current_date}-gcm${xtra_tag}.zip" "$MISTER_ROOT/"
            rm -rf "$bkp_dir" 2>>"$ERR_OUT"
        fi

        MESSAGE_LN2=("$SAVE_BACKUP_FILE_1" "$current_date" "$xtra_tag")
        MESSAGE_LN3=("$SAVE_BACKUP_FILE_2")
        showMessageActionDone
    fi

    STATE="MENU_BACKUP"
    return
}

### menuRestoreBackup - Backup restore function
menuRestoreBackup() {
    local backup_type
    local selected_backup
    local name_backup
    local exit_string
    local backup_info
    local restore_file

    backup_type="GCM" # GCM only, FULL (GCM + MiSTer .map)

    if ! generateMenuBackup; then
        return
    fi

    generateHeader "$RESTORE_BACKUP_MENU"

    SEPARATOR_MENU_EQUAL="$MENU_GENERIC_SEPARATOR_EQUAL"

    generateMenu MENU_RESTORE_BACKUP

    DIALOG_ARGS+=("${DIALOG_BACKUP[@]}")

    while true; do
        runDialog

        processMenuChoice MENU_RESTORE_BACKUP

        if [ "$STATE" = "EXIT_MENU" ]; then
            STATE="MENU_BACKUP"
            return
        elif [ "$STATE" = "MENU_RESTORE_BACKUP" ]; then
            continue
        else
            break
        fi
    done
    selected_backup="${BACKUPS[$CHOICE - 1]}"
    name_backup="${selected_backup##*/}"

    MESSAGE_LN1=("$ACTION: $RESTORE_BACKUP_ACTION")
    MESSAGE_LN2=("$SELECTED_ITEM: $name_backup")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if toggleYesNoDialog; then
        showMessageActionCanceled

        STATE="MENU_BACKUP"
        return
    fi

    if [[ "$selected_backup" == *gcm_full* ]]; then
        MESSAGE_LN1=("$RESTORE_BACKUP_FULL_1")

        if toggleYesNoDialog; then
            showMessageActionCanceled

            STATE="MENU_BACKUP"
            return
        else
            TITLE=("$WARNING")
            MESSAGE_LN1=("$RESTORE_BACKUP_FULL_2")

            if toggleYesNoDialog; then
                showMessageActionCanceled

                STATE="MENU_BACKUP"
                return
            else
                backup_type="FULL"
                backup_info="$RESTORE_BACKUP_FULL"

                exit_string="$EXIT"
                EXIT="$CONTINUE"

                TITLE=("$CONFIRMATION")
                MESSAGE_LN1=("$RESTORE_BACKUP_INFO_1")
                MESSAGE_LN2=("$RESTORE_BACKUP_INFO_2")
                showDialogMessage

                EXIT="$exit_string"
            fi
        fi
    else
        backup_type="GCM"
        backup_info="$RESTORE_BACKUP_GCM"
    fi

    MESSAGE_LN1=("$ACTION: $RESTORE_BACKUP_ACTION")
    MESSAGE_LN2=("$RESTORE_BACKUP_TYPE: $backup_info")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if ! toggleYesNoDialog; then
        if [ -z "$GCM_DIR" ] || [ "$GCM_DIR" == "/" ]; then
            STATE="MENU_BACKUP"
            return
        fi

        if restoreBackupFiles "$selected_backup" "$backup_type"; then
            restore_file="${selected_backup##*/}"

            MESSAGE_LN2=("$RESTORE_BACKUP_COMPLETED_1" "$restore_file")
            MESSAGE_LN3=("$RESTORE_BACKUP_COMPLETED_2")
            showMessageActionDone
        else
            MESSAGE_LN2=("$RESTORE_BACKUP_ERROR")
            showMessageActionCanceled
        fi
    else
        showMessageActionCanceled
    fi

    countRegisteredGamepads

    STATE="MENU_HOME"

    return
}

### menuDeleteBackup - Backup delete function
menuDeleteBackup() {
    local selected_backup
    local name_backup

    if ! generateMenuBackup; then
        return
    fi

    generateHeader "$DELETE_BACKUP_MENU"

    SEPARATOR_MENU_EQUAL="$MENU_GENERIC_SEPARATOR_EQUAL"

    generateMenu MENU_DELETE_BACKUP

    DIALOG_ARGS+=("${DIALOG_BACKUP[@]}")

    while true; do
        runDialog

        processMenuChoice MENU_DELETE_BACKUP

        if [ "$STATE" = "EXIT_MENU" ]; then
            STATE="MENU_BACKUP"
            return
        elif [ "$STATE" = "MENU_DELETE_BACKUP" ]; then
            continue
        else
            break
        fi
    done

    selected_backup="${BACKUPS[$CHOICE - 1]}"
    name_backup="${selected_backup##*/}"

    MESSAGE_LN1=("$ACTION: $DELETE_BACKUP_ACTION")
    MESSAGE_LN2=("$SELECTED_ITEM: $name_backup")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if ! toggleYesNoDialog; then
        if [ -e "$selected_backup" ]; then
            rm -f "$selected_backup" 2>>"$ERR_OUT"

            MESSAGE_LN2=("$DELETE_BACKUP_COMPLETED" "$name_backup")
            showMessageActionDone
        else
            MESSAGE_LN2=("$DELETE_BACKUP_ERROR")
            showMessageActionCanceled
        fi
    else
        showMessageActionCanceled
    fi

    STATE="MENU_BACKUP"
    return
}

### menuUninstall - Uninstall the GCM script and folder
menuUninstall() {
    MESSAGE_LN1=("$ACTION: $UNINSTALL_ACTION")
    MESSAGE_LN2=("$UNINSTALL_QUESTION_1")
    MESSAGE_LN3=("$UNINSTALL_QUESTION_2")
    MESSAGE_LN4=("$MESSAGE_CONFIRMATION")

    if ! toggleYesNoDialog; then
        TITLE=("$WARNING")
        MESSAGE_LN1=("$UNINSTALL_CONFIRMATION_1")
        MESSAGE_LN2=("$UNINSTALL_CONFIRMATION_2")

        if ! toggleYesNoDialog; then
            MESSAGE_LN1=("$UNINSTALL_EXECUTE")

            if ! toggleYesNoDialog; then
                if [ -z "$GCM_DIR" ] || [ "$GCM_DIR" == "/" ] ||
                    [ -z "$MISTER_ROOT" ] || [ "$MISTER_ROOT" == "/" ]; then
                    STATE="MENU_HOME"
                    return
                else
                    if [ -d "$GCM_DIR" ] && [ "$GCM_DIR" != "/" ]; then
                        rm -rf "$GCM_DIR" 2>>"$ERR_OUT"
                    fi

                    cleanRamTmp

                    rm -f "${MISTER_ROOT}/Scripts/gamepad_config_manager.sh" 2>>"$ERR_OUT"
                    rm -f "${MISTER_ROOT}/Scripts/gamepad_config_loader.sh" 2>>"$ERR_OUT"
                fi

                dialog --title "$SLOGAN" --timeout 2 --msgbox "\n $UNINSTALATION_COMPLETED" 7 30
                exit 0
            fi
        fi
    fi

    MESSAGE_LN2=("$UNINSTALL_CANCELED")
    showMessageActionCanceled

    STATE="MENU_ADVANCED_SETTINGS"
    return
}

# === menuCoreMain - Show menu to access SLOTS of the selected CORE
menuCoreMain() {
    local lines_value
    local message_dialog

    messageWait "$PROCESSING_DIALOG"

    MENU_CORE_OPEN="ON" # Enable ID information in menus
    renameCoreDisplayIfNeeded "$CORE"
    CORE_DIR="${GCM_GPD}/${ID}/${CORE}"
    readFileContent "${GCM_GPD}/${ID}/gamepad_tag.txt" LAYOUT_TAG
    checkCoreConfig "$CORE"
    countSlots
    loadCoreConfigContents
    checkCurrentSlotStatus
    verifyTipsFlagsCore

    lines_value=23

    if [ "$SHOW_TIPS_MESSAGE_CORE" = "ON" ]; then
        ((lines_value++))
    fi

    generateHeader "$CORE_MENU - $SELECT_OPTIONS" "$lines_value" "$MENUS_WIDTH" 18 CORE

    SEPARATOR_MENU_EQUAL="$MENU_CORE_MAIN_SEPARATOR_EQUAL"
    SEPARATOR_MENU_UNDERLINE="$MENU_CORE_MAIN_SEPARATOR_UNDERLINE"

    generateMenu MENU_CORE_MAIN

    message_dialog="SLOTS:$COUNTER_SLOTS / LOADED SLOT:$CURRENT"
    calculateFooterSpaces "$message_dialog"

    DIALOG_ARGS+=("-" "${MENU_LEFT_SPACES}${message_dialog}${MENU_RIGHT_SPACES}")

    if [ "$SHOW_TIPS_MESSAGE_CORE" = "ON" ]; then
        message_dialog="${TIP_FOOTER_CORE_MAIN}: ${FOOTER_MESSAGE_CORE}"
        calculateFooterSpaces "$message_dialog"

        DIALOG_ARGS+=("-" "${MENU_LEFT_SPACES}${message_dialog}${MENU_RIGHT_SPACES}")
    fi

    while true; do
        runDialog

        processMenuChoice MENU_CORE_MAIN

        if [ "$STATE" = "MENU_CORE_MAIN" ]; then
            continue
        fi

        break
    done
}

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

### menuSaveSlot - Create a new SLOT
menuSaveSlot() {
    local new_slot_id

    if [ "$COUNTER_SLOTS" -ne 0 ]; then
        new_slot_id=$((COUNTER_SLOTS + 1))
    else
        new_slot_id=1
    fi

    if ! checkMapFiles; then
        return
    fi

    MESSAGE_LN1=("$ACTION: $SAVE_SLOT_ACTION")
    MESSAGE_LN2=("CORE: $CORE_DISPLAY --> SLOT $new_slot_id")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if ! yesNoDialog; then
        showMessageActionCanceled

        STATE="MENU_CORE_MAIN"
        return
    fi

    messageWait "$PROCESSING_DIALOG"

    createNewSlot "$new_slot_id"

    setIniValue "${CORE_DIR}/${CORE}.cfg" selected_SLOT "$new_slot_id"

    MESSAGE_LN2=("$SAVE_SLOT_COMPLETED" "$new_slot_id")
    showMessageActionDone

    ((COUNTER_SLOTS++))

    CURRENT="$new_slot_id"

    STATE="MENU_SHOW_LAYOUTS"
    STATE_ARG_1="ADD_SLOT"
    return
}

### menuEditLayout - Show menu and edit 'button map' of the selected SLOT
menuEditLayout() {

    messageWait "$PROCESSING_DIALOG"

    if ! checkCounterSlots; then
        return
    fi

    generateSlotHeader "$EDIT_LAYOUT_MENU"
    generateLayoutsRun

    if ! storeChoiceAndClean; then
        STATE="MENU_CORE_MAIN"
        return
    fi

    case "$CHOICE" in
    "-")
        STATE="MENU_EDIT_LAYOUT"
        ;;
    *)
        if [ -f "${CORE_DIR}/SLOT_${CHOICE}/LAYOUT.cfg" ]; then
            cp "${CORE_DIR}/SLOT_${CHOICE}/LAYOUT.cfg" "${GCM_TMP}/LAYOUT_${ID}_${CHOICE}.tmp" 2>>"$ERR_OUT"
            echo -e "← ↓ ↑ → \n${LAYOUT_TAG} |${LINE_TAG}${COMMENTS} -----|\n\n ${EDIT_LAYOUT_MESSAGE_1}\n ${EDIT_LAYOUT_MESSAGE_2}" >>"${GCM_TMP}/LAYOUT_${ID}_${CHOICE}.tmp" 2>>"$ERR_OUT"

            if [ -s "${CORE_DIR}/SLOT_${CHOICE}/LAYOUT.cfg" ]; then
                echo -e "\n ${EDIT_LAYOUT_MESSAGE_3}\n ${EDIT_LAYOUT_MESSAGE_4}\n\n ${EDIT_LAYOUT_MESSAGE_5}" >>"${GCM_TMP}/LAYOUT_${ID}_${CHOICE}.tmp" 2>>"$ERR_OUT"
            fi

            if dialog --ok-label "$SAVE" --cancel-label "$CANCEL" --title "${FILE_EDITING} - ${CORE_DISPLAY} - ${EDIT_LAYOUT_BUTTON_MAP} '${CHOICE}'" --editbox "${GCM_TMP}/LAYOUT_${ID}_${CHOICE}.tmp" 20 70 \
                2>"$TMP_DIALOG"; then
                saveFirstLine "$TMP_DIALOG" "${CORE_DIR}/SLOT_${CHOICE}/LAYOUT.cfg" 128

                if [ "$FLAG_SHOW_TIPS_EDIT_LAYOUTS" = "ON" ]; then
                    setIniValue "${CORE_DIR}/${CORE}.cfg" show_tips_edit_layouts "OFF"
                    FLAG_SHOW_TIPS_EDIT_LAYOUTS="OFF"
                fi
            else
                rm -f "$TMP_DIALOG" "${GCM_TMP}/LAYOUT_${ID}_${CHOICE}.tmp" 2>>"$ERR_OUT"
                showMessageActionCanceled

                STATE="MENU_CORE_MAIN"
                return
            fi

            MESSAGE_LN2=("$EDIT_LAYOUT_COMPLETED" "$CHOICE")
            showMessageActionDone
        fi

        rm -f "$TMP_DIALOG" "${GCM_TMP}/LAYOUT_${ID}_${CHOICE}.tmp" 2>>"$ERR_OUT"
        STATE="MENU_SHOW_LAYOUTS"
        STATE_ARG_1=""
        ;;
    esac

    return
}

### menuEditGames - Show menu and edit 'game list' of selected SLOT
menuEditGames() {
    messageWait "$PROCESSING_DIALOG"

    if ! checkCounterSlots; then
        return
    fi

    generateSlotHeader "$EDIT_GAMES_MENU"
    generateLayoutsRun

    if ! storeChoiceAndClean; then
        STATE="MENU_CORE_MAIN"
        return
    fi

    case "$CHOICE" in
    "-")
        STATE="MENU_EDIT_GAMES"
        ;;
    *)
        if [ -f "${CORE_DIR}/SLOT_${CHOICE}/GAMES.cfg" ]; then
            cp "${CORE_DIR}/SLOT_${CHOICE}/GAMES.cfg" "${GCM_TMP}/GAMES_${ID}_${CHOICE}.tmp" 2>>"$ERR_OUT"

            if dialog --ok-label "$SAVE" --cancel-label "$CANCEL" --title "${FILE_EDITING} - ${CORE_DISPLAY} - ${EDIT_GAMES_LIST} '${CHOICE}'" --editbox "${GCM_TMP}/GAMES_${ID}_${CHOICE}.tmp" 20 60 \
                2>"$TMP_DIALOG"; then
                sed -i '/^[[:space:]]*$/d' "$TMP_DIALOG" 2>>"$ERR_OUT"
                sed -i "s/\"/'/g; s/\`/'/g" "$TMP_DIALOG" 2>>"$ERR_OUT"
                cp "$TMP_DIALOG" "${CORE_DIR}/SLOT_${CHOICE}/GAMES.cfg" 2>>"$ERR_OUT"

                if [ "$FLAG_SHOW_TIPS_EDIT_GAMES" = "ON" ]; then
                    setIniValue "${CORE_DIR}/${CORE}.cfg" show_tips_edit_games "OFF"
                    FLAG_SHOW_TIPS_EDIT_GAMES="OFF"
                fi

                MESSAGE_LN2=("$EDIT_GAMES_COMPLETED" "$CHOICE")
                showMessageActionDone
            else
                rm -f "$TMP_DIALOG" "${GCM_TMP}/GAMES_${ID}_${CHOICE}.tmp" 2>>"$ERR_OUT"
                showMessageActionCanceled

                STATE="MENU_CORE_MAIN"
                return
            fi
        else
            MESSAGE_LN1=("$SLOTS_NOT_FOUND")
            showMessageAttention
        fi

        rm -f "$TMP_DIALOG" "${GCM_TMP}/GAMES_${ID}_${CHOICE}.tmp" 2>>"$ERR_OUT"
        STATE="MENU_SHOW_GAMES"
        ;;
    esac

    return
}

### menuSlotTools - Manage SLOT maintenance and organization options
menuSlotTools() {

    if ! checkCounterSlots; then
        return
    fi

    prepareMenu MENU_SLOT_TOOLS "$MENU_SLOT_TOOLS - $SELECT_OPTIONS" 14 "$MENUS_WIDTH" 5

    runDialog

    processMenuChoice MENU_SLOT_TOOLS

    return
}

### menuMoveSlot - Move a SLOT to a different position
menuMoveSlot() {
    local first_slot
    local destination_slot
    local condition
    local inc
    local new_current

    messageWait "$PROCESSING_DIALOG"

    STATE="MENU_SLOT_TOOLS"

    if ! checkOneSlot; then
        return
    fi

    selectFirstSlot() {
        while true; do
            generateSlotHeader "$MOVE_SLOT_FIRST"
            generateLayoutsRun

            if ! storeChoiceAndClean; then
                return 1
            fi

            first_slot="$CHOICE"

            if [ "$CHOICE" = "-" ]; then
                continue
            fi

            break
        done

        return
    }

    if ! selectFirstSlot; then
        return
    fi

    selectSecondSlot() {
        while true; do
            messageWait "$PROCESSING_DIALOG"

            generateSlotHeader "$MOVE_SLOT_SECOND"
            generateLayoutsRun EXCLUDE "$first_slot"

            if ! storeChoiceAndClean; then
                return 1
            fi

            destination_slot="$CHOICE"

            if [ "$CHOICE" = "-" ]; then
                continue
            fi

            break
        done

        return
    }

    if ! selectSecondSlot; then
        return
    fi

    MESSAGE_LN1=("$ACTION: $MOVE_SLOT_ACTION SLOT")
    MESSAGE_LN2=("SLOT: $first_slot --> $MOVE_SLOT_POSITION $destination_slot")

    if [ "$COUNTER_SLOTS" -gt 2 ]; then
        MESSAGE_LN3=("$MOVE_SLOT_INFORMATION")
        MESSAGE_LN4=("$MESSAGE_CONFIRMATION")
    else
        MESSAGE_LN3=("$MESSAGE_CONFIRMATION")
    fi

    if yesNoDialog; then
        messageWait "$PROCESSING_DIALOG"

        relocateSlot "$first_slot" "TEMP"

        if [ "$first_slot" -gt "$destination_slot" ]; then
            condition="i > destination_slot"
            inc=-1
        else
            condition="i < destination_slot"
            inc=1
        fi

        reorganizeSlotsOrder "$first_slot" "$condition" "$inc"
        relocateSlot "TEMP" "$destination_slot"
        new_current="$CURRENT"

        if [ "$first_slot" = "$CURRENT" ]; then
            new_current="$destination_slot"

        elif [ "$destination_slot" = "$CURRENT" ]; then
            if [ "$first_slot" -gt "$destination_slot" ]; then
                new_current=$((CURRENT + 1))
            else
                new_current=$((CURRENT - 1))
            fi

        elif [[ "$CURRENT" =~ ^[0-9]+$ ]] && [ "$destination_slot" -lt "$CURRENT" ] && [ "$first_slot" -gt "$CURRENT" ]; then
            new_current=$((CURRENT + 1))

        elif [[ "$CURRENT" =~ ^[0-9]+$ ]] && [ "$destination_slot" -gt "$CURRENT" ] && [ "$first_slot" -lt "$CURRENT" ]; then
            new_current=$((CURRENT - 1))
        fi

        updateCurrentSlot "$new_current"

        MESSAGE_LN2=("$MOVE_SLOT_COMPLETED" "$first_slot" "$destination_slot")
        showMessageActionDone
    else
        showMessageActionCanceled

        return
    fi

    STATE="MENU_SHOW_LAYOUTS"
    STATE_ARG_1="MENU_SLOT_TOOLS"
    return
}

### menuSwitchSlots - Swap the position of two SLOTS
menuSwitchSlots() {
    local first_slot
    local second_slot
    local new_current

    messageWait "$PROCESSING_DIALOG"

    STATE="MENU_SLOT_TOOLS"

    if ! checkOneSlot; then
        return
    fi

    selectFirstSlot() {
        while true; do
            generateSlotHeader "$SWITCH_SLOT_FIRST"
            generateLayoutsRun

            if ! storeChoiceAndClean; then
                return 1
            fi

            first_slot="$CHOICE"

            if [ "$CHOICE" = "-" ]; then
                continue
            fi

            break
        done

        return
    }

    if ! selectFirstSlot; then
        return
    fi

    selectSecondSlot() {
        while true; do
            messageWait "$PROCESSING_DIALOG"

            generateSlotHeader "$SWITCH_SLOT_SECOND"
            generateLayoutsRun EXCLUDE "$first_slot"

            if ! storeChoiceAndClean; then
                return 1
            fi

            second_slot="$CHOICE"

            if [ "$CHOICE" = "-" ]; then
                continue
            fi

            break
        done

        return
    }

    if ! selectSecondSlot; then
        return
    fi

    MESSAGE_LN1=("$ACTION: $SWITCH_SLOT_ACTION")
    MESSAGE_LN2=("SLOTS: $first_slot <-> $second_slot")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if yesNoDialog; then
        relocateSlot "$first_slot" "TEMP"
        relocateSlot "$second_slot" "$first_slot"
        relocateSlot "TEMP" "$second_slot"
        new_current="$CURRENT"

        if [ "$first_slot" = "$CURRENT" ]; then
            new_current="$second_slot"
        elif [ "$second_slot" = "$CURRENT" ]; then
            new_current="$first_slot"
        fi

        updateCurrentSlot "$new_current"

        MESSAGE_LN2=("$SWITCH_SLOT_COMPLETED" "$first_slot" "$second_slot")
        showMessageActionDone
    else
        showMessageActionCanceled

        return
    fi

    STATE="MENU_SHOW_LAYOUTS"
    STATE_ARG_1="MENU_SLOT_TOOLS"
    return
}

### menuDeleteSlot - Delete a SLOT
menuDeleteSlot() {
    local slot_to_delete
    local condition
    local inc
    local new_current

    messageWait "$PROCESSING_DIALOG"

    generateSlotHeader "$DELETE_SLOT_MENU"
    generateLayoutsRun

    STATE="MENU_SLOT_TOOLS"

    if ! storeChoiceAndClean; then
        return
    fi

    case "$CHOICE" in
    "-")
        STATE="MENU_DELETE_SLOT"
        ;;
    "")
        STATE="MENU_CORE_MAIN"
        ;;
    *)
        MESSAGE_LN1=("$ACTION: $DELETE_SLOT_ACTION SLOT")
        MESSAGE_LN2=("SLOT: $CHOICE --> delete")
        MESSAGE_LN3=("$DELETE_SLOT_INFORMATION")
        MESSAGE_LN4=("$MESSAGE_CONFIRMATION")

        if toggleYesNoDialog; then
            showMessageActionCanceled

            STATE="MENU_SLOT_TOOLS"
            return
        fi

        if [ -d "${CORE_DIR}/SLOT_${CHOICE}" ]; then
            rm -rf "${CORE_DIR}/SLOT_${CHOICE}" 2>>"$ERR_OUT"
        fi

        slot_to_delete="$CHOICE"
        condition="i < COUNTER_SLOTS"
        inc=1
        reorganizeSlotsOrder "$slot_to_delete" "$condition" "$inc"
        new_current="$CURRENT"

        if [ "$CHOICE" = "$CURRENT" ]; then
            new_current="X"
        elif [[ "$CURRENT" =~ ^[0-9]+$ ]] && [ "$CHOICE" -lt "$CURRENT" ]; then
            new_current=$((CURRENT - 1))
        fi

        updateCurrentSlot "$new_current"

        MESSAGE_LN2=("$DELETE_SLOT_COMPLETED" "$CHOICE")
        showMessageActionDone

        ((COUNTER_SLOTS--))

        if [ "$COUNTER_SLOTS" -eq 0 ]; then
            setIniValue "${CORE_DIR}/${CORE}.cfg" show_tips_edit_games "ON"
            setIniValue "${CORE_DIR}/${CORE}.cfg" show_tips_edit_layouts "ON"

            MESSAGE_LN1=("$DELETE_SLOTS_EMPTY")
            showMessageInformation

            STATE="MENU_SLOT_TOOLS"
            return
        fi

        STATE="MENU_SHOW_LAYOUTS"
        STATE_ARG_1="MENU_SLOT_TOOLS"
        ;;
    esac

    return
}

### menuOverwriteSlot - Overwrite an existing SLOT with the CORE configuration
menuOverwriteSlot() {
    local overwrite_slot
    local map_type
    local map_file

    overwriteSlot() {
        if [ "$COUNTER_SLOTS" -eq 1 ]; then
            MESSAGE_LN1=("$OVERWRITE_SLOT_ONLY_ONE_1" "$CORE_DISPLAY")
            MESSAGE_LN2=("$OVERWRITE_SLOT_ONLY_ONE_2")

            if toggleYesNoDialog; then
                showMessageActionCanceled
                return 1
            fi

            overwrite_slot="1"
        else
            while true; do
                generateSlotHeader "$OVERWRITE_SLOT_MENU"
                generateLayoutsRun

                if ! storeChoiceAndClean; then
                    return 1
                fi

                overwrite_slot="$CHOICE"

                if [ "$CHOICE" = "-" ]; then
                    continue
                fi

                break
            done
        fi

        return
    }

    STATE="MENU_SLOT_TOOLS"
    if ! overwriteSlot; then
        return
    fi

    MESSAGE_LN1=("$ACTION: $OVERWRITE_SLOT_ACTION SLOT")
    MESSAGE_LN2=("CORE: $CORE --> SLOT $overwrite_slot")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if ! toggleYesNoDialog; then
        if ! checkMapFiles; then
            return
        fi

        for map_type in v4 v3 v1 jk; do
            case "_${TYPE}_" in
            *"_${map_type}_"*)
                case "$map_type" in
                v4) map_file="${CORE}_input_${ID}_v4.map" ;;
                v3) map_file="${CORE}_input_${ID}_v3.map" ;;
                v1) map_file="${CORE}_advanced_input_${ID}_v1.map" ;;
                jk) map_file="${CORE}_input_${ID}_jk.map" ;;
                esac

                cp "${INPUT_MISTER}/${map_file}" \
                    "${CORE_DIR}/SLOT_${overwrite_slot}" 2>>"$ERR_OUT"
                ;;
            *)
                case "$map_type" in
                v1) map_file="${CORE}_advanced_input_${ID}_v1.map" ;;
                *) map_file="${CORE}_input_${ID}_${map_type}.map" ;;
                esac

                rm -f "${CORE_DIR}/SLOT_${overwrite_slot}/${map_file}" 2>>"$ERR_OUT"
                ;;
            esac
        done

        CURRENT="$overwrite_slot"
        setIniValue "${CORE_DIR}/${CORE}.cfg" selected_SLOT "$CURRENT"

        MESSAGE_LN2=("$OVERWRITE_SLOT_COMPLETED_1" "$CURRENT")
        MESSAGE_LN3=("$OVERWRITE_SLOT_COMPLETED_2" "$CORE")
        showMessageActionDone
    else
        showMessageActionCanceled
        return
    fi

    STATE="MENU_SHOW_LAYOUTS"
    STATE_ARG_1="MENU_SLOT_TOOLS"
    return
}

### menuCopySlot - Copy SLOT to new SLOT
menuCopySlot() {
    local new_slot
    local copy_slot

    messageWait "$PROCESSING_DIALOG"

    selectCopySlot() {
        while true; do
            generateSlotHeader "$COPY_SLOT_MENU"
            generateLayoutsRun

            if ! storeChoiceAndClean; then
                STATE="MENU_SLOT_TOOLS"
                return 1
            fi

            copy_slot="$CHOICE"

            if [ "$copy_slot" = "-" ]; then
                continue
            fi

            break
        done
    }

    if ! selectCopySlot; then
        return
    fi

    new_slot=$((COUNTER_SLOTS + 1))

    MESSAGE_LN1=("$ACTION: $COPY_SLOT_ACTION SLOT")
    MESSAGE_LN2=("SLOT: $copy_slot --> $NEW SLOT $new_slot")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if toggleYesNoDialog; then
        showMessageActionCanceled

        STATE="MENU_CORE_MAIN"
        return
    fi

    cp -R -f "${CORE_DIR}/SLOT_${copy_slot}" "${CORE_DIR}/SLOT_${new_slot}" 2>>"$ERR_OUT"
    ((COUNTER_SLOTS++))

    MESSAGE_LN2=("$COPY_SLOT_COMPLETED" "$copy_slot" "$new_slot")
    showMessageActionDone

    STATE="MENU_SHOW_LAYOUTS"
    STATE_ARG_1="MENU_SLOT_TOOLS"
    return
}

### menuCleanup - Clean up CORE and SLOT configurations
menuCleanup() {

    if ! checkCounterSlots; then
        return
    fi

    prepareMenu MENU_CLEANUP "$CLEANUP_MENU - $SELECT_OPTIONS" 11 "$MENUS_WIDTH" 5

    runDialog

    processMenuChoice MENU_CLEANUP

    return
}

### menuClearCore - Clear CORE configurations, keeping only the default MiSTer configuration
menuClearCore() {
    local map_type
    local map_file

    if ! ls "$INPUT_MISTER"/"$CORE"_*input_"$ID"_*.map >/dev/null 2>&1; then
        MESSAGE_LN1=("$MENU_CLEAR_CORE_NO_CONFIG_1")
        MESSAGE_LN2=("$MENU_CLEAR_CORE_NO_CONFIG_2")
        showMessageAttention

        STATE="MENU_CLEANUP"
        return
    fi

    MESSAGE_LN1=("$ACTION: $MENU_CLEAR_CORE_ACTION_1")
    MESSAGE_LN2=("$ACTION_SPACES  $MENU_CLEAR_CORE_ACTION_2")
    MESSAGE_LN3=("CORE: $CORE_DISPLAY --> $MENU_CLEAR_CORE_CLEAR")
    MESSAGE_LN4=("$MESSAGE_CONFIRMATION")

    if ! toggleYesNoDialog; then
        for map_type in v4 v3 v1 jk; do
            if [ "$map_type" = "v1" ]; then
                map_file="${CORE}_advanced_input_${ID}_${map_type}.map"
            else
                map_file="${CORE}_input_${ID}_${map_type}.map"
            fi

            if [ -f "${INPUT_MISTER}/${map_file}" ]; then
                rm "${INPUT_MISTER}/${map_file}" 2>>"$ERR_OUT"
            fi
        done

        if ls "${INPUT_MISTER}/${CORE}_"*input_"${ID}"_*.map >/dev/null 2>&1; then
            MESSAGE_LN1=("$MENU_CLEAR_CORE_ERROR_1")
            MESSAGE_LN2=("$MENU_CLEAR_CORE_ERROR_2" "$CORE")
            showMessageAttention
        else
            MESSAGE_LN2=("$MENU_CLEAR_CORE_COMPLETED" "$CORE")
            showMessageActionDone
        fi
    else
        showMessageActionCanceled
    fi

    STATE="MENU_CLEANUP"
    return
}

### menuDeleteMaps - Delete selected joystick or remap definitions from inputs and SLOTS
menuDeleteMaps() {
    local find_map
    local message_selected_map
    local search
    local extension
    local counter
    local line
    local slot_directory
    local core_directory

    messageDeleteMaps

    MESSAGE_LN1=("$MENU_DELETE_MAPS_OPEN_CONFIRMATION")

    if toggleYesNoDialog; then
        STATE="MENU_CLEANUP"
        return
    fi

    if ! menuCoresList "DELETE_MAPS"; then
        MESSAGE_LN1=("$MENU_DELETE_MAPS_NO_CORE_DETECTED_1")
        MESSAGE_LN2=("$MENU_DELETE_MAPS_NO_CORE_DETECTED_2")
        showMessageAttention

        STATE="MENU_CLEANUP"
        return
    fi

    while true; do
        prepareMenu MENU_DELETE_MAPS "$MENU_DELETE_MAPS_MENU $CORE:" 11 72 4

        runDialog

        processMenuChoice MENU_DELETE_MAPS

        if [ "$STATE" = "EXIT_MENU" ]; then
            STATE="MENU_CLEANUP"
            return
        elif [ "$STATE" = "MENU_DELETE_MAPS" ]; then
            continue
        elif [ "$STATE" = "v4 v3" ]; then
            find_map="v4 v3"
            message_selected_map="$MENU_DELETE_MAPS_JOYSTICK_CONFIRMATION"
        elif [ "$STATE" = "v1 jk" ]; then
            find_map="v1 jk"
            message_selected_map="$MENU_DELETE_MAPS_REMAP_CONFIRMATION"
        fi

        MESSAGE_LN1=("$message_selected_map")
        MESSAGE_LN2=("$MENU_DELETE_MAPS_ACTION_CONFIRMATION" "$CORE")

        if toggleYesNoDialog; then
            MESSAGE_LN2=("$MENU_DELETE_MAPS_CANCELED")
            showMessageActionCanceled

            STATE="MENU_CLEANUP"
            return
        fi

        if [ -f "$TMP_FILE" ]; then
            rm -f "$TMP_FILE" 2>>"$ERR_OUT"
        fi

        if [ -f "${TMP_FILE}_2" ]; then
            rm -f "${TMP_FILE}_2" 2>>"$ERR_OUT"
        fi

        for search in $find_map; do
            if [ "$search" = "v1" ]; then
                extension="_advanced"
            else
                extension=""
            fi

            find "${INPUT_MISTER}/" -type f -name "${CORE}${extension}_input_*_${search}.map" >>"$TMP_FILE"
            find "${GCM_GPD}/" -type f -name "${CORE}${extension}_input_*_${search}.map" >>"$TMP_FILE"
        done

        counter=0

        while IFS= read -r line; do
            ((counter++))
            if [ -n "$line" ] && [ "$line" != "/" ]; then
                rm -f "$line" 2>>"$ERR_OUT"
                slot_directory="${line%/*}"
                core_directory="${slot_directory%/*}"

                case "$slot_directory/" in
                "$GCM_GPD"/*)
                    if [ -z "$(find "$slot_directory" -type f -name "*.map" -print)" ]; then
                        if [ -n "$slot_directory" ] && [ "$slot_directory" != "/" ]; then
                            rm -rf "$slot_directory" 2>>"$ERR_OUT"
                            echo "$core_directory" >>"${TMP_FILE}_2" 2>>"$ERR_OUT"
                        fi
                    fi
                    ;;
                esac
            fi
        done <"$TMP_FILE"

        if [ -f "${TMP_FILE}_2" ]; then
            sort -u "${TMP_FILE}_2" -o "${TMP_FILE}_2" 2>>"$ERR_OUT"

            while IFS= read -r line; do
                CORE_DIR="$line"
                FLAG_COUNTER_SLOTS="ON"
                countSlots NO_ERROR_MESSAGE
            done <"${TMP_FILE}_2"

            rm -f "${TMP_FILE}_2" 2>>"$ERR_OUT"
        fi

        if [ "$counter" = 0 ]; then
            MESSAGE_LN1=("$MENU_DELETE_MAPS_NO_FILES_1")
            MESSAGE_LN2=("$MENU_DELETE_MAPS_NO_FILES_2")
        else
            MESSAGE_LN1=("$MENU_DELETE_MAPS_DELETE_FILES")
        fi

        showMessageInformation

        STATE="MENU_CLEANUP"
        return
    done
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

### menuShowNotes - A page to store GAMEPAD/CORE notes
menuShowNotes() {
    if [ ! -f "${CORE_DIR}/NOTES.txt" ]; then
        touch "${CORE_DIR}/NOTES.txt" 2>>"$ERR_OUT"
    fi

    prepareMenu MENU_SHOW_NOTES "$SHOW_NOTES_MENU - $SELECT_OPTIONS" 11 70 4 CORE

    runDialog

    processMenuChoice MENU_SHOW_NOTES

    if [ "$STATE" = "EXIT_MENU" ]; then
        STATE="MENU_CORE_MAIN"
        return
    elif [ "$STATE" = "MENU_SHOW_NOTES_READ" ]; then
        showNotes
    elif [ "$STATE" = "MENU_SHOW_NOTES_EDIT" ]; then
        cp "${CORE_DIR}/NOTES.txt" "${GCM_TMP}/NOTES_${CORE}-${ID}.tmp" 2>>"$ERR_OUT"

        if dialog --ok-label "$SAVE" --cancel-label "$CANCEL" --title "${CORE_DISPLAY} - ${MODEL_CUT} - ${SHOW_NOTES_MENU_EDIT}" \
            --editbox "${GCM_TMP}/NOTES_${CORE}-${ID}.tmp" 20 "$MENUS_WIDTH" 2>"$TMP_DIALOG"; then
            sed -i "s/\"/'/g; s/\`/'/g" "$TMP_DIALOG" 2>>"$ERR_OUT"
            cp "$TMP_DIALOG" "${CORE_DIR}/NOTES.txt" 2>>"$ERR_OUT"

            MESSAGE_LN2=("$SHOW_NOTES_COMPLETED")
            showMessageActionDone
        else
            MESSAGE_LN2=("$SHOW_NOTES_CANCELED")
            showMessageActionCanceled
        fi

        rm -f "$TMP_DIALOG" "${GCM_TMP}/NOTES_${CORE}-${ID}.tmp" 2>>"$ERR_OUT"
    fi

    STATE="MENU_SHOW_NOTES"
    return
}

# =========================================================================== #
# === SECONDARY_FUNCTIONS - Configuration and shared functions in this script #
# =========================================================================== #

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

### generateCoresList - Generate, remove duplicates, and sort the CORES list
generateCoresList() {
    local item
    local check_cores
    local dir
    local header
    local size_header
    local number_spaces
    local string_spaces
    local core_dir
    local file
    local filename
    local setname
    local mgl_name
    local cores_lines
    local folder_list
    local sorted_line

    if [ "$FLAG_GENERATE_CORES_LIST" = "OFF" ]; then
        return
    fi

    cores_lines=()

    while IFS= read -r item; do
        check_cores+=("$item")
    done <"${GCM_CFG}/folders.cfg"

    for dir in "${check_cores[@]}"; do
        messageProcessingList "$dir"

        header="${dir#_}"
        size_header=${#header}
        number_spaces=$(((40 - size_header) / 2))
        printf -v string_spaces "%${number_spaces}s" ""

        core_dir="${MISTER_CORES_FOLDERS}/_${dir}"

        if [ -d "$core_dir" ]; then
            folder_list=()

            if [ "$dir" = "Unstable" ]; then
                for file in "$core_dir"/*.rbf; do
                    if [ -f "$file" ]; then
                        filename="${file##*/}"
                        filename="${filename%.rbf}"
                        filename="${filename%_*_*_*}"
                        filename="${filename%_*}"

                        if [[ "$filename" != *Arcade-* ]]; then
                            folder_list+=("$filename")
                        fi
                    fi
                done
            else
                for file in "$core_dir"/*.rbf; do
                    if [ -f "$file" ]; then
                        filename="${file##*/}"
                        filename="${filename%.rbf}"
                        filename="${filename%_*}"
                        folder_list+=("$filename")
                    fi
                done
            fi

            for file in "$core_dir"/*.mgl; do
                if [ -f "$file" ]; then
                    setname=$(sed -n 's/.*<setname>\(.*\)<\/setname>.*/\1/p' "$file" 2>>"$ERR_OUT")

                    if [ -z "$setname" ]; then
                        continue
                    fi

                    mgl_name="${file##*/}"
                    mgl_name="${mgl_name%.mgl}"
                    folder_list+=("${setname} ==> ${mgl_name}")
                fi
            done

            cores_lines+=("_______________________________________________")
            cores_lines+=("${string_spaces}=== ${header} ===")

            if [ "${#folder_list[@]}" -gt 0 ]; then
                while IFS= read -r sorted_line; do
                    cores_lines+=("$sorted_line")
                done < <(printf '%s\n' "${folder_list[@]}" | awk '!seen[$0]++' | sort)
            fi
        fi
    done

    if [ "${#cores_lines[@]}" -gt 0 ]; then
        printf '%s\n' "${cores_lines[@]}" >"${GCM_TMP}/cores_list_processed" 2>>"$ERR_OUT"
    else
        : >"${GCM_TMP}/cores_list_processed" 2>>"$ERR_OUT"
    fi

    mv "${GCM_TMP}/cores_list_processed" "${GCM_TMP}/cores_list" 2>>"$ERR_OUT"

    FLAG_GENERATE_CORES_LIST="OFF"
}

### generateTextFromOption - Apply the selected text formatting options to a file
generateTextFromOption() {
    local target_file

    # ARGUMENTS:
    target_file="$1"

    if [ "$CASE" = "UPPERCASE" ]; then
        convertTextToUpperCase "$target_file"
        if [ "$target_file" = "${GCM_DAT}/HELP.txt" ]; then
            restoreHelpStrings "$target_file"
        fi
    fi

    if { [ "$LANGUAGE" = "pt" ] || [ "$LANGUAGE" = "es" ]; } && [ "$MENU_ACCENTS" = "OFF" ]; then
        removeAccentsFromFile "$target_file"
    fi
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

### countRegisteredGamepads - Count registered gamepads (COUNTER_GAMEPADS)
countRegisteredGamepads() {
    if [ ! -f "$GCM_RGP" ] || ! grep -q "_" "$GCM_RGP"; then
        COUNTER_GAMEPADS=0
        updateNoGamepadMessage
        messageNoGamepadConfigured
        STATE="MENU_REGISTER_GAMEPAD"
        return 1
    else
        COUNTER_GAMEPADS=$(wc -l <"$GCM_RGP" 2>>"$ERR_OUT")
    fi

    importSelectedGamepadData
}

### checkGamepads - 0: menuRegisterGamepad; >=1 & none: menuSelectGamepad
checkGamepads() {
    if [ "$COUNTER_GAMEPADS" -eq 0 ]; then
        messageNoGamepadConfigured
        STATE="MENU_REGISTER_GAMEPAD"
        return 1
    elif [ "$COUNTER_GAMEPADS" -ge 1 ] && [ -z "$ID" ]; then
        STATE="MENU_SELECT_GAMEPAD"
        STATE_ARG_1="SHOW_CANCELL_BUTTON"
        return 1
    fi
}

### checkRegisteredGamepads - Check COUNTER_GAMEPADS; if 0, go to menuGamepads
checkRegisteredGamepads() {
    if [ "$COUNTER_GAMEPADS" -eq 0 ]; then
        STATE="MENU_GAMEPADS"
        return 1
    fi
}

### extractModelName - Get the last quoted text of a list_gamepad_IDS.txt line (same result as sed 's/.*"\([^"]*\)".*/\1/')
extractModelName() {
    local id_line
    local before_quote

    # ARGUMENTS:
    id_line="$1"

    local -n model_target="$2"

    if [[ "$id_line" == *\"*\"* ]]; then
        before_quote="${id_line%\"*}"
        model_target="${before_quote##*\"}"
    else
        model_target="$id_line"
    fi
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

### organizeGamepadIds - Remove duplicate records and sort them for prevention
organizeGamepadIds() {
    awk '!seen[$1]++' "$GCM_LGI" | sort >"$TMP_SAFE" 2>>"$ERR_OUT"
    mv "$TMP_SAFE" "$GCM_LGI" 2>>"$ERR_OUT"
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

### showUpdateList - Show updated gamepad list
showUpdateList() {
    local function_argument

    # ARGUMENTS:
    function_argument="${1:-0}"

    if [ "$function_argument" = "SHOWLIST" ]; then
        STATE="MENU_HOME"
    else
        STATE="MENU_GAMEPADS"
        if [ "$function_argument" -eq 0 ]; then
            return
        fi
    fi

    MODEL_CUT="$MESSAGE_UPDATE_LIST"
    ID=""
    menuListGamepads RETURN
    importSelectedGamepadData
}

### updateNoGamepadMessage - Update NO_GAMEPAD message in selected language
updateNoGamepadMessage() {
    if [ ! -f "$GCM_RGP" ] || [ "$COUNTER_GAMEPADS" -eq 0 ]; then
        {
            echo "ID=\"\""
            echo "MODEL=\"$NO_GAMEPAD\""
        } >"$GCM_SGP" 2>>"$ERR_OUT"

        importSelectedGamepadData
    fi
}

### messageNoGamepadConfigured - Show message if no gamepad is registered
messageNoGamepadConfigured() {
    dialog --title "$SLOGAN - $ATTENTION" --textbox "${GCM_DAT}/NO_GAMEPAD.txt" 16 72
}

### menuConnectedGamepadsList - Show a list of connected gamepads
menuConnectedGamepadsList() {
    local file
    local output
    local search
    local name
    local model
    local id
    local counter_gamepads
    local indicator
    local arrow_indicator
    local blank_indicator
    local gamepad_ids
    local list_lines
    local -A seen_ids

    counter_gamepads=0

    messageWait "$PROCESSING_DIALOG"

    arrow_indicator="⇒ "
    blank_indicator="  "

    if ! cd "$INPUT_MISTER" 2>>"$ERR_OUT"; then
        STATE="MENU_GAMEPADS"
        return
    fi

    gamepad_ids=()
    list_lines=()

    for file in *.map; do
        [ -f "$file" ] || continue

        output=""

        if [[ "$file" =~ ^.*input_([a-fA-F0-9]{4}_[a-fA-F0-9]{4}).*\.map ]]; then
            output="${BASH_REMATCH[1]}"
        fi

        [ -n "$output" ] || continue

        if [ -z "${seen_ids[${output,,}]}" ]; then
            seen_ids[${output,,}]=1
            gamepad_ids+=("$output")
        fi
    done

    loadConnectedInputs

    for id in "${gamepad_ids[@]}"; do
        [ -n "$id" ] || continue

        output="$id"
        search=${output/_/:}

        if isGamepadConnected "$output"; then

            if grep -qi "^${output}" "$GCM_RGP" 2>>"$ERR_OUT"; then
                indicator="$arrow_indicator"
            else
                indicator="$blank_indicator"
            fi

            name=$(grep -m 1 "^(\"${search}\"" "$GCM_LGI" 2>>"$ERR_OUT")

            if [ -n "$name" ]; then
                extractModelName "$name" model

                list_lines+=("${indicator}${output} - ${model}")
            else
                list_lines+=("${indicator}${output} - ${MENU_CONNECTED_NO_NAME}")
            fi

            counter_gamepads=$((counter_gamepads + 1))
        fi
    done

    LINES_MENU=$((counter_gamepads + 12))

    {
        echo ""
        echo "$MENU_CONNECTED_TEXT_1"
        echo "$MENU_CONNECTED_TEXT_2"
        echo "$MENU_CONNECTED_TEXT_3"
        echo ""
        echo "  -- ID: --   --- MODEL: ---"
        echo ""
        if [ "$counter_gamepads" -eq 0 ]; then
            ((LINES_MENU++))
            echo " $MENU_CONNECTED_EMPTY_LIST"
        else
            printf '%s\n' "${list_lines[@]}"
        fi
    } >"$TMP_MENU" 2>>"$ERR_OUT"

    dialog --exit-label "$EXIT" \
        --title "$SLOGAN - $MODEL_CUT" \
        --textbox "$TMP_MENU" "$LINES_MENU" 54

    rm -f "$TMP_MENU" 2>>"$ERR_OUT"

    STATE="MENU_GAMEPADS"
    return
}

# === verify

### verifyGamepadDir - Check and recreate the gamepad directory if missing
verifyGamepadDir() {
    if [ -z "$ID" ]; then
        return
    fi

    if [ ! -d "$GAMEPAD_DIR" ]; then
        mkdir "$GAMEPAD_DIR" 2>>"$ERR_OUT"
    fi

    if [ ! -f "${GAMEPAD_DIR}/rename.cfg" ]; then
        touch "${GAMEPAD_DIR}/rename.cfg" 2>>"$ERR_OUT"
    fi

    if [ ! -f "${GAMEPAD_DIR}/gamepad_tag.txt" ]; then
        echo "${LAYOUT_TAGS[1]}" >"${GAMEPAD_DIR}/gamepad_tag.txt" 2>>"$ERR_OUT"
    fi
}

### verifyTipsFlagsHome - Verify flags and variables and set tip text in HOME and GAMEPADS menu
verifyTipsFlagsHome() {
    SHOW_TIPS_MESSAGE_HOME="OFF"

    HOME_HELP_COL2="$HOME_HELP_COL2_DEFAULT"
    HOME_EXIT_COL2="$HOME_EXIT_COL2_DEFAULT"
    HOME_GAMEPADS_COL2="$HOME_GAMEPADS_COL2_DEFAULT"
    HOME_ADD_COL2="$HOME_ADD_COL2_DEFAULT"
    GAMEPADS_REGISTER_COL2="$GAMEPADS_REGISTER_COL2_DEFAULT"
    GAMEPADS_RETURN_COL2="$GAMEPADS_RETURN_COL2_DEFAULT"

    # If FLAG_SHOW_TIPS is ON, check the other conditions
    if [ "$FLAG_SHOW_TIPS" = "ON" ]; then
        if [ "$FLAG_SHOW_TIP_HELP" = "ON" ]; then
            SHOW_TIPS_MESSAGE_HOME="ON"
            FOOTER_MESSAGE_HOME="$HOME_HELP_SHOW_MESSAGE"
            HOME_HELP_COL2="$HOME_HELP_COL2_TIPS"
            return
        fi

        if [ "$NO_MISTER_GAMEPAD" = "ON" ]; then
            SHOW_TIPS_MESSAGE_HOME="ON"
            FOOTER_MESSAGE_HOME="$HOME_NO_GAMEPAD_SHOW_MESSAGE"
            HOME_EXIT_COL2="$HOME_EXIT_COL2_TIPS"

            MESSAGE_GAMEPADS="ON"
            FOOTER_MESSAGE_GAMEPADS="$HOME_NO_GAMEPAD_SHOW_MESSAGE"
            GAMEPADS_RETURN_COL2="$GAMEPADS_RETURN_COL2_TIPS"
            return
        fi

        if [ "$COUNTER_GAMEPADS" -eq 0 ]; then
            SHOW_TIPS_MESSAGE_HOME="ON"
            FOOTER_MESSAGE_HOME="$GAMEPADS_REGISTER_SHOW_MESSAGE"
            HOME_GAMEPADS_COL2="$HOME_GAMEPADS_COL2_TIPS"
            GAMEPADS_REGISTER_COL2="$GAMEPADS_REGISTER_COL2_TIPS"

            MESSAGE_GAMEPADS="ON"
            FOOTER_MESSAGE_GAMEPADS="$GAMEPADS_REGISTER_SHOW_MESSAGE"
            GAMEPAD_EXIT_COL2="$GAMEPADS_RETURN_COL2_TIPS"
            return
        fi

        if [ "$COUNTER_CORES" -eq 0 ]; then
            SHOW_TIPS_MESSAGE_HOME="ON"
            FOOTER_MESSAGE_HOME="$HOME_ADD_CORE_SHOW_MESSAGE"
            HOME_ADD_COL2="$HOME_ADD_COL2_TIPS"
            return
        fi
    fi
}

### verifyTipsFlagsCore - Verify flags and variables and set tip text in CORE menu
verifyTipsFlagsCore() {
    SHOW_TIPS_MESSAGE_CORE="OFF"
    CORE_SAVE_COL2="$CORE_SAVE_COL2_DEFAULT"
    CORE_EDIT_LAYOUT_COL2="$CORE_EDIT_LAYOUT_COL2_DEFAULT"
    CORE_EDIT_GAMES_COL2="$CORE_EDIT_GAMES_COL2_DEFAULT"

    if [ "$FLAG_SHOW_TIPS" = "ON" ]; then
        if [ "$COUNTER_SLOTS" -eq 0 ]; then
            MESSAGE_SAVE_SLOT="ON"
            SHOW_TIPS_MESSAGE_CORE="ON"
            FOOTER_MESSAGE_CORE="$CORE_SAVE_SHOW_MESSAGE"
            CORE_SAVE_COL2="$CORE_SAVE_COL2_TIPS"
            return
        fi

        if [ "$FLAG_SHOW_TIPS_EDIT_LAYOUTS" = "ON" ] || [ "$FLAG_SHOW_TIPS_EDIT_GAMES" = "ON" ]; then
            if [ "$FLAG_SHOW_TIPS_EDIT_LAYOUTS" = "ON" ]; then
                SHOW_TIPS_MESSAGE_CORE="ON"
                MESSAGE_EDIT_LAYOUT="ON"
                FOOTER_MESSAGE_CORE="$CORE_LAYOUT_SHOW_MESSAGE"
                CORE_EDIT_LAYOUT_COL2="$CORE_EDIT_LAYOUT_COL2_TIPS"
                return
            fi

            if [ "$FLAG_SHOW_TIPS_EDIT_GAMES" = "ON" ]; then
                SHOW_TIPS_MESSAGE_CORE="ON"
                MESSAGE_EDIT_GAMES="ON"
                FOOTER_MESSAGE_CORE="$CORE_GAMES_SHOW_MESSAGE"
                CORE_EDIT_GAMES_COL2="$CORE_EDIT_GAMES_COL2_TIPS"
                return
            fi
        fi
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

### inputDialog - Open an input box in the dialog
inputDialog() {
    local button
    local input_args

    # ARGUMENTS:
    if [ -z "$1" ]; then
        button="$OK"
    else
        button="$1"
    fi

    formatMessage
    adjustMenuSize
    formatDialogMessage
    SIZE_LINES=$((SIZE_LINES + 2))

    input_args=(--ok-label "$button" --cancel-label "$CANCEL" --stdout --title "$TITLE_FORMATTED" --inputbox "$OUTPUT" $SIZE_LINES $SIZE_DIALOG)

    TMP_INPUT=$(dialog "${input_args[@]}")

    resetDialogMessage

    return "$STATUS_MESSAGE"
}

### sanitizeInputText - Replace in TMP_INPUT the characters that break the dialog commands
sanitizeInputText() {
    TMP_INPUT=$(printf '%s' "$TMP_INPUT" |
        sed 's/"/'\''/g; s/`/'\''/g; s/\\/\//g; s/\$/S/g' 2>>"$ERR_OUT")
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

### alertMiSTerNoMaps - Show message if MiSTer configs are missing: 'Joystick' or 'B/K remap'
alertMiSTerNoMaps() {
    LINES=$(($(wc -l <"${GCM_DAT}/ALERT_NO_MAPS.txt") + 5))
    dialog --title "$SLOGAN - $ATTENTION" --textbox "${GCM_DAT}/ALERT_NO_MAPS.txt" "$LINES" 72
}

### messageProcessingList - Display a message while processing the list
messageProcessingList() {
    local dir
    local sizetext_1
    local sizetext_2
    local sizedir
    local sizedialog

    # ARGUMENTS:
    dir="$1"

    sizetext_1=${#PROCESSING_DIR}
    sizetext_2=${#PROCESSING_WAIT}
    sizedir=${#dir}
    sizedialog=$((sizetext_1 + sizetext_2 + sizedir + 12))
    dialog --title "$INFORMATION" \
        --infobox "\n${PROCESSING_DIR} '${dir}'. ${PROCESSING_WAIT}..." 5 "$sizedialog"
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

### messageDeleteMaps - Display messages related to deleting joystick or remap definitions
messageDeleteMaps() {
    dialog --title "${SLOGAN} - ${ATTENTION}" --textbox "${GCM_DAT}/ALERT_DELETE_MAPS.txt" 25 61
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

### showMessageInformation - Display an information message (LN1,LN2,LN3,LN4)
showMessageInformation() {
    TITLE=("$INFORMATION")
    showDialogMessage
}

# === backup

### generateMenuBackup - Generate the menu from the backup files found on disk
generateMenuBackup() {
    local backups_found
    local line
    local i
    local output

    DIALOG_BACKUP=()
    BACKUPS=()

    while IFS= read -r line; do
        BACKUPS+=("$line")
    done < <(find "$MISTER_ROOT" -maxdepth 1 \( -name '*gcm.zip' -o -name '*gcm_full.zip' \) 2>>"$ERR_OUT")

    backups_found="${#BACKUPS[@]}"

    if [ "$backups_found" -eq 0 ]; then
        MESSAGE_LN1=("$NO_BACKUP_FILES")
        showMessageAttention

        STATE="MENU_BACKUP"
        return 1
    fi

    LINES_MENU=$((backups_found + 9))
    PARAM_2="$MENUS_WIDTH"
    PARAM_3=$((LINES_MENU - 7))
    adjustLinesMenuSize

    for ((i = 0; i < ${#BACKUPS[@]}; i++)); do
        output="${BACKUPS[$i]##*/}"
        DIALOG_BACKUP+=("$((i + 1))" "$((i + 1))) $output")
    done
}

### restoreBackupFiles - Restore backup files from a .zip archive
restoreBackupFiles() {
    local zip_file
    local backup_type
    local directory
    local bkp_dir
    local extraction_dir

    # ARGUMENTS:
    zip_file="$1"
    backup_type="$2"

    bkp_dir="${GCM_SDT}/Backup-GCM-MiSTer"
    mkdir -p "$bkp_dir" 2>>"$ERR_OUT"

    extraction_dir="${zip_file##*/}"
    extraction_dir="$bkp_dir/${extraction_dir%.zip}"

    if [ "$backup_type" = "FULL" ]; then
        extraction_dir="${extraction_dir//-gcm_full/}"
    else
        extraction_dir="${extraction_dir//-gcm/}"
    fi

    extraction_dir="${extraction_dir/Backup-MiSTer/Backup-GCM-MiSTer}"

    if [[ "$extraction_dir" != *Backup-GCM-MiSTer* ]]; then
        return 1
    fi

    rm -rf "$extraction_dir" 2>>"$ERR_OUT"

    if ! unzip "$zip_file" -d "$bkp_dir" >/dev/null 2>&1 || [ ! -d "$extraction_dir" ] || [ ! -d "$extraction_dir/configs" ]; then
        if [ -d "$bkp_dir" ] && [ "$bkp_dir" != "/" ]; then
            rm -rf "$bkp_dir" 2>>"$ERR_OUT"
        fi

        return 1
    fi

    for directory in "$GCM_CFG" "$GCM_DAT" "$GCM_GPD"; do
        if [ -d "$directory" ] && [ "$directory" != "/" ]; then
            rm -rf "$directory" 2>>"$ERR_OUT"
        fi
    done

    mv "$extraction_dir"/gamepads "$GCM_DIR"/ 2>>"$ERR_OUT"
    mv "$extraction_dir"/configs "$GCM_DIR"/ 2>>"$ERR_OUT"
    mv "$extraction_dir"/data "$GCM_DIR"/ 2>>"$ERR_OUT"

    if [ "$backup_type" = "FULL" ]; then
        mv "$extraction_dir"/*.map "$INPUT_MISTER"/ 2>>"$ERR_OUT"
    fi

    if [ -d "$bkp_dir" ] && [ "$bkp_dir" != "/" ]; then
        rm -rf "$bkp_dir" 2>>"$ERR_OUT"
    fi

    scriptInit

    MESSAGE_LN2=("$RESTORE_COMPLETED")
    showMessageActionDone

    return 0
}

# === CORES

### addExpertModeFolder - Add folder and its subfolders to the Expert Mode menu
addExpertModeFolder() {
    local dir
    local name
    local filtered_name
    local option
    local subdir
    local subname
    local subfiltered_name
    local suboption
    local folders_name
    local lines_name
    local window_name

    # ARGUMENTS:
    dir="$1"
    folders_name="$2"
    lines_name="$3"
    window_name="$4"

    local -n folders_ref="$folders_name"
    local -n lines_ref="$lines_name"
    local -n window_ref="$window_name"

    if [ ! -d "$dir" ]; then
        return
    fi

    name="${dir#"$MISTER_CORES_FOLDERS"/}"

    if [ "$name" = "_Computer/_X68000 Games" ]; then
        return
    fi

    filtered_name="${name#_}"

    if grep -Fqx "$filtered_name" "${GCM_CFG}/folders.cfg" 2>>"$ERR_OUT"; then
        option="on"
    else
        option="off"
    fi

    folders_ref+=("$filtered_name" "" "$option")
    ((lines_ref++))
    ((window_ref++))

    if [ "$name" = "_Arcade" ] || [ "$name" = "_#Insert-Coin" ]; then
        return
    fi

    for subdir in "$dir"/_*; do
        if [ -d "$subdir" ]; then
            subname="${subdir#"$MISTER_CORES_FOLDERS"/}"

            if [ "$subname" = "_Computer/_X68000 Games" ]; then
                continue
            fi

            subfiltered_name="${subname#_}"

            if grep -Fqx "$subfiltered_name" "${GCM_CFG}/folders.cfg" 2>>"$ERR_OUT"; then
                suboption="on"
            else
                suboption="off"
            fi

            folders_ref+=("$subfiltered_name" "" "$suboption")
            ((lines_ref++))
            ((window_ref++))
        fi
    done
}

### checkTypedCore - Check if the typed CORE exists and is not already added
checkTypedCore() {
    local item
    local check_cores
    local find_cores
    local dir
    local check
    local filename
    local filepath
    local core_name
    local suffix
    local check_mgl
    local setname

    check_cores=()

    if [ -d "$GAMEPAD_DIR"/"$CORE_CHOICE" ]; then
        MESSAGE_LN1=("$CHECK_CORE_ALREADY_EXISTS")
        showMessageAttention

        STATE="MENU_ADD_CORE"
        return 1
    fi

    while IFS= read -r item; do
        check_cores+=("${MISTER_CORES_FOLDERS}/_${item}")
    done <"${GCM_CFG}/folders.cfg"

    find_cores=0

    for dir in "${check_cores[@]}"; do
        check=""

        while IFS= read -r filepath; do
            filename="${filepath##*/}"

            if [ "$filename" = "$CORE_CHOICE.rbf" ]; then
                check="$filepath"
                break
            fi

            core_name="${filename%.rbf}"

            if [ "${core_name%_*}" = "$CORE_CHOICE" ]; then
                suffix="${core_name##*_}"

                case "$suffix" in
                '' | *[!0-9]*) ;;
                *)
                    check="$filepath"
                    break
                    ;;
                esac
            fi
        done <<EOF
$(find "$dir" -type f -iname "$CORE_CHOICE*.rbf" 2>>"$ERR_OUT")
EOF

        check_mgl=$(find "$dir" -type f -name "*.mgl" 2>>"$ERR_OUT" |
            while read -r filepath; do
                setname=$(sed -n 's/.*<setname>\(.*\)<\/setname>.*/\1/p' "$filepath" 2>>"$ERR_OUT")

                if [ "$setname" = "$CORE_CHOICE" ]; then
                    echo "$filepath" 2>>"$ERR_OUT"
                fi
            done)

        if [ -n "$check" ] || [ -n "$check_mgl" ]; then
            ((find_cores++))
        fi
    done

    if [ "$find_cores" -eq 0 ]; then
        MESSAGE_LN1=("$CHECK_CORE_NOT_FOUND" "$CORE_CHOICE")
        showMessageAttention

        return 1
    fi
}

### addCoreChoice - Add selected or entered CORE
addCoreChoice() {
    MESSAGE_LN1=("$ACTION: $ADD_CORE_CHOICE_ACTION")
    MESSAGE_LN2=("CORE: $CORE_CHOICE")
    MESSAGE_LN3=("$MESSAGE_CONFIRMATION")

    if ! yesNoDialog; then
        showMessageActionCanceled

        STATE="MENU_HOME"
        return
    fi

    if [ -d "${GAMEPAD_DIR}/${CORE_CHOICE}-stored" ]; then
        mv "${GAMEPAD_DIR}/${CORE_CHOICE}-stored" "${GAMEPAD_DIR}/${CORE_CHOICE}" 2>>"$ERR_OUT"

        MESSAGE_LN2=("$ADD_CORE_CHOICE_RESTORED" "$CORE_CHOICE")
    else
        mkdir "${GAMEPAD_DIR}/${CORE_CHOICE}" 2>>"$ERR_OUT"
        checkCoreConfig "$CORE_CHOICE"

        MESSAGE_LN2=("$ADD_CORE_CHOICE_CREATED" "$CORE_CHOICE")
    fi

    showMessageActionDone

    ((COUNTER_CORES++))
}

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

### checkCounterCores - Check COUNTER_CORES; if 0, return to the menuHome
checkCounterCores() {
    if [ "$COUNTER_CORES" -eq 0 ]; then
        STATE="MENU_HOME"
        return 1
    fi
}

### loadCoreConfigContents - Load CORE config contents and store variables in the script
loadCoreConfigContents() {
    CURRENT=$(readIniValue selected_SLOT "${CORE_DIR}/${CORE}.cfg")
    FLAG_SHOW_TIPS_EDIT_GAMES=$(readIniValue show_tips_edit_games "${CORE_DIR}/${CORE}.cfg")
    FLAG_SHOW_TIPS_EDIT_LAYOUTS=$(readIniValue show_tips_edit_layouts "${CORE_DIR}/${CORE}.cfg")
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

### replaceRenameEntry - Replace the CORE@@DISPLAY line in rename.cfg without sed ('&', '|' and '/' are kept as typed)
replaceRenameEntry() {
    local core
    local new_name
    local line
    local new_lines

    # ARGUMENTS:
    core="$1"
    new_name="$2"

    new_lines=()

    while IFS= read -r line || [ -n "$line" ]; do
        if [[ "$line" == "${core}@@"* ]]; then
            new_lines+=("${core}@@${new_name}")
        else
            new_lines+=("$line")
        fi
    done <"${GAMEPAD_DIR}/rename.cfg" 2>>"$ERR_OUT"

    printf '%s\n' "${new_lines[@]}" >"$TMP_SAFE" 2>>"$ERR_OUT"
    mv "$TMP_SAFE" "${GAMEPAD_DIR}/rename.cfg" 2>>"$ERR_OUT"
}

### renameCoreIfNeeded - If a rename exists in rename.cfg (CORE@@DISPLAY), return DISPLAY; otherwise return original CORE
renameCoreIfNeeded() {
    local line
    local result

    # ARGUMENTS:
    line="$1"

    result=""
    loadRenameEntries

    if [ -n "$line" ]; then
        result="${RENAME_ENTRIES[$line]}"
    fi

    if [ -n "$result" ]; then
        printf '%s\n' "$result"
    else
        printf '%s\n' "$line"
    fi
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

### checkOneSlot - Show message if one slot exists
checkOneSlot() {
    if [ "$COUNTER_SLOTS" -eq 1 ]; then
        MESSAGE_LN1=("$ONLY_ONE_1")
        MESSAGE_LN2=("$ONLY_ONE_2")
        showMessageInformation

        return 1
    fi
}

### relocateSlot - Relocate SLOT from source to target
relocateSlot() {
    local source_slot
    local target_slot

    # ARGUMENTS:
    source_slot="$1"
    target_slot="$2"

    mv "${CORE_DIR}/SLOT_${source_slot}" "${CORE_DIR}/SLOT_${target_slot}" 2>>"$ERR_OUT"
}

### reorganizeSlotsOrder - Reorganize the order of SLOTS after a move or delete
reorganizeSlotsOrder() {
    local first_slot_rso
    local condition_rso
    local inc_rso
    local i

    # ARGUMENTS:
    first_slot_rso="$1"
    condition_rso="$2"
    inc_rso="$3"

    for ((i = first_slot_rso; condition_rso; i += inc_rso)); do
        mv "${CORE_DIR}/SLOT_$((i + inc_rso))" "${CORE_DIR}/SLOT_${i}" 2>>"$ERR_OUT"
    done
}

### createNewSlot - Create new SLOT from MiSTer .map; create empty GAMES and LAYOUTS files/lists
createNewSlot() {
    local new_slot
    local map_type
    local map_file

    # ARGUMENTS:
    new_slot="$1"

    if [ ! -d "${CORE_DIR}/SLOT_${new_slot}" ]; then
        mkdir "${CORE_DIR}/SLOT_${new_slot}" 2>>"$ERR_OUT"
    fi

    for map_type in v4 v3 v1 jk; do
        case "_${TYPE}_" in
        *"_${map_type}_"*)
            case "$map_type" in
            v4) map_file="${CORE}_input_${ID}_v4.map" ;;
            v3) map_file="${CORE}_input_${ID}_v3.map" ;;
            v1) map_file="${CORE}_advanced_input_${ID}_v1.map" ;;
            jk) map_file="${CORE}_input_${ID}_jk.map" ;;
            esac

            cp "${INPUT_MISTER}/${map_file}" \
                "${CORE_DIR}/SLOT_${new_slot}" 2>>"$ERR_OUT"
            ;;
        esac
    done

    touch "${CORE_DIR}/SLOT_${new_slot}/GAMES.cfg" 2>>"$ERR_OUT"
    touch "${CORE_DIR}/SLOT_${new_slot}/LAYOUT.cfg" 2>>"$ERR_OUT"
}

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

### updateCurrentSlot - Update CURRENT and selected_SLOT when CURRENT changes
updateCurrentSlot() {
    local new_current="$1"

    if [ "$CURRENT" != "$new_current" ]; then
        setIniValue "${CORE_DIR}/${CORE}.cfg" selected_SLOT "$new_current"

        CURRENT="$new_current"
    fi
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

### countSlots - Count slots and fix structure if errors are found
countSlots() {
    local show_error_message
    local i
    local slot_number
    local slot_test
    local new_slot

    # ARGUMENTS:
    show_error_message="$1"

    if [ "$FLAG_COUNTER_SLOTS" = "OFF" ]; then
        return
    fi

    countSlotFolders

    for ((i = 1; i <= COUNTER_SLOTS; i++)); do
        if [[ ! -d "${CORE_DIR}/SLOT_${i}" ]] ||
            [[ ! -f "${CORE_DIR}/SLOT_${i}/LAYOUT.cfg" ]] ||
            [[ ! -f "${CORE_DIR}/SLOT_${i}/GAMES.cfg" ]] ||
            ! hasMapFile "${CORE_DIR}/SLOT_${i}"; then

            if [ "$show_error_message" != "NO_ERROR_MESSAGE" ]; then
                MESSAGE_LN1=("$CORE_STRUCTURE_ERROR_1")
                MESSAGE_LN2=("$CORE_STRUCTURE_ERROR_2")
                showMessageAttention
            fi

            slot_number=1

            find "$CORE_DIR" -type d -name "SLOT_*" | sort -V |
                while IFS= read -r slot_test; do
                    if [[ ! -f "${slot_test}/LAYOUT.cfg" ]] ||
                        [[ ! -f "${slot_test}/GAMES.cfg" ]] ||
                        ! hasMapFile "$slot_test"; then

                        rm -rf "$slot_test" 2>>"$ERR_OUT"
                        continue
                    fi

                    new_slot="${CORE_DIR}/SLOT_${slot_number}"

                    if [[ "$slot_test" != "$new_slot" ]]; then
                        mv "$slot_test" "$new_slot"
                    fi

                    ((slot_number++))
                done

            countSlotFolders

            break
        fi
    done

    FLAG_COUNTER_SLOTS="OFF"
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

# === language

### deleteLanguageAndMenuFiles - Delete language and menu files to switch to another language
deleteLanguageAndMenuFiles() {
    local language_file
    local menu_file

    for language_file in ALERT_DELETE_MAPS ALERT_NO_MAPS HELP LANGUAGE MiSTer_Kun_message \
        MiSTer_Kun_message_in_use NO_GAMEPAD; do
        if [ -f "${GCM_DAT}/${language_file}.txt" ]; then
            rm -f "${GCM_DAT}/${language_file}.txt" 2>>"$ERR_OUT"
        fi

        if [ -f "${GCM_DAT}/lang_files/${language_file}.txt" ]; then
            rm -f "${GCM_DAT}/lang_files//${language_file}.txt" 2>>"$ERR_OUT"
        fi
    done

    for menu_file in MENUS_COL1 MENUS_COL2 MENUS_ONLY_COL1; do
        if [ -f "${GCM_DAT}/${menu_file}.txt" ]; then
            rm -f "${GCM_DAT}/${menu_file}.txt" 2>>"$ERR_OUT"
        fi
    done
}

### updateLanguageFirstRun - Update language text strings on First-run
updateLanguageFirstRun() {
    messageWait "$RENDERING_LANGUAGE"
    deleteLanguageAndMenuFiles
    loadLanguageSettings
    generateLanguageFile
    loadLanguageFile
    formatMenuMessages
}

### generateFilesFirstRun - Generate other language files on First-run
generateFilesFirstRun() {
    generateHelpFile
    generateAlertFiles
    generateGCMiSTerKun
    updateNoGamepadMessage
}

## updateLanguage - Update the language text strings
updateLanguage() {
    messageWait "$RENDERING_LANGUAGE"
    deleteLanguageAndMenuFiles
    loadLanguageSettings
    generateLanguageFile
    loadLanguageFile
    formatMenuMessages
    generateHelpFile
    generateAlertFiles
    generateGCMiSTerKun
    updateNoGamepadMessage
}

### applyLanguageOptions - Apply language options for case and accents
applyLanguageOptions() {
    messageWait "$RENDERING_LANGUAGE"
    loadLanguageSettings
    changeLanguageFromOptions
}

### restoreLanguageOptions - Save the original texts and apply case and accents again after the language files are rebuilt
restoreLanguageOptions() {
    local current_case
    local current_accents
    local language_file

    if [ "$FLAG_LANGUAGE_REBUILT" != "ON" ] || [ "$FIRST_RUN" = "ON" ]; then
        return
    fi

    FLAG_LANGUAGE_REBUILT="OFF"

    current_case="$CASE"
    current_accents="$MENU_ACCENTS"
    CASE="NORMAL"
    MENU_ACCENTS="ON"

    for language_file in HELP NO_GAMEPAD ALERT_NO_MAPS ALERT_DELETE_MAPS; do
        rm -f "${GCM_DAT}/${language_file}.txt" 2>>"$ERR_OUT"
    done

    generateHelpFile
    generateAlertFiles

    CASE="$current_case"
    MENU_ACCENTS="$current_accents"

    cp "${GCM_DAT}"/*.txt "${GCM_DAT}"/lang_files/ 2>>"$ERR_OUT"

    if [ "$CASE" = "UPPERCASE" ] ||
        { [ "$LANGUAGE" != "en" ] && [ "$MENU_ACCENTS" = "OFF" ]; }; then

        applyLanguageOptions
        formatMenuMessages
    fi
}

### changeLanguageFromOptions - Change case and accents according to options
changeLanguageFromOptions() {
    local language_file

    for language_file in ALERT_DELETE_MAPS ALERT_NO_MAPS HELP LANGUAGE MiSTer_Kun_message MiSTer_Kun_message_in_use \
        NO_GAMEPAD MENUS_COL2 MENUS_ONLY_COL1; do
        if [ -f "${GCM_DAT}/${language_file}.txt" ]; then
            rm -f "${GCM_DAT}/${language_file}.txt" 2>>"$ERR_OUT"
        fi

        cp "${GCM_DAT}/lang_files/${language_file}.txt" "${GCM_DAT}/${language_file}.txt" 2>>"$ERR_OUT"
        generateTextFromOption "${GCM_DAT}/${language_file}.txt"
    done

    source "${GCM_DAT}/LANGUAGE.txt"
    source "${GCM_DAT}/MENUS_COL1.txt"
    source "${GCM_DAT}/MENUS_COL2.txt"
    source "${GCM_DAT}/MENUS_ONLY_COL1.txt"
}

### removeAccentsFromFile - Replace accented characters in a text file
removeAccentsFromFile() {
    local file
    local sed_commands
    local accents
    local replacements
    local i

    # ARGUMENTS:
    file="$1"

    sed_commands=""

    accents=(
        "á" "à" "ã" "â" "ä" "Á" "À" "Ã" "Â" "Ä"
        "é" "è" "ê" "ë" "É" "È" "Ê" "Ë"
        "í" "ì" "î" "ï" "Í" "Ì" "Î" "Ï"
        "ó" "ò" "õ" "ô" "ö" "Ó" "Ò" "Õ" "Ô" "Ö"
        "ú" "ù" "û" "ü" "Ú" "Ù" "Û" "Ü"
        "ç" "Ç" "ñ" "Ñ"
    )

    replacements=(
        "a" "a" "a" "a" "a" "A" "A" "A" "A" "A"
        "e" "e" "e" "e" "E" "E" "E" "E"
        "i" "i" "i" "i" "I" "I" "I" "I"
        "o" "o" "o" "o" "o" "O" "O" "O" "O" "O"
        "u" "u" "u" "u" "U" "U" "U" "U"
        "c" "C" "n" "N"
    )

    for ((i = 0; i < ${#accents[@]}; i++)); do
        sed_commands="${sed_commands};s#${accents[i]}#${replacements[i]}#g"
    done

    sed -i "$sed_commands" "$file" 2>>"$ERR_OUT"
}

### convertTextToUpperCase - Convert text to uppercase
convertTextToUpperCase() {
    local file
    local sed_commands
    local lower_chars
    local upper_chars
    local exceptions_from
    local exceptions_to
    local i

    # ARGUMENTS:
    file="$1"

    sed_commands=""

    lower_chars=(
        "á" "à" "ã" "â" "ä" "é" "è" "ê" "ë"
        "í" "ì" "î" "ï" "ó" "ò" "õ" "ô" "ö"
        "ú" "ù" "û" "ü" "ç" "ñ"
    )

    upper_chars=(
        "Á" "À" "Ã" "Â" "Ä" "É" "È" "Ê" "Ë"
        "Í" "Ì" "Î" "Ï" "Ó" "Ò" "Õ" "Ô" "Ö"
        "Ú" "Ù" "Û" "Ü" "Ç" "Ñ"
    )

    exceptions_from=(
        "SCRIPTS/GCM"
        "BACKUP-GCM-MISTER"
        "MISTER"
        "'INPUTS'"
        "%S"
        "'FULL'"
        "\.MAP"
        "NAMES.TXT"
        "\"DEFINE 'CORENAME' BUTTONS\""
        "\"DEFINE 'NOMEDOCORE' BUTTONS"
        "\"BUTTON/KEY REMAP\""
        "'DEFINE BUTTONS'"
        "'BUTTON/KEY REMAP'"
    )

    exceptions_to=(
        "Scripts/gcm"
        "Backup-GCM-MiSTer"
        "MiSTer"
        "'inputs'"
        "%s"
        "'full'"
        ".map"
        "names.txt"
        "\"Define 'CORENAME' buttons\""
        "\"Define 'NOMEDOCORE' buttons"
        "\"Button/Key remap\""
        "'Define Buttons'"
        "'Button/Key Remap'"
    )

    for ((i = 0; i < ${#lower_chars[@]}; i++)); do
        sed_commands="${sed_commands};s#${lower_chars[i]}#${upper_chars[i]}#g"
    done

    sed_commands="${sed_commands};y/abcdefghijklmnopqrstuvwxyz/ABCDEFGHIJKLMNOPQRSTUVWXYZ/"

    for ((i = 0; i < ${#exceptions_from[@]}; i++)); do
        sed_commands="${sed_commands};s#${exceptions_from[i]}#${exceptions_to[i]}#g"
    done

    sed -i "$sed_commands" "$file" 2>>"$ERR_OUT"
}

### restoreHelpStrings - Restore HELP strings to their original format
restoreHelpStrings() {
    local file
    local sed_commands
    local restore_from
    local restore_to
    local i

    # ARGUMENTS:
    file="$1"

    sed_commands=""

    restore_from=(
        "'/MEDIA/FAT/CONFIG/INPUTS'"
        "'SMB://IP/SDCARD/CONFIG/INPUTS'"
        "'SMB://IP/SDCARD/SCRIPTS'"
        "'Scripts/gcm/DATA/HELP_EN.TXT'"
        "'Scripts/gcm/DATA/HELP_PT.TXT'"
        "'Scripts/gcm/DATA/HELP_ES.TXT'"
        "'SCRIPTS/GCM'"
        "'INPUTS'"
        "Scripts/gcm/GAMEPADS/1234_abcd/MSX"
        "Scripts/gcm/GAMEPADS/1234_abcd/Intellivision"
        "Scripts/gcm/GAMEPADS/1234_abcd/Apple-II"
        "SCRIPTS/GCM"
        "/MEDIA/FAT"
        "INPUT_1234_ABCD_V4\.map"
        "CORE_INPUT_ID_JK\.map"
        "CORE_ADVANCED_INPUT_ID_V1\.map"
        "ZX81_INPUT_1234_ABCD_JK\.map"
        "ZX81_ADVANCED_INPUT_1234_ABCD_V1\.map"
        "CORE_INPUT_ID_V4\.map"
        "MSX_INPUT_1234_ABCD_V4\.map"
        "MSX_INPUT_1234_ABCD_JK\.map"
        "MSX_ADVANCED_INPUT_1234_ABCD_V1\.map"
        "INTELLIVISION_INPUT_1234_ABCD_V4\.map"
        "INPUT     - FILE PREFIX"
        "INPUT     - PREFIXO DO ARQUIVO"
        "'DEFINE JOYSTICK BUTTONS'"
        "'DEFINE CORENAME BUTTONS'"
        "'DEFINE INTELLIVISION BUTTONS'"
        "'DEFINE INTELLIVISION"
        "JOYSTICK BUTTONS'"
        "'DEFINE"
        "BUTTONS'"
        "GCM_FULL."
        "GCM.ZIP"
        "-GCM."
        "'GCM'"
        "'FULL'"
        "INTELLIVISION"
        "APPLE-II"
        "ATLANTIS"
        "BUMP'N'JUMP"
        "BURGERTIME"
        "TRON"
        "LODE RUNNER"
        "KARATEKA"
        "1234_ABCD"
        "ADVANCED_INPUT"
        "'CONFIGS'"
        "'DATA'"
        "'FONTS'"
        "'TMP'"
        "'GAMEPADS'"
        "JK"
        "V1"
        "V4"
        "V3"
        "\.ZIP"
        "GAMEPAD_CONFIG_MANAGER\.SH"
        "GAMEPAD_CONFIG_LOADER\.SH"
        "SCRIPTS"
    )

    restore_to=(
        "'/media/fat/config/inputs'"
        "'smb://IP/sdcard/config/inputs'"
        "'smb://IP/sdcard/Scripts'"
        "'Scripts/gcm/data/HELP_en.txt'"
        "'Scripts/gcm/data/HELP_pt.txt'"
        "'Scripts/gcm/data/HELP_es.txt'"
        "'Scripts/gcm'"
        "'inputs'"
        "Scripts/gcm/gamepads/1234_abcd/MSX"
        "Scripts/gcm/gamepads/1234_abcd/Intellivision"
        "Scripts/gcm/gamepads/1234_abcd/Apple-II"
        "Scripts/gcm"
        "/media/fat"
        "input_1234_abcd_v4.map"
        "CORE_input_ID_jk.map"
        "CORE_advanced_input_ID_v1.map"
        "ZX81_input_1234_abcd_jk.map"
        "ZX81_advanced_input_1234_abcd_v1.map"
        "CORE_input_ID_v4.map"
        "MSX_input_1234_abcd_v4.map"
        "MSX_input_1234_abcd_jk.map"
        "MSX_advanced_input_1234_abcd_v1.map"
        "Intellivision_input_1234_abcd_v4.map"
        "input     - FILE PREFIX"
        "input     - PREFIXO DO ARQUIVO"
        "'Define joystick buttons'"
        "'Define CoreName buttons'"
        "'Define Intellivision buttons'"
        "'Define Intellivision"
        "joystick buttons'"
        "'Define"
        "buttons'"
        "gcm_full."
        "gcm.zip"
        "-gcm."
        "'gcm'"
        "'full'"
        "Intellivision"
        "Apple-II"
        "Atlantis"
        "Bump'n'Jump"
        "Burgertime"
        "Tron"
        "Lode Runner"
        "Karateka"
        "1234_abcd"
        "advanced_input"
        "'configs'"
        "'data'"
        "'fonts'"
        "'tmp'"
        "'gamepads'"
        "jk"
        "v1"
        "v4"
        "v3"
        ".zip"
        "gamepad_config_manager.sh"
        "gamepad_config_loader.sh"
        "Scripts"
    )

    for ((i = 0; i < ${#restore_from[@]}; i++)); do
        sed_commands="${sed_commands};s#${restore_from[i]}#${restore_to[i]}#g"
    done

    sed -i "$sed_commands" "$file" 2>>"$ERR_OUT"
}

# === font

### confirmFontSize - Confirm the selected font size
confirmFontSize() {
    local font_size_change

    # ARGUMENTS:
    font_size_change="$1"

    MESSAGE_LN1=("$FONT_SIZE_CONFIRMATION_1")
    MESSAGE_LN2=("$FONT_SIZE_CONFIRMATION_2")

    if ! yesNoDialog; then
        setFontSize "$FONT_SIZE"

        MESSAGE_LN1=("$FONT_SIZE_CANCELED_1")

        if [ "$font_size_change" != "SMALL" ]; then
            MESSAGE_LN2=("$FONT_SIZE_CANCELED_2")
        fi

        showMessageAttention
    else
        setIniValue "$GCM_INI" font_size "$font_size_change"
        FONT_SIZE="$font_size_change"
    fi
}

### testFontSizeScreen - Open a test window with the maximum GCM screen size
testFontSizeScreen() {
    clear

    local option
    local selected_message

    # ARGUMENTS:
    option="$1"

    if [ "$option" = "IN_USE" ]; then
        selected_message="MiSTer_Kun_message_in_use"
    else
        selected_message="MiSTer_Kun_message"
    fi

    cat "${GCM_DAT}/${selected_message}.txt" "${GCM_DAT}/MiSTer_Kun_logo.txt" >"$TMP_FILE" 2>>"$ERR_OUT"

    dialog --exit-label "$EXIT" --title "$FONT_SIZE_TEST_SCREEN" \
        --textbox "${TMP_FILE}" 28 78

    rm -f "$TMP_FILE" 2>>"$ERR_OUT"
}

# === color theme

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

### applySelectedColorTheme - Apply selected color theme
applySelectedColorTheme() {
    local color_selected
    local color_initializing

    # ARGUMENTS:
    color_selected="$1"
    color_initializing="$2"

    # RESET MAIN ARGUMENTS:
    STATE_ARG_1=""

    if [ "$THEME_COLOR" != "$color_selected" ]; then
        messageWait "$PROCESSING_DIALOG"

        setIniValue "$GCM_INI" dialogrc_theme_color "$color_selected"
        THEME_COLOR="$color_selected"
        setIniValue "$GCM_INI" initializing_gcm_color "$color_initializing"
        rm -f "${GCM_CFG}/dialogrc" 2>>"$ERR_OUT"
        generateDialogSettings
    fi
}

### applySelectedColorStyle - Apply selected color style
applySelectedColorStyle() {
    local selected_color_style

    # ARGUMENTS:
    selected_color_style="$1"

    if [ "$SELECTOR_COLOR" != "$selected_color_style" ]; then
        messageWait "$PROCESSING_DIALOG"

        setIniValue "$GCM_INI" dialogrc_selector_color "$selected_color_style"
        SELECTOR_COLOR="$selected_color_style"
        rm -f "${GCM_CFG}/dialogrc" 2>>"$ERR_OUT"
        generateDialogSettings
    fi
}

# === exit

### cleanRamTmp - Remove the temporary directory kept in RAM
cleanRamTmp() {
    if [ "$GCM_TMP" != "$GCM_SDT" ] && [ -n "$GCM_TMP" ] && [ "$GCM_TMP" != "/" ] && [ -d "$GCM_TMP" ]; then
        rm -rf "$GCM_TMP" 2>>"$ERR_OUT"
    fi
}

### exitScript - End the script
exitScript() {
    if [ "$1" != "NO_GAMEPAD" ]; then
        EXIT_MESSAGE_LN1="$EXIT_QUESTION"
    else
        EXIT_MESSAGE_LN1="$EXIT_GAMEPAD_CONFIGURE"
    fi

    # RESET MAIN ARGUMENTS:
    STATE_ARG_1=""

    MESSAGE_LN1=("$EXIT_MESSAGE_LN1")

    if ! yesNoDialog; then
        STATE="MENU_HOME"
        return
    fi

    if [ -f "${GCM_TMP}/cores_list" ]; then
        rm "${GCM_TMP}/cores_list"
    fi

    cleanRamTmp

    if [ "$CURRENT_FONT" != "$SMALL_FONT" ] || [ "$FONT_SIZE" = "LARGE" ] || [ "$FONT_SIZE" = "EXTRA_LARGE" ]; then
        setfont "$CURRENT_FONT" 2>>"$ERR_OUT"
    fi

    setIniValue "$GCM_INI" gcm_state "STOP"

    clear
    echo "finished... script gamepad_config_manager.sh v1.0 26.12.31" 2>>"$ERR_OUT"

    exit 0
}

# ======================================= #
# === LAUNCH_MAIN_APPLICATION - Start GCM #
# ======================================= #

STATE="SCRIPT_INIT"
MAIN

# === END OF SCRIPT
