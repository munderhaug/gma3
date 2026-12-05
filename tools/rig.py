#!/usr/bin/env python3
"""Venue rig model from a rules.yaml: units, sides, 3D targets, scene objects, plugin data.

Usage:
    .venv/bin/python tools/rig.py units     venues/stavanger/rules.yaml   # FID, role, row, column, side
    .venv/bin/python tools/rig.py positions venues/stavanger/rules.yaml   # 3D targets per FID
    .venv/bin/python tools/rig.py layouts   venues/stavanger/rules.yaml   # layout-view targets
    .venv/bin/python tools/rig.py groups    venues/stavanger/rules.yaml --inventory <inventory.json.gz>
    .venv/bin/python tools/rig.py lua       venues/stavanger/rules.yaml --inventory <inventory.json.gz> \
                                            --write plugins/WOT_Tools.lua

`lua --write` replaces the GENERATED blocks "positions", "objects", "layouts" and (with --inventory)
"groups" (between "-- BEGIN GENERATED: <name>" and "-- END GENERATED: <name>") in the plugin.
The group rules match the group names in a WOT_Inventory report, so groups need --inventory.
Read-only otherwise. Needs PyYAML.
"""
from __future__ import annotations

import argparse
import gzip
import json
import math
import re
import sys
from pathlib import Path

import yaml

ROW_ORDER = ["LX", "RISER", "FLOOR"]


def load(path: str | Path) -> dict:
    with open(path, encoding="utf-8") as f:
        return yaml.safe_load(f)


def units(rules: dict) -> list[dict]:
    """Every unit with an explicit position: fid, role, row, col, dummy, side."""
    centre = rules["layout"]["centre_column"]
    out = []
    for role, r in rules["roles"].items():
        pos = r.get("positions")
        if not isinstance(pos, dict):
            continue                      # e.g. PLATE: "role:BLINDER"
        dummies = set(r.get("dummies", []))
        for fid, (row, col) in pos.items():
            side = "centre" if col == centre else ("left" if col < centre else "right")
            if fid in dummies:
                side = "dummy"
            out.append({"fid": int(fid), "role": role, "row": row, "col": col,
                        "dummy": fid in dummies, "side": side})
    return sorted(out, key=lambda u: u["fid"])


def column_pitch(rules: dict) -> float:
    """Metres per stage-map column: the stage width spread over the columns, or an explicit pitch."""
    sp = rules["space3d"]
    if sp.get("stage"):
        return float(sp["stage"]["width_m"]) / int(rules["layout"]["columns"])
    return float(sp["column_pitch_m"])


def row_y(rules: dict, row: str) -> float:
    sp = rules["space3d"]
    return float((sp.get("rows") or {}).get(row, sp.get("y_m", 0.0)))


def positions3d(rules: dict) -> dict[int, dict]:
    """Target PosX/PosY/PosZ (m) and RotX/RotY/RotZ (deg) per FID, from space3d."""
    sp = rules["space3d"]
    centre = rules["layout"]["centre_column"]
    pitch = column_pitch(rules)
    out = {}
    for u in units(rules):
        mount = sp["mounts"].get(u["role"], {}).get(u["row"])
        if mount is None:
            raise SystemExit(f"space3d.mounts has no entry for {u['role']} / {u['row']} (FID {u['fid']})")
        rx, ry, rz = (float(v) for v in mount["rot"])
        out[u["fid"]] = {"x": round((u["col"] - centre) * pitch, 3), "y": row_y(rules, u["row"]),
                         "z": float(mount["z"]), "rx": rx, "ry": ry, "rz": rz,
                         "role": u["role"], "row": u["row"], "col": u["col"], "dummy": u["dummy"]}
    return out


OBJ_KEYS = ["x", "y", "z", "rx", "ry", "rz", "sx", "sy", "sz"]


