#!/usr/bin/env python3
"""P0603 explicit chart-owned modifier input; native waypoint remains sole source."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda name:(R/name).read_text()
p=read('Logres/Navigation/MinimapPreview.lua')
a=p.split('-- P0603: explicit, modifier-held waypoint input.',1)[1].split('-- P0573: independent detail layer',1)[0]
for token in ('read(IsControlKeyDown)==true','ordinaryFalse(IsAltKeyDown)','ordinaryFalse(IsShiftKeyDown)','waypointRuleAllows()','WorldMapTrackingPinDisabled','view.surfaceScope~="outdoor-zone-trial"','shell:CanWaypointInput(view)','view.mapID~=prior.mapID','view.instanceID~=prior.instanceID','view.floorKey~=prior.floorKey','view.zoom~=prior.zoom','view.radius~=prior.radius','px/scale-cx,py/scale-cy','Logres.MinimapProjection:Unproject(view,','last.view.generation~=first.view.generation','(last.px-first.px)^2+(last.py-first.py)^2>=16','read(IsMouseButtonDown,"LeftButton")==false','read(IsMouseButtonDown,"RightButton")==false','frame:EnableMouseWheel(false)','frame:SetPropagateMouseClicks(false)','frame:SetAllPoints(Overlay.root)','frame:SetScript("OnHide"','frame:SetScript("OnMouseDown"','frame:SetScript("OnMouseUp"','read(frame.IsVisible,frame)~=true','read(C_Map.CanSetUserWaypointOnMap,target.mapID)~=true','read(UiMapPoint.CreateFromCoordinates,target.mapID,target.x,target.y)','pcall(C_Map.SetUserWaypoint,point)','pcall(C_Map.ClearUserWaypoint)','pcall(C_Map.GetUserWaypoint)','waypoint-place-unconfirmed','waypoint-clear-unconfirmed','self.waypointInput:Hide()'):
    assert token in a,token
for token in ('C_SuperTrack','OnUpdate','C_Timer','Minimap:Set','SetParent(','hooksecurefunc','GetChildren(','GetRegions('):assert token not in a,token
assert a.count('pcall(C_Map.SetUserWaypoint,point)')==1 and a.count('pcall(C_Map.ClearUserWaypoint)')==1
# P0604: constructed and native points are deliberately distinct contracts.
constructed=a.split('local function constructedWaypointXY(point)',1)[1].split('local function nativeWaypointXY(point)',1)[0]
native=a.split('local function nativeWaypointXY(point)',1)[1].split('local function waypointApply(target,button)',1)[0]
assert 'point.position' in constructed and 'point.position' not in native
for token in ('read(function() return point.uiMapID end)','read(C_Map.GetUserWaypointPositionForMap,id)','pos:GetXY()','number(x,0,1)','number(y,0,1)'):assert token in native,token
assert 'nativeWaypointXY(previous)' in a and 'nativeWaypointXY(after)' in a and 'constructedWaypointXY(point)' in a
assert 'waypoint-source-"..reason.."-unverified' in a
assert 'if self.waypointShell then self.waypointShell:CancelWaypointInput() end' in p
n=read('Logres/Immersion/NativeAccess.lua')
assert 'shell.CanWaypointInput = function(_,view)' in n and 'not owner.worldMapPriorityOpen' in n and 'owner:IsChartBuildSupported(view.build)' in n
assert 'pcall(s.CancelWaypointInput,s)' in n and 'Logres.MinimapPreview.CancelMoveMode(s)' in n
assert 'pcall(shell.UpdateWaypointInput,shell)' in n
for field in ('InputReady','InputActive','Attempts','Result'):
    assert 'liveMinimapWaypoint'+field in n and 'liveMinimapWaypoint'+field in read('Logres/Dev/Panel.lua')
s=read('Logres/Navigation/NavigationSourceProbe.lua').split('function Projection:Unproject(view, x, y)',1)[1].split('-- A manual geometry sample',1)[0]
for token in ('self:Project(view,view)','2*x/view.width,-2*y/view.height','dx*c+dy*s,-dx*s+dy*c','mx<0 or mx>1 or my<0 or my>1','outside-chart','outside-map'):
    assert token in s,token
assert 'P0603' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0603_CHART_WAYPOINT_INPUT.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0603_chart_waypoint_input.lua'),str(R)],cwd=R,check=True)
print('P0603 direct chart waypoint STATIC PASS; Forever UNVERIFIED')
