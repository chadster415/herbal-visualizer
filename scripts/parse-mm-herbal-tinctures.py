#!/usr/bin/env python3
"""
Parse Michael Moore's Herbal Tinctures in Clinical Practice 3.0 (1996) and match
entries to DB herbs. Reuses the synonym map and matching logic from
parse-mm-materia-medica.py.

Source: https://swsbm.henriettesherbal.com/ManualsMM/HerbTinct3.txt
Outputs: lib/mm-herbal-tinctures.ts
"""

import importlib.util
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
APP_DIR = "/Users/chadarmstrong/Library/Mobile Documents/com~apple~CloudDocs/Archive/Classes/Health and Plants/BHC/Apprenticeship/App"
SRC_FILE = os.path.join(APP_DIR, "MM_Herbal_Tinctures_3.txt")
OUT_TS = os.path.join(HERE, "..", "lib", "mm-herbal-tinctures.ts")

_spec = importlib.util.spec_from_file_location("mm_mm", os.path.join(HERE, "parse-mm-materia-medica.py"))
mm = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(mm)

# Tinctures-specific header keys -> DB latin names (checked before the shared map).
EXTRA_SYNONYMS = {
    'xanthoxylum':          ['zanthoxylum americanum'],  # old spelling
    'ephedra vulgaris':     ['ephedra sinica'],
    'eleutherococcus senticosus': ['eleutherococcus senticosus'],
    'echinacea angustifolia': ['echinacea angustifolia', 'echinacea spp.'],
    'cardamon':             ['elettaria cardamomum'],
    'actea rubra':          [],  # baneberry - not in DB
    # Genus headers that must NOT spread to every species of the genus
    'berberis':             ['berberis vulgaris'],          # not Agarita
    'juglans':              ['juglans nigra'],              # "Black Walnut Leaves", not Butternut
    'vaccinium':            ['vaccinium myrtillus'],        # blueberry/huckleberry leaf, not Cranberry
    'scutellaria':          ['scutellaria lateriflora'],    # not Chinese Skullcap
    'verbena':              ['verbena hastata'],            # "Blue Vervain"
    'panax':                ['panax ginseng', 'panax quinquefolius'],  # entry covers both
    'asarum':               ['asarum canadense'],           # N. American wild ginger, not TCM Herba Asari
    'paeonia':              [],  # Moore's herbaceous peony root; not Moutan or White Peony (TCM)
    'coptis':               [],  # Coptis trifolia (goldthread); DB only has TCM Coptis chinensis
    'aesculus glabra':      [],  # Ohio Buckeye, not Horse Chestnut
    'rhamnus frangula':     [],  # Alder buckthorn; DB Buckthorn is R. cathartica
    'corydalis aureus':     [],  # Golden Smoke; DB has C. yanhusuo
    'eryngium yuccafolium': [],  # Rattlesnake Master; DB has Sea Holly
    # Spelling / old-name variants in this book
    'anemone pulsatilla':   ['pulsatilla vulgaris'],
    'cimicifuga':           ['actaea racemosa'],
    'eschscholtzia californica': ['eschscholzia californica'],
    'populus tremuliodes':  ['populus tremuloides'],        # typo in source
    'triticum':             ['elymus repens'],              # couch grass
    'corynanthe':           ['pausinystalia johimbe'],      # yohimbe
    'mirabilis multiflora': ['mirabilis multiflorum'],
}


def normalize_key(header):
    norm = header.lstrip('*').strip()
    norm = re.sub(r'\s*\(.*', '', norm)
    norm = re.sub(r'\s*\[.*', '', norm)
    norm = re.sub(r'\s*-(\s.*|$)', '', norm)  # "ARCTIUM - Burdock", "FOENICULUM- (Fennel Seed)"; keeps AGNUS-CASTUS
    norm = norm.split(',')[0]          # "EPHEDRA VULGARIS, E. SINICA" -> first name
    # Keep only the all-caps latin tokens: "MYRICA Bayberry" -> "MYRICA"
    tokens = []
    for t in norm.split():
        if t != t.upper():
            break
        tokens.append(t)
    norm = ' '.join(tokens).rstrip('.').strip()
    return norm.lower()


