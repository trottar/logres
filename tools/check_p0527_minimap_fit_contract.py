#!/usr/bin/env python3
"""Live-only viewport geometry, uniform native root fit, no child mutation."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
n=read('Logres/Immersion/NativeAccess.lua');p=read('Logres/Navigation/MinimapPreview.lua')
# P0532 permits only the captured-button parking writer, not map/cluster reparenting.
assert n.count('SetParent(')==1 and 'token.button:SetParent(to)' in n.split('local function writeMapParkParent(',1)[1].split('local function captureMapZoomParking(',1)[0]
for token in ('local WIDTH, HEIGHT = 360, 310','local VIEW_WIDTH, FIXTURE_VIEW_HEIGHT = 328, 221','local LIVE_VIEW_HEIGHT = VIEW_WIDTH','self.liveGeometry and LIVE_VIEW_HEIGHT or FIXTURE_VIEW_HEIGHT','root:SetSize(width, height)','}, width, height)','viewport:SetSize(VIEW_WIDTH, viewHeight)','setmetatable({liveGeometry = true}', 'theme.assets.panel'):
    assert token in p,token
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
for token in ('if not self:PlaceLiveMinimapShell(shell) then return nil end','mapNumber(width, 1, 2000)','mapNumber(height, 1, 2000)','math.min(width / lease.width, height / lease.height)','mapNumber(scale, 0.5, 2)','lease.fitScale, lease.viewWidth, lease.viewHeight = scale, vw, vh','frame:SetScale(scale)'):
    assert token in opening,token
assert opening.index('mapNumber(scale, 0.5, 2)') < opening.index('self.liveMapLease = lease') < opening.index('frame:SetScale(scale)')
assert 'mapNumber(w, sw, 100000)' in n and 'mapNumber(h, sh, 100000)' in n
for token in ('SetMaskTexture(', 'GetRegions(', 'Minimap:SetSize(', 'Minimap:SetScale(', 'MinimapContainer:SetSize(', 'MinimapBackdrop:Hide()', 'OnUpdate', 'C_Timer'):
    assert token not in n,token
for key in ('FitScale','ViewWidth','ViewHeight','ClusterWidth','ClusterHeight'):
    assert 'liveMinimap'+key in n and 'liveMinimap'+key in read('Logres/Dev/Panel.lua')
# P0528 allows exactly one captured-token mask setter wrapper; preserve the
# historical ban on every direct or additional native mask write.
assert n.count('pcall(lease.map.SetMaskTexture, lease.map, asset)') == 1
assert n.count('SetMaskTexture') == 3  # presence gate, exact posthook, guarded writer
assert 'lease.mask.touched = true' in n and 'lease.mask.external' in n
# P0529 permits only one explicit, bounded incident-only button inventory.
audit=n.split('function NativeAccess:CaptureLiveMapButtonAudit()',1)[1].split('-- P0532: exact native Button identities only.',1)[0]
assert n.count('GetChildren(')==1 and audit.count('GetChildren(')==1
for token in ('SetPoint(', 'SetSize(', ':Hide()', ':Show()', 'SetScale(', 'SetAlpha(', 'SetVertexColor(', 'SetScript('):
    assert token not in audit,token
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0527 live geometry and native lease contract PASS; Forever UNVERIFIED')
