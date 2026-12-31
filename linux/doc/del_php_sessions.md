# del_php_sessions.sh
### Simon's tools for System administrators (https://github.com/simonszoft/stools)

_PHP munkamenet-fájlok takarítása régi fájlok törlésével / Cleanup of old PHP session files_

## Leírás / Description

A szkript a megadott könyvtárakban (alapértelmezés: `/var/www/*/tmp`) megkeresi a `sess_*` nevű PHP munkamenet-fájlokat, amelyek módosítása a megadott napnál régebbi, és törli őket.

The script searches the given directories (default: `/var/www/*/tmp`) for PHP session files named `sess_*` whose modification time is older than the given number of days, and deletes them.

## Használat / Usage

```bash
./del_php_sessions.sh [command] [directory] [days] [verbose] [log_file]
./del_php_sessions.sh --help
```

## Paraméterek / Parameters

| Pozíció / Position | Paraméter / Parameter | Alapérték / Default | Leírás / Description |
|---|---|---|---|
| 1 | `command` | – | Parancs (`delete`, `list`). Jelenleg a szkript nem használja fel, csak elfogadja. / Command (`delete`, `list`). Currently accepted but not used by the script. |
| 2 | `directory` | `/var/www/*/tmp` | A munkamenet-fájlokat tartalmazó könyvtár(ak). Glob-minta is megadható. / Directory (or glob pattern) containing the session files. |
| 3 | `days` | `2` | Ennél régebbi fájlok törlendők. / Files older than this many days are deleted. |
| 4 | `verbose` | `true` | `true` esetén a parancssorra kiírja a feldolgozott könyvtárat és a talált fájlok számát. / If `true`, prints each processed directory and the number of files found. |
| 5 | `log_file` | `del_php_sessions.log` | Naplófájl, ahová a kezdési/befejezési időt és a könyvtárankénti darabszámot írja. / Log file for start/end times and per-directory file counts. |

## Működés / Behavior

1. A `directory` paramétert a shell nem bontja ki, a szkript a glob-mintát maga bontja ki könyvtárakra. Nem létező könyvtárakat kihagy.
2. Könyvtáranként a `find` megkeresi a `sess_*` fájlokat (`-mtime +days`).
3. Ha `verbose` = `true`, kiírja a könyvtár nevét és a talált fájlok számát (konkrét fájlnevek nem íródnak ki).
4. A talált fájlokat törli. A törölt fájlok nevei nem kerülnek naplózásra.
5. A naplófájlba (ha meg van adva) bekerül a kezdési és befejezési idő, valamint könyvtárankénti darabszám.

1. The directory argument is expanded by the script itself, so glob patterns work. Non-existent directories are skipped.
2. For each directory, `find` locates `sess_*` files older than `days`.
3. If `verbose` is `true`, the directory and the number of files found are printed (file names are not printed).
4. The found files are deleted.
5. Start/end times and per-directory counts are written to the log file, if one is given.

## Példák / Examples

```bash
# Alapértelmezett beállítások / Default settings
./del_php_sessions.sh

# Csak a megadott könyvtár, 7 napnál régebbi fájlok, verbose kikapcsolva
# Only the given directory, files older than 7 days, verbose off
./del_php_sessions.sh delete "/var/www/site1/tmp" 7 false

# Naplófájllal / With a log file
./del_php_sessions.sh delete "/var/www/*/tmp" 2 true /var/log/del_php_sessions.log
```

## Megjegyzések / Notes

- A könyvtár-mintát idézőjelben adja meg (`"/var/www/*/tmp"`), különben a shell kibontja, és a szkript csak az első találatot kapja meg.
- A `command` paraméter jelenleg nincs hatással a működésre; a `list` parancs nincs implementálva.
- Követelmények / Requirements: `bash` 4.4 vagy újabb (a `mapfile -d` miatt), GNU `find`, és a törléshez megfelelő jogosultság.
- A törlés visszavonhatatlan. Előbb érdemes `verbose` módban, kis könyvtárral kipróbálni.

- Quote the directory pattern (`"/var/www/*/tmp"`); otherwise the shell expands it and the script only receives the first match.
- The `command` parameter currently has no effect; `list` is not implemented.
- Requirements: `bash` 4.4+ (for `mapfile -d`), GNU `find`, and permission to delete the files.
- Deletion is irreversible. Test with `verbose` on a small directory first.
