#!/usr/bin/env python3
"""P0542 pure projection and explicit sample; no visible overlay promotion."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
s=read('Logres/Navigation/NavigationSourceProbe.lua')
q=read('Logres/Navigation/QuestieDBNearby.lua')
n=read('Logres/Immersion/NativeAccess.lua')
c=read('Logres/Core/Commands.lua')
p=read('Logres/Dev/Panel.lua')
a=s.split('-- P0542: independent, original projection math.',1)[1].split('function Probe:DistanceYards',1)[0]
g=q.split('function Nearby:GetQuestGeographySnapshot(map)',1)[1].split('function Nearby:GetNearbyRows',1)[0]
i=n.split('function NativeAccess:GetLiveProjectionIntent()',1)[1].split('function NativeAccess:GetDebugStatus()',1)[0]
for token in ('function Projection:Project(view, point)','point.floorKey ~= view.floorKey','point.instanceID ~= view.instanceID',
              'point.generation ~= view.generation','view.shape == "ROUND"','math.cos(view.facing)',
              'function Probe:CaptureMinimapProjection(emit)','pcall(Probe.ReadMap, scratch)',
              'C_Map.GetWorldPosFromMapPos','pcall(UnitPosition,"player")','alignment="UNVERIFIED"','floorEvidence="UNVERIFIED"'):
    assert token in a,token
for token in ('MAX_CACHED_SPAWNS','MAX_QUEST_IDS_PER_NPC','self.observedNoOfferNPCIDs',
              'self.questEligibilityCache','self.questIDTruncated','map-context-unverified','source="QuestieDB"'):
    assert token in g,token
for token in ('EligibilityForQuest(', 'StartIndex(', 'ScanChunk(', 'MAX_NEARBY', 'LOCAL_RADIUS_YARDS'):
    assert token not in g,token
for token in ('self.liveMapClosePending','self.liveMapRequested','lease.independentLayout','lease.mask.external','lease.terrainWidth','lease.shapeProvider.provider'):
    assert token in i,token
for block in (a,g,i):
    for token in ('CreateFrame(',':SetPoint(',':SetAlpha(',':SetScript(',':SetParent(',':Hide(',':Show(', 'SetSuperTrackedQuestID','SetMinimapObject','C_Timer','hooksecurefunc','EnumeratePins'):
        assert token not in block,token
assert c.count(':CaptureMinimapProjection(emit)')==1 and 'if command == "minimapcapability" then' in c
assert 'incident.snapshot.minimapProjection = pickTraceStatus' in p and '.minimapProjectionSample' in p
assert 'P0542' in read('docs/memory/CURRENT.md')
assert 'P0542' in read('docs/memory/PRE_HANDOFF_AUDIT.md')
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine,'actual-source Lua fixture required'
subprocess.run([engine,str(R/'tools/test_p0542_minimap_projection.lua'),str(R)],cwd=R,check=True)
print('P0542 explicit projection capability and geography snapshot contract STATIC PASS; explicit sample remains read-only')