def parse_entries(path):
    with open(path, encoding='utf-8') as f:
        text = f.read().replace('\r', '')
    start = text.index('THE TINCTURES AND APPLICATIONS:')
    end = text.index('INDEX OF ALTERNATIVE NAMES')
    body = text[start:end]
    blocks = re.split(r'\n\s*-{20,}\s*\n', body)
    entries = []
    for block in blocks[1:]:
        lines = [l.rstrip() for l in block.strip('\n').split('\n')]
        while lines and not lines[0].strip():
            lines.pop(0)
        if not lines:
            continue
        header = lines[0].strip()
        entry = '\n'.join([header] + lines[1:]).strip()
        entries.append((normalize_key(header), header, entry))
    return entries


def match(entries, herbs):
    latin_index, genus_index = {}, {}
    for h in herbs:
        ll = h['latin_name'].lower()
        latin_index.setdefault(ll, []).append(h['id'])
        genus_index.setdefault(ll.split()[0], []).append(h['id'])

    synonyms = {**mm.SYNONYM_MAP, **EXTRA_SYNONYMS}
    mapping, unmatched = {}, []
    for key, header, text in entries:
        ids = []
        if key in synonyms:
            if synonyms[key] == []:
                continue
            for t in synonyms[key]:
                ids += latin_index.get(t.lower(), [])
        if not ids:
            ids += latin_index.get(key, [])
        words = key.split()
        if not ids and len(words) >= 2 and ' '.join(words[:2]) in synonyms:
            for t in synonyms[' '.join(words[:2])]:
                ids += latin_index.get(t.lower(), [])
        if not ids and len(words) == 1:
            ids += genus_index.get(words[0], [])
        if not ids and len(words) >= 2:
            ids += latin_index.get(words[0] + ' spp.', [])
        if not ids and words and words[0] in synonyms and len(words) >= 2:
            pass  # don't fall back from species to genus synonym (too loose)
        if ids:
            for hid in set(ids):
                mapping.setdefault(hid, (header, text))
        else:
            unmatched.append(header)
    return mapping, unmatched


def generate_ts(mapping, herbs):
    herb_map = {h['id']: h for h in herbs}
    out = [
        '// Auto-generated by parse-mm-herbal-tinctures.py',
        '// Michael Moore, Herbal Tinctures in Clinical Practice 3.0 (1996) - herb_id -> entry text',
        'export const MM_HERBAL_TINCTURES: Record<number, string> = {',
    ]
    for hid in sorted(mapping):
        h = herb_map[hid]
        out.append(f"  // {h['common_name']} ({h['latin_name']})")
        out.append(f"  {hid}: `{mm.ts_escape(mapping[hid][1])}`,")
        out.append('')
    out.append('};')
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    entries = parse_entries(SRC_FILE)
    print(f"Parsed {len(entries)} entries")
    herbs = mm.get_db_herbs()
    mapping, unmatched = match(entries, herbs)
    herb_map = {h['id']: h for h in herbs}
    print(f"\n=== MATCHED {len(mapping)} herbs ===")
    for hid in sorted(mapping, key=lambda i: herb_map[i]['common_name']):
        h = herb_map[hid]
        print(f"  {hid}: {h['common_name']} ({h['latin_name']}) <- {mapping[hid][0]}")
    print(f"\n=== UNMATCHED {len(unmatched)} entries ===")
    for u in unmatched:
        print(f"  {u}")
    with open(OUT_TS, 'w', encoding='utf-8') as f:
        f.write(generate_ts(mapping, herbs))
    print(f"\nWrote {os.path.normpath(OUT_TS)}")
