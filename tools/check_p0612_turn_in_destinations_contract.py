#!/usr/bin/env python3
"""Shared ready-turn-in publication and native-first, no new driver or ownership."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda name:(R/name).read_text(encoding="utf-8")
q=read("Logres/Navigation/QuestieDBNearby.lua")
n=read("Logres/Navigation/NavigationSourceProbe.lua")
p=read("Logres/Quest/Progress.lua")
c=read("Logres/Navigation/Compass.lua")
m=read("Logres/Navigation/MinimapPreview.lua")
d=read("Logres/Dev/Panel.lua")
assert 'read(_G.UnitFactionGroup,"player")' in q
assert n.index('if ready and native and native[id]') < n.index('pcall(provider.ReadObjectiveTerritory,provider,map,id,groups,nil,4096')
assert 'if ready and type(log.GetNextWaypointForMap)=="function"' in n
assert 'if not same then cache.turnInRows=turnIns end' in p
assert 'if cache.index<=#ids' in p and 'if entry.ready and nearestPoint then' in p
assert 'cache.context.map~=map or cache.context.instanced~=instanced' in p
assert 'if row.role=="quest" then seen[row.questID]=true end' in p
assert 'focus:ReadTurnInRows(mapID,self.context=="instance")' in c and 'focus:MergeTurnInRows(mapRows,turnIns)' in c
assert 'row.role=="quest" and row.questID==focusedQuestID' in c
assert 'row.historicalTurnIn~=true' in c and 'if row.historicalTurnIn==true then candidate.mapOnly=true end' in c
assert 'self:UpdateTurnInRows(view,cache)' in m and 'cache.nativeAccepted=cache.accepted' in m
assert 'if cache.turnInRows==turnIns then return end' in m and 'self:GroupMarkers(cache.accepted,view)' in m
assert 'questTurnInDecisions' in d and 'questTurnInFallbackCandidates' in d and '"turnInAdded"' in d
assert 'P0612' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0612_TURN_IN_DESTINATIONS.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua')
assert engine
for name in ('test_p0605_proximity_focus.lua','test_p0544_live_minimap_quests.lua','test_p0481_npc_arrival.lua'):
    subprocess.run([engine,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0612 actual-source destination and chart integration PASS; Forever UNVERIFIED')
