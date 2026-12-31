#!/bin/bash

# Simon's tools for System administrators (https://github.com/simonszoft/stools)
# PHP session cleanup script / PHP munkamenet tisztító szkript
# Deletes old PHP session files from the default session directory / Régi PHP munkamenet fájlok törlése az alapértelmezett könyvtárból

# ------------------------------------------------------------------------------
# Parameter processing / Paraméterek feldolgozása
# ------------------------------------------------------------------------------
# Here you can add code to process command-line parameters if needed / Itt adhatsz hozzá kódot a parancssori paraméterek feldolgozásához, ha szükséges
if [ "$1" = "--help" ]; then
    # First param command, second param directory, third param number of days, fourth param verbose flag (optional), fifth param log file (optional) / Első paraméter parancs, második paraméter könyvtár, harmadik paraméter napok száma, negyedik paraméter verbose jelző (opcionális), ötödik paraméter naplófájl (opcionális)
    echo "Usage: $0 [command] [directory] [days] [verbose] [log_file]"
    echo "  command   : Command to execute (commands: delete, list) / Végrehajtandó parancs (parancsok: delete, list)"   
    echo "  directory : Directory containing PHP session files / A PHP munkamenet fájlokat tartalmazó könyvtár"
    echo "  days      : Number of days after which session files are considered old / Hány nap után tekintjük a munkamenet fájlokat réginek"
    echo "  verbose   : Enable verbose output (true/false) / Verbose kimenet engedélyezése (true/false)"
    echo "  log_file  : Log file to record deleted sessions / Naplófájl a törölt munkamenetekhez"
    echo "Example: $0 delete /var/www/*/tmp 2"
    exit 0
fi


# ------------------------------------------------------------------------------
# Configuration / Konfiguráció:
# ------------------------------------------------------------------------------

# Command to execute (delete or list) / Végrehajtandó parancs (delete vagy list)
if [ -n "$1" ]; then
    COMMAND="$1"
else
    COMMAND="delete"
fi

# Directory containing PHP session files /  Könyvtár(ak), ahol a PHP munkamenet fájlok találhatók
if [ -n "$2" ]; then
    SESSION_DIR="$2"
else
    SESSION_DIR="/var/www/*/tmp"
fi


# Number of days after which session files are considered old / Hány nap után tekintjük a munkamenet fájlokat réginek
if [ -n "$3" ]; then
    DAYS="$3"
else
    DAYS=2
fi

# CLI output / Parancssori kimenet 
if [ -n "$4" ]; then
    VERBOSE="$4"
else
    VERBOSE=true
fi

# Log file to record deleted sessions / Naplófájl a törölt munkamenetekhez
if [ -n "$5" ]; then
    LOG_FILE="$5"
else
    LOG_FILE="del_php_sessions.log"
fi

# ------------------------------------------------------------------------------
# Script execution / Szkript végrehajtása:
# ------------------------------------------------------------------------------

# Start time / Kezdési idő
START_TIME=$(date +"%Y-%m-%d %H:%M:%S")

# Print start time to CLI if verbose / Kiírjuk a kezdési időt a parancssorba, ha verbose mód van
if [ "$VERBOSE" = true ]; then
    echo "PHP session cleanup script started"
    echo "Cleaning sessions in directory: $SESSION_DIR"
    echo "Deleting sessions older than $DAYS days"    
    echo "Script started at $START_TIME"
    if [ -n "$LOG_FILE" ]; then
        echo "Log file: $LOG_FILE"
    fi
fi

# Log start time to the log file if specified / Ha meg van adva, írjuk ki a kezdési időt a naplófájlba
if [ -n "$LOG_FILE" ]; then
    echo "Script started at $START_TIME" >> "$LOG_FILE"
    echo "Cleaning sessions in directory: $SESSION_DIR" >> "$LOG_FILE"
    echo "Deleting sessions older than $DAYS days" >> "$LOG_FILE"
fi    


# Find and delete old session files (older than $DAYS days) / Régi munkamenet fájlok keresése és törlése ($DAYS napnál régebbiek)
# SESSION_DIR is intentionally unquoted so the glob expands to each matching directory / SESSION_DIR szándékosan nincs idézőjelben, hogy a glob minden könyvtárra kibontódjon
for dir in $SESSION_DIR; do
    [ -d "$dir" ] || continue

    mapfile -d '' files < <(find "$dir" -type f -name 'sess_*' -mtime +$DAYS -print0)

    # Print directory and the number of old session files found / A régi könyvtárban található munkamenet fájlok számának kiírása
    if [ "$VERBOSE" = true ]; then
        echo "Directory: $dir - files found: ${#files[@]}"        
    fi

    # Log the number of old session files found to the log file if specified / Ha meg van adva, írjuk ki a régi munkamenet fájlok számát a naplófájlba
    if [ -n "$LOG_FILE" ]; then
        echo "Directory: $dir - files found: ${#files[@]}" >> "$LOG_FILE"
    fi

    # if command=delete / ha a parancs törlés
    if [ "$COMMAND" = "delete" ]; then
    # Delete each old session file / Minden régi munkamenet fájl törlése
    for file in "${files[@]}"; do        
        rm -f -- "$file"
    done
    fi

done

# End time / Befejezési idő
END_TIME=$(date +"%Y-%m-%d %H:%M:%S")

# Print end time to CLI if verbose / Kiírjuk a befejezési időt a parancssorba, ha verbose mód van
if [ "$VERBOSE" = true ]; then
    echo "Script ended at $END_TIME"
fi

# Log end time to the log file if specified / Ha meg van adva, írjuk ki a befejezési időt a naplófájlba
if [ -n "$LOG_FILE" ]; then
    echo "Script ended at $END_TIME" >> "$LOG_FILE"
fi  