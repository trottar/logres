#!/usr/bin/env python3
"""P0544 ownership/input/cache invariants; P0548 supersedes the per-pin display."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
s=read('Logres/Navigation/MinimapPreview.lua').split('-- P0544: independent native-minimap quest presentation trial.',1)[1]
for t in ('local REGION_CAP, PIN_CAP, PIN_SIZE, MARGIN = 128,32,16,64','function Regions:Validate','function Regions:Plan','function Overlay:GroupMarkers','self.fieldReady and cache.model','view.width/2-PIN_SIZE/2','view.height/2-PIN_SIZE/2','read(IsOutdoors),read(IsInInstance)','instanced==false and outdoors~=true','outdoors==false and instanced==false','view.mapType~=3','ordinary-world-basis-candidate','cache.revision==revision','cache.rows==rows','cache.radius','self.driver:SetScript("OnUpdate",nil)','self:GroupMarkers(cache.accepted,view)','active.FocusQuestID','b:EnableMouse(false)','root:EnableMouse(false)'):
    assert t in s,t
for t in ('Minimap:Set','Minimap:Hide','Minimap:Show','GetChildren(','GetRegions(','SetParent(','C_Timer','hooksecurefunc','SetCVar(','SetSuperTrackedQuestID,'):
    assert t not in s,t
assert s.count('probe:CaptureQuestDensityEvidence(')==1
assert s.count('OnUpdate')==2 and 'self.driver:SetScript("OnUpdate",function' in s
assert 'self.elapsed>=MOTION_INTERVAL' in s and 'self.driver:UnregisterAllEvents()' in s
p=read('Logres/Quest/Progress.lua')
assert p.count('pcall(C_SuperTrack.SetSuperTrackedQuestID, nextQuestID)')==1
assert 'function Progress:RequestFocus(questID)' in p
assert 'function ActiveQuest:FocusQuestID(questID)' in read('Logres/Quest/ActiveQuest.lua')
n=read('Logres/Immersion/NativeAccess.lua')
assert 'LiveMinimapQuests.Start' in n and 'LiveMinimapQuests.Stop' in n
assert 'liveMinimapQuests' in read('Logres/Dev/Panel.lua')
assert 'P0544' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0544_LIVE_MINIMAP_QUESTS.md').is_file()
engine=shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua')
assert engine,'Lua engine required'
subprocess.run([engine,str(R/'tools/test_p0544_live_minimap_quests.lua'),str(R)],cwd=R,check=True)
print('P0544 independent native minimap quest contract STATIC PASS; Forever UNVERIFIED')
