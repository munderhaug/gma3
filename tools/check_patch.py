#!/usr/bin/env python3
"""Check a WOT_Inventory JSON against a venue rules.yaml, and diff it with a baseline.

Usage:
    .venv/bin/python tools/check_patch.py venues/stavanger/rules.yaml INVENTORY.json \
        [--baseline BASELINE.json.gz] [--out report.md]

Read-only. Checks per role FID: fixture type, mode, DMX address, dummies unpatched;
group contents as sets (order is the group builder's job); 3D position and rotation
against the rules' space3d targets (tools/rig.py); preset data per FID compared with
the baseline. FIDs under out_of_scope are listed, not checked. Needs PyYAML
(tools/requirements.txt).
"""
from __future__ import annotations

import argparse
import collections
import gzip
import json
import re
import sys

import yaml

from rig import group_targets, positions3d, units  # tools/rig.py, same folder

NBSP = " "


def load(path: str) -> dict:
    opener = gzip.open if path.endswith(".gz") else open
    with opener(path, "rt", encoding="utf-8") as f:
        return json.load(f)


def strip_no(s: str | None) -> str:
    """'75 MAC Viper Profile' -> 'MAC Viper Profile' (pool / mode number off)."""
    return re.sub(r"^\d+\s+", "", (s or "").strip())


def fixtures(inv: dict) -> dict[int, dict]:
    out = {}
    for s in inv["subfixtures"].values():
        if s.get("class") != "Fixture":
            continue
        p = s.get("props", {})
        fid = p.get("FID")
        if fid and fid.isdigit():
            out[int(fid)] = {"type": strip_no(s.get("fixtureType")), "mode": strip_no(p.get("MODE")),
                             "patch": p.get("PATCH"), "name": s.get("name"),
                             "new": p.get("OLDSUBFIXTUREINDEX") == "4294967295",
                             "pos": (p.get("POSX"), p.get("POSY"), p.get("POSZ")),
                             "rot": (p.get("ROTX"), p.get("ROTY"), p.get("ROTZ"))}
    return out


def num(s: str | None) -> float | None:
    """'-6.000' / '  -0.00°' -> float."""
    m = re.search(r"-?\d+(?:\.\d+)?", s or "")
    return float(m.group()) if m else None


def pos_diff(cur: list, want: list) -> bool:
    """True if any of X/Y/Z (5 mm) or RotX/Y/Z (0.05°, modulo 360) is off."""
    for i, (c, w) in enumerate(zip(cur, want)):
        if c is None:
            return True
        if i < 3 and abs(c - w) > 0.005:
            return True
        if i >= 3 and min((c - w) % 360, (w - c) % 360) > 0.05:
            return True
    return False


def preset_counts(inv: dict) -> collections.Counter:
    c = collections.Counter()
    for pool in inv["presetPools"]:
        for p in pool.get("presets", []):
            for fid in (p.get("coverage") or {}).get("byFixture") or {}:
                c[fid] += 1
    return c


