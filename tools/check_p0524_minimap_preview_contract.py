#!/usr/bin/env python3
"""P0524: exact additive NAV source/gallery and preview-only read boundary."""
from pathlib import Path
import hashlib, json, re, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
digest=lambda data:hashlib.sha256(json.dumps(data,separators=(',',':')).encode()).hexdigest()
paths=[line.strip() for line in read('Logres/Logres.toc').splitlines() if line.strip().endswith('.lua')]
added=r'Navigation\MinimapPreview.lua'
assert paths.count(added)==1 and len(paths)==99
journal=[r"Navigation\CraftJournalCatalog.lua",r"Navigation\CraftJournal.lua"]
assert all(paths.count(p)==1 for p in journal)
assert digest([p for p in paths if p!=added and p not in journal])=='b9e864ad87b65a92b734c8977d14519c1215c51000f6242c13cdf985d753446d'
acts=re.findall(r'Logres:RegisterDevPanelAction\(\s*"([^"]+)"\s*,\s*"([^"]+)"\s*,\s*"([^"]+)"\s*,\s*"([0A-HP])"\s*\)',read('Logres/Core/Commands.lua'),re.S)
new=[('minimapArtPreview','Minimap Art Preview','minimapartpreview','P'),('minimapCapability','Minimap Capability','minimapcapability','E')]
assert all(acts.count(x)==1 for x in new) and len(acts)==124
assert digest([a for a in acts if a not in new])=='69ae429af81ae87172bcb6d9d80fab53179bb2c477147f60d19dcc2567f3e578'
# P0535 adds a distinct chart controller after the historical preview source.
s=read('Logres/Navigation/MinimapPreview.lua').split('-- P0535: isolated',1)[0]
for token in ('root:SetAlpha(0.75)','Logres.PanelSurface.Paint','theme.assets.panel','model.kind ~= "fixture"','Illustrative terrain - not live navigation','viewport:EnableMouseWheel(true)','root:SetClampedToScreen(true)','root:SetScript("OnHide"','function Preview:Probe(emit)','pcall(issecretvalue, value)','if not ordinary(value) then'):
    assert token in s,token
for forbidden in ('Minimap:Set','Minimap:Hide','Minimap:Show','MinimapCluster','GetChildren(', 'GetRegions(', 'SetCVar(', 'GetPoint(', 'OnUpdate', 'C_Timer', 'RegisterEvent(', 'SetBinding(', 'SetParent('):
    assert forbidden not in s,forbidden
for path, expected in [('docs/design/navigation/P0524_APPROVED_MINIMAP_CONCEPT.png', '2826727ee4cff80d70993ef8990baec80c2a2a0d07015318853f7cea39e6d183'), ('Logres/Media/Compass/minimap_preview_fixture.tga', 'ffc10ffd51e4f84b763c6cb46235754b180047da6baca4652b0cc719388e9bcf')]:
    assert hashlib.sha256((R/path).read_bytes()).hexdigest()==expected,path
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine,'P0524 requires actual-source Lua fixture'
subprocess.run([engine,str(R/'tools/test_p0524_minimap_preview.lua'),str(R)],cwd=R,check=True)
print('P0524 preview-only additive contract STATIC PASS; Forever UNVERIFIED')
