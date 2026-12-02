#!/usr/bin/env python3
"""
gma3show.py - read-only inspection of grandMA3 .show files.

Reverse-engineered from grandMA3 2.5 show files (Dec 2026). This is NOT an MA
format spec: everything here is heuristic. Never write .show files with it.

Usage:
  python3 gma3show.py decode  SHOW.show OUT.bin
  python3 gma3show.py summary SHOW.show [--json OUT.json]
  python3 gma3show.py patch   SHOW.show
  python3 gma3show.py groups  SHOW.show
  python3 gma3show.py sequences SHOW.show [--pool Default]
  python3 gma3show.py recipes SHOW.show [--group WASH]
  python3 gma3show.py presets SHOW.show

Format notes (see docs/showfile-format.md):
  * Header "GMA3" + save history, then the body: a chain of LZ4 blocks.
    Each block = uint16 compressed size + raw LZ4 block, decoding to 32768
    bytes (last block shorter). Blocks are dependent (matches may reach back
    into earlier blocks' output), so decode into one growing buffer.
  * Decoded data is a tree of object records. Named objects carry:
      u32 handle, u32 aux, u16 name_len, name, u32 0x30, 48-byte base.
    A class marker (u16 len + class name) precedes a record whose class differs
    from its parent's default child class; "*" means the default class.
  * Recipe lines are named "[<group no> '<group>'/<preset no> '<preset>']".
"""
import argparse, bisect, json, re, struct, sys
from collections import Counter, defaultdict

BLOCK = 32768

# ---------------------------------------------------------------- decoding
def _lz4_block(src, i, end, out):
    while i < end:
        tok = src[i]; i += 1
        ll = tok >> 4
        if ll == 15:
            while True:
                b = src[i]; i += 1; ll += b
                if b != 255: break
        out += src[i:i + ll]; i += ll
        if i >= end: break
        off = src[i] | (src[i + 1] << 8); i += 2
        ml = tok & 15
        if ml == 15:
            while True:
                b = src[i]; i += 1; ml += b
                if b != 255: break
        ml += 4
        if off == 0 or off > len(out):
            raise ValueError("bad offset")
        s = len(out) - off
        if off >= ml:
            out += out[s:s + ml]
        else:
            for _ in range(ml): out.append(out[-off])
    return i

def _decode_from(raw, start):
    out = bytearray(); i = start; sizes = []
    while i + 2 <= len(raw):
        sz = raw[i] | (raw[i + 1] << 8); i += 2
        if sz == 0: break
        before = len(out)
        j = _lz4_block(raw, i, i + sz, out)
        if j != i + sz: raise ValueError("block overrun")
        sizes.append(len(out) - before)
        i += sz
    return out, sizes, i

def decode(raw):
    """Find the body start (just before the literal '\\x08\\x00ShowData') and decode."""
    if raw[:4] != b"GMA3":
        raise ValueError("not a grandMA3 show file")
    anchor = raw.find(b"\x08\x00ShowData")
    if anchor < 0: raise ValueError("ShowData anchor not found")
    for start in range(anchor - 8, anchor - 1):
        try:
            out, sizes, end = _decode_from(raw, start)
        except (ValueError, IndexError):
            continue
        if sizes and all(s == BLOCK for s in sizes[:-1]) and end == len(raw):
            return bytes(out)
    raise ValueError("could not find a consistent LZ4 block chain")

# ---------------------------------------------------------------- objects
def lp_strings(d, minlen=2):
    """All length-prefixed ASCII strings: [(offset_of_len, text)]."""
    res = []
    for m in re.finditer(rb"[\x20-\x7e]{%d,}" % minlen, d):
        s = m.start()
        if s >= 2:
            L = d[s - 2] | (d[s - 1] << 8)
            if minlen <= L <= len(m.group()) and L <= 255:
                res.append((s - 2, d[s:s + L].decode("latin1")))
    return res

def objects(d):
    """Named objects: [(rec_offset, handle, aux, name, name_end)]."""
    objs = []
    for m in re.finditer(rb"\x30\x00\x00\x00", d):
        e = m.start()
        for L in range(0, 200):
            s = e - L
            if s - 10 < 0: break
            if d[s - 2] | (d[s - 1] << 8) == L:
                try: nm = d[s:e].decode("utf8")
                except UnicodeDecodeError: break
                if any(ord(c) < 32 for c in nm): break
                h, aux = struct.unpack("<II", d[s - 10:s - 2])
                if h != 0 and aux < 100000:
                    objs.append((s - 10, h, aux, nm, e))
                break
    objs.sort()
    return objs

