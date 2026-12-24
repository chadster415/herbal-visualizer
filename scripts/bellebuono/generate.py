"""Build Bellebuono rows from parsed.json + config.py and write the content migrations.

Run: python3 parse.py && python3 generate.py [--report]
"""
import json
import re
import subprocess
import sys
from collections import OrderedDict, defaultdict
from pathlib import Path

import config as C
from parse import tiers_in

HERE = Path(__file__).parent
MIG = HERE.parent.parent / 'supabase' / 'migrations'
PSQL = ['/opt/homebrew/Cellar/libpq/18.6/bin/psql', '-h', '127.0.0.1', '-p', '54322', '-U', 'postgres', '-d', 'postgres', '-Atc']

parsed = json.load(open(HERE / 'parsed.json'))
DB = {h['id']: h for h in json.load(open(HERE / 'db_herbs.json'))}
problems = []


def q(sql):
    return subprocess.run(PSQL + [sql], capture_output=True, text=True, env={'PGPASSWORD': 'postgres'}).stdout.strip()


EXISTING_DISORDERS = set(tuple(r.split('|')) for r in q(
    "SELECT d.name || '|' || b.name FROM herbal.disorders d JOIN herbal.body_systems b ON b.id=d.body_system_id WHERE NOT d.is_case_study").split('\n'))
SYSTEMS = set(q('SELECT name FROM herbal.body_systems').split('\n'))


# ---------------------------------------------------------------- herbs

def herb_key(ref):
    """id or NEW_HERBS key -> (latin, part, common)"""
    if isinstance(ref, str):
        lat, com, part = C.NEW_HERBS[ref]
        return (lat, part, com)
    h = DB[ref]
    return (h['l'], h['p'], h['c'])


def norm_name(s):
    s = s.strip().strip('.').strip().lower()
    s = re.sub(r'\s+', ' ', s)
    return s


def resolve(name, section=None, latin=None):
    n = norm_name(name)
    if section and (section, n) in C.SECTION_ALIAS:
        return C.SECTION_ALIAS[(section, n)]
    if latin and (n, latin.strip()) in C.ALIAS_BY_LATIN:
        return C.ALIAS_BY_LATIN[(n, latin.strip())]
    return C.ALIAS.get(n)


# longest-first patterns for scanning prose
MENTION_NAMES = sorted((k for k, v in C.ALIAS.items() if v and k not in C.MENTION_SKIP), key=len, reverse=True)
MENTION_RE = re.compile(r'(?<![\w’-])(' + '|'.join(re.escape(k) for k in MENTION_NAMES) + r')(?![\w-])', re.I)


def mentions(text, section):
    out = []
    for m in MENTION_RE.finditer(text):
        ids = resolve(m.group(1), section)
        if ids:
            out.extend(ids)
    return out


def sentences(text):
    return [s for s in re.split(r'(?<=[.!?;])(?<!St\.)(?<!spp\.)(?<!Dr\.)\s+(?=[A-Z“])', text) if s]


# ---------------------------------------------------------------- bullets

def bullet_head(text):
    m = re.match(r'^(.{1,170}?):\s', text)
    if m and ('(' in m.group(1) or len(m.group(1).split()) <= 7):
        return m.group(1), text[m.end():]
    m = re.match(r'^([^()]+\([^)]*\)(?:\s*(?:and|,)\s*[^()]+\([^)]*\))*(?:\s+(?:leaf|root|bark))?)', text)
    if m:
        return m.group(1), text[m.end():].strip()
    if len(text.split()) <= 4:
        return text, ''
    return None, text


def head_herbs(head, section):
    """-> list of (ids, book_name) or None when the head is not purely herbs"""
    found = re.findall(r'([^(),]+?)\s*\(([^)]*)\)\s*(leaf|root|bark)?', head)
    pairs = []
    if found:
        rest = re.sub(r'\([^)]*\)', '', head)
        for nm, lat, part in found:
            nm = re.sub(r'^(and|or)\s+', '', nm.strip())
            pairs.append((nm + (' ' + part if part else ''), lat))
    else:
        pairs = [(x, None) for x in re.split(r',\s*|\s+and\s+', head) if x.strip()]
    out = []
    for nm, lat in pairs:
        ids = resolve(nm, section, lat)
        if ids is None:
            return None
        out.append((ids, norm_name(nm)))
    return out


