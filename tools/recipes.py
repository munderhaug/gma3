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
import math
import re
import sys
from pathlib import Path

import yaml

from rig import group_targets, lua_str, write_block  # tools/rig.py, same folder

NBSP = " "
MKEYS = {"XGroup": "XGROUP", "XWings": "XWINGS", "XWidth": "XWIDTH", "XBlock": "XBLOCK",
         "X": "X", "XShuffle": "XSHUFFLE", "XShift": "XSHIFT", "Y": "Y", "YGroup": "YGROUP"}
SHOWN = ["XGroup", "XWings", "XBlock", "XWidth", "X", "XShuffle", "YGroup", "Y"]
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
    if w.get("sequences") and norm(line.get("_seq", "")) not in [norm(q) for q in w["sequences"]]:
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
    if w.get("has_step") and mval(line["props"], "X") is None and mval(line["props"], "Y") is None:
        return False
    if w.get("has_matricks") and not (has_matricks(line) or line["class"] == "PhaserRecipe"):
        return False
    return True


def steps_targets(rule: dict, line: dict) -> dict:
    """A step rule's full MAtricks target for one line: one grid column (axis X) or row (axis Y)
    per cue, the step taken from the cue's place in the sequence (line["_step"])."""
    st = rule["steps"]
    ax = st["axis"].upper()
    other = "Y" if ax == "X" else "X"
    return {f"{ax}Group": st["count"], ax: line["_step"], f"{other}Group": "None", other: "None",
            "XWings": "None", "XBlock": "None", "XShuffle": "None"}


