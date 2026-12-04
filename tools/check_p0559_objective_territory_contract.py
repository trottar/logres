#!/usr/bin/env python3
"""Independent historical objective geography, guarded rendering and existing pennon focus."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
p=read('Logres/Navigation/QuestieDBNearby.lua')
s=read('Logres/Navigation/NavigationSourceProbe.lua')
v=read('Logres/Navigation/MinimapPreview.lua')
d=read('Logres/Dev/Panel.lua')
for t in ('function Nearby:ReadObjectiveTerritory','current~=map or leaf~=map','forever-flavor-unverified','item.npcDrops','item.objectDrops','item-indirect-source','count>spawnCap','phaseSecret~=false','historical-spawn-support'):
    assert t in p,t
for t in ('function Probe:ReadObjectiveTerritories','read(log.IsOnQuest,id),read(log.ReadyForTurnIn,id)','on~=true','ready~=false','row.finished==false','result.checked>=32','GetQuestIDForLogIndex','result.decisions=decisions','result.points+#points<=128'):
    assert t in s,t
for t in ('function Territory:Plan','HATCH_CAP = 24,10,384','if count>=HATCH_CAP/2','p.focus and not prev.focus','self:ClearTerritory()','self.territoryReady=false','self.focusHaloReady','not reusable and type(probe.ReadObjectiveTerritories)','b.focusHalo:Hide()','self.territoryRoot:CreateLine','line:SetHitRectThickness(0)'):
    assert t in v,t
for t in ('territoryReady','territorySource','territoryChecked','territoryRegions','territoryStrokes','focusHaloReady'):
    assert '"'+t+'"' in d,t
assert 'P0559' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0559_MINIMAP_OBJECTIVE_TERRITORY.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua')
assert engine,'Lua engine required'
for name in ('test_p0559_objective_territory.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0559 actual-source objective territory and focus contract PASS; client UNVERIFIED')