# ---------------------------------------------------------------- formulas

ING = re.compile(r'^(\d+(?:\s*to\s*\d+)?|½(?:\s*to\s*\d+)?)\s+(parts?\s+)?(.+)$')


def parse_formula(b, section):
    title = b['title']
    instr = []
    m = re.search(r'\s*\((as [^)]*)\)\s*$', title)
    if m:
        title = title[:m.start()].strip()
        prep = m.group(1)
        instr.append(prep[0].upper() + prep[1:] + '.')
    if b['instructions']:
        instr.append(b['instructions'])
    rows, extra = [], []
    for ord_, ing in enumerate(b['ingredients']):
        m = ING.match(ing)
        qty, partword, rest = m.group(1), (m.group(2) or '').strip(), m.group(3)
        parts = f'{qty} {partword}'.strip() if partword else qty
        note_paren = None
        pm = re.search(r'\s*[\(\[](.*)[\)\]]\s*(oil|extract)?$', rest)
        name_txt = rest
        if pm:
            note_paren = pm.group(1)
            name_txt = rest[:pm.start()] + (' ' + pm.group(2) if pm.group(2) else '')
        # bracketed corollary placeholder: "[corollary treatment: wild cherry for cough, goldenseal for congestion, etc.]"
        if rest.startswith('['):
            ids = mentions(rest, section)
            for hid in ids:
                rows.append({'herb': hid, 'parts': parts, 'note': rest.strip('[]'), 'ord': ord_})
            continue
        alts = re.split(r'\s+or\s+', name_txt.strip())
        resolved = []
        for a in alts:
            ids = resolve(a, section)
            if ids is None:
                # "oatstraw or oats milky tops" style keys
                ids = resolve(name_txt, section)
                if ids is not None:
                    resolved = [(ids, name_txt)]
                    break
            resolved.append((ids, a))
        if any(ids is None or ids == [] for ids, _ in resolved):
            extra.append(f'{parts} {rest}'.replace('  ', ' '))
            continue
        multi = len(resolved) > 1 or any(len(ids) > 1 for ids, _ in resolved)
        seen = set()
        for ids, a in resolved:
            for hid in ids:
                if hid in seen:
                    continue
                seen.add(hid)
                lat, part, com = herb_key(hid)
                plain = norm_name(a) in (com.lower(), f'{com.lower()} {part or ""}'.strip())
                note = None
                if multi or not plain or note_paren:
                    note = rest
                rows.append({'herb': hid, 'parts': parts, 'note': note, 'ord': ord_})
    if extra:
        instr.append('Also includes: ' + '; '.join(extra) + '.')
    return {'title': title, 'instructions': ' '.join(instr), 'herbs': rows}


# ---------------------------------------------------------------- sections

class Target:
    def __init__(self):
        self.notes = []                    # (heading, text)
        self.herbs = OrderedDict()         # herb id -> {tiers, group, desc, mention}
        self.formulas = []

    def add_herb(self, hid, tiers, group, desc, mention):
        cur = self.herbs.get(hid)
        if cur is None:
            self.herbs[hid] = {'tiers': set(tiers), 'group': group, 'desc': desc, 'mention': mention}
            return
        cur['tiers'] |= set(tiers)
        if desc and not cur['desc']:
            cur['desc'] = desc
            cur['group'] = group
            cur['mention'] = False
        elif desc and desc not in cur['desc']:
            cur['desc'] += '\n\n' + desc


disorders = OrderedDict()   # (name, system) -> Target
systems = OrderedDict()     # system -> Target


