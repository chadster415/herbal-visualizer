"""Parse Bellebuono "An Herbalist's Guide to Formulary" notes into structured sections.

Every line of the source file is assigned to exactly one block (heading, prose, bullet,
formula, list item, glossary entry) so coverage can be checked. Output is consumed by
generate.py, which maps herbs/disorders and writes the SQL migrations.
"""
import json
import re
import sys
from pathlib import Path

SRC = Path('/Users/chadarmstrong/Library/Mobile Documents/com~apple~CloudDocs/Archive/Classes/'
           'Health and Plants/BHC/Apprenticeship/App/4-part formulation/An Herbalists Guide to Formulary.txt')

# (first line number, section key). A section runs until the next split.
SPLITS = [
    (1, 'sys:Digestive'), (3, 'liver'), (78, 'ibs'), (85, 'crohns'), (159, 'ulcers'),
    (206, 'diverticulitis'), (245, 'gas'), (273, 'diarrhea'), (310, 'constipation'),
    (325, 'cardio_intro'), (416, 'hypertension'), (460, 'hypotension'), (521, 'cholesterol'),
    (560, 'stroke'), (601, 'grief'), (648, 'headache'),
    (710, 'sys:Respiratory'), (712, 'ear'), (800, 'nose'), (909, 'throat'), (932, 'lower_resp'),
    (1074, 'sys:Nervous'), (1076, 'depression_intro'), (1098, 'parkinsons'), (1128, 'stress'),
    (1188, 'depression'), (1279, 'adhd'), (1313, 'memory'), (1388, 'dementia'),
    (1488, 'sys:Immune'), (1490, 'bacteria'), (1539, 'fungi'), (1581, 'parasites'),
    (1639, 'viruses'), (1725, 'immune_strength'), (1776, 'lymph'), (1792, 'lyme'),
    (1875, 'inflammation'), (1979, 'internal_inflammation'), (1987, 'pelvic_pain'),
    (2026, 'sys:Skin'), (2028, 'eczema'), (2131, 'burns'), (2189, 'wounds'), (2317, 'dry_skin'),
    (2373, 'acne'),
    (2431, 'sys:Female'), (2433, 'female_intro'), (2442, 'anovulation'), (2467, 'amenorrhea'),
    (2545, 'dysmenorrhea'), (2614, 'menorrhagia'), (2681, 'bones'), (2711, 'acne_hormonal'),
    (2742, 'bloating'), (2763, 'pms_hormone'), (2789, 'pms_pelvic'), (2795, 'pms_emotional'),
    (2801, 'pms_breast'), (2843, 'fibroids'), (2905, 'fertility'), (2950, 'morning_sickness'),
    (3000, 'labor_contractions'), (3015, 'labia'), (3029, 'transition'), (3048, 'milk_produce'),
    (3063, 'milk_dry'), (3074, 'menopause'),
    (3251, 'sys:Endocrine'), (3253, 'adrenal'), (3292, 'hypothyroid'), (3360, 'hyperthyroid'),
    (3435, 'sys:Male'), (3437, 'prostate'), (3514, 'ed'), (3558, 'energy'), (3572, 'men_stress'),
    (3588, 'hair_loss'),
    (3611, 'sys:Urinary'), (3613, 'muscle_debility'), (3620, 'urinary_infection'),
    (3627, 'urinary_prostate'), (3633, 'proteinuria'), (3638, 'dysuria'), (3643, 'hematuria'),
    (3648, 'edema'), (3654, 'urinary_actions'),
    (3756, 'glossary_tonics'), (3902, 'tonics_by_system'), (4049, 'ups'),
]

