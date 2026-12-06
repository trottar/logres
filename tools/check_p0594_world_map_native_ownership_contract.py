#!/usr/bin/env python3
"""P0594: native world map/quest-log hierarchy must remain entirely native."""
from pathlib import Path
import os,re,shutil,subprocess
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
roots=n.split('local CHART_FOREGROUND_ROOTS = {',1)[1].split('}',1)[0]
roots=set(re.findall(r'"([A-Za-z]+)"',roots))
assert not roots.intersection({'WorldMapFrame','QuestMapFrame','QuestLogPopupDetailFrame'})
assert {'MerchantFrame','QuestFrame','GossipFrame','ClassTrainerFrame','TaxiFrame'}<=roots
addons=n.split('local CHART_FOREGROUND_ADDONS = {',1)[1].split('}',1)[0]
assert 'Blizzard_WorldMap' not in addons
acquire=n.split('function NativeAccess:AcquireChartForeground(name,frame)',1)[1].split('function NativeAccess:SyncChartForeground',1)[0]
assert acquire.index('CHART_FOREGROUND_NAMES[name]~=true')<acquire.index('not mapUnlocked()')
assert 'CHART_FOREGROUND_NAMES[name]==true' in n
fixture=(R/'tools/test_p0525_live_minimap.lua').read_text()
for token in ('mapTouches==0','mapOriginal("MEDIUM")','mapOriginal("FULLSCREEN")','not lease("QuestLogPopupDetailFrame")','not native:AcquireChartForeground("WorldMapFrame",world)','not native:AcquireChartForeground("QuestMapFrame",questLog)','not native:AcquireChartForeground("QuestLogPopupDetailFrame",popup)','P0594 native world map/quest log/popup exclusion'):
    assert token in fixture,token
for p in ('CURRENT.md','investigations/ISSUE_LEDGER.md','evidence/P0594_WORLD_MAP_NATIVE_OWNERSHIP.md'):
    assert 'P0594' in (R/'docs/memory'/p).read_text(),p
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0594 native map and quest-log exclusion, retained ordinary foreground and combat behavior STATIC PASS; client UNVERIFIED')
