#!/usr/bin/env python3
"""Rules engine, offline dry run: the venue's effect rules against an inventory's recipe lines.

Reads the rules (`effects`, `colour_by_role`, `roles`) and a WOT_Inventory JSON, and writes
  - a markdown report: per rule, every sequence recipe line it matches and what it would change,
    then the MAtricks lines on roles whose unit count changed that no rule covers yet;
  - a JSON plan with the changes of the rules that aren't check-only (for a plugin apply later).
Nothing here talks to onPC. Read only.

Usage: tools/recipes.py <rules.yaml> <inventory.json[.gz]> [--out report.md] [--plan plan.json]
"""
from __future__ import annotations

import argparse
import collections
import gzip
import json
import re
import sys
from pathlib import Path

import yaml

NBSP = " "
MKEYS = {"XGroup": "XGROUP", "XWings": "XWINGS", "XWidth": "XWIDTH", "XBlock": "XBLOCK",
         "X": "X", "XShuffle": "XSHUFFLE", "XShift": "XSHIFT"}
SHOWN = ["XGroup", "XWings", "XBlock", "XWidth", "X", "XShuffle"]
OWNER = re.compile(r"^(?P<pool>[^/]+)/Seq (?P<no>\d+) '(?P<seq>.*)'/Cue (?P<cue>\d+)/Part (?P<part>\d+)$")


def load(path: str) -> dict:
    op = gzip.open if path.endswith(".gz") else open
    with op(path, "rt", encoding="utf-8") as f:
        return json.load(f)


def norm(s: str | None) -> str:
    return (s or "").replace(NBSP, " ").strip()


def mval(props: dict, key: str):
    """MAtricks value as a number, or None when unset ("None", "", missing)."""
    v = props.get(MKEYS.get(key, key))
    if v in (None, "", "None"):
        return None
    try:
        f = float(str(v).split()[0])
        return int(f) if f == int(f) else f
    except ValueError:
        return v


def group_of(line: dict) -> str:
    ref = (line.get("refs") or {}).get("SELECTION") or {}
    if ref.get("name"):
        return norm(ref["name"])
    m = re.search(r"'(.*)'$", line["props"].get("SELECTION", ""))
    return norm(m.group(1)) if m else ""


def has_matricks(line: dict) -> bool:
    return any(mval(line["props"], k) is not None for k in ("XGroup", "XWings", "XBlock", "XWidth", "X"))


def matches(rule: dict, line: dict, group: str) -> bool:
    w = rule.get("where") or {}
    if w.get("groups") and group not in [norm(g) for g in w["groups"]]:
        return False
    for key, want in (w.get("matricks") or {}).items():
        have = mval(line["props"], key)
        if want is None:
            if have is not None:
                return False
        elif isinstance(want, list):
            if have not in want:
                return False
        elif have != want:
            return False
    if w.get("has_x") and mval(line["props"], "X") is None:
        return False
    if w.get("has_matricks") and not (has_matricks(line) or line["class"] == "PhaserRecipe"):
        return False
    return True


def change_for(rule: dict, line: dict) -> dict:
    out = {}
    for key, v in (rule.get("set") or {}).items():
        if mval(line["props"], key) != v:
            out[key] = v
    x = mval(line["props"], "X")
    if rule.get("map_x") and x is not None:
        new = {int(k): v for k, v in rule["map_x"].items()}.get(int(x))
        if new is None:
            out["X"] = "?"            # a step the map doesn't cover: flagged in the report
        elif new != x:
            out["X"] = new
    return out


def mstr(props: dict) -> str:
    parts = [f"{k} {mval(props, k)}" for k in SHOWN if mval(props, k) is not None]
    return ", ".join(parts) or "–"


def role_of(group: str, roles: dict) -> str | None:
    first = group.split(" ")[0] if group else ""
    return first if first in roles else None