def objects3d(rules: dict) -> list[dict]:
    """Targets for scene objects (no FID) by name. Only the keys present are set."""
    sp = rules["space3d"]
    st, rs = sp.get("stage") or {}, sp.get("riser") or {}
    out = []
    for o in sp.get("objects") or []:
        t = {"name": o["name"], "what": o.get("what", ""), "optional": bool(o.get("optional"))}
        shape = o.get("shape")
        if shape in ("stage", "riser"):
            w, d, h, back = (float(st["width_m"]), float(st["depth_m"]), float(st["height_m"]),
                             float(st.get("back_y_m", 0.0)))
            if shape == "stage":
                t.update(what=t["what"] or "stage deck", x=0.0, y=back - d / 2, z=h / 2,
                         rx=0.0, ry=0.0, rz=0.0, sx=w, sy=d, sz=h)
            else:
                rd, rh = float(rs["depth_m"]), float(rs["height_m"])
                t.update(what=t["what"] or "riser", x=0.0, y=back - rd / 2, z=h + rh / 2,
                         rx=0.0, ry=0.0, rz=0.0, sx=float(rs.get("width_m", w)), sy=rd, sz=rh)
        elif shape:
            raise SystemExit(f"space3d.objects: unknown shape {shape!r} for {o['name']}")
        if o.get("z") == "truss":
            t.update(what=t["what"] or "LX truss", z=float(sp["truss_z_m"]))
        for k in OBJ_KEYS:
            if k in o and not isinstance(o[k], str):
                t[k] = float(o[k])
        out.append(t)
    return out


def layout_targets(rules: dict) -> list[dict]:
    """Element targets per layout view: the fixture, then its parts right under it.

    X = (column - centre) * col_units; Y = the unit's band, evenly spaced and centred on 0
    (top band highest when y_up). Each view spaces only the bands it shows (Martin, 2026-12-03:
    the single-role views were too spread out), so the BLINDER view has 3 rows band_pitch apart. Positions are element centres, rounded to whole units.
    A dummy is half as wide (dummy_w, default element w / 2) and sits right beside its role's
    centre unit, on the dummy's side, so the views show it where the groups have it.
    """
    lv = rules["layout_view"]
    centre = rules["layout"]["centre_column"]
    cu, pitch = float(lv["col_units"]), float(lv["band_pitch"])
    ew, eh, ph = float(lv["element"]["w"]), float(lv["element"]["h"]), float(lv.get("part_h", 25))
    sign = 1 if lv.get("y_up", True) else -1
    def band_ys(roles: list[str]) -> dict:
        shown = [b for b in lv["bands"] if any(rr.split()[0] in roles for rr in b)]
        out = {}
        for i, band in enumerate(shown):
            for rr in band:
                role, row = rr.split()
                out[(role, row)] = ((len(shown) - 1) / 2 - i) * pitch * sign
        return out

    by_role: dict[str, list[dict]] = {}
    for u in units(rules):
        by_role.setdefault(u["role"], []).append(u)

    def r(v: float) -> int:
        return int(math.floor(v + 0.5))

    col_of = {u["fid"]: u["col"] for u in units(rules)}
    out = []
    for no, view in sorted(lv["layouts"].items(), key=lambda kv: int(kv[0])):
        band_y = band_ys(view["roles"])
        for role in view["roles"]:
            for u in sorted(by_role.get(role, []), key=lambda u: (u["col"], u["fid"])):
                key = (u["role"], u["row"])
                if key not in band_y:
                    raise SystemExit(f"layout_view.bands has no band for {role} {u['row']} (FID {u['fid']})")
                w = ew
                x, y = (u["col"] - centre) * cu, band_y[key]
                if u["dummy"]:
                    c = rules["roles"][role].get("centre")
                    if c is None or int(c) not in col_of:
                        raise SystemExit(f"dummy {u['fid']}: role {role} has no centre unit to sit beside")
                    w = float(lv.get("dummy_w", ew / 2))
                    side = 1 if u["col"] > col_of[int(c)] else -1
                    x = (col_of[int(c)] - centre) * cu + side * (ew + w) / 2
                base = {"layout": int(no), "name": view["name"], "role": role, "row": u["row"], "col": u["col"],
                        "dummy": u["dummy"]}
                out.append({**base, "id": str(u["fid"]), "x": r(x), "y": r(y), "w": r(w), "h": r(eh), "part": 0})
                n = int((lv.get("parts") or {}).get(role, 0))
                for k in range(1, n + 1):
                    pw = w / n
                    out.append({**base, "id": f"{u['fid']}.{k}", "part": k,
                                "x": r(x - w / 2 + pw * (k - 0.5)), "y": r(y - sign * (eh + ph) / 2),
                                "w": r(pw), "h": r(ph)})
    return out


NBSP = "\u00a0"