class Show:
    def __init__(self, path):
        self.path = path
        self.raw = open(path, "rb").read()
        self.d = decode(self.raw)
        self.lps = lp_strings(self.d)
        self.objs = objects(self.d)
        self._lp_off = [o for o, _ in self.lps]

    # first lp-string == text at or after offset
    def find_lp(self, text, after=0):
        i = bisect.bisect_left(self._lp_off, after)
        for o, s in self.lps[i:]:
            if s == text: return o
        return None

    def named(self, a, b):
        return [(o, h, aux, nm, e) for o, h, aux, nm, e in self.objs if a <= o < b and nm]

    def header_size(self, o):
        """Size field of the '*' class marker 55 bytes before a record (sequence detection)."""
        pre = self.d[max(0, o - 80):o]
        k = pre.rfind(b"\x01\x00\x2a")
        if k >= 0 and len(pre) - k == 55:
            return int.from_bytes(pre[k + 3:k + 7], "little")
        return None

    # ------------------------------------------------------------ regions
    def datapools(self):
        """[(name, start, end)] for each data pool, using 'Worlds' as pool start."""
        dp = self.find_lp("DataPools")
        if dp is None: return []
        starts = []
        o = dp
        while True:
            w = self.find_lp("Worlds", o + 1)
            if w is None: break
            # pool name = last non-section lp-string before 'Worlds'
            i = bisect.bisect_left(self._lp_off, w) - 1
            name = self.lps[i][1]
            starts.append((name, w))
            o = w
        pools = []
        for k, (name, s) in enumerate(starts):
            e = starts[k + 1][1] if k + 1 < len(starts) else len(self.d)
            pools.append((name, s, e))
        return pools

    def pool_section(self, pool, section, next_section):
        for name, s, e in self.datapools():
            if name == pool:
                a = self.find_lp(section, s)
                b = self.find_lp(next_section, a) if a else None
                if a and b and a < e: return a, min(b, e)
        return None

    # ------------------------------------------------------------ patch
    def patch(self):
        a = self.find_lp("Fixtures", self.find_lp("Stages") or 0)
        b = self.find_lp("DmxUniverses", a or 0)
        if a is None or b is None: return []
        fix = self.named(a, b)
        rows = []
        for k, (o, h, aux, nm, e) in enumerate(fix):
            end = fix[k + 1][0] if k + 1 < len(fix) else b
            seg = self.d[e:min(end, e + 0x400)]
            m = re.search(rb"\x02[\x02\x03\x43].\x00\xff{8}", seg, re.S)
            if not m:
                rows.append(dict(name=nm, handle=h, kind="subfixture/other")); continue
            # layout after the marker: FID, 0, 0, stage index, first channel index, footprint
            fid, _, _, idx, chan, foot = struct.unpack_from("<iiIIII", seg, m.end())
            rows.append(dict(name=nm, handle=h, fid=fid if fid > 0 else None,
                             footprint=foot if foot < 4096 else 0,
                             kind="fixture" if foot and foot < 4096 else "collect",
                             record_bytes=end - o))
        return rows

    # ------------------------------------------------------------ groups
    def groups(self, pool="Default"):
        r = self.pool_section(pool, "Groups", "Sequences")
        if not r: return []
        out = []
        for o, h, aux, nm, e in self.named(*r):
            pre = self.d[o - 600:o]
            k = pre.rfind(b"\x01\x00\x2a")
            body = pre[k + 7:-56] if k >= 0 else b""
            # heuristic: an empty selection ends with this 4-byte hash and nothing after it
            empty = body.endswith(bytes.fromhex("f8b585ce"))
            out.append(dict(name=nm, handle=h, empty_guess=empty))
        return out

    # ------------------------------------------------------------ sequences
    def sequences(self, pool="Default"):
        r = self.pool_section(pool, "Sequences", "Plugins")
        if not r: return []
        A, B = r
        sel = self.named(A, B)
        everything = [(o, nm) for o, h, aux, nm, e in self.objs if A <= o < B]
        seqs = [(o, nm or "(unnamed)") for o, nm in everything if (self.header_size(o) or 0) > 400]
        res = []
        for i, (o, nm) in enumerate(seqs):
            end = seqs[i + 1][0] if i + 1 < len(seqs) else B
            seg = self.d[o:end]
            inner = [(o2, n2) for o2, h2, a2, n2, e2 in sel if o < o2 < end]
            cues = [(o2, n2) for o2, n2 in inner if not n2.startswith("[")]
            lines = [n2 for o2, n2 in inner if n2.startswith("[") and "'" in n2]
            cue_stats = []
            for j, (co, cn) in enumerate(cues):
                cend = cues[j + 1][0] if j + 1 < len(cues) else end
                nrec = sum(1 for o2, n2 in inner if co < o2 < cend and n2.startswith("["))
                cue_stats.append(dict(name=cn, bytes=cend - co, recipe_lines=nrec))
            res.append(dict(
                name=nm, bytes=end - o,
                cue_headers=len(re.findall(rb"\x01\x00\x2a\x6c\x00\x00\x00", seg)),
                standard_recipes=seg.count(b"\x0e\x00StandardRecipe"),
                phaser_recipes=seg.count(b"\x0c\x00PhaserRecipe"),
                recipe_lines=lines, cues=cue_stats,
                # heuristic: a named cue with no recipe line and >1.5 KB likely holds stored values
                stored_value_cues=[c["name"] for c in cue_stats
                                   if c["recipe_lines"] == 0 and c["bytes"] > 1500]))
        return res

    # ------------------------------------------------------------ presets
    def presets(self, pool="Default"):
        r = self.pool_section(pool, "PresetPools", "Groups")
        if not r: return []
        return [dict(name=nm, handle=h) for o, h, aux, nm, e in self.named(*r)
                if not nm.startswith("[")]

