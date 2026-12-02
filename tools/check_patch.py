#!/usr/bin/env python3
"""Check a WOT_Inventory JSON against a venue rules.yaml, and diff it with a baseline.

Usage:
    .venv/bin/python tools/check_patch.py venues/stavanger/rules.yaml INVENTORY.json \
        [--baseline BASELINE.json.gz] [--out report.md]

Read-only. Checks per role FID: fixture type, mode, DMX address, dummies unpatched;
group contents as sets (order is the group builder's job); preset data per FID
compared with the baseline. Needs PyYAML (tools/requirements.txt).
"""
from __future__ import annotations

import argparse
import collections
import gzip
import json
import re
import sys

import yaml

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
                             "pos": (p.get("POSX"), p.get("POSY"), p.get("POSZ"))}
    return out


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
    others = [fid for fid, f in sorted(fx.items()) if fid not in known and f["patch"]]
    if others:
        say()
        say("**Patched FIDs outside the rules:** " + ", ".join(
            f"{fid} ({fx[fid]['type']}, {fx[fid]['patch']})" for fid in others))

    say()
    say("## Groups (contents as sets; order and grid come from the group builder)")
    sf = inv["subfixtures"]
    groups = {g["name"].replace(NBSP, " "): g for g in inv["groups"] if g.get("dataPool") == "Default"}
    seen, ok = set(), 0
    for rule in rules["groups"]:
        if "new" in rule:
            say(f"- `{rule['new']}` (new group): {'exists' if rule['new'] in groups else '**missing**'}")
            continue
        exp = set(resolve(rule["fixtures"], roles))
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
    print(f"{problems} patch problems", file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
