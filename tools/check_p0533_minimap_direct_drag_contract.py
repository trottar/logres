#!/usr/bin/env python3
"""P0533: exact, capability-gated direct mouse binding and palette leases."""
from pathlib import Path
import subprocess,shutil
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
p=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
d=(R/'Logres/Dev/Panel.lua').read_text()
cap=n.split('local function captureMapDirectDrag(lease)',1)[1].split('local function writeMapDragScript(',1)[0]
for t in ('lease.independentLayout','mapLeaseParentSafe(map,lease.independentLayout.container)','map:HasScript(event)','map:GetScript(event)','mapOrdinary(fn)','prior.OnMouseDown~=nil','prior.OnMouseUp~=nil','clickMethod~=stock','stockClick=prior.OnClick==stock'):
    assert t in cap,t
for t in ('SetScript(event,',':RegisterForDrag(', 'StartMoving(', ':Hide()',':Show()'): assert t not in cap,t
writer=n.split('local function writeMapDragScript(',1)[1].split('local function cancelMapDirectDrag(',1)[0]
assert n.count(':SetScript(')==2 and 'events:SetScript("OnEvent"' in n and 't.map:SetScript(event,replacement)' in writer
for t in ('mapUnlocked()','mapLeaseParentSafe(t.map,t.parent)','t.map:GetScript(event)','mapOrdinary(current)','current~=expected'): assert t in writer,t
assert 'local MAP_DRAG_EVENTS={"OnMouseDown","OnMouseUp","OnClick"}' in n
assert 'if current==t.handlers[event] then\n                writeMapDragScript(t,event,current,t.prior[event])' in n
assert 't.active=false' in n and 't.touched[event]=true\n        writeMapDragScript(t,event,t.prior[event],t.handlers[event])' in n
assert 'pcall(GetCursorPosition)' in n and 'mapNumber(x,-100000,100000)' in n
assert 'g.moved=not active() or not x or ((x-g.x)^2+(y-g.y)^2>=16)' in n
assert 'elseif g.clickArgs or t.stockClick then dispatch(g,frame)' in n
assert 'pcall(t.prior.OnClick,frame,(unpack or table.unpack)(args,1,args.n))' in n
assert 'pcall(IsMouseButtonDown,"LeftButton")' in n and 'mapOrdinary(held) and held==false' in n
assert 'direct-click-dispatch-failed' in n and 'pcall(restoreMapDirectDrag,t,shell)' in n
assert 'if direct and direct.gesture and not direct.gesture.finished then active=false end' in n
assert n.count('cancelMapDirectDrag(self.liveMapLease and self.liveMapLease.directDrag,self.liveMapShell)')>=3
for t in ('RegisterForDrag(', 'SetCVar(', 'C_Timer','OnUpdate','GetMouseFocus(', 'GetMouseFoci(', 'SetBlipTexture(', 'SetPlayerTexture(', 'SetIconScale(', 'Minimap:Set'):
    assert t not in n,t
for t in ('shell.viewport:EnableMouse(false)','shell.viewport:EnableMouseWheel(false)','shell:SetMoveMode(active)','publishMapShape(lease)'): assert t in n,t
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
assert opening.index('captureMapDirectDrag(lease)')<opening.index('self.liveMapLease = lease')<opening.index('applyMapDirectDrag(self,lease,shell)')
assert opening.index('captureMapPalette(lease)')<opening.index('self.liveMapLease = lease')<opening.index('writeMapPalette(t,false)')
rel=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
assert rel.index('restoreMapDirectDrag(lease.directDrag,self.liveMapShell)')<rel.index('self.liveMapLease = nil')<rel.index('self.liveMapShell.root:Hide()')
assert rel.index('writeMapPalette(t,true)')<rel.index('self.liveMapLease = nil')
pal=n.split('local function captureMapPalette(lease)',1)[1].split('local function writeMapPalette(',1)[0]
for t in ('tracking.Button','button.StateTexture','button.AddTexture','ui-hud-minimap-tracking-button','ui-hud-minimap-daycycle','ui-hud-minimap-nightcycle','v.frame.CoordText','mapLeaseParentSafe(region,parent)','mapOrdinary(atlas)','mapNumber(a4,0,1)','region:GetTextColor()'): assert t in pal,t
for t in (':Hide()',':Show()',':SetScript(',':SetAtlas(',':SetTexture(',':SetVertexColor(',':SetTextColor('): assert t not in pal,t
for t in ('name:SetFont(path,15,flags)','self.terrainInset=inset','if model.terrainFit and model.squareFit then self.terrainInset:Show() else self.terrainInset:Hide() end','self.locationName:SetTextColor(0.94,0.84,0.62,1)'): assert t in p,t
for key in ('PaletteCount','DirectReason','DirectActive','DirectDown','DirectUp','DirectDrags','DirectClicks','DirectFailures'):
    assert 'liveMinimap'+key in n and 'liveMinimap'+key in d,key
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0533 direct drag and palette STATIC PASS; Forever UNVERIFIED')