FORMULA_START = re.compile(r'^(A|Another) Formula\b')
FORMULAS_HEADER = re.compile(r'^[A-Z][^.]*\bFormulas?( for [A-Za-z]+)?:?\s*$')
INGREDIENT = re.compile(r'^(\d+(?:\s*to\s*\d+)?|½(?:\s*to\s*\d+)?)\s+(parts?\s+)?(.+)$')
TIER = re.compile(r'\btier\s+(\d)(?:\s*(?:,|or|and)\s*(?:tier\s+)?(\d))?(?:\s*(?:,|or|and)\s*(?:tier\s+)?(\d))?', re.I)
FOOTNOTE = re.compile(r'(?<=[.\)”])\s\d{1,3}(?=\s|$)')
# footnote markers that sit mid-sentence in the source
INLINE_FOOTNOTES = [('the brain 39;', 'the brain;'), ('their results 76,', 'their results,')]


def clean(text: str) -> str:
    text = text.replace('—', ' - ')
    text = FOOTNOTE.sub('', text)
    for a, b in INLINE_FOOTNOTES:
        text = text.replace(a, b)
    text = re.sub(r'\s+', ' ', text).strip()
    text = text.replace(' - ,', ' -,')
    return text


def join_lines(lines):
    out = ''
    for ln in lines:
        ln = ln.strip()
        if not out:
            out = ln
        elif out.endswith('-') and not out.endswith(' -'):
            out += ln
        elif out.endswith('—'):
            out += ln
        else:
            out += ' ' + ln
    return clean(out)


def tiers_in(text):
    found = set()
    for m in TIER.finditer(text):
        for g in m.groups():
            if g:
                found.add(int(g))
    # "tier 3 or 4 herb", "tier 2, 3, or 4"
    for m in re.finditer(r'\btiers?\s+(\d)((?:\s*,?\s*(?:or|and)?\s*\d)+)', text, re.I):
        found.update(int(d) for d in re.findall(r'\d', m.group(0)))
    return sorted(t for t in found if 1 <= t <= 4)


SMALL_WORDS = ('and', 'or', 'of', 'for', 'the', 'to', 'in')
LIST_SECTIONS = {'adrenal', 'energy'}


def is_title_heading(t):
    t = t.strip()
    if not t or len(t) > 70 or t.endswith(('.', ',', ';')) or not t[0].isupper():
        return False
    words = re.sub(r'\([^)]*\)', '', t).replace(',', ' ').rstrip(':').split()
    return 0 < len(words) <= 6 and all(w[0].isupper() or w in SMALL_WORDS for w in words)


def is_list_item(t):
    t = t.strip()
    return bool(t) and len(t.split()) <= 4 and not re.search(r'[.,;:()]', t.replace('St.', 'St'))


def is_ingredient(line):
    return bool(INGREDIENT.match(line.strip())) and not FORMULA_START.match(line.strip())


