"""Preset coverage check (read only): recipe lines whose preset has no values for a fixture type
in the line's group. Universal presets apply to every type and are not gaps; presets whose data
reads empty show up as gaps for every type (check those by hand).

Usage: .venv/bin/python tools/preset_coverage.py <WOT_inventory.json.gz>
"""
import json,gzip,collections,re,sys
inv=json.load(gzip.open(sys.argv[1]))
sf=inv['subfixtures']
def ftype(i):
    v=sf.get(str(i)) or {}
    return v.get('fixtureType')
def fid(i):
    v=sf.get(str(i)) or {}
    return v.get('fid') or v.get('address')
groups={}
for g in inv['groups']:
    if g['dataPool']=='Default': groups[g['name']]=g
presets={}
for p in inv['presetPools']:
    for pr in p['presets']:
        presets[(p['dataPool'],p['name'],pr['name'])]=pr
        presets.setdefault(('Default',p['index'],pr['no']),pr)
seqs={s['name']:s for s in inv['sequences']}
gaps=collections.defaultdict(list); nogroup=0; missing=collections.Counter()
for l in inv['lines']:
    r=l.get('refs') or {}
    if 'PRESET' not in r or 'SELECTION' not in r: continue
    g=groups.get(r['SELECTION']['name'])
    m=re.match(r"Preset (\d+)\.(\d+)$",r['PRESET'].get('addrNum',''))
    if not g or not m: nogroup+=1; continue
    key=('Default',int(m[1]),m[2]) if ('Default',int(m[1]),m[2]) in presets else None
    if not key:
        missing[r['PRESET']['addr']]+=1; continue
    cov=presets[key]['coverage']['byType']
    types=collections.Counter(ftype(f['subfixture']) for f in g['fixtures'])
    lack=[t for t in types if t and t not in cov and 'Dummy' not in t]
    if lack:
        gaps[(r['PRESET']['addr'],tuple(sorted(lack)))].append((l['owner'].split('/')[1] if '/' in l['owner'] else l['owner'], r['SELECTION']['name']))
print('lines without group/preset parse:',nogroup,'| presets not found:',dict(missing))
print('preset gaps:',len(gaps))
for (p,lack),users in sorted(gaps.items(),key=lambda x:-len(x[1])):
    seqn=sorted({u[0] for u in users})
    print(f"{p} | lacks {', '.join(lack)} | {len(users)} lines | groups {sorted({u[1] for u in users})} | {seqn[:6]}{'…' if len(seqn)>6 else ''}")
