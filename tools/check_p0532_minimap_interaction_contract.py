#!/usr/bin/env python3
"""P0532 exact control parking, independent header, input priority and public map shape."""
from pathlib import Path
import subprocess,shutil
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
p=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
d=(R/'Logres/Dev/Panel.lua').read_text()
cap=n.split('local function captureMapPark(button,parent)',1)[1].split('local function writeMapParkParent',1)[0]
for token in ('mapLeaseParentSafe(button,parent)','kind~="Button"','mapOrdinary(shown)','mapNumber(level,0,10000,true)','captureMapPoints(button,parent)','button:GetScale()'):
    assert token in cap,token
for token in ('SetParent(', ':Hide()', ':Show()', 'SetScript(', 'SetPoint('): assert token not in cap,token
writer=n.split('local function writeMapParkParent(token,from,to)',1)[1].split('local function captureMapZoomParking',1)[0]
assert n.count('SetParent(')==1 and 'token.button:SetParent(to)' in writer
assert 'mapUnlocked()' in writer and 'mapLeaseParentSafe(token.button,from)' in writer and 'mapFrameSafe(to)' in writer
assert 'captureMapPark(lease.map.ZoomIn,lease.map),captureMapPark(lease.map.ZoomOut,lease.map)' in n
assert 'captureMapPark(lease.independentLayout.button,lease.frame)' in n
assert 'if ok and a and b and a.button~=b.button then return {a,b} end' in n
assert 'token.touched=true\n    writeMapParkParent(token,token.parent,park)' in n
assert 'restoreMapPoints(token.button,token.points,token.points[1])' in n
op=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
for token in ('captureMapZoomParking(lease,shell)','captureMapLocationParking(lease,shell,self.liveMapZoneEvents)','captureMapShapeProvider(lease)'):
    assert op.index(token)<op.index('self.liveMapLease = lease')
assert op.index('shell:RenderLocation(lease.locationModel)')<op.index('parkMapControl(lease.locationPark,shell.nativeParking)')
rel=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
assert rel.index('restoreMapControl(lease.locationPark,self.liveMapShell.nativeParking)')<rel.index('restoreMapPoints(t.button,t.buttonPoints')<rel.index('frame:SetFrameLevel(lease.level)')<rel.index('finishMapControl(lease.locationPark)')<rel.index('self.liveMapLease = nil')
assert 'releaseMapShape(lease)' in rel
for token in ('mapOrdinary(prior)','type(prior)~="function"','_G.GetMinimapShape~=t.prior','if t.active and not lease.mask.external then return "SQUARE" end','_G.GetMinimapShape==t.provider then _G.GetMinimapShape=t.prior end'):
    assert token in n,token
for token in ('GetMinimapZoneText()','C_PvP.GetZonePVPInfo()','mapOrdinary(name)','mapOrdinary(pvp)','ZONE_CHANGED_NEW_AREA','ToggleWorldMap()','self:RequestLiveMinimap(false,"location-data-unavailable")'):
    assert token in n,token
for token in ('header:EnableMouse(true)','bindDrag(header)','header:SetScript("OnDragStart"','self.headerDragged=true','theme.titleFont','name:SetAllPoints(header)','park:Hide()','park:EnableMouse(false)','{self.moveOverlay,self.root:GetFrameLevel()+80}','SetFixedFrameStrata(true)','SetPropagateMouseClicks(false)','move:SetScript("OnMouseDown"','move:SetScript("OnMouseUp"','self.moveDown=(self.moveDown or 0)+1','pcall(self.root.StartMoving,self.root)'):
    assert token in p,token
assert n.index('shell.root:SetFrameStrata("LOW")')<n.index('shell:ConfigureLiveInputLayers()')
# P0544 permits a finite moving-map driver only in its independent owner.
assert 'OnUpdate' not in n and 'OnUpdate' not in p.split('-- P0544: independent native-minimap quest presentation trial.',1)[0]
for token in ('SetCVar(', 'C_Timer', 'Minimap:Set', 'SetOverrideBinding', 'SetBinding('): assert token not in n and token not in p,token
for token in ('liveMinimapZoomParkCount','liveMinimapLocationOwned','liveMinimapShapePublished','liveMinimapMoveDown','liveMinimapMoveUp','liveMinimapMoveStarts','liveMinimapMoveStops','liveMinimapMoveSaves','liveMinimapMoveFailures'):
    assert token in n and token in d,token
assert '| L-069 |' in (R/'docs/memory/investigations/ISSUE_LEDGER.md').read_text()
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0532 source contract STATIC PASS; Forever UNVERIFIED')