def parse_section(key, lines, start_no):
    """lines: list of (line_no, text). Returns list of blocks."""
    blocks = []
    i = 0
    n = len(lines)
    title = None
    if lines and lines[0][1].startswith('='):
        title = lines[0][1].lstrip('=').strip().rstrip(':').strip()
        blocks.append({'type': 'title', 'lines': [lines[0][0]], 'text': title})
        i = 1

    def para_end(j):
        """index after the paragraph starting at j (stops at blank, bullet, formula)."""
        k = j + 1
        while k < n:
            t = lines[k][1].strip()
            if not t or t.startswith('- ') or FORMULA_START.match(t) or FORMULAS_HEADER.match(t):
                break
            if is_title_heading(t) or HERB_LINE.match(t):
                break
            if key in LIST_SECTIONS and is_list_item(t):
                break
            k += 1
        return k

    while i < n:
        no, raw = lines[i]
        t = raw.strip()
        if not t or set(t) == {'='}:
            blocks.append({'type': 'blank', 'lines': [no]})
            i += 1
            continue
        if FORMULA_START.match(t):
            ftitle = [t]
            used = [no]
            j = i + 1
            # title continuation: unclosed paren or a line starting with "("
            while j < n:
                nt = lines[j][1].strip()
                if nt and (ftitle[-1].count('(') > ftitle[-1].count(')') or nt.startswith('(')):
                    ftitle.append(nt)
                    used.append(lines[j][0])
                    j += 1
                else:
                    break
            ings, instr = [], []
            while j < n:
                nt = lines[j][1].strip()
                if not nt or FORMULA_START.match(nt):
                    break
                if is_ingredient(nt):
                    ings.append(nt)
                elif ings and (ings[-1].count('(') > ings[-1].count(')') or ings[-1].count('[') > ings[-1].count(']')):
                    ings[-1] += ' ' + nt
                else:
                    instr.append(nt)
                used.append(lines[j][0])
                j += 1
            blocks.append({'type': 'formula', 'lines': used, 'title': join_lines(ftitle),
                           'ingredients': [clean(x) for x in ings], 'instructions': join_lines(instr) if instr else ''})
            i = j
            continue
        if FORMULAS_HEADER.match(t) and not t.lower().startswith('a formula'):
            blocks.append({'type': 'formulas_header', 'lines': [no], 'text': t.rstrip(':')})
            i += 1
            continue
        if t.startswith('- '):
            j = i + 1
            body = [t[2:]]
            used = [no]
            while j < n:
                nt = lines[j][1].strip()
                if not nt or nt.startswith('- ') or FORMULA_START.match(nt) or FORMULAS_HEADER.match(nt):
                    break
                if HERB_LINE.match(nt):
                    break
                body.append(nt)
                used.append(lines[j][0])
                j += 1
            blocks.append({'type': 'bullet', 'lines': used, 'text': join_lines(body)})
            i = j
            continue
        if HERB_LINE.match(t):
            # un-dashed herb entry like "milk thistle (Silybum marianum): ..." or a bare "chamomile (Matricaria recutita)"
            j = i + 1
            body = [t]
            used = [no]
            bare = not ':' in t and t.endswith(')')
            while j < n and not bare:
                nt = lines[j][1].strip()
                if not nt or nt.startswith('- ') or FORMULA_START.match(nt) or HERB_LINE.match(nt) or FORMULAS_HEADER.match(nt):
                    break
                body.append(nt)
                used.append(lines[j][0])
                j += 1
            blocks.append({'type': 'bullet', 'lines': used, 'text': join_lines(body), 'undashed': True})
            i = j
            continue
        if key in LIST_SECTIONS and is_list_item(t) and not is_title_heading(t):
            blocks.append({'type': 'bullet', 'lines': [no], 'text': clean(t), 'undashed': True})
            i += 1
            continue
        # heading: short line, no terminal period, followed by non-blank text
        nxt = lines[i + 1][1].strip() if i + 1 < n else ''
        prev_blank = i == 0 or not lines[i - 1][1].strip() or blocks and blocks[-1]['type'] in ('title',)
        if len(t) <= 70 and nxt and not t.endswith(('.', ',')) and t[0].isupper() and (
                (t.endswith(':') and prev_blank) or is_title_heading(t)):
            blocks.append({'type': 'heading', 'lines': [no], 'text': t.rstrip(':').strip()})
            i += 1
            continue
        j = para_end(i)
        used = [lines[k][0] for k in range(i, j)]
        blocks.append({'type': 'prose', 'lines': used, 'text': join_lines([lines[k][1] for k in range(i, j)])})
        i = j
    return {'key': key, 'title': title, 'blocks': blocks}


# lowercase common name followed by a capitalised Latin binomial in parentheses
HERB_LINE = re.compile(r'^[a-z][a-z’\'\- ]{1,40}\s\((?:[A-Z][a-z]+|[A-Z]\.)[^)]*\)\s*(leaf|root|bark|seed|flower)?\s*(:|$)')