def target(ref):
    if ref[0] == 'SYSTEM':
        return systems.setdefault(ref[1], Target())
    if ref not in EXISTING_DISORDERS and ref not in [tuple(x) for x in C.NEW_DISORDERS]:
        problems.append(f'unknown disorder {ref}')
    return disorders.setdefault(ref, Target())


def ctx_override(key, text):
    for (k, prefix), tiers in C.CTX_TIERS.items():
        if k == key and text.startswith(prefix):
            return tiers
    return None


def last_tier_sentence(text):
    t = []
    for s in sentences(text):
        st = tiers_in(s)
        if st:
            t = st
    return t


for sec in parsed['sections']:
    key = sec['key']
    if key.startswith('sys:'):
        continue
    cfg = C.SECTIONS[key]
    prim = target(cfg['primary'])
    also = [target(a) for a in cfg.get('also', [])]
    base_heading = cfg.get('heading') or sec['title']
    heading = base_heading
    ctx = []
    group = None
    after_heading = False

    def herb_row(hid, tiers, grp, desc, mention):
        prim.add_herb(hid, tiers, grp, desc, mention)
        for t in also:
            t.add_herb(hid, tiers, grp, desc, mention)

    def scan_prose(text, para_tiers=None, fallback=None):
        """mentions in prose, tiers sentence by sentence (single-tier context carries forward)"""
        carry = []
        for s in sentences(text):
            st = tiers_in(s)
            use = para_tiers if para_tiers is not None else (st or (carry if len(carry) == 1 else (fallback or [])))
            for hid in mentions(s, key):
                herb_row(hid, use, group, None, True)
            carry = st          # a single stated tier carries to the next sentence only

    for b in sec['blocks']:
        t = b['type']
        if t in ('blank', 'title', 'formulas_header'):
            continue
        if t == 'heading':
            after_heading = True
            group = b['text']
            heading = b['text'] if base_heading == sec['title'] else f"{base_heading}: {b['text']}"
            ov = ctx_override(key, b['text'])
            tt = tiers_in(b['text'])
            if ov is not None:
                ctx = ov
            elif tt:
                ctx = tt
            elif not cfg.get('sticky'):
                ctx = []
            scan_prose(b['text'], ctx if not tt else None)
            continue
        if t == 'prose':
            if b['text'].endswith(':') and len(b['text']) <= 130 and not after_heading:
                group = b['text'].rstrip(':').strip()
            elif not after_heading:
                group = None
            after_heading = False
            prim.notes.append((heading, b['text']))
            ov = ctx_override(key, b['text'])
            lt = last_tier_sentence(b['text'])
            new_ctx = ov if ov is not None else (lt or (ctx if cfg.get('sticky') else []))
            scan_prose(b['text'], ov, new_ctx if cfg.get('sticky') else None)
            ctx = new_ctx
            for (k, prefix), after in C.CTX_AFTER.items():
                if k == key and b['text'].startswith(prefix):
                    ctx = after
            continue
        if t == 'bullet':
            after_heading = False
            head, body = bullet_head(b['text'])
            herbs = head_herbs(head, key) if head else None
            if herbs:
                own = tiers_in(b['text'])
                for ids, nm in herbs:
                    tiers = C.BULLET_TIERS.get((key, nm)) or own or ctx
                    for hid in ids:
                        herb_row(hid, tiers, group, b['text'], False)
            else:
                # action-group bullet ("Astringents: lady's mantle, ...") or prose-like bullet: keep as a note
                prim.notes.append((heading, b['text']))
                label = head if head and len(head.split()) <= 6 else group
                ov = ctx_override(key, b['text'])
                saved = group
                group = label
                scan_prose(body or b['text'], ov if ov is not None else (ctx if not last_tier_sentence(b['text']) else None))
                group = saved
            continue
        if t == 'formula':
            f = parse_formula(b, key)
            dests = []
            only = False
            for rx, extra, only_flag in cfg.get('formulas', []):
                if re.search(rx, f['title']):
                    dests.extend(extra)
                    only = only or only_flag
            if cfg.get('formulas_to'):
                dests = list(cfg['formulas_to'])
                only = True
            if not only:
                if cfg['primary'][0] == 'SYSTEM':
                    problems.append(f'formula in system section {key}')
                dests = [cfg['primary']] + dests
            for d in dests:
                target(d).formulas.append(f)
            continue
        problems.append(f'unhandled block {key} {t}')

