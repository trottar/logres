#!/usr/bin/env python3
"""Independent bounded chart details and fail-open native lease transaction."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
v=read('Logres/Navigation/MinimapPreview.lua');n=read('Logres/Immersion/NativeAccess.lua');p=read('Logres/Navigation/QuestieDBNearby.lua');d=read('Logres/Dev/Panel.lua')
a=v.split('-- P0573: independent detail layer',1)[1];query=p.split('function Nearby:QueryChartServices(',1)[1].split('function Nearby:GetNearbyRows(',1)[0]
for t in ('DETAIL_CAP, SERVICE_CAP, DETAIL_SAMPLE_TICKS=24,18,6','checked(C_Map.GetUserWaypoint)','checked(C_Map.GetUserWaypointPositionForMap,view.mapID)','checked(UnitIsDeadOrGhost,"player")','checked(C_DeathInfo and C_DeathInfo.GetCorpseMapPosition,view.mapID)','checked(C_Map.GetPlayerMapPosition,view.mapID,unit)','if raid then return nil,"detail-raid-stock-required" end','if map==view.mapID then','self.detailSampleTicks>=DETAIL_SAMPLE_TICKS','self.detailDrawReservations==self.detailReservations','self.detailServiceCache','provider.QueryChartServices','pin:EnableMouse(false);pin:EnableMouseWheel(false)','pin.leader:SetHitRectThickness(0)','if reservation.kind~="service" and overlaps(reservation,ax,ay) then return false end','if kind~="service" then missing=missing+1 end','if missing>0 then self:ClearDetails','self.detailReady=false','Logres.MinimapProjection:Project(view,'):
    assert t in a,t
for t in ('current~=map or leaf~=map','MAX_SERVICE_CACHED_SPAWNS','enabled[role]==true','#result.rows>=64','seen[row.npcID]','historical-service-subset'):
    assert t in query,t
for t in ('SetIconScale','SetTracking','SetUserWaypoint','ClearUserWaypoint','GetChildren(','GetRegions(','C_Timer','OnUpdate','SetScript(','SetParent(','UnitPosition('):assert t not in a,t
entry=n.split('function NativeAccess:TryCleanBlips()',1)[1].split('function NativeAccess:ToggleCleanBlips()',1)[0]
assert entry.index('pcall(o.UpdateDetails,o,o.view,true)')<entry.index('self.StepBlipTrial,self,true')
assert 'pcall(o.UpdateDetails,o,view,false)' in n and 'if not t.pending then self:RestoreBlipTrial("clean-context-lost") end' in n
assert 'overlay:ClearDetails("stock-mode")' in v and 'self:InvalidateDetails()' in v
assert '"detailReady","detailCount","detailLiveCount","detailServiceCount","detailEdgeCount","detailReason","detailServiceReason"' in d
assert 'P0573' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0573_CHART_DETAILS.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for name in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua','test_p0559_objective_territory.lua'):
    subprocess.run([engine,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0573 chart details and native fallback STATIC PASS; Forever UNVERIFIED')