def resolve(spec, roles):
    if isinstance(spec, str) and spec.startswith("role:"):
        return resolve(roles[spec[5:]]["fixtures"], roles)
    if isinstance(spec, list):
        out = []
        for x in spec:
            out += resolve(x, roles) if isinstance(x, str) else [x]
        return out
    return spec


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("rules")
    ap.add_argument("inventory")
    ap.add_argument("--baseline")
    ap.add_argument("--out")
    a = ap.parse_args()

    rules = yaml.safe_load(open(a.rules, encoding="utf-8"))
    inv = load(a.inventory)
    fx = fixtures(inv)
    roles = rules["roles"]
    lines: list[str] = []
    problems = 0

    def say(s=""):
        lines.append(s)

    say(f"# Patch check: `{a.inventory.split('/')[-1]}`")
    say(f"Rules: `{a.rules}`. Inventory v{inv.get('pluginVersion')}, counts {inv.get('counts')}.")
    say()
    say("## Patch per role")
    say("| FID | Type | Mode | DMX | Expected | Status |")
    say("| --- | --- | --- | --- | --- | --- |")
    for role, r in roles.items():
        if not isinstance(r.get("fixtures"), list):
            continue
        dummies = set(r.get("dummies", []))
        for fid in r["fixtures"]:
            f = fx.get(fid)
            want_patch = None if fid in dummies else (r.get("patch") or {}).get(fid)
            exp = f"{r.get('ma_type', '?')} / {r.get('ma_mode', '?')} / {want_patch or 'no DMX'}"
            if not f:
                problems += 1
                say(f"| {fid} | – | – | – | {exp} | **missing** |")
                continue
            issues = []
            if r.get("ma_type") and f["type"] != r["ma_type"] and not (fid in dummies and f["type"] == "Dummy"):
                issues.append("type")
            if r.get("ma_mode") and f["mode"] != r["ma_mode"] and fid not in dummies:
                issues.append("mode")
            if (f["patch"] or None) != want_patch:
                issues.append("DMX")
            problems += bool(issues)
            status = ("**" + ", ".join(issues) + "**") if issues else "ok"
            if f["new"]:
                status += " (new fixture, no cloned data)"
            say(f"| {fid} | {f['type']} | {f['mode']} | {f['patch'] or '–'} | {exp} | {status} |")

    known = {fid for r in roles.values() if isinstance(r.get("fixtures"), list) for fid in r["fixtures"]}
    out_scope = {int(k): v for k, v in (rules.get("out_of_scope") or {}).items()}
    others = [fid for fid, f in sorted(fx.items()) if fid not in known and fid not in out_scope and f["patch"]]
    if others:
        say()
        say("**Patched FIDs outside the rules:** " + ", ".join(
            f"{fid} ({fx[fid]['type']}, {fx[fid]['patch']})" for fid in others))
    if out_scope:
        say()
        say("**Out of scope (not checked):** " + ", ".join(
            f"{fid} ({out_scope[fid]})" for fid in sorted(out_scope)))

    say()
    say("## Groups (contents as sets; order and grid come from the group builder)")
    sf = inv["subfixtures"]
    groups = {g["name"].replace(NBSP, " "): g for g in inv["groups"] if g.get("dataPool") == "Default"}
    side_of = {u["fid"]: u["side"] for u in units(rules)}
    row_of = {u["fid"]: u["row"] for u in units(rules)}
    seen, ok = set(), 0
    for rule in rules["groups"]:
        if "new" in rule:
            say(f"- `{rule['new']}` (new group): {'exists' if rule['new'] in groups else '**missing**'}")
            continue
        exp = set(resolve(rule["fixtures"], roles))
        if rule.get("side"):
            exp = {f for f in exp if side_of.get(f) == rule["side"]}
        if rule.get("row"):
            want = rule["row"] if isinstance(rule["row"], list) else [rule["row"]]
            exp = {f for f in exp if row_of.get(f) in want}
        for name in sorted(groups):
            if name in seen or not re.fullmatch(rule["match"], name):
                continue
            seen.add(name)
            act = {int(f) for x in groups[name].get("fixtures", [])
                   if (f := (sf.get(str(x["subfixture"])) or {}).get("fid")) and f.isdigit()}
            if act == exp:
                ok += 1
                continue
            miss, extra = sorted(exp - act), sorted(act - exp)
            def short(v):
                return (f"{v[0]}–{v[-1]} ({len(v)})" if len(v) > 6 else ", ".join(map(str, v))) or "–"
            say(f"- `{name}`: missing {short(miss)}; extra {short(extra)}")
    say(f"- {ok} groups match.")
    if rules.get("group_mirrors"):
        targets, _ = group_targets(rules, inv)
        mirrors = [m for m in targets if m["rule"].startswith("mirror of ")]
        bad = []
        for m in mirrors:
            g = groups.get(m["name"])
            want = sorted(f"{c['id']}@{c['x']}/{c['y']}" for c in m["cells"])
            have = sorted(f"{str((sf.get(str(x['subfixture'])) or {}).get('address', '?')).replace('Fixture ', '')}"
                          f"@{x.get('x')}/{x.get('y')}" for x in (g or {}).get("fixtures", []))
            if not g:
                bad.append(f"`{m['name']}` ({m['no']}) missing")
            elif have != want:
                bad.append(f"`{m['name']}`: grid {', '.join(have)} (want {', '.join(want)})")
        say(f"- Subfixture groups (group_mirrors): {len(mirrors) - len(bad)} of {len(mirrors)} as the rules"
            + ("; " + "; ".join(bad) if bad else "") + ".")

    pos_off = 0
    if rules.get("space3d"):
        say()
        say("## 3D positions (targets from space3d in the rules)")
        targets = positions3d(rules)
        rows = []
        for fid, t in sorted(targets.items()):
            f = fx.get(fid)
            if not f:
                continue
            cur = [num(v) for v in f["pos"] + f["rot"]]
            want = [t["x"], t["y"], t["z"], t["rx"], t["ry"], t["rz"]]
            if pos_diff(cur, want):
                def fmt(v):
                    return ", ".join("?" if x is None else f"{x:g}" for x in v[:3]) + " / " + \
                           ", ".join("?" if x is None else f"{x:g}" for x in v[3:])
                rows.append(f"| {fid} | {fmt(cur)} | {fmt(want)} |")
        pos_off = len(rows)
        if rows:
            say("| FID | Now: X, Y, Z (m) / rot (°) | Target |")
            say("| --- | --- | --- |")
            lines.extend(rows)
        say(f"- {len(targets) - pos_off} of {len(targets)} fixtures at the target"
            f"{' (WOT_Tools positions sets them)' if pos_off else ''}.")

    if a.baseline:
        base = load(a.baseline)
        po, pn = preset_counts(base), preset_counts(inv)
        say()
        say("## Presets with data per FID (baseline → now)")
        for role, r in roles.items():
            if isinstance(r.get("fixtures"), list):
                say(f"- **{role}:** " + ", ".join(
                    f"{fid} {po.get(str(fid), 0)}→{pn.get(str(fid), 0)}" for fid in r["fixtures"]))

    text = "\n".join(lines) + "\n"
    if a.out:
        open(a.out, "w", encoding="utf-8").write(text)
        print(f"written: {a.out}")
    else:
        print(text)
    print(f"{problems} patch problems, {pos_off} fixtures off their 3D target", file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