def load_inventory(path: str | Path) -> dict:
    opener = gzip.open if str(path).endswith(".gz") else open
    with opener(path, "rt", encoding="utf-8") as f:
        return json.load(f)


def resolve_fixtures(spec, roles: dict) -> list[int]:
    """FIDs of a fixtures spec: a list of FIDs and/or "role:<ROLE>" (followed through), in order, once each."""
    out: list[int] = []

    def walk(x):
        if isinstance(x, str) and x.startswith("role:"):
            walk(roles[x[5:]]["fixtures"])
        elif isinstance(x, list):
            for y in x:
                walk(y)
        elif x is not None:
            if int(x) not in out:
                out.append(int(x))
    walk(spec)
    return out


def sym_clockwise(rules: dict, members: list[dict]) -> list[dict]:
    """SYM order, clockwise as seen from FOH (column 1 on the left, rows top to bottom as listed).

    The right half (columns right of the centre, plus dummies) is walked clockwise around its own
    centre point, starting at the unit nearest the stage centre (ties: the one due west of that point,
    i.e. towards the stage centre). The left half is the mirror of that path, walked back, so the
    order is a closed clockwise loop and every pair (1st/last, 2nd/second last, ...) is a mirror image.
    One row: right half from the centre out, then left half from the outside in. A dummy mirrors its
    role's centre unit."""
    centre = rules["layout"]["centre_column"]
    rows = rules["layout"]["rows"]
    centre_of = {int(d): int(r["centre"]) for r in rules["roles"].values()
                 for d in (r.get("dummies") or []) if r.get("centre") is not None}
    by_fid = {u["fid"]: u for u in members}
    by_pos = {(u["row"], u["col"]): u for u in members if not u["dummy"]}

    def y(u):
        return len(rows) - 1 - rows.index(u["row"])

    def mirror(u):
        if u["dummy"]:
            return by_fid.get(centre_of.get(u["fid"]))
        return by_pos.get((u["row"], 2 * centre - u["col"]))

    right = [u for u in members if u["dummy"] or u["col"] > centre]
    if not right or 2 * len(right) != len(members):
        raise SystemExit(f"group: sym needs mirrored halves, got {sorted(by_fid)}")
    cx = sum(u["col"] for u in right) / len(right)
    cy = sum(y(u) for u in right) / len(right)

    def cw(u):                       # degrees clockwise from west, 0 <= cw < 360
        return round((180 - math.degrees(math.atan2(y(u) - cy, u["col"] - cx))) % 360, 6)

    start = min(right, key=lambda u: (abs(u["col"] - centre), cw(u)))
    path = sorted(right, key=lambda u: ((cw(u) - cw(start)) % 360, abs(u["col"] - centre)))
    left = [mirror(u) for u in path]
    if any(m is None for m in left) or len({m["fid"] for m in left}) != len(left):
        raise SystemExit(f"group: sym: no mirror unit for {[u['fid'] for u, m in zip(path, left) if m is None]}")
    return path + left[::-1]