RECIPE_RE = re.compile(r"\[(\d+) '([^']*)'(?:/(\d+) '([^']*)')?\]")

def recipe_table(seqs):
    rows = []
    for s in seqs:
        for l in s["recipe_lines"]:
            m = RECIPE_RE.match(l)
            if not m: continue
            rows.append(dict(sequence=s["name"], group_no=int(m.group(1)), group=m.group(2).replace("\xa0", " "),
                             preset_no=int(m.group(3)) if m.group(3) else None, preset=m.group(4)))
    return rows

# ---------------------------------------------------------------- CLI
def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=["decode", "summary", "patch", "groups", "sequences", "recipes", "presets"])
    ap.add_argument("show")
    ap.add_argument("out", nargs="?")
    ap.add_argument("--pool", default="Default")
    ap.add_argument("--group", default=None, help="filter recipes by group name substring")
    ap.add_argument("--json", default=None, help="write full result as JSON")
    a = ap.parse_args()

    if a.cmd == "decode":
        raw = open(a.show, "rb").read()
        open(a.out or a.show + ".bin", "wb").write(decode(raw))
        return
    sh = Show(a.show)
    result = None
    if a.cmd == "patch":
        result = sh.patch()
        for r in result:
            if r.get("kind") == "fixture":
                print(f"{str(r['fid']):>5}  {r['name']:<24} {r['footprint']:>4} ch")
            else:
                print(f"{'':>5}  {r['name']:<24} ({r['kind']})")
    elif a.cmd == "groups":
        result = sh.groups(a.pool)
        for g in result: print(f"{g['name']:<20} {'(empty?)' if g['empty_guess'] else ''}")
    elif a.cmd == "sequences":
        result = sh.sequences(a.pool)
        for s in result:
            print(f"{s['name'][:40]:40} cues~{s['cue_headers']:3} std={s['standard_recipes']:3} "
                  f"ph={s['phaser_recipes']:2} stored~{len(s['stored_value_cues'])}")
        print(len(result), "sequences")
    elif a.cmd == "recipes":
        result = recipe_table(sh.sequences(a.pool))
        if a.group: result = [r for r in result if a.group.lower() in r["group"].lower()]
        by = Counter((r["group_no"], r["group"]) for r in result)
        for (no, g), n in sorted(by.items(), key=lambda x: -x[1]): print(f"{no:>4} {g:<20} {n}")
        print(len(result), "recipe lines")
    elif a.cmd == "presets":
        result = sh.presets(a.pool)
        print(" | ".join(p["name"] for p in result))
    elif a.cmd == "summary":
        seqs = sh.sequences(a.pool)
        rec = recipe_table(seqs)
        result = dict(
            show=a.show, decoded_bytes=len(sh.d),
            datapools=[p[0] for p in sh.datapools()],
            fixtures=[r for r in sh.patch() if r.get("kind") == "fixture"],
            groups=sh.groups(a.pool),
            sequences=len(seqs), recipe_lines=len(rec),
            recipe_lines_by_group=Counter(r["group"] for r in rec).most_common(),
            stored_value_cues={s["name"]: s["stored_value_cues"] for s in seqs if s["stored_value_cues"]},
        )
        print(f"data pools: {', '.join(result['datapools'])}")
        print(f"fixtures: {len(result['fixtures'])}, groups: {len(result['groups'])}, "
              f"sequences: {result['sequences']}, recipe lines: {result['recipe_lines']}")
    if a.json and result is not None:
        json.dump(result, open(a.json, "w"), indent=1, ensure_ascii=False, default=str)

if __name__ == "__main__":
    main()
