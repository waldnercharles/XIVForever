import csv
import io
import os
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor

BUILD = "1.60.1.71619"
SOURCE = "https://wago.tools/db2/%s/csv?build=" + BUILD + "&locale=%s"
BASE = "enUS"
LOCALES = ("deDE", "frFR", "esES", "esMX", "ptBR", "ruRU", "koKR", "zhCN", "zhTW")
FETCHES = 4
TRIES = 4
WAIT = 3

DUNGEON, RAID = "1", "2"
ANY_DIFFICULTY, NORMAL = "0", "1"
TEST_MAP = 13
SEASON_MAPS = range(2720, 2922)
SEASON_BOSSES = {3018}
BRAZIER_BOSSES = {3055, 3070, 3758, 3759, 3760, 3761}
LEFT_OUT = SEASON_BOSSES | BRAZIER_BOSSES


def fetch(table, locale):
    request = urllib.request.Request(SOURCE % (table, locale), headers={"User-Agent": "Mozilla/5.0"})
    for left in reversed(range(TRIES)):
        try:
            text = urllib.request.urlopen(request).read().decode("utf-8")
            return list(csv.DictReader(io.StringIO(text)))
        except urllib.error.HTTPError:
            if left == 0:
                raise
            time.sleep(WAIT)


def instances(maps):
    found = set()
    for row in maps:
        number = int(row["ID"])
        if row["InstanceType"] in (DUNGEON, RAID) and number != TEST_MAP and number not in SEASON_MAPS:
            found.add(number)
    return found


def bosses(rows, kept):
    found = {}
    for row in rows:
        number, place = int(row["ID"]), int(row["MapID"])
        if place in kept and row["DifficultyID"] in (ANY_DIFFICULTY, NORMAL) and number not in LEFT_OUT:
            found.setdefault(place, []).append((int(row["OrderIndex"]), number))
    return {place: [number for _, number in sorted(found[place])] for place in sorted(found)}


def quoted(text):
    return '"%s"' % text.replace("\\", "\\\\").replace('"', '\\"')


def write_names(lines, order, names):
    lines.append("xiv.BOSS_NAMES = {")
    for place in order:
        for number in order[place]:
            assert names[number], number
            lines.append("    [%d] = %s," % (number, quoted(names[number])))
    lines.append("}")


def save(path, lines):
    with open(path, "w", encoding="utf-8") as out:
        out.write("\n".join(lines + [""]))


def write_all(code, order, names):
    lines = ["local _, xiv = ...", "", "xiv.BOSSES = {"]
    for place, numbers in order.items():
        lines.append("    [%d] = { %s }," % (place, ", ".join(str(number) for number in numbers)))
    lines += ["}", ""]
    write_names(lines, order, names[BASE])
    save(os.path.join(code, "Bosses.lua"), lines)

    folder = os.path.join(code, "BossNames")
    os.makedirs(folder, exist_ok=True)
    for locale in LOCALES:
        lines = ["local _, xiv = ...", ""]
        write_names(lines, order, names[locale])
        save(os.path.join(folder, locale + ".lua"), lines)


if __name__ == "__main__":
    with ThreadPoolExecutor(FETCHES) as pool:
        maps = pool.submit(fetch, "Map", BASE)
        tables = dict(zip((BASE,) + LOCALES, pool.map(lambda locale: fetch("DungeonEncounter", locale), (BASE,) + LOCALES)))
    order = bosses(tables[BASE], instances(maps.result()))
    names = {locale: {int(row["ID"]): row["Name_lang"] for row in rows} for locale, rows in tables.items()}
    write_all(sys.argv[1], order, names)
    print(len(order), "maps,", sum(len(numbers) for numbers in order.values()), "bosses")
