#!/usr/bin/env python3
"""P0618: exact source-audited admission, no widening of native leases."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
n=read('Logres/Immersion/NativeAccess.lua'); c=read('Logres/Actions/Context.lua');p=read('Logres/Dev/Panel.lua')
assert '(build=="71139" or build=="71309" or build=="71346" or build=="71427" or build=="71542")' in n
assert '(build == "71309" or build == "71346" or build == "71427" or build == "71542")' in c
# P0640 adds a separately admitted read-only controller HUD source, not a
# widening of the P0617 palette lease or P0618/P0629 chart build gate.
legacy,live=c.split('-- Begin P0640 live controller HUD adapter.',1)
# P0670's separately qualified ordinary cursor texture lease is not
# a palette or core action admission. Preserve exact original build count.
cursor=legacy.split('function Focus:ConcealNativeCursor(token)',1)[1].split('function Focus:GetAudit()',1)[0]
assert cursor.count('"71427"')==1 and cursor.count('"71542"')==1 and '(build~="71427" and build~="71542")' in cursor and '"71346"' not in cursor
legacy_admission=legacy.replace(cursor,'')
assert all(n.count(build)==1 and legacy_admission.count(build)==1 for build in ('"71346"','"71427"','"71542"'))
assert live.count('"71427"')==1 and live.count('"71542"')==1 and '(build=="71427" or build=="71542") and interface==16001' in live and '"71346"' not in live
assert 'if ok and ordinary(v) then\n                if v == nil then return initial end' in p
for text in ('ownedField(Logres,"controllerKeyboardYielded",false)','ownedField(actionContext,"controllerActionReason","not-attempted")','ownedField(actionContext,"controllerPaletteReason","not-attempted")','ownedField(actionContext,"controllerPaletteCaptured",0)','ownedField(actionContext,"controllerPaletteLeased",0)'):
    assert text in p,text
assert '733304ddcbc8d5253be566457fd2e95f59985d76' in read('docs/memory/evidence/P0618_BUILD_COMPATIBILITY.md')
assert 'P0618' in read('docs/memory/CURRENT.md')
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
for file,extra in [('test_p0617_controller_palette.lua',['71346']),('test_p0525_live_minimap.lua',['71346']),('test_p0544_live_minimap_quests.lua',[]),('test_p0614_controller_foundation.lua',[])]:
    subprocess.run([engine,str(R/'tools'/file),str(R),*extra],cwd=R,check=True)
print('P0618 exact 71346 palette/chart/diagnostic compatibility fixture PASS; client UNVERIFIED')

# P0629: unchanged 71427 native source; exercise each exact-build gate on new build.
for file in ('test_p0617_controller_palette.lua','test_p0525_live_minimap.lua','test_p0621_radial_dispatch.lua','test_p0622_radial_direct.lua','test_p0627_bag_back.lua','test_p0628_panel_focus.lua'):
    subprocess.run([engine,str(R/'tools'/file),str(R),'71427'],cwd=R,check=True)
print('P0629 71427 chart, palette, radial and gossip source fixtures PASS; client UNVERIFIED')
