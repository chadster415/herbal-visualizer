"""Collect every herb name the book uses, for building the alias map."""
import json, re
from collections import defaultdict

d = json.load(open('parsed.json'))
names = defaultdict(lambda: {'latin': set(), 'n': 0, 'where': set()})

def add(name, latin=None, where=''):
    name = name.strip().strip('.').strip().lower()
    if not name:
        return
    names[name]['n'] += 1
    names[name]['where'].add(where)
    if latin:
        names[name]['latin'].add(latin.strip())

def bullet_head(text):
    m = re.match(r'^(.{1,170}?):\s', text)
    if m and ('(' in m.group(1) or len(m.group(1).split()) <= 7):
        return m.group(1)
    m = re.match(r'^([^()]+\([^)]*\)(?:\s*(?:and|,)\s*[^()]+\([^)]*\))*(?:\s+(?:leaf|root|bark))?)', text)
    if m:
        return m.group(1)
    return text if len(text.split()) <= 4 else None

def split_names(head):
    found = re.findall(r'([^(),]+?)\s*\(([^)]*)\)\s*(leaf|root|bark)?', head)
    if found:
        out = []
        for nm, lat, part in found:
            nm = re.sub(r'^(and|or)\s+', '', nm.strip())
            out.append((nm + (' ' + part if part else ''), lat))
        return out
    return [(x, None) for x in re.split(r',\s*|\s+and\s+', head)]

for s in d['sections']:
    for b in s['blocks']:
        if b['type'] == 'bullet':
            h = bullet_head(b['text'])
            if h:
                for nm, lat in split_names(h):
                    add(nm, lat, 'bullet:' + s['key'])
        elif b['type'] == 'formula':
            for ing in b['ingredients']:
                m = re.match(r'^(?:\d+(?:\s*to\s*\d+)?|½(?:\s*to\s*\d+)?)\s+(?:parts?\s+)?(.+)$', ing)
                nm = re.sub(r'\s*[\(\[].*$', '', m.group(1))
                for alt in re.split(r'\s+or\s+', nm):
                    add(alt, None, 'formula')
for e in d['glossary']:
    add(e['name'], e['latin'], 'glossary')
for it in d['tonics_by_system']['items']:
    add(re.sub(r'\s*\(.*$', '', it['herb']), None, 'tonics')
for it in d['ups']:
    add(it['name'], it['latin'], 'ups')
json.dump({k: {'latin': sorted(v['latin']), 'n': v['n'], 'where': sorted(v['where'])} for k, v in names.items()},
          open('names.json', 'w'), indent=1, ensure_ascii=False)
for k in sorted(names):
    v = names[k]
    print(f"{k} | {'; '.join(sorted(v['latin']))} | {v['n']}")
