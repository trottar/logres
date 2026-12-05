#!/usr/bin/env python3
"""P0530 bounded canonical stock mask policy and native footer geometry."""
from pathlib import Path
import subprocess,shutil
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
p=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
d=(R/'Logres/Dev/Panel.lua').read_text()
policy=n.split('local function stockMapMaskPolicy(lease)',1)[1].split('local function mapAsset',1)[0]
for token in ('lease.independentLayout','lease.trim','mapUnlocked()', 'GetBuildInfo()', 'version ~= "1.60.1"','not NativeAccess:IsChartBuildSupported(build)','interface ~= 16001','mapOrdinary(build)','mapOrdinary(rotated)','rotated ~= false','lease.frame.UpdateMinimapConfig','MinimapClusterMixin.UpdateMinimapConfig','method~=nativeMethod'):
    assert token in policy,token
for token in ('SetCVar(', 'SetMaskTexture(', ':UpdateMinimapConfig(', 'SetPoint(', 'SetScale(', ':Hide()', ':Show()'):
    assert token not in policy,token
assert n.count('"ui-hud-minimap-frame-generic-mask"')==1
capture=n.split('function NativeAccess:CaptureLiveMapMask(lease)',1)[1].split('function NativeAccess:WriteLiveMapMask',1)[0]
assert capture.index('mask-getter-restricted-or-invalid')<capture.index('if not self.liveMapMaskExternalSeen then')
assert 'return {asset=FOREVER_STOCK_MASK, stockPolicy=true}' in capture
assert 'return {asset=asset}, "mask-token-captured"' in capture
assert 'owner.liveMapMaskExternalSeen = true' in n and 'self.liveMapMaskExternalSeen = false' in n
assert 'square-stock-policy-requested' in n and 'stock-mask-restored' in n
assert n.count('SetMaskTexture')==3 and 'SetCVar(' not in n
cap=n.split('local function captureMapFooter(lease)',1)[1].split('local function restoreMapPoints',1)[0]
for token in ('lease.independentLayout','lease.frame.DielFrame','d.Background:GetAtlas()','ui-hud-minimap-daycycle','ui-hud-minimap-nightcycle','t.container.PlayerCoords','c.CoordText','capture(c,lease.map,96,18,298)','mapLeaseParentSafe(frame,t.container)','captureMapPoints(frame,relative)','mapNumber(target,0.05,3)'):
    assert token in cap,token
for token in ('SetPoint(', 'SetScale(', ':Hide()', ':Show()', 'GetText(', 'SetText('):
    assert token not in cap,token
apply=n.split('local function applyMapFooter(lease,shell)',1)[1].split('function NativeAccess:CaptureLiveMapButtonAudit()',1)[0]
assert apply.index('v.touched=true')<apply.index('v.frame:SetScale(v.targetScale)')<apply.index('v.frame:SetPoint(')
release=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
assert release.index('restoreMapPoints(v.frame,v.points')<release.index('self.liveMapLease = nil')
assert 'mapLeaseParentSafe(v.frame,v.parent)' in release and 'v.frame:SetScale(v.scale)' in release
for k in ('liveMinimapStockMaskPolicy','liveMinimapStockPolicyReason','liveMinimapFooterReason','liveMinimapFooterCount'):
    assert k in n and k in d
assert 'model.footerFit==true' in p and 'self.zoomOrnament:Show()' in p and 'self.zoomOrnament:Hide()' in p
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0530 stock policy and native footer STATIC PASS; Forever UNVERIFIED')