def change_for(rule: dict, line: dict) -> dict:
    out = {}
    if rule.get("steps"):
        for key, v in steps_targets(rule, line).items():
            have = mval(line["props"], key)
            if v == "None" and have is None:
                continue
            if have != v:
                out[key] = v
        return out
    for key, v in (rule.get("set") or {}).items():
        have = mval(line["props"], key)
        if v == "None" and have is None:
            continue                       # already unset
        if have != v:
            out[key] = v
    x = mval(line["props"], "X")
    if rule.get("x_to_y") and x is not None:
        out["Y"], out["X"] = x, "None"     # the step moves from X to Y (rows instead of columns)
        return out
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
    ap.add_argument("--write", help="plugin file: regenerate its GENERATED bumps block")
    ap.add_argument("--baseline", help="inventory of the unpatched base show: design values for the phaser "
                    "rule and for coverage, so the plan stays the same after an apply")
    a = ap.parse_args()
    rules = yaml.safe_load(Path(a.rules).read_text(encoding="utf-8"))
    inv = load(a.inventory)
    roles = rules["roles"]
    base = {}
    if a.baseline:
        for bl in load(a.baseline)["lines"]:
            base[(bl["owner"], bl["index"])] = bl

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
        bl = base.get((l["owner"], l["index"]))
        l["_design"] = bl["props"] if bl and norm(bl["name"]) == norm(l["name"]) else None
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
    groups_by_name = {norm(g["name"]): g for g in inv.get("groups") or []}
    bump_seqs = {norm(b["sequence"]) for b in rules.get("bumps") or []}
    for rule in rules.get("effects") or []:
        if rule.get("manual") or not rule.get("where"):
            say("")
            say(f"## {rule['id']} (manual)")
            say(f"- {rule.get('note', '')}")
            continue
        hits = [l for l in lines if matches(rule, l, l["_group"])
                and not (rule.get("skip_bumps") and norm(l["_seq"]) in bump_seqs)]
        target_group = None
        if rule.get("steps"):              # step per cue: the cue's place in its sequence picks the step
            st = rule["steps"]
            target_group = groups_by_name.get(norm(st.get("group"))) if st.get("group") else None
            if st.get("group") and not target_group:
                raise SystemExit(f"{rule['id']}: group {st['group']!r} not in the inventory")
            by_seq = collections.defaultdict(set)
            for l in hits:
                by_seq[l["_seq"]].add(l["_cue"])
            for l in hits:
                order = st.get("order")
                order = order.get(l["_seq"], order.get("default")) if isinstance(order, dict) else order
                seq = step_order(order, st["count"])
                l["_step"] = seq[sorted(by_seq[l["_seq"]]).index(l["_cue"]) % st["count"]]
        for l in lines:                    # applied already: the base show's values still match
            if l["_design"] and matches(rule, {**l, "props": l["_design"]}, l["_group"]):
                covered.add(id(l))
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
            assign = None
            if target_group and norm(l["_group"]) != norm(target_group["name"]):
                assign = {"groupNo": int(target_group["no"]), "group": norm(target_group["name"]),
                          "toName": re.sub(r"^\[\d+ '[^']*'", f"[{target_group['no']} '{target_group['name']}'", l["name"])}
                # after the Assign every target is sent and read back (unset ones only if set now)
                ch = {k: v for k, v in steps_targets(rule, l).items() if not (v == "None" and mval(p, k) is None)}
            shown = ([f"group → {assign['group']}"] if assign else []) + [f"{k} → {v}" for k, v in ch.items()]
            say(f"| {l['_seq']} | {cue(l)} | {l['_part']} | {l['index']} | {l['_group']} | "
                f"{'phaser' if l['class'] == 'PhaserRecipe' else 'std'} | {norm(p.get('PRESET') or p.get('VALUES')) or '–'} | "
                f"{p.get('SPEEDX', '').strip() or '–'} | {mstr(p)} | "
                f"{'check' if check else (', '.join(shown) or 'none')} |")
            if ch and not check:
                plan.append({"rule": rule["id"], "owner": l["owner"], "index": l["index"], "line": l["name"],
                             "sequence": l["_seq"], "sequenceNo": l["_no"], "cue": l["_cue"], "part": l["_part"],
                             "group": l["_group"], "set": ch, **({"assign": assign} if assign else {}),
                             "from": {k: (p.get(MKEYS.get(k, k.upper())) or "None").strip() for k in ch}})

    plan += plan_phasers(rules, lines, plan, say, roles, covered, bool(base))
    bump_plan = plan_bumps(rules, inv, lines, say, covered)
    new_bumps = plan_new_bumps(rules, inv, lines, say)

    # Colour per role: parts with a line on the role's groups that lack the colour line.
    colour_plan = []
    for cr in rules.get("colour_by_role") or []:
        rx = re.compile(norm(cr["groups"]))
        skip_seqs = {norm(q) for q in cr.get("skip_sequences") or []}
        want = re.search(r'"(.*)"', cr["add_line"]["preset"])
        want = want.group(1) if want else cr["add_line"]["preset"]
        parts = collections.defaultdict(list)
        for l in lines:
            if rx.fullmatch(l["_group"]) and not norm(l["_seq"]) in skip_seqs:
                parts[l["owner"]].append(l)
        need = [(o, ls) for o, ls in parts.items()
                if not any(norm(x["props"].get("PRESET")) == want for x in ls)]
        off = {norm(v) for v in cr.get("skip_if_all_presets") or []}
        skipped = [(o, ls) for o, ls in need if off and all(norm(x["props"].get("PRESET")) in off for x in ls)]
        need = [(o, ls) for o, ls in need if (o, ls) not in skipped]
        pm = re.match(r'Preset (\d+)\."(.*)"', cr["add_line"]["preset"])
        for o, ls in sorted(need, key=lambda x: (x[1][0]["_seq"], x[1][0]["_cue"])):
            seen = []
            for x in sorted(ls, key=lambda x: x["index"]):
                gref = (x.get("refs") or {}).get("SELECTION") or {}
                gno = re.match(r"Group (\d+)$", gref.get("addrNum", ""))
                if gno and gno.group(1) not in seen:
                    seen.append(gno.group(1))
                    colour_plan.append({"role": cr["role"], "sequence": x["_seq"], "sequenceNo": x["_no"], "cue": x["_cue"],
                                        "part": x["_part"], "group": norm(gref.get("name")), "groupNo": int(gno.group(1)),
                                        "presetPool": int(pm.group(1)) if pm else None, "presetName": pm.group(2) if pm else want})
        say("")
        say(f"## colour-by-role {cr['role']}: add `{group_rx_text(cr)}` + {cr['add_line']['preset']} "
            f"to {len(need)} of {len(parts)} cue parts")
        say("- Parts that already have a line with that preset on these groups are left alone. Which group the new line "
            "uses is still open (the part's own BLINDER group, or BLINDER LIN).")
        by_seq = collections.Counter(ls[0]["_seq"] for _, ls in need)
        say("- " + ", ".join(f"{s} ({n})" for s, n in sorted(by_seq.items())))
        if skipped:
            say(f"- Skipped {len(skipped)} parts whose {cr['role']} lines only go to " + ", ".join(sorted(off)) + " (off cues): "
                + ", ".join(f"{ls[0]['_seq']} cue {ls[0]['_cue']:g}" for _, ls in skipped))
        say(f"- New line per part: the part's own {cr['role']} group (one line per group, appended last).")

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
        Path(a.plan).write_text(json.dumps({"inventory": Path(a.inventory).name, "changes": plan,
                                            "bumps": bump_plan},
                                           ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print(f"written: {a.plan}")
    if a.write:
        write_block(Path(a.write), "newbumps", lua_new_bumps(new_bumps, a.rules, a.inventory))
        write_block(Path(a.write), "bumps", lua_bumps(bump_plan, a.rules, a.inventory))
        write_block(Path(a.write), "recipes", lua_recipes(plan, a.rules, a.inventory))
        write_block(Path(a.write), "colourlines", lua_colourlines(colour_plan, a.rules, a.inventory))
        print(f"written: GENERATED bumps and recipes blocks in {a.write}")
    print(f"{len(plan)} planned line changes: {dict(by_rule)}")
    return 0


def step_order(order: str, n: int) -> list[int]:
    if order in ("sequential", "left_to_right", "top_down"):
        return list(range(1, n + 1))
    if order == "odd_even":                   # 1, 3, 5, ..., then 2, 4, 6, ...: on 4 1, 3, 2, 4
        return list(range(1, n + 1, 2)) + list(range(2, n + 1, 2))
    if order == "outer_centre":
        return [1] + ([n] if n > 1 else []) + list(range(2, n))
    if order == "outside_in":                 # 1, N, 2, N-1, ...: on 6 the base show's 1, 6, 2, 5, 3, 4
        out, lo, hi = [], 1, n
        while lo <= hi:
            out += [lo] if lo == hi else [lo, hi]
            lo, hi = lo + 1, hi - 1
        return out
    if order == "halves_first_last":          # per half: first, last, then the middle ones: on 6 1, 3, 2, 4, 6, 5
        if n % 2:
            raise SystemExit(f"bumps: halves_first_last needs an even step count, got {n}")
        h, out = n // 2, []
        for start in (1, h + 1):
            end = start + h - 1
            out += [start] + ([end] if end != start else []) + list(range(start + 1, end))
        return out
    raise SystemExit(f"bumps: unknown order {order!r}")


def plan_bumps(rules: dict, inv: dict, lines: list[dict], say, covered: set) -> list[dict]:
    """Rotating bumps: per role its own step count (grid columns / XWings), lcm(steps) cues."""
    if not rules.get("bumps"):
        return []
    targets, _ = group_targets(rules, inv)
    cols = {norm(t["name"]): len({c["x"] for c in t["cells"]}) for t in targets}
    out = []
    say("")
    say("## bumps: rotating bump sequences, each role on its own step count")
    say("- Each hit plays the next cue (Go+ then Off, Restart Mode Next Cue). Steps per role = grid columns / XWings; "
        "cues = lcm(steps). New cues are copies of cue 1 with Group and X set per line.")
    for b in rules["bumps"]:
        name = norm(b["sequence"])
        ls = [l for l in lines if norm(l["_seq"]) == name]
        if not ls:
            say(f"- **{name}: no recipe lines found**")
            continue
        for l in ls:
            covered.add(id(l))
        cues = sorted({l["_cue"] for l in ls})
        def key(l):
            return (l["_part"], l["_group"], norm(l["props"].get("PRESET") or l["props"].get("VALUES")))
        per_cue = {c: sorted(key(l) for l in ls if l["_cue"] == c) for c in cues}
        template = per_cue[cues[0]]
        if any(v != template for v in per_cue.values()):
            say(f"- **{name}: the cues hold different lines; not planned**")
            continue
        steps, problems = {}, []
        for part, g, _ in template:
            wings = {mval(l["props"], "XWings") or 1 for l in ls if l["_group"] == g}
            if len(wings) != 1 or g not in cols:
                problems.append(f"{g}: wings {sorted(wings, key=str)}, columns {cols.get(g)}")
                continue
            w = wings.pop()
            if cols[g] % w:
                problems.append(f"{g}: {cols[g]} columns don't split into {w} wings")
                continue
            steps[g] = cols[g] // w
        if problems:
            say(f"- **{name}: not planned:** " + "; ".join(problems))
            continue
        n = math.lcm(*steps.values())
        orders = {g: step_order(b["order"], s) for g, s in steps.items()}
        say("")
        say(f"### {name}: {len(cues)} → {n} cues ({b['order']}; "
            + ", ".join(f"{g} {s} steps" for g, s in steps.items()) + ")")
        groups = list(dict.fromkeys(g for _, g, _ in template))
        say("| Cue | " + " | ".join(groups) + " |")
        say("| --- |" + " --- |" * len(groups))
        now = {(l["_cue"], l["_group"]): mval(l["props"], "X") for l in ls}
        cue_rows = []
        for k in range(1, n + 1):
            cells, sets = [], []
            for g in groups:
                x = orders[g][(k - 1) % steps[g]]
                was = now.get((float(k), g))
                cells.append(f"X {x}" + (f" (was {was})" if was is not None and was != x else "")
                             + ("" if k <= len(cues) else " new"))
                sets.append({"group": g, "XGroup": steps[g], "X": x})
            cue_rows.append({"cue": k, "new": k > len(cues), "lines": sets})
            say(f"| {k} | " + " | ".join(cells) + " |")
        seq_no = ls[0]["_no"]
        out.append({"sequence": name, "sequenceNo": seq_no, "cuesNow": len(cues), "cues": n,
                    "copyFrom": int(cues[0]), "parts": sorted({p for p, _, _ in template}),
                    "steps": steps, "order": b["order"], "plan": cue_rows})
    return out


def lua_bumps(bump_plan: list[dict], rules_path: str, inv_path: str) -> str:
    out = [f"-- BEGIN GENERATED: bumps (tools/recipes.py {rules_path} {Path(inv_path).name} --write)",
           "-- Per sequence: cue count now and planned, the cue new cues copy, and per cue the Group/X per line group.",
           "local BUMP_TARGETS = {"]
    for b in bump_plan:
        out.append(f"  {{ sequence = {lua_str(b['sequence'])}, no = {b['sequenceNo']}, cuesNow = {b['cuesNow']}, "
                   f"cues = {b['cues']}, copyFrom = {b['copyFrom']}, plan = {{")
        for c in b["plan"]:
            ls = ", ".join(f"{{ group = {lua_str(l['group'])}, xgroup = {l['XGroup']}, x = {l['X']} }}" for l in c["lines"])
            out.append(f"    {{ cue = {c['cue']}, lines = {{ {ls} }} }},")
        out.append("  } },")
    out += ["}", "-- END GENERATED: bumps"]
    return "\n".join(out)


def num(v):
    """Leading number of a property value ("2.00", "120.00 BPM"), or None."""
    m = re.match(r"\s*(-?\d+(?:\.\d+)?)", str(v or ""))
    return float(m.group(1)) if m else None


def clean(x: float):
    x = round(x, 4)
    return int(x) if x == int(x) else x


def plan_phasers(rules: dict, lines: list[dict], plan: list[dict], say, roles: dict, covered: set,
                 base: bool = False) -> list[dict]:
    """Width and timing of phasers on roles whose count changed (rules: phaser_scaling)."""
    ps = rules.get("phaser_scaling")
    if not ps:
        return []
    locked = {norm(x).lower() for x in ps.get("step_locked_shapes") or []}
    smooth = {norm(x).lower() for x in ps.get("smooth_shapes") or []}
    bump_seqs = {norm(b["sequence"]) for b in rules.get("bumps") or []}
    out, rows = [], []
    for l in sorted(lines, key=lambda l: (l["_seq"], l["_cue"], l["_part"], l["index"])):
        r = role_of(l["_group"], roles)
        if l["class"] != "PhaserRecipe" or r not in (ps.get("roles") or []):
            continue
        if ps.get("skip_bumps") and norm(l["_seq"]) in bump_seqs:
            continue
        n, new_n = roles[r].get("design_count"), unit_count(r, roles)
        cur = l["props"]
        if base and not l["_design"]:
            rows.append((l, norm(cur.get("SHAPE")), "?", None, None, 1, n, new_n, None, None, "", {},
                         ["no base-show line to take design values from: by hand"]))
            continue
        p = l["_design"] or cur                          # design values: the plan stays the same after an apply
        g_old = mval(p, "XGroup")
        wings = mval(p, "XWings") or 1
        shape = norm(p.get("SHAPE") or p.get("VALUES") or p.get("PRESET"))
        sets, notes = {}, []
        g_new = g_old
        if g_old is None:
            pass                                         # per unit: scales by itself
        elif n % g_old == 0 and (g_old * new_n) % n == 0:
            g_new = g_old * new_n // n
            if g_new != mval(cur, "XGroup"):
                sets["XGroup"] = g_new
        else:
            notes.append(f"Group {g_old} doesn't split {n} units evenly: width left as is")
        steps_old = min(g_old, n / wings) if g_old else n / wings
        steps_new = min(g_new, new_n / wings) if g_new else new_n / wings
        ratio = steps_new / steps_old
        measure, speed, master = num(p.get("MEASURE")), num(p.get("SPEEDX")), norm(p.get("SPEEDMASTEROVERRIDE"))
        master = "" if master in ("", "None") else master
        kind = "step" if shape.lower() in locked else "smooth" if shape.lower() in smooth else "?"
        def differs(key, target):
            now = num(cur.get(key.upper()))
            return now is None or abs(now - target) > 0.006
        if kind == "step" and ratio != 1:
            if measure:
                if differs("Measure", measure * ratio):
                    sets["Measure"] = clean(measure * ratio)
            elif not master:
                if differs("SpeedX", speed / ratio):
                    sets["SpeedX"] = clean(speed / ratio)
            else:
                notes.append("no Measure on the line and a speed master: timing by hand")
        elif kind == "?":
            notes.append(f"shape {shape!r} not classified: timing by hand")
        covered.add(id(l))
        rows.append((l, shape, kind, g_old, g_new, wings, steps_old, steps_new, measure, speed, master, sets, notes))
        if sets:
            out.append({"rule": "phaser-scaling", "owner": l["owner"], "index": l["index"], "line": l["name"],
                        "sequence": l["_seq"], "sequenceNo": l["_no"], "cue": l["_cue"], "part": l["_part"],
                        "group": l["_group"], "set": sets,
                        "from": {k: (cur.get(k.upper()) or "").strip() for k in sets}})
    say("")
    say(f"## phaser-scaling: {len(rows)} phasers on {', '.join(ps.get('roles') or [])}, {len(out)} to change")
    say("- Width keeps the design's units per step; step-locked shapes keep the design's step length "
        "(Measure x new/old steps); smooth shapes keep their cycle. Spots are the reference and stay.")
    say("")
    say("| Sequence | Cue | Group | Shape | Kind | Group (Wings) | Steps | Measure | Speed | Change | Note |")
    say("| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for (l, shape, kind, g_old, g_new, wings, so, sn, measure, speed, master, sets, notes) in rows:
        gw = (f"{g_old}" if g_old == g_new else f"{g_old} -> {g_new}") if g_old else "per unit"
        if wings != 1:
            gw += f" (W{wings})"
        say(f"| {l['_seq']} | {l['_cue']:g} | {l['_group']} | {shape} | {kind} | {gw} | {so:g} -> {sn:g} | "
            f"{measure if measure is not None else '–'} | {f'{speed:g}' if speed else '–'}{' ' + master if master else ''} | "
            f"{', '.join(f'{k} -> {v}' for k, v in sets.items()) or 'keep'} | {'; '.join(notes)} |")
    return out


def lua_recipes(plan: list[dict], rules_path: str, inv_path: str) -> str:
    out = [f"-- BEGIN GENERATED: recipes (tools/recipes.py {rules_path} {Path(inv_path).name} --write)",
           "-- Per recipe line: sequence, cue, part (Index), line (Index), line name, and per property the",
           "-- value the inventory read (from) and the target (to). The plugin changes a line only while it holds from.",
           "local RECIPE_TARGETS = {"]
    for c in plan:
        sets = ", ".join(f"{{ prop = {lua_str(k)}, from = {lua_str(c['from'][k])}, to = {lua_str(v) if isinstance(v, str) else v} }}" for k, v in c["set"].items())
        out.append(f"  {{ rule = {lua_str(c['rule'])}, sequence = {lua_str(c['sequence'])}, no = {c['sequenceNo']}, "
                   f"cue = {c['cue']:g}, part = {c['part']}, line = {c['index']}, name = {lua_str(c['line'])}, "
                   f"sets = {{ {sets} }}"
                   + (f", assign = {{ groupNo = {c['assign']['groupNo']}, group = {lua_str(c['assign']['group'])}, "
                      f"toName = {lua_str(c['assign']['toName'])} }}" if c.get("assign") else "") + " },")
    out += ["}", "-- END GENERATED: recipes"]
    return "\n".join(out)


def plan_new_bumps(rules: dict, inv: dict, lines: list[dict], say) -> list[dict]:
    """New bumps copied from an existing one: keep its first `cues` cues, then per cue either one MAtricks
    step (`steps`) or its own group (`groups`, in cue order: the line moves there, its MAtricks cleared)."""
    out = []
    used = {int(s["no"]): norm(s["name"]) for s in inv["sequences"] if s["dataPool"] == "Default"}
    say("")
    say(f"## New bumps: {len(rules.get('new_bumps') or [])}")
    for nb in rules.get("new_bumps") or []:
        src = [l for l in lines if norm(l["_seq"]) == norm(nb["from"])]
        if not src:
            raise SystemExit(f"new_bumps {nb['name']}: no sequence {nb['from']!r}")
        cues = sorted({l["_cue"] for l in src if l["_cue"] >= 1})
        if len(cues) < nb["cues"]:
            raise SystemExit(f"new_bumps {nb['name']}: {nb['from']} has only {len(cues)} cues")
        keep, drop = cues[:nb["cues"]], cues[nb["cues"]:]
        if nb["seq"] in used and used[nb["seq"]] != norm(nb["name"]):
            raise SystemExit(f"new_bumps {nb['name']}: Sequence {nb['seq']} is {used[nb['seq']]!r}")
        st = nb.get("steps")
        groups_by_name = {norm(g["name"]): g for g in inv.get("groups") or []}
        if st:
            order = step_order(st["order"], st["count"])
            rule = {"steps": st}
        else:
            if len(nb["groups"]) != nb["cues"]:
                raise SystemExit(f"new_bumps {nb['name']}: {len(nb['groups'])} groups for {nb['cues']} cues")
            targets = []
            for gname in nb["groups"]:
                g = groups_by_name.get(norm(gname))
                if not g:
                    raise SystemExit(f"new_bumps {nb['name']}: no group {gname!r}")
                targets.append(g)
        tl = []
        for l in sorted(src, key=lambda l: (l["_cue"], l["_part"], l["index"])):
            if l["_cue"] not in keep or (mval(l["props"], "X") is None and mval(l["props"], "Y") is None):
                continue
            k = keep.index(l["_cue"])
            t = {"cue": l["_cue"], "part": l["_part"], "line": l["index"], "name": l["name"]}
            if st:
                l2 = {**l, "_step": order[k % st["count"]]}
                t["set"] = {key: v for key, v in steps_targets(rule, l2).items()
                            if not (v == "None" and mval(l["props"], key) is None) and mval(l["props"], key) != v}
            else:
                g = targets[k]
                t["assign"] = {"groupNo": int(g["no"]), "group": norm(g["name"]),
                               "toName": re.sub(r"^\[\d+ '[^']*'", f"[{g['no']} '{g['name']}'", l["name"])}
                t["set"] = {key: "None" for key in ("X", "XGroup", "XWings", "XBlock", "XShuffle", "Y", "YGroup")
                            if mval(l["props"], key) is not None}
            tl.append(t)
        if len(tl) != len(keep):
            raise SystemExit(f"new_bumps {nb['name']}: {len(tl)} step lines for {len(keep)} cues")
        out.append({"name": nb["name"], "no": nb["seq"], "from": norm(nb["from"]), "fromNo": src[0]["_no"],
                    "delete": drop, "exists": nb["seq"] in used, "lines": tl})
        say(f"- {nb['name']} (Sequence {nb['seq']}{', exists' if nb['seq'] in used else ''}): copy of "
            f"{nb['from']} (Sequence {src[0]['_no']}), cues {', '.join(f'{c:g}' for c in keep)} kept"
            + (f", {', '.join(f'{c:g}' for c in drop)} deleted" if drop else "") + "; "
            + "; ".join(f"cue {t['cue']:g}: " + ", ".join(([f"group {t['assign']['group']}"] if t.get("assign") else [])
                                                         + [f"{k} {v}" for k, v in t["set"].items()]) for t in tl))
    return out


def lua_new_bumps(plan: list[dict], rules_path: str, inv_path: str) -> str:
    out = [f"-- BEGIN GENERATED: newbumps (tools/recipes.py {rules_path} {Path(inv_path).name} --write)",
           "-- New bumps: copy of `from` (fromNo) at Sequence no, renamed, cues in `delete` deleted, then per step",
           "-- line (cue, part Index, line Index, name as copied) the MAtricks targets.",
           "local NEW_BUMPS = {"]
    for b in plan:
        ls = []
        for t in b["lines"]:
            sets = ", ".join(f"{{ prop = {lua_str(k)}, to = {lua_str(v) if isinstance(v, str) else v} }}" for k, v in t["set"].items())
            asg = (f", assign = {{ groupNo = {t['assign']['groupNo']}, group = {lua_str(t['assign']['group'])}, "
                   f"toName = {lua_str(t['assign']['toName'])} }}") if t.get("assign") else ""
            ls.append(f"      {{ cue = {t['cue']:g}, part = {t['part']}, line = {t['line']}, name = {lua_str(t['name'])}, sets = {{ {sets} }}{asg} }},")
        out.append(f"  {{ name = {lua_str(b['name'])}, no = {b['no']}, from = {lua_str(b['from'])}, fromNo = {b['fromNo']}, "
                   f"delete = {{ {', '.join(f'{c:g}' for c in b['delete'])} }}, lines = {{")
        out += ls
        out.append("  } },")
    out += ["}", "-- END GENERATED: newbumps"]
    return "\n".join(out)


def lua_colourlines(plan: list[dict], rules_path: str, inv_path: str) -> str:
    out = [f"-- BEGIN GENERATED: colourlines (tools/recipes.py {rules_path} {Path(inv_path).name} --write)",
           "-- Per cue part: the role group that gets a colour line (appended last) and the colour preset.",
           "local COLOUR_LINES = {"]
    for c in plan:
        out.append(f"  {{ role = {lua_str(c['role'])}, sequence = {lua_str(c['sequence'])}, no = {c['sequenceNo']}, "
                   f"cue = {c['cue']:g}, part = {c['part']}, group = {lua_str(c['group'])}, groupNo = {c['groupNo']}, "
                   f"presetPool = {c['presetPool']}, presetName = {lua_str(c['presetName'])} }},")
    out += ["}", "-- END GENERATED: colourlines"]
    return "\n".join(out)


def group_rx_text(cr: dict) -> str:
    return cr["groups"]


if __name__ == "__main__":
    sys.exit(main())
