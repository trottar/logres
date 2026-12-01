#!/usr/bin/env python3
"""P0531 addon-owned drag mode and live presentation; preserve native input."""
from pathlib import Path
import subprocess,shutil
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
p=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
# P0532 permits only the captured-button parking writer, not map/cluster reparenting.
assert n.count('SetParent(')==1 and 'token.button:SetParent(to)' in n.split('local function writeMapParkParent(',1)[1].split('local function captureMapZoomParking(',1)[0]
for token in ('root:EnableMouse(true)','bindDrag(root)','move:SetAllPoints(root)','move:Hide()','Move map  |  Alt + drag','function Preview:SetMoveMode(active)','self:CanDrag()','function Preview:CancelMoveMode()','inset:EnableMouse(false)','inset:EnableMouseWheel(false)','model.terrainFit and model.squareFit','ready and n == 6 and model.footerFit == true','self.zoomStops[z+1]','self:SetZoomLevel(index)','self.zoomSlider:Hide()'):
    assert token in p,token
for token in ('"MODIFIER_STATE_CHANGED"','pcall(IsAltKeyDown)','mapOrdinary(held)','shell:SetMoveMode(active)','shell.viewport:EnableMouse(false)','shell.viewport:EnableMouseWheel(false)','function NativeAccess:SetLiveMinimapZoom(level)','mapNumber(level,0,64,true)','pcall(lease.map.SetZoom, lease.map, level)','self.liveMapShell:CancelMoveMode()'):
    assert token in n,token
assert n.count('SetMaskTexture')==3 and n.count('pcall(lease.map.SetZoom,')==1
assert 'SetParent(' not in p
# P0544 permits a finite moving-map driver only in its independent owner.
assert 'OnUpdate' not in n and 'OnUpdate' not in p.split('-- P0544: independent native-minimap quest presentation trial.',1)[0]
for token in ('SetCVar(','C_Timer','Minimap:Set'):
    assert token not in n and token not in p,token
for issue in ('L-067','L-068'):
    assert f'| {issue} |' in (R/'docs/memory/investigations/ISSUE_LEDGER.md').read_text()
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0531 drag/style STATIC PASS; Forever UNVERIFIED')