def sym_check(rules: dict) -> list[str]:
    """SYM orders whose pairs (1st and last, 2nd and second last, ...) are not mirror images:
    same row, columns mirrored about the centre. A dummy may pair with its role's centre unit."""
    centre = rules["layout"]["centre_column"]
    by_fid = {u["fid"]: u for u in units(rules)}
    msgs = []
    for role, r in rules["roles"].items():
        if not isinstance(r.get("positions"), dict):
            continue
        fids = resolve_fixtures(f"role:{role}", rules["roles"])
        if len(fids) % 2:
            continue
        order = []
        for c in group_cells(rules, fids, "sym"):
            if c["fid"] not in order:
                order.append(c["fid"])
        n = len(order)
        for i in range(n // 2):
            a, b = by_fid[order[i]], by_fid[order[n - 1 - i]]
            if {a["fid"], b["fid"]} & set(r.get("dummies", [])) and r.get("centre") in (a["fid"], b["fid"]):
                continue
            if a["row"] != b["row"] or a["col"] + b["col"] != 2 * centre:
                msgs.append(f"{role}: SYM pair {a['fid']} ({a['row']} col {a['col']}) / "
                            f"{b['fid']} ({b['row']} col {b['col']}) is not a mirror")
    return msgs


def group_cells(rules: dict, fids: list[int], layout: str | None, select_only: list | None = None) -> list[dict]:
    """Grid cells for a group: per unit its x/y, then one cell entry per selected part (group_select).

    lin:  one row in column order; units in the same column top to bottom (LX, RISER, FLOOR).
    sym:  clockwise from FOH (sym_clockwise): one row = right half from the centre out, then the left
          half from the outside in; several rows = a clockwise loop. sym_check() checks the mirror.
    grid: X = column rank in the group, Y = row rank in the group (no empty columns or rows).
    """
    by_fid = {u["fid"]: u for u in units(rules)}
    rows = rules["layout"]["rows"]
    select = rules.get("group_select") or {}
    missing = [f for f in fids if f not in by_fid]
    if missing:
        raise SystemExit(f"group: FIDs without a position in the rules: {missing}")
    members = [by_fid[f] for f in fids]
    order = sorted(members, key=lambda u: (u["col"], rows.index(u["row"]), u["fid"]))
    layout = layout or "lin"
    if layout == "lin":
        placed = [(u, i, 0) for i, u in enumerate(order)]
    elif layout == "sym":
        placed = [(u, i, 0) for i, u in enumerate(sym_clockwise(rules, members))]
    elif layout == "grid":
        cols = sorted({u["col"] for u in members})
        rws = sorted({rows.index(u["row"]) for u in members})
        placed = [(u, cols.index(u["col"]), rws.index(rows.index(u["row"]))) for u in order]
    else:
        raise SystemExit(f"group: unknown layout {layout!r}")
    cells = []
    for u, x, y in placed:
        for part in (select_only or select.get(u["role"], ["fixture"])):   # a rule's own `select` wins
            cid = str(u["fid"]) if part == "fixture" else f"{u['fid']}.{part}"
            cells.append({"id": cid, "fid": u["fid"], "x": x, "y": y,
                          "role": u["role"], "row": u["row"], "col": u["col"], "dummy": u["dummy"]})
    return cells


def group_targets(rules: dict, inventory: dict) -> tuple[list[dict], list[dict]]:
    """Targets for the Default-pool groups the rules match (first match wins), plus new groups.

    Returns (targets, left_alone). Names are compared with NBSP read as a space."""
    roles = rules["roles"]
    side_of = {u["fid"]: u["side"] for u in units(rules)}
    row_of = {u["fid"]: u["row"] for u in units(rules)}
    pool = sorted(((int(g["no"]), g["name"].replace(NBSP, " ")) for g in inventory["groups"]
                   if g.get("dataPool", "Default") == "Default"))
    seen: set[int] = set()
    out = []
    for rule in rules["groups"]:
        fids = resolve_fixtures(rule.get("fixtures"), roles)
        if rule.get("side"):
            fids = [f for f in fids if side_of.get(f) == rule["side"]]
        if rule.get("row"):
            want = rule["row"] if isinstance(rule["row"], list) else [rule["row"]]
            fids = [f for f in fids if row_of.get(f) in want]
        layout = rule.get("layout") or "lin"
        if "new" in rule:
            have = [no for no, name in pool if name == rule["new"]]
            no = have[0] if have else int(rule["pool_no"])
            if not have and any(n == no for n, _ in pool):
                raise SystemExit(f"new group {rule['new']!r}: pool number {no} is taken")
            seen.add(no)
            out.append({"no": no, "name": rule["new"], "new": not have, "rule": f"new: {rule['new']}",
                        "layout": layout, "cells": group_cells(rules, fids, layout, rule.get("select"))})
            continue
        for no, name in pool:
            if no in seen or not re.fullmatch(rule["match"], name):
                continue
            seen.add(no)
            out.append({"no": no, "name": name, "new": False, "rule": rule["match"],
                        "layout": layout if fids else "empty", "cells": group_cells(rules, fids, layout)})
    out += mirror_targets(rules, out, pool)
    seen |= {t["no"] for t in out}
    left = [{"no": no, "name": name} for no, name in pool if no not in seen]
    return out, left


def mirror_targets(rules: dict, parents: list[dict], pool: list[tuple[int, str]]) -> list[dict]:
    """Subfixture groups (rules: group_mirrors): the parent's grid, one part per cell.

    A parent whose name starts with a key of `names` gets a mirror named with that prefix replaced,
    at pool number parent + offset. Empty parents get no mirror."""
    gm = rules.get("group_mirrors")
    if not gm:
        return []
    part, offset = int(gm["part"]), int(gm["offset"])
    by_no = dict(pool)
    out = []
    for t in parents:
        prefix = next((p for p in gm["names"] if t["name"].startswith(p)), None)
        if prefix is None or not t["cells"]:
            continue
        name = gm["names"][prefix] + t["name"][len(prefix):]
        no = t["no"] + offset
        if no in by_no and by_no[no] != name:
            raise SystemExit(f"mirror {name!r}: pool number {no} holds {by_no[no]!r}")
        cells, seen = [], set()
        for c in t["cells"]:
            key = (c["fid"], c["x"], c["y"])
            if key not in seen:
                seen.add(key)
                cells.append({**c, "id": f"{c['fid']}.{part}"})
        out.append({"no": no, "name": name, "new": no not in by_no, "rule": f"mirror of {t['name']}",
                    "layout": t["layout"], "cells": cells})
    return out


def lin_order_check(rules: dict) -> list[str]:
    """Roles whose lin_order in the rules differs from the computed column order."""
    msgs = []
    for role, r in rules["roles"].items():
        if isinstance(r.get("lin_order"), list):
            got = []
            for c in group_cells(rules, resolve_fixtures(f"role:{role}", rules["roles"]), "lin"):
                if c["fid"] not in got:
                    got.append(c["fid"])
            if got != [int(f) for f in r["lin_order"]]:
                msgs.append(f"{role}: lin_order {r['lin_order']} but column order gives {got}")
    return msgs


def lua_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def num(v: float) -> str:
    s = f"{v:.3f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def lua_positions(rules: dict, rules_path: str) -> str:
    lines = [f"-- BEGIN GENERATED: positions (tools/rig.py lua {rules_path})",
             f'local VENUE = "{rules.get("venue", "?")}"',
             "local POSITIONS = {"]
    for fid, p in sorted(positions3d(rules).items()):
        lines.append(f"  {{ fid = {fid}, x = {num(p['x'])}, y = {num(p['y'])}, z = {num(p['z'])}, "
                     f"rx = {num(p['rx'])}, ry = {num(p['ry'])}, rz = {num(p['rz'])}"
                     f"{', dummy = true' if p['dummy'] else ''} }},  -- {p['role']} {p['row']} col {p['col']}")
    lines += ["}", "-- END GENERATED: positions"]
    return "\n".join(lines)


def lua_objects(rules: dict, rules_path: str) -> str:
    lines = [f"-- BEGIN GENERATED: objects (tools/rig.py lua {rules_path})", "local OBJECTS = {"]
    for t in objects3d(rules):
        parts = [f"name = {lua_str(t['name'])}", f"what = {lua_str(t['what'])}"]
        if t["optional"]:
            parts.append("optional = true")
        parts += [f"{k} = {num(t[k])}" for k in OBJ_KEYS if k in t]
        lines.append("  { " + ", ".join(parts) + " },")
    lines += ["}", "-- END GENERATED: objects"]
    return "\n".join(lines)


def lua_layouts(rules: dict, rules_path: str) -> str:
    lv = rules["layout_view"]
    lines = [f"-- BEGIN GENERATED: layouts (tools/rig.py lua {rules_path})", "local LAYOUT_VIEWS = {"]
    for no, view in sorted(lv["layouts"].items(), key=lambda kv: int(kv[0])):
        lines.append(f"  {{ no = {int(no)}, name = {lua_str(view['name'])} }},")
    lines += ["}", "-- Elements to delete from every view above, by object name (no FID, not part of the rig).",
              "local LAYOUT_REMOVE = { " + ", ".join(lua_str(n) for n in (lv.get("remove") or [])) + " }",
              "local LAYOUT_TARGETS = {"]
    for t in layout_targets(rules):
        what = f"part {t['part']}" if t["part"] else f"{t['role']} {t['row']} col {t['col']}" + (" dummy" if t.get("dummy") else "")
        lines.append(f"  {{ layout = {t['layout']}, id = {lua_str(t['id'])}, x = {t['x']}, y = {t['y']}, "
                     f"w = {t['w']}, h = {t['h']}{', part = true' if t['part'] else ''} }},  -- {t['name']}: {what}")
    lines += ["}", "-- END GENERATED: layouts"]
    return "\n".join(lines)


def lua_groups(rules: dict, inventory: dict, rules_path: str, inv_path: str) -> str:
    targets, _ = group_targets(rules, inventory)
    lines = [f"-- BEGIN GENERATED: groups (tools/rig.py lua {rules_path} --inventory {Path(inv_path).name})",
             "-- Per group: pool number and name (NBSP read as a space) as in the inventory; cells = {id, x, y}.",
             "local GROUP_TARGETS = {"]
    for t in targets:
        cells = ", ".join(f"{{ {lua_str(c['id'])}, {c['x']}, {c['y']} }}" for c in t["cells"])
        lines.append(f"  {{ no = {t['no']}, name = {lua_str(t['name'])}{', new = true' if t['new'] else ''}, "
                     f"layout = {lua_str(t['layout'])}, cells = {{ {cells} }} }},  -- rule {t['rule']}")
    lines += ["}", "-- END GENERATED: groups"]
    return "\n".join(lines)


def write_block(path: Path, name: str, block: str) -> None:
    text = path.read_text(encoding="utf-8")
    pat = re.compile(rf"-- BEGIN GENERATED: {name}.*?-- END GENERATED: {name}", re.S)
    if not pat.search(text):
        raise SystemExit(f"{path}: no GENERATED block named {name}")
    path.write_text(pat.sub(lambda _: block, text), encoding="utf-8")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("what", choices=["units", "positions", "layouts", "groups", "lua"])
    ap.add_argument("rules")
    ap.add_argument("--inventory", metavar="JSON", help="WOT_Inventory report (.json or .json.gz) for the group names")
    ap.add_argument("--write", metavar="PLUGIN", help="with lua: replace the GENERATED block in this file")
    a = ap.parse_args()
    rules = load(a.rules)
    inv = load_inventory(a.inventory) if a.inventory else None

    if a.what == "units":
        for u in units(rules):
            print(f"{u['fid']}  {u['role']:8} {u['row']:6} col {u['col']:>2}  {u['side']}")
    elif a.what == "positions":
        print(f"column pitch {column_pitch(rules):.4f} m")
        print("FID   role     row     col     PosX   PosY   PosZ    RotX  RotY  RotZ")
        for fid, p in sorted(positions3d(rules).items()):
            print(f"{fid}   {p['role']:8} {p['row']:6} {p['col']:>3}  {p['x']:7.2f} {p['y']:6.2f} {p['z']:6.2f}"
                  f"  {p['rx']:6.0f} {p['ry']:5.0f} {p['rz']:5.0f}{'  dummy' if p['dummy'] else ''}")
        for t in objects3d(rules):
            print(f"object {t['name']!r} ({t['what']}{', optional' if t['optional'] else ''}): "
                  + ", ".join(f"{k} {t[k]:g}" for k in OBJ_KEYS if k in t))
    elif a.what == "groups":
        if inv is None:
            raise SystemExit("groups needs --inventory")
        targets, left = group_targets(rules, inv)
        for msg in lin_order_check(rules) + sym_check(rules):
            print("WARNING", msg)
        for t in targets:
            cells = " ".join(f"{c['id']}@{c['x']}/{c['y']}" for c in t["cells"]) or "(empty)"
            print(f"Group {t['no']:>3} {t['name']!r:18} {'NEW ' if t['new'] else ''}{t['layout']:5} "
                  f"[{t['rule']}] {len(t['cells'])} cells: {cells}")
        print("left alone: " + ", ".join(f"{g['no']} {g['name']}" for g in left))
    elif a.what == "layouts":
        for t in layout_targets(rules):
            print(f"Layout {t['layout']:>2} {t['name']:8} {t['id']:6} x {t['x']:5} y {t['y']:5}  {t['w']} x {t['h']}"
                  + ("" if t["part"] else f"  {t['role']} {t['row']} col {t['col']}"))
    else:
        blocks = {"positions": lua_positions(rules, a.rules), "objects": lua_objects(rules, a.rules)}
        if rules.get("layout_view"):
            blocks["layouts"] = lua_layouts(rules, a.rules)
        if inv is not None:
            blocks["groups"] = lua_groups(rules, inv, a.rules, a.inventory)
        else:
            print("note: no --inventory, so the groups block is left as it is", file=sys.stderr)
        for name, block in blocks.items():
            if a.write:
                write_block(Path(a.write), name, block)
                print(f"written: GENERATED {name} block in {a.write}")
            else:
                print(block)
    return 0


if __name__ == "__main__":
    sys.exit(main())
