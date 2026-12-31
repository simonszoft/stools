# del_php_sessions.sh
### Simon's tools for System administrators (https://github.com/simonszoft/stools)

_PHP munkamenet-fájlok takarítása régi fájlok törlésével / Cleanup of old PHP session files_

## Leírás / Description

A szkript a megadott könyvtárakban (alapértelmezés: `/var/www/*/tmp`) megkeresi a `sess_*` nevű PHP munkamenet-fájlokat, amelyek módosítása a megadott napnál régebbi, és könyvtáranként megszámolja őket. A `command` paraméter (alapértelmezés: `delete`) dönti el, hogy a talált fájlok törlődnek-e.

The script searches the given directories (default: `/var/www/*/tmp`) for PHP session files named `sess_*` whose modification time is older than the given number of days, and counts them per directory. The `command` parameter (default: `delete`) decides whether the matched files are deleted.

## Használat / Usage

```bash
./del_php_sessions.sh [command] [directory] [days] [verbose] [log_file]
./del_php_sessions.sh --help
```

## Paraméterek / Parameters

| Pozíció / Position | Paraméter / Parameter | Alapérték / Default | Leírás / Description |
|---|---|---|---|
| 1 | `command` | `delete` | Parancs (`delete`: törli a talált fájlokat, `list`: csak számlál). / Command (`delete`: deletes the matched files, `list`: count only). |
| 2 | `directory` | `/var/www/*/tmp` | A munkamenet-fájlokat tartalmazó könyvtár(ak). Glob-minta is megadható. / Directory (or glob pattern) containing the session files. |
| 3 | `days` | `2` | Ennél régebbi fájlok a találatok. / Files older than this many days are matched. |
| 4 | `verbose` | `true` | `true` esetén a parancssorra kiírja a könyvtárat, a talált fájlok számát és a kezdési/befejezési időt. / If `true`, prints each directory, the number of files found, and the start/end times. |
| 5 | `log_file` | `del_php_sessions.log` | Naplófájl: kezdési/befejezési idő és könyvtárankénti darabszám. / Log file: start/end times and per-directory file counts. |

## Működés / Behavior

1. Az indításkor a szkript naplózza (és `verbose` esetén kiírja) a kezdési időt, a könyvtárat és a napok számát.
2. A `directory` paramétert a szkript maga bontja ki könyvtárakra (glob-minta működik). A nem létező könyvtárakat kihagyja.
3. Könyvtáranként a `find` megkeresi a `sess_*` fájlokat (`-mtime +days`).
4. Kiírja (`verbose`) és naplózza a könyvtár nevét és a talált fájlok számát. Fájlneveket nem ír ki.
5. Ha a `command` = `delete`, törli a talált fájlokat. `list` esetén csak számlál.
6. A szkript végén kiírja (`verbose`) és naplózza a befejezési időt.

1. At start, the script logs (and prints, if `verbose`) the start time, directory and number of days.
2. The script expands the `directory` argument itself, so glob patterns work. Non-existent directories are skipped.
3. For each directory, `find` locates `sess_*` files older than `days`.
4. The directory and the number of files found are printed (if `verbose`) and logged. File names are not printed.
5. If `command` = `delete`, the found files are deleted. With `list`, only the count is shown.
6. At the end, the end time is printed (if `verbose`) and logged.

## Példák / Examples

```bash
# Alapértelmezett beállítások (törléssel, 2 napnál régebbi fájlok) / Default settings (deletes files older than 2 days)
./del_php_sessions.sh

# Csak számlálás, törlés nélkül / Count only, no deletion
./del_php_sessions.sh list "/var/www/*/tmp" 2

# Csak a megadott könyvtár, 7 napnál régebbi fájlok törlése, verbose kikapcsolva / Delete only in the given directory, files older than 7 days, verbose off
./del_php_sessions.sh delete "/var/www/site1/tmp" 7 false

# Naplófájllal / With a log file
./del_php_sessions.sh delete "/var/www/*/tmp" 2 true /var/log/del_php_sessions.log
```

## Megjegyzések / Notes

- A könyvtár-mintát idézőjelben adja meg (`"/var/www/*/tmp"`), különben a shell kibontja, és a szkript csak az első találatot kapja meg. / Quote the directory pattern (`"/var/www/*/tmp"`); otherwise the shell expands it and the script only receives the first match.
- Ha a `command` paraméter más értéket kap, mint `delete`, a szkript nem töröl. / If `command` is anything other than `delete`, nothing is deleted.
- Követelmények / Requirements: `bash` 4.4 vagy újabb (a `mapfile -d` miatt), GNU `find`, és a törléshez megfelelő jogosultság. / `bash` 4.4+ (for `mapfile -d`), GNU `find`, and permission to delete the files.
- A törlés visszavonhatatlan. Előbb érdemes `verbose` módban, kis könyvtárral kipróbálni. / Deletion is irreversible. Test with `verbose` on a small directory first.
