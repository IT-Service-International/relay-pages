"""Check release metadata and theme coverage before publishing."""
from pathlib import Path
import json
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
version = re.search(r'^Version: (\d+\.\d+\.\d+)$', (ROOT / 'system/version.txt').read_text(), re.M)[1]
index = json.loads((ROOT / 'notes/index.json').read_text())
assert index['version'] == version, 'Notes version differs from system version'
assert f'RELAY {version} -' in (ROOT / 'logs/relay.log').read_text(), 'Release is missing from the operator log'
assert f'**{version} -' in (ROOT / 'README.md').read_text(), 'README version differs'
assert (ROOT / 'notes' / index['notes'][0]['url']).is_file(), 'Latest terminal note is missing'
release_page = str(Path(index['notes'][0]['url']).with_suffix('.html'))
assert release_page in (ROOT / 'notes/index.html').read_text(), 'Visible release card is missing'
assert (ROOT / 'notes' / release_page).is_file(), 'Release page is missing'
xml = (ROOT / 'sitemap.xml').read_text()
ET.fromstring(xml)
assert release_page in xml, 'Release page is missing from sitemap'
count = 0
for page in ROOT.rglob('*.html'):
    if '.git' in page.parts or page.name.startswith('yandex_') or page.relative_to(ROOT).as_posix().startswith('brand/'):
        continue
    text = page.read_text()
    for asset in ('theme.js', 'theme.css'):
        urls = re.findall(r'(?:src|href)="([^" ]*assets/' + re.escape(asset) + r'(?:\?[^" ]*)?)"', text)
        assert len(urls) == 1, f'{page.relative_to(ROOT)}: expected one {asset} import'
        assert (page.parent / urls[0].split('?')[0]).resolve().is_file(), f'{page}: broken {asset} path'
    for url in re.findall(r'href="([^" ]+\.css(?:\?[^" ]*)?)"', text):
        if not url.startswith(('http:', 'https:', '//')):
            assert '?v=' in url, f'{page}: unversioned stylesheet {url}'
    count += 1
for lang in ('en', 'ru', 'de', 'nl', 'be', 'az', 'ar'):
    messages = json.loads((ROOT / 'assets/locales' / f'{lang}.json').read_text())['messages']
    for key in ('theme_release_title', 'theme_release_intro', 'theme_release_behavior'):
        assert messages.get(key), f'{lang}: missing {key}'
print(f'PASS: release {version}, log, Notes, sitemap, seven locales, {count} themed pages')
