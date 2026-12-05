#!/usr/bin/env python3
"""Indoor chart hints must not promote zone geography into floor-qualified information."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
v=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
cache=v.split('function Overlay:RefreshCache(view)',1)[1].split('function Overlay:Draw(view,cache)',1)[0]
assert cache.index('densityReason="indoor-geography-withheld"')<cache.index('probe:CaptureQuestDensityEvidence(')
assert 'pending=false,accepted={},result={}' in cache
proof=v.split('function Overlay:QualifyIndoorServices(view,rows)',1)[1].split('function Overlay:ReadChartServices(view)',1)[0]
for token in ('read(InCombatLockdown)~=false','number(row.npcID,1,10000000)','dx*dx+dy*dy<=9','{"softinteract","npc","mouseover","target"}','read(UnitGUID,unit)','read(CheckInteractDistance,unit,3)==true','proved[row.npcID]','indoor-proximity-candidates'):
    assert token in proof,token
for bad in ('UnitPosition','ClosestUnitPosition','SetCVar','SetScript','SetIconScale','SetTracking','GetChildren','GetRegions'):
    assert bad not in proof,bad
assert 'return {},"indoor-native-live-details"' in v
assert 'self:QualifyIndoorServices(view,prev.result.rows)' in v
assert 'self:QualifyIndoorServices(view,result.rows)' in v
assert 'or o.ordinaryIndoor==true or not o.presented' in n
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v
assert 'P0585' in (R/'docs/memory/CURRENT.md').read_text()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0544_live_minimap_quests.lua'),str(R)],cwd=R,check=True)
print('P0585 indoor marker eligibility STATIC PASS; floor coverage and selective native replacement UNVERIFIED')