# ---------------------------------------------------------------- glossary / tonics / UpS

glossary = []
for e in parsed['glossary']:
    ids = C.ALIAS.get(norm_name(e['name']))
    if not ids:
        problems.append(f"glossary herb {e['name']}")
        continue
    content = f"{e['name'][0].upper() + e['name'][1:]} ({e['latin']})\n" + '\n'.join(f'{k}: {v}' for k, v in e['fields'])
    for hid in ids:
        glossary.append((hid, content))

tonic_rows = []   # (system, hid, group, desc)
for it in parsed['tonics_by_system']['items']:
    sysmap = C.TONIC_SYSTEMS.get((it['system'], it['subgroup'])) or C.TONIC_SYSTEMS.get((it['system'], None))
    if not sysmap:
        problems.append(f"tonic system {it['system']} / {it['subgroup']}")
        continue
    raw = it['herb']
    m = re.match(r'^(.*?)\s*\((.*)\)\s*$', raw)
    name, paren = (m.group(1), m.group(2)) if m else (raw, None)
    ids = C.ALIAS.get(norm_name(name))
    if not ids:
        problems.append(f'tonic herb {raw}')
        continue
    grp = 'Herbal Tonics by Body System' + (f" - {it['subgroup']}" if it['subgroup'] else '')
    desc = raw if (paren or norm_name(name) != norm_name(herb_key(ids[0])[2])) else None
    for s in sysmap:
        for hid in ids:
            tonic_rows.append((s, hid, grp, desc))

ups_rows = []
for it in parsed['ups']:
    ids = C.UPS_ALIAS.get(norm_name(it['name']), [None])
    for hid in ids:
        ups_rows.append({'herb': hid, 'name': it['name'], 'latin': it['latin'], 'list': it['list'], 'region': it['region']})

# ---------------------------------------------------------------- report

if '--report' in sys.argv:
    def hname(h):
        lat, part, com = herb_key(h)
        return com + (f' ({part})' if part else '')
    for ref, tg in list(disorders.items()) + [(('SYSTEM', s), t) for s, t in systems.items()]:
        print(f'\n### {ref[0]} [{ref[1]}]  notes={len(tg.notes)} herbs={len(tg.herbs)} formulas={len(tg.formulas)}')
        for hid, r in tg.herbs.items():
            tiers = ','.join(map(str, sorted(r['tiers']))) or '-'
            kind = 'mention' if r['mention'] else 'bullet'
            print(f"   T[{tiers:7}] {hname(hid):28} {kind:7} | {r['group'] or ''}"[:120])
        for f in tg.formulas:
            print(f"   F {f['title']} :: " + ', '.join(f"{x['parts']} {hname(x['herb'])}" for x in f['herbs']) + (f"  [{f['instructions'][:60]}]" if f['instructions'] else ''))
    print('\nPROBLEMS', problems)
    sys.exit(0)

if problems:
    print('PROBLEMS:', *problems, sep='\n  ')
    sys.exit(1)

json.dump({
    'disorders': [{'ref': list(k), 'notes': v.notes, 'herbs': [[h, sorted(r['tiers']), r['group'], r['desc'], r['mention']] for h, r in v.herbs.items()],
                   'formulas': v.formulas} for k, v in disorders.items()],
    'systems': [{'system': k, 'notes': v.notes, 'herbs': [[h, sorted(r['tiers']), r['group'], r['desc'], r['mention']] for h, r in v.herbs.items()]} for k, v in systems.items()],
    'glossary': glossary, 'tonics': tonic_rows, 'ups': ups_rows,
    'tonics_intro': parsed['tonics_by_system']['intro'],
}, open(HERE / 'rows.json', 'w'), indent=1, ensure_ascii=False)
print('rows.json written')