def unit_count(role: str, roles: dict) -> int:
    f = roles[role].get("fixtures")
    if isinstance(f, str) and f.startswith("role:"):
        return unit_count(f[5:], roles)
    return len(f or [])


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("rules")
    ap.add_argument("inventory")
    ap.add_argument("--out")
    ap.add_argument("--plan")
    a = ap.parse_args()
    rules = yaml.safe_load(Path(a.rules).read_text(encoding="utf-8"))
    inv = load(a.inventory)
    roles = rules["roles"]

    lines, other_pools = [], collections.Counter()
    for l in inv["lines"]:
        m = OWNER.match(l["owner"])
        if not m:
            continue
        if m["pool"] != "Default":
            other_pools[m["pool"]] += 1
            continue
        l["_seq"], l["_no"] = m["seq"], int(m["no"])
        l["_cue"], l["_part"] = int(m["cue"]) / 1000, int(m["part"])
        l["_group"] = group_of(l)
        lines.append(l)

    out: list[str] = []
    say = out.append
    say(f"# Rules engine dry run: `{Path(a.inventory).name}`")
    say(f"Rules: `{a.rules}`. Offline (no onPC). {len(lines)} recipe lines in Default-pool sequences"
        + (f"; skipped: {', '.join(f'{n} in {p}' for p, n in other_pools.items())}" if other_pools else "") + ".")
    say("")
    say("Unit counts (design → now): " + ", ".join(
        f"{r} {roles[r].get('design_count', '?')} → {unit_count(r, roles)}" for r in roles) + ". Dummies count as units.")

    def cue(l):
        c = l["_cue"]
        return f"{int(c) if c == int(c) else c:g}"

    plan, covered = [], set()
    for rule in rules.get("effects") or []:
        if rule.get("manual") or not rule.get("where"):
            say("")
            say(f"## {rule['id']} (manual)")
            say(f"- {rule.get('note', '')}")
            continue
        hits = [l for l in lines if matches(rule, l, l["_group"])]
        check = bool(rule.get("check"))
        say("")
        say(f"## {rule['id']}{' (check only)' if check else ''}: {len(hits)} lines")
        if rule.get("note"):
            say(f"- {rule['note']}")
        if rule.get("set") or rule.get("map_x"):
            say(f"- Change: set {rule.get('set') or {}}" + (f", X map {rule['map_x']}" if rule.get("map_x") else ""))
        if rule.get("speed_scale"):
            locked = rule.get("step_locked") or []
            say(f"- Speed × {rule['speed_scale']} only for step-locked effects; listed so far: "
                f"{', '.join(locked) if locked else 'none (review the Preset/Speed columns below)'}.")
        if not hits:
            continue
        say("")
        say("| Sequence | Cue | Part | Line | Group | Class | Preset / values | Speed | MAtricks now | Change |")
        say("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
        for l in sorted(hits, key=lambda l: (l["_seq"], l["_cue"], l["_part"], l["index"])):
            covered.add(id(l))
            ch = change_for(rule, l)
            p = l["props"]
            say(f"| {l['_seq']} | {cue(l)} | {l['_part']} | {l['index']} | {l['_group']} | "
                f"{'phaser' if l['class'] == 'PhaserRecipe' else 'std'} | {norm(p.get('PRESET') or p.get('VALUES')) or '–'} | "
                f"{p.get('SPEEDX', '').strip() or '–'} | {mstr(p)} | "
                f"{'check' if check else (', '.join(f'{k} → {v}' for k, v in ch.items()) or 'none')} |")
            if ch and not check:
                plan.append({"rule": rule["id"], "owner": l["owner"], "index": l["index"], "line": l["name"],
                             "sequence": l["_seq"], "sequenceNo": l["_no"], "cue": l["_cue"], "part": l["_part"],
                             "group": l["_group"], "set": ch})

    # Colour per role: parts with a line on the role's groups that lack the colour line.
    for cr in rules.get("colour_by_role") or []:
        rx = re.compile(norm(cr["groups"]))
        want = re.search(r'"(.*)"', cr["add_line"]["preset"])
        want = want.group(1) if want else cr["add_line"]["preset"]
        parts = collections.defaultdict(list)
        for l in lines:
            if rx.fullmatch(l["_group"]):
                parts[l["owner"]].append(l)
        need = [(o, ls) for o, ls in parts.items()
                if not any(norm(x["props"].get("PRESET")) == want for x in ls)]
        say("")
        say(f"## colour-by-role {cr['role']}: add `{group_rx_text(cr)}` + {cr['add_line']['preset']} "
            f"to {len(need)} of {len(parts)} cue parts")
        say("- Parts that already have a line with that preset on these groups are left alone. Which group the new line "
            "uses is still open (the part's own BLINDER group, or BLINDER LIN).")
        by_seq = collections.Counter(ls[0]["_seq"] for _, ls in need)
        say("- " + ", ".join(f"{s} ({n})" for s, n in sorted(by_seq.items())))

    # Lines on changed roles with MAtricks that no rule covers.
    say("")
    say("## Not covered yet: MAtricks lines on roles whose count changed")
    changed = [r for r in roles if roles[r].get("design_count") and unit_count(r, roles) != roles[r]["design_count"]]
    counts = ", ".join(f"{r} ({roles[r]['design_count']} → {unit_count(r, roles)})" for r in changed)
    say(f"Roles: {counts}. Grouped by group and MAtricks; these need a rule or a look.")
    for r in changed:
        rows = collections.defaultdict(list)
        for l in lines:
            if id(l) in covered or role_of(l["_group"], roles) != r or not has_matricks(l):
                continue
            key = (l["_group"], mstr({k: v for k, v in l["props"].items() if k != "X"}))
            rows[key].append(l)
        n = sum(len(v) for v in rows.values())
        say("")
        say(f"### {r}: {n} lines")
        if not rows:
            continue
        say("| Group | MAtricks (without X) | Lines | X steps | Sequences |")
        say("| --- | --- | --- | --- | --- |")
        for (g, m), ls in sorted(rows.items(), key=lambda kv: (-len(kv[1]), kv[0])):
            xs = sorted({mval(l["props"], "X") for l in ls if mval(l["props"], "X") is not None})
            seqs = sorted({l["_seq"] for l in ls})
            say(f"| {g} | {m} | {len(ls)} | {', '.join(map(str, xs)) or '–'} | "
                f"{', '.join(seqs[:6])}{f' +{len(seqs) - 6}' if len(seqs) > 6 else ''} |")

    say("")
    say(f"## Plan: {len(plan)} line changes from rules that aren't check-only")
    by_rule = collections.Counter(p["rule"] for p in plan)
    say("- " + (", ".join(f"{k}: {v}" for k, v in by_rule.items()) or "none"))

    text = "\n".join(out) + "\n"
    if a.out:
        Path(a.out).write_text(text, encoding="utf-8")
        print(f"written: {a.out}")
    else:
        sys.stdout.write(text)
    if a.plan:
        Path(a.plan).write_text(json.dumps({"inventory": Path(a.inventory).name, "changes": plan},
                                           ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print(f"written: {a.plan}")
    print(f"{len(plan)} planned line changes: {dict(by_rule)}")
    return 0


def group_rx_text(cr: dict) -> str:
    return cr["groups"]


if __name__ == "__main__":
    sys.exit(main())
