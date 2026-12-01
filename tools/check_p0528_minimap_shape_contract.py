#!/usr/bin/env python3
"""P0528: narrowly observed reversible mask, addon-only launchers and native font."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
n=read('Logres/Immersion/NativeAccess.lua')
observer=n.split('function NativeAccess:InstallLiveMapMaskObserver()',1)[1].split('function NativeAccess:CaptureLiveMapMask',1)[0]
# P0532 permits only the captured-button parking writer, not map/cluster reparenting.
assert n.count('SetParent(')==1 and 'token.button:SetParent(to)' in n.split('local function writeMapParkParent(',1)[1].split('local function captureMapZoomParking(',1)[0]
for t in ('mapUnlocked()', 'mapFrameSafe(map)', 'self.liveMapMaskObserverFrame == map', 'pcall(hooksecurefunc, map, "SetMaskTexture"', 'mapOrdinary(frame)', 'mapAsset(asset)', 'owner.liveMapMaskWriting ~= nil', 'owner.liveMapMaskObserved = ordinary and asset or nil', 'lease.mask.external = true'):
    assert t in observer,t
for t in ('WriteLiveMapMask','SetAlpha(',':Hide()',':Show()',':SetPoint(', 'RequestLiveMinimap'):
    assert t not in observer,t
capture=n.split('function NativeAccess:CaptureLiveMapMask(lease)',1)[1].split('function NativeAccess:WriteLiveMapMask',1)[0]
for t in ('if not lease.trim then','self:InstallLiveMapMaskObserver()', 'self.liveMapMaskObserved','map.GetMaskTexture','mapAsset(observed)','mask-getter-restricted-or-invalid','mask-restore-token-unobserved','return {asset=asset}'):
    assert t in capture,t
writer=n.split('function NativeAccess:WriteLiveMapMask(lease, asset)',1)[1].split('local function captureMapLauncher',1)[0]
for t in ('mapUnlocked()', 'mapFrameSafe(lease.map)', 'mapAsset(asset)', 'lease.map ~= self.liveMapMaskObserverFrame','self.liveMapMaskWriting = asset','pcall(lease.map.SetMaskTexture, lease.map, asset)','self.liveMapMaskWriting = nil'):
    assert t in writer,t
assert n.count('hooksecurefunc')==2 and observer.count('hooksecurefunc')==2
assert n.count('SetMaskTexture')==3 and n.count('pcall(lease.map.SetMaskTexture, lease.map, asset)')==1
assert n.count('self:WriteLiveMapMask(')==2
for t in ('SetMaskTexture(', 'GetRegions(', 'Minimap:SetSize(', 'Minimap:SetScale(', 'SetCVar(', 'OnUpdate', 'C_Timer', 'MinimapBackdrop:Hide()', 'Minimap:Hide()'):
    assert t not in n,t
launcher=n.split('local function captureMapLauncher',1)[1].split('local function mapFont',1)[0]
for t in ('mapFrameSafe(button)', 'button:GetParent()', 'button:GetName()', 'button:GetObjectType()', 'button:IsShown()', 'owner ~= parent', 'name ~= expectedName', 'mapOrdinary(shown)', 'if not shown then', 'AddonCompartmentFrame', 'LibStub:GetLibrary("LibDBIcon-1.0", true)', 'lib:GetButtonList()', 'library.GetMinimapButton', 'mapNumber(#names, 0, 128, true)', 'mapOrdinary(name)', '"LibDBIcon10_" .. name'):
    assert t in launcher,t
for t in (':Hide()',':Show()','SetAlpha(','.db','SetScript('):
    assert t not in launcher,t
zone=n.split('local function captureMapZoneFont',1)[1].split('local function mapLeaseParentSafe',1)[0]
for t in ('MinimapZoneText, lease.frame.ZoneTextButton','mapFrameSafe(region)', 'region:GetParent()', 'button:GetParent()', 'kind ~= "FontString"','region:GetFont()', 'Logres.Theme.activeQuest.titleFont','math.min(targetSize, height, 12)', 'mapFont(path,size,flags)', 'region:SetFont(path, size, flags)'):
    assert t in zone,t
for t in ('SetText(', 'GetText(', 'SetTextColor(', 'SetScript(', 'SetFontObject(', ':Hide()', ':Show()'):
    assert t not in zone,t
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
for t in ('self:CaptureLiveMapMask(lease)','captureMapLaunchers(lease)','captureMapZoneFont(lease)','captureMapTerrainFit(lease)'):
    assert opening.index(t)<opening.index('self.liveMapLease = lease')
assert opening.index('lease.mask.touched = true')<opening.index('self:WriteLiveMapMask(lease, SQUARE_MAP_MASK)')
assert opening.index('token.touched = true')<opening.index('token.button:Hide()')
assert opening.index('z.touched = true')<opening.index('writeMapZoneFont(z.region, z.targetPath')
release=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
for t in ('lease.mask.external', 'not lease.mask.touched','self:WriteLiveMapMask(lease, lease.mask.asset)','lease.zoneFont.touched','mapLeaseParentSafe(z.region, z.parent)','writeMapZoneFont(z.region, z.path, z.size, z.flags)','token.touched','mapLeaseParentSafe(token.button, token.parent)','token.button:Show()'):
    assert release.index(t)<release.index('self.liveMapLease = nil')
assert 'if lease.mask and not lease.mask.external then' in opening
for key in ('MaskReason','MaskObserved','MaskObserver','MaskLease','LauncherReason','LauncherCount','ZoneFontReason','TerrainWidth','TerrainHeight'):
    assert 'liveMinimap'+key in n and 'liveMinimap'+key in read('Logres/Dev/Panel.lua')
for lid in ('064','065','066'):
    assert '| L-'+lid+' |' in read('docs/memory/investigations/ISSUE_LEDGER.md')
# P0529 permits only one explicit, bounded incident-only button inventory.
audit=n.split('function NativeAccess:CaptureLiveMapButtonAudit()',1)[1].split('-- P0532: exact native Button identities only.',1)[0]
assert n.count('GetChildren(')==1 and audit.count('GetChildren(')==1
for token in ('SetPoint(', 'SetSize(', ':Hide()', ':Show()', 'SetScale(', 'SetAlpha(', 'SetVertexColor(', 'SetScript('):
    assert token not in audit,token
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0528 exact-token mask trial, launcher/font leases and prior contracts STATIC PASS; Forever UNVERIFIED')
