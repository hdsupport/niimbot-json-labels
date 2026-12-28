#!/usr/bin/env python3
"""Create a customized editable JSON label from an existing V20 template."""
import argparse
import json
from pathlib import Path
import uuid

ROOT = Path(__file__).resolve().parents[1]
p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--template', type=Path, default=ROOT / 'examples' / '01_Server.json')
p.add_argument('--output', type=Path, required=True)
p.add_argument('--name', help='Label name in NIIMBOT')
for field in ('header', 'hostname', 'model', 'asset-id', 'location', 'brand', 'website', 'phone'):
    p.add_argument('--' + field)
a = p.parse_args()
if a.template.resolve() == a.output.resolve():
    p.error('Use a different output file; the original template must remain unchanged.')
doc = json.loads(a.template.read_text(encoding='utf-8-sig'))
if a.name is not None:
    doc['name'] = a.name
by_name = {e.get('name'): e for e in doc['elements']}

def change(name, value):
    if value is None:
        return
    if name not in by_name:
        p.error(f'Element not found in selected template: {name}')
    e = by_name[name]
    for key in ('value', 'content', 'text', 'textContent'):
        if key in e or key == 'value':
            e[key] = value

for key, value in [('header',a.header), ('hostname',a.hostname), ('model',a.model),
                   ('asset id',a.asset_id), ('qr-asset',a.asset_id), ('location',a.location),
                   ('HDSupport wordmark',a.brand), ('website',a.website), ('phone',a.phone)]:
    change(key,value)
for e in doc['elements']:
    if 'id' in e:
        e['id'] = uuid.uuid4().hex
if a.output.suffix.lower() != '.json':
    p.error('Use a .json output filename.')
a.output.parent.mkdir(parents=True, exist_ok=True)
# Exclusive creation prevents accidental overwrite.
with a.output.open('x', encoding='utf-8') as f:
    json.dump(doc,f,ensure_ascii=False,indent=2)
    f.write('\n')
print(f'Saved {a.output} ({len(doc["elements"])} elements). Preview and test-print before use.')
