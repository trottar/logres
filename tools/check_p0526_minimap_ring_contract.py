#!/usr/bin/env python3
"""Fixed ring only: no loss of native control/terrain and safe layout lease."""
from pathlib import Path
import subprocess, shutil
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
n=read('Logres/Immersion/NativeAccess.lua')
capture=n.split('local function captureMapTrim()',1)[1].split('local SQUARE_MAP_MASK',1)[0]
# P0532 permits only the captured-button parking writer, not map/cluster reparenting.
assert n.count('SetParent(')==1 and 'token.button:SetParent(to)' in n.split('local function writeMapParkParent(',1)[1].split('local function captureMapZoomParking(',1)[0]
for t in ('MinimapCompassTexture, MinimapBackdrop','mapFrameSafe(region)','mapFrameSafe(parent)','region:GetParent()','parent:GetParent()','backdropOwner ~= Minimap','region:GetObjectType()','kind ~= "Texture"','mapOrdinary(atlas)','atlas:lower() ~= "ui-hud-minimap-frame"','mapOrdinary(shown)','if not shown then','return {region=region, parent=parent}'):
    assert t in capture,t
assert ':Hide()' not in capture and ':Show()' not in capture
release=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
assert release.index('mapFrameSafe(trim.region)') < release.index('trim.region:Show()') < release.index('self.liveMapLease = nil') < release.index('self.liveMapShell.root:Hide()')
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
assert opening.index('captureMapTrim()') < opening.index('self.liveMapLease = lease') < opening.index('lease.trim.region:Hide()')
assert 'if self.liveMapTrimEvent then' in opening and 'self:ReleaseLiveMinimap("setup-rolled-back")' in opening
for t in ('MinimapBackdrop:Hide()', 'Minimap:Hide()', 'MinimapCompassTextureUnderlay:Hide()', 'SetMaskTexture(', 'GetRegions(', 'SetCVar(', 'OnUpdate', 'C_Timer'):
    assert t not in n,t
assert 'self.events, "CVAR_UPDATE")' in n and 'arg:lower() == "rotateminimap"' in n and 'self:RequestLiveMinimap(false, "rotation-changed")' in n
p=read('Logres/Dev/Panel.lua')
for t in ('liveMinimapTrimLease','liveMinimapTrimReason'):
    assert t in n and t in p
assert '| L-063 |' in read('docs/memory/investigations/ISSUE_LEDGER.md')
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
print('P0526 fixed-ring-only native decoration lease contract PASS; Forever UNVERIFIED')