def parse_glossary(lines):
    entries, cur = [], None
    prev_blank = True
    for no, raw in lines:
        t = raw.strip()
        if not t or set(t) == {'='} or t == 'HERBAL TONICS':
            prev_blank = True
            continue
        m = re.match(r'^([a-z][^,:]+), ([A-Z][^:]+)$', t)
        if m and prev_blank:
            cur = {'name': m.group(1).strip(), 'latin': m.group(2).strip(), 'fields': [], 'lines': [no]}
            entries.append(cur)
            continue
        fm = re.match(r'^(Best taken as|Indicated for|Contraindications|Contraindicated in|High in|Contains|Combines well with|Note):\s*(.*)$', t)
        if fm:
            cur['fields'].append([fm.group(1), fm.group(2)])
        elif not m:
            cur['fields'][-1][1] += ' ' + t
        cur['lines'].append(no)
        prev_blank = False
    for e in entries:
        e['fields'] = [[k, clean(v)] for k, v in e['fields']]
    return entries


def parse_tonics_by_system(lines):
    intro, groups, cur_sys, cur_sub = [], [], None, None
    used_intro = []
    for no, raw in lines:
        t = raw.strip()
        if not t or set(t) == {'='} or t == 'Herbal Tonics by Body System':
            continue
        if t.endswith(':') and 'System' in t or t in ('Detoxification/Elimination System:',):
            cur_sys, cur_sub = t.rstrip(':'), None
            continue
        if cur_sys is None:
            intro.append(t)
            used_intro.append(no)
            continue
        if t.startswith('- '):
            cur_sub = t[2:].strip()
            continue
        groups.append({'system': cur_sys, 'subgroup': cur_sub, 'herb': t, 'line': no})
    return {'intro': join_lines(intro), 'items': groups}


def parse_ups(lines):
    items, cur = [], None
    for no, raw in lines:
        t = raw.strip()
        if not t or set(t) == {'='} or t == 'United Plant Savers Lists':
            continue
        if t.startswith('UpS ') and t.endswith(':'):
            cur = 'At-Risk' if 'At-Risk' in t else 'To Watch'
            continue
        # one line can hold two entries ("slippery elm, Ulmus rubra Sundew, Drosera spp.")
        for part in re.split(r'(?<=[a-z]) (?=Sundew, )', t):
            m = re.match(r'^([^,]+), (.+?)(?:\s*\(([^)]*only)\))?$', part)
            items.append({'list': cur, 'name': m.group(1).strip(), 'latin': m.group(2).strip(),
                          'region': m.group(3), 'line': no})
    return items


def main():
    raw = SRC.read_text(encoding='utf-8').split('\n')
    numbered = [(i + 1, l) for i, l in enumerate(raw)]
    bounds = SPLITS + [(len(raw) + 1, None)]
    out = {'sections': [], 'glossary': None, 'tonics_by_system': None, 'ups': None}
    for (start, key), (end, _) in zip(bounds, bounds[1:]):
        chunk = numbered[start - 1:end - 1]
        if key.startswith('sys:'):
            out['sections'].append({'key': key, 'title': None, 'blocks': [
                {'type': 'system_heading', 'lines': [no for no, _ in chunk], 'text': key[4:]}]})
        elif key == 'glossary_tonics':
            out['glossary'] = parse_glossary(chunk)
            out['glossary_lines'] = [no for no, _ in chunk]
        elif key == 'tonics_by_system':
            out['tonics_by_system'] = parse_tonics_by_system(chunk)
            out['tonics_lines'] = [no for no, _ in chunk]
        elif key == 'ups':
            out['ups'] = parse_ups(chunk)
            out['ups_lines'] = [no for no, _ in chunk]
        else:
            out['sections'].append(parse_section(key, chunk, start))
    # coverage: every non-blank line must be in some block
    covered = set()
    for s in out['sections']:
        for b in s['blocks']:
            covered.update(b['lines'])
    for k in ('glossary_lines', 'tonics_lines', 'ups_lines'):
        covered.update(out[k])
    missing = [no for no, l in numbered if l.strip() and no not in covered]
    out['uncovered'] = missing
    json.dump(out, open(Path(__file__).parent / 'parsed.json', 'w'), indent=1, ensure_ascii=False)
    print('sections', len(out['sections']), 'uncovered', missing[:20], len(missing))


if __name__ == '__main__':
    main()
