import os
import sys

import wdc5

INSTANCE_TYPES = {1, 2}
MAP = {"instance": 8, "area": 10, "screen": 11}
AREA = {"continent": 2, "parent": 3}
SCREEN_FILES = (0, 1, 2, 4)
ASSIGNMENT_AREA = 7
UI_MAP_TYPE = 5
ZONE = 3


def load(dbc):
    path = lambda name: os.path.join(dbc, name + ".db2")
    return {
        "maps": {key: row["values"] for key, row in wdc5.read(path("Map")).items()},
        "screens": {key: row["values"] for key, row in wdc5.read(path("LoadingScreens")).items()},
        "areas": {key: row["values"] for key, row in wdc5.read(path("AreaTable")).items()},
        "assignments": list(wdc5.read(path("UiMapAssignment")).values()),
        "uiMaps": {key: row["values"] for key, row in wdc5.read(path("UiMap")).items()},
    }


def screen_file(screens, screen):
    values = screens.get(screen)
    if not values:
        return 0
    for index in SCREEN_FILES:
        if values[index]:
            return values[index]
    return 0


def collect_screens(data):
    files = {}
    for map_id, values in data["maps"].items():
        if values[MAP["instance"]] in INSTANCE_TYPES:
            files[map_id] = screen_file(data["screens"], values[MAP["screen"]])
    screens = {}
    for area, values in data["areas"].items():
        file = files.get(values[AREA["continent"]], 0)
        if file and values[AREA["parent"]] == 0:
            screens[area] = file
    for map_id, file in files.items():
        area = data["maps"][map_id][MAP["area"]]
        if file and area and area in data["areas"]:
            screens[area] = file
    return dict(sorted(screens.items()))


def collect_maps(data):
    maps = {}
    for row in data["assignments"]:
        ui_map, area = row["parent"], row["values"][ASSIGNMENT_AREA]
        if area and data["uiMaps"].get(ui_map, [0] * 6)[UI_MAP_TYPE] == ZONE:
            maps[area] = ui_map
    return dict(sorted(maps.items()))


def write_lua(path, screens, maps):
    lines = ["local _, xiv = ...", "", "xiv.QUEST_SCREENS = {"]
    for area, file in screens.items():
        lines.append("    [%d] = %d," % (area, file))
    lines += ["}", "", "xiv.QUEST_MAPS = {"]
    for area, ui_map in maps.items():
        lines.append("    [%d] = %d," % (area, ui_map))
    lines += ["}", ""]
    with open(path, "w") as out:
        out.write("\n".join(lines))


if __name__ == "__main__":
    dbc, out = sys.argv[1], sys.argv[2]
    data = load(dbc)
    screens, maps = collect_screens(data), collect_maps(data)
    print(len(screens), "instance areas,", len(maps), "zones")
    write_lua(out, screens, maps)
