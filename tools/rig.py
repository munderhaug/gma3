#!/usr/bin/env python3
"""Venue rig model from a rules.yaml: units, sides, 3D targets, scene objects, plugin data.

Usage:
    .venv/bin/python tools/rig.py units     venues/stavanger/rules.yaml   # FID, role, row, column, side
    .venv/bin/python tools/rig.py positions venues/stavanger/rules.yaml   # 3D targets per FID
    .venv/bin/python tools/rig.py lua       venues/stavanger/rules.yaml --write plugins/WOT_Tools.lua

`lua --write` replaces the GENERATED blocks "positions" and "objects" (between
"-- BEGIN GENERATED: <name>" and "-- END GENERATED: <name>") in the plugin.
Read-only otherwise. Needs PyYAML.
"""
from __future__ import annotations

import argparse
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


def write_block(path: Path, name: str, block: str) -> None:
    text = path.read_text(encoding="utf-8")
    pat = re.compile(rf"-- BEGIN GENERATED: {name}.*?-- END GENERATED: {name}", re.S)
    if not pat.search(text):
        raise SystemExit(f"{path}: no GENERATED block named {name}")
    path.write_text(pat.sub(lambda _: block, text), encoding="utf-8")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("what", choices=["units", "positions", "lua"])
    ap.add_argument("rules")
    ap.add_argument("--write", metavar="PLUGIN", help="with lua: replace the GENERATED block in this file")
    a = ap.parse_args()
    rules = load(a.rules)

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
    else:
        blocks = {"positions": lua_positions(rules, a.rules), "objects": lua_objects(rules, a.rules)}
        for name, block in blocks.items():
            if a.write:
                write_block(Path(a.write), name, block)
                print(f"written: GENERATED {name} block in {a.write}")
            else:
                print(block)
    return 0


if __name__ == "__main__":
    sys.exit(main())
