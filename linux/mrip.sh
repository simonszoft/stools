#!/bin/bash

# Simon's tools for System administrators (https://github.com/simonszoft/stools)
# Most resource-intensive processes / Leginkább erőforrást fogyasztó folyamatok 

# ------------------------------------------------------------------------------
# Help / Súgó
# ------------------------------------------------------------------------------
if [ "$1" = "--help" ]; then
    echo "Usage: $0 [number_of_processes] [order by]"
    echo "  number_of_processes : Number of processes to display / Megjelenítendő folyamatok száma"
    echo "  order by            : Order by which resource to sort (both/cpu/mem) / Melyik erőforrás szerint rendezze (both/cpu/mem)"
    exit 0
fi

# ------------------------------------------------------------------------------
# Configuration / Konfiguráció:
# ------------------------------------------------------------------------------
# Number of processes to display / Megjelenítendő folyamatok száma
if [ -n "$1" ]; then
    NUM_PROCESSES="$1"
else
    NUM_PROCESSES=10
fi

# Order by which resource to sort (both/cpu/mem) / Melyik erőforrás szerint rendezze (both/cpu/mem)
if [ -n "$2" ]; then
    ORDER_BY="$2"
else
    ORDER_BY="both"
fi

# ------------------------------------------------------------------------------
# Script execution / Szkript végrehajtása:
# ------------------------------------------------------------------------------

PS_FORMAT="pid,ppid,%cpu,%mem,rss,args"

# Process snapshot, own ps process excluded / Folyamatlista pillanatkép, a saját ps folyamat nélkül
PS_ROWS=$(self=$BASHPID; ps -eo "$PS_FORMAT" --no-headers | awk -v self="$self" '$2 != self')

# Current CPU % from top's second sample (1 s), ps %CPU is only a lifetime average / Aktuális CPU % a top második mintájából (1 s), a ps %CPU csak élettartam-átlag
CPU_NOW=$(LC_ALL=C top -b -n 2 -d 1 -w 512 | awk '/^ *PID /{blk++; next} blk == 2 && NF >= 12 {print $1, $9}')

# Replace %CPU with the current value, then select top N by CPU and top N by memory / %CPU cseréje az aktuális értékre, majd top N CPU és top N memória kiválasztása
# RSS is in KiB; shown as MB or GB / Az RSS KiB-ban érkezik, MB-ban vagy GB-ban jelenik meg
MERGED=$(awk '
    # First input (CPU_NOW): remember the current CPU % per PID / Első bemenet (CPU_NOW): az aktuális CPU % PID-enként
    NR == FNR { cpu[$1] = $2; next }
    # Second input (PS_ROWS): rebuild the line with args joined back into one field / Második bemenet (PS_ROWS): a parancssor újra egy mezőbe fűzése
    {
        args = ""
        for (i = 6; i <= NF; i++) args = args (i > 6 ? " " : "") $i
        # Use the current CPU % if top reported this PID, otherwise 0 / Aktuális CPU %, ha a top jelentette ezt a PID-et, egyébként 0
        c = ($1 in cpu) ? cpu[$1] : 0
        print $1, $2, c, $4, $5, args
    }
' <(echo "$CPU_NOW") <(echo "$PS_ROWS"))

{
    if [ "$ORDER_BY" = "both" ] || [ "$ORDER_BY" = "cpu" ]; then
        echo "$MERGED" | sort -k3,3gr | head -n "$NUM_PROCESSES"
    fi
    if [ "$ORDER_BY" = "both" ] || [ "$ORDER_BY" = "mem" ]; then
        echo "$MERGED" | sort -k4,4gr | head -n "$NUM_PROCESSES"
    fi
} | awk -v num="$NUM_PROCESSES" '
 # Helper: repeat string s k times (used for the separator lines) / Segédfüggvény: s karakterlánc k-szori ismétlése (elválasztó sorokhoz)
function rep(s, k,    out, i) { out = ""; for (i = 0; i < k; i++) out = out s; return out }
# Helper: print one table row from array a, row index "row" (0 = header), padded to column widths w[] / Segédfüggvény: egy táblázatsor kiírása a(row) alapján, a w[] oszlopszélességekre igazítva
function pr(a, row,    s, c) {
    s = "|"
    for (c = 1; c <= 6; c++) s = s sprintf(" %-" w[c] "s |", a[row, c])
    print s
}
BEGIN {
    # Header row is stored at index 0 / A fejléc a 0. indexbe kerül
    r[0, 1] = "PID"; r[0, 2] = "PPID"; r[0, 3] = "%CPU"; r[0, 4] = "%MEM"; r[0, 5] = "MEMORY"; r[0, 6] = "CMD"
    # Column width starts at header length / Oszlopszélesség kezdetben a fejléc hossza
    for (c = 1; c <= 6; c++) w[c] = length(r[0, c])
    n = 0
}
# Skip a PID already printed (CPU and memory lists can overlap) / Már kiírt PID kihagyása (a CPU- és memórialista átfedhet)
!seen[$1]++ {
    # Rebuild the command from field 6 onward / A parancs összeállítása a 6. mezőtől
    cmd = ""
    for (i = 6; i <= NF; i++) cmd = cmd (i > 6 ? " " : "") $i
    # Cut the command to 50 characters / A parancs 50 karakterre vágása
    if (length(cmd) > 50) cmd = substr(cmd, 1, 50)
    # RSS is in KiB: use GB from 1 GiB (1048576 KiB), otherwise MB / RSS KiB-ban: 1 GiB (1048576 KiB) felett GB, különben MB
    if ($5 >= 1048576) mem = sprintf("%.1f GB", $5 / 1048576)
    else mem = sprintf("%.1f MB", $5 / 1024)
    n++
    r[n, 1] = $1; r[n, 2] = $2; r[n, 3] = $3; r[n, 4] = $4; r[n, 5] = mem; r[n, 6] = cmd
    # Widen columns to fit the longest value / Oszlopok szélesítése a leghosszabb értékhez
    for (c = 1; c <= 6; c++) if (length(r[n, c]) > w[c]) w[c] = length(r[n, c])
}
END {
    # Build the "+----+" separator line from the final column widths / Az elválasztó sor ("+----+") összeállítása a végső szélességekből
    sep = "+"
    for (c = 1; c <= 6; c++) sep = sep rep("-", w[c] + 2) "+"
    # Title row spans the full table width, inside the frame / A címsor a teljes táblázat szélességében, a keretben van
    inner = length(sep) - 2
    title = "Most resource-intensive processes [" num "]"
    print "+" rep("-", inner) "+"
    print sprintf("| %-" (inner - 2) "s |", title)
    print sep
    pr(r, 0)
    print sep
    for (i = 1; i <= n; i++) pr(r, i)
    print sep
}
'

