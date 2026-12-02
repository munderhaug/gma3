#!/usr/bin/env python3
"""Venue rig model from a rules.yaml: units, sides, 3D targets, plugin data.

Usage:
    .venv/bin/python tools/rig.py units     venues/stavanger/rules.yaml   # FID, role, row, column, side
    .venv/bin/python tools/rig.py positions venues/stavanger/rules.yaml   # 3D targets per FID
    .venv/bin/python tools/rig.py lua       venues/stavanger/rules.yaml --write plugins/WOT_Tools.lua

`lua --write` replaces the block between "-- BEGIN GENERATED: positions" and
"-- END GENERATED: positions" in the plugin. Read-only otherwise. Needs PyYAML.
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


def positions3d(rules: dict) -> dict[int, dict]:
    """Target PosX/PosY/PosZ (m) and RotX/RotY/RotZ (deg) per FID, from space3d."""
    sp = rules["space3d"]
    centre = rules["layout"]["centre_column"]
    pitch = float(sp["column_pitch_m"])
    out = {}
    for u in units(rules):
        mount = sp["mounts"].get(u["role"], {}).get(u["row"])
        if mount is None:
            raise SystemExit(f"space3d.mounts has no entry for {u['role']} / {u['row']} (FID {u['fid']})")
        rx, ry, rz = (float(v) for v in mount["rot"])
        out[u["fid"]] = {"x": round((u["col"] - centre) * pitch, 3), "y": float(sp.get("y_m", 0.0)),
                         "z": float(mount["z"]), "rx": rx, "ry": ry, "rz": rz,
                         "role": u["role"], "row": u["row"], "col": u["col"], "dummy": u["dummy"]}
    return out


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
        print("FID   role     row     col     PosX   PosY   PosZ    RotX  RotY  RotZ")
        for fid, p in sorted(positions3d(rules).items()):
            print(f"{fid}   {p['role']:8} {p['row']:6} {p['col']:>3}  {p['x']:7.2f} {p['y']:6.2f} {p['z']:6.2f}"
                  f"  {p['rx']:6.0f} {p['ry']:5.0f} {p['rz']:5.0f}{'  dummy' if p['dummy'] else ''}")
    else:
        block = lua_positions(rules, a.rules)
        if a.write:
            write_block(Path(a.write), "positions", block)
            print(f"written: GENERATED positions block in {a.write}")
        else:
            print(block)
    return 0


if __name__ == "__main__":
    sys.exit(main())
