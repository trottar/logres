#!/usr/bin/env python3
"""P0525 explicit native layout lease with unchanged preview/focus/compass source boundaries."""
from pathlib import Path
import shutil, subprocess, xml.etree.ElementTree as ET
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
n=read('Logres/Immersion/NativeAccess.lua');p=read('Logres/Navigation/MinimapPreview.lua')
# P0532 permits only the captured-button parking writer, not map/cluster reparenting.
assert n.count('SetParent(')==1 and 'token.button:SetParent(to)' in n.split('local function writeMapParkParent(',1)[1].split('local function captureMapZoomParking(',1)[0]
for token in ('function NativeAccess:OpenLiveMinimap()', 'function NativeAccess:ReleaseLiveMinimap(reason)', 'mapFrameSafe(frame)', 'mapUnlocked()', 'frame:GetNumPoints()', 'frame:GetPoint(i)', 'frame:SetScale(lease.scale)', 'frame:SetAlpha(lease.alpha)', 'frame:SetFrameStrata(lease.strata)', 'frame:SetFrameLevel(lease.level)', 'if not result then self.liveMapReason = "restore-failed"; return false end', 'shell.viewport:EnableMouse(false)', 'shell.viewport:EnableMouseWheel(false)', 'Logres.db.meta.minimapPosition = { x = x / w, y = y / h }', 'MINIMAP_UPDATE_ZOOM', 'self:ReleaseLiveMinimap("native-layout-transition")', 'function Logres_ToggleMinimap()', 'self:Restore("navigation", "live-map-open")', 'local prior = self.liveMapPrior', 'frame:SetAlpha(1)'):
    assert token in n, token
# P0541 deliberately supersedes the live cluster's 0.75 alpha only. Keep the
# captured stock restoration, exactly one setup alpha writer, no reassertion.
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
assert opening.count('frame:SetAlpha(')==1 and n.count('frame:SetAlpha(')==2
assert opening.index('frame:SetAlpha(1)')<opening.index('lease.requestedAlpha = 1')
assert 'root:SetAlpha(0.75)' in p
panel=read('Logres/Dev/Panel.lua')
for key in ('liveMinimapRequestedAlpha','liveMinimapCapturedAlpha'):
    assert key in n and f'"{key}"' in panel
assert 'liveMinimapRequestedAlpha = self.liveMapLease and self.liveMapLease.requestedAlpha or nil' in n
assert 'liveMinimapCapturedAlpha = self.liveMapLease and self.liveMapLease.alpha or nil' in n
release=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
assert release.index('frame:SetFrameLevel(lease.level)') < release.index('self.liveMapLease = nil') < release.index('self.liveMapShell.root:Hide()')
for token in ('GetRegions(', 'SetMaskTexture(', 'SetCVar(', 'SetBinding(', 'SetOverrideBinding', 'OnUpdate', 'C_Timer', 'SetAlpha(0)'):
    assert token not in n, token
assert 'function Preview:NewLiveShell()' in p and 'function Preview:RenderNative(model)' in p and 'self.terrain:Hide()' in p
assert 'if Logres.MinimapLiveActive then return false, "live-map-open" end' in p
x=ET.parse(R/'Logres/Bindings.xml').getroot()
assert len(x)==2 and x[0].attrib=={'name':'LOGRES_NEXT_FOCUSED_QUEST','category':'ADDONS','header':'LOGRES'} and x[0].text.strip()=='Logres_NextFocusedQuest()'
assert x[1].attrib=={'name':'LOGRES_TOGGLE_MINIMAP','category':'ADDONS','header':'LOGRES'} and x[1].text.strip()=='Logres_ToggleMinimap()'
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
print('P0525 reversible native map lease and binding contract PASS; Forever UNVERIFIED')
