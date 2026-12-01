#!/usr/bin/env python3
"""P0529 exact native container/header layout and incident-only inventory."""
from pathlib import Path
import subprocess, shutil
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
p=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
d=(R/'Logres/Dev/Panel.lua').read_text()
cap=n.split('local function captureMapIndependentLayout(lease)',1)[1].split('local function restoreMapPoints',1)[0]
for t in ('if not lease.trim or not lease.zoneFont','mapLeaseParentSafe(container,frame)','mapLeaseParentSafe(map,container)','container.Minimap ~= map','captureMapPoints(map,container)','mp[1][1] ~= "CENTER"','mp[1][4] ~= 0','captureMapPoints(container,frame)','container:GetScale()','math.min(lease.viewWidth/mw,lease.viewHeight/mh)','mapNumber(target,0.1,3)','captureMapPoints(button,frame)','captureMapPoints(region,button)','captureMapHeaderTexture(button.StateTexture,button)','captureMapHeaderTexture(button.AddTexture,button)'):
    assert t in cap,t
for t in (':SetScale(', ':SetSize(', ':SetPoint(', 'SetVertexColor(', ':Hide()', ':Show()'):
    assert t not in cap,t
apply=n.split('local function applyMapIndependentLayout(lease, shell)',1)[1].split('function NativeAccess:CaptureLiveMapButtonAudit()',1)[0]
for touched,write in [('t.containerTouched=true','t.container:SetScale(t.targetScale)'),('t.buttonTouched=true','t.button:SetSize(t.targetButtonWidth,t.buttonHeight)'),('t.regionTouched=true','t.region:SetSize(t.targetRegionWidth,t.regionHeight)'),('v.touched=true','v.region:SetVertexColor(v.r,v.g,v.b,0)')]:
    assert apply.index(touched)<apply.index(write)
assert 't.container:SetPoint("CENTER",shell.viewport,"CENTER",0,0)' in apply
assert 'lease.terrainWidth,lease.terrainHeight=t.width,t.height' in apply
release=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
for t in ('restoreMapPoints(t.container,t.points','t.container:SetScale(t.scale)','restoreMapPoints(t.button,t.buttonPoints','restoreMapPoints(t.region,t.regionPoints','v.region:SetVertexColor(v.r,v.g,v.b,v.a)','t.button:SetSize(t.buttonWidth,t.buttonHeight)','t.region:SetSize(t.regionWidth,t.regionHeight)'):
    assert release.index(t)<release.index('self.liveMapLease = nil')
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
assert opening.index('captureMapIndependentLayout(lease)')<opening.index('self.liveMapLease = lease')<opening.index('applyMapIndependentLayout(lease,shell)')
# P0530 adds a build/layout-gated canonical stock fallback; observed/restricted
# token paths and independent fit remain unchanged. P0530 owns extra policy tests.
assert 'mask-restore-token-unobserved' in n and 'if not mapAsset(asset) then' in n
assert 'if not self.liveMapMaskExternalSeen then' in n and 'local eligible,reason=stockMapMaskPolicy(lease)' in n
assert n.count('SetMaskTexture')==3 and 'SetCVar(' not in n
# No direct map sizing/reparenting, blanket hiding or newly invented native controls.
for t in ('Minimap:SetSize(', 'Minimap:SetScale(', 'Minimap:Hide()', 'SetParent(', 'SetScript("OnUpdate"', 'C_Timer', 'SetTextColor(', 'GetRegions('):
    assert t not in apply and t not in cap,t
for t in ('parent == lease.map','parent == lease.frame','parent == container','parent == MinimapBackdrop','mapFrameSafe(button)','"LibDBIcon10_" .. name'):
    assert t in n,t
audit=n.split('function NativeAccess:CaptureLiveMapButtonAudit()',1)[1].split('-- P0532: exact native Button identities only.',1)[0]
for t in ('if not lease or not mapUnlocked()','mapFrameSafe(parent)','mapNumber(n,0,128,true)','mapLeaseParentSafe(button,parent)','mapOrdinary(kind)','mapOrdinary(shown)','mapOrdinary(n)','if #names<32','GetChildren()'):
    assert t in audit,t
assert n.count('GetChildren(')==1 and n.count('CaptureLiveMapButtonAudit()')==1
assert d.count(':CaptureLiveMapButtonAudit()')==1 and 'incident.snapshot.minimapButtonAudit=audit' in d
for t in ('SetPoint(', 'SetSize(', ':Hide()', ':Show()', 'SetScale(', 'SetVertexColor(', 'SetScript('):
    assert t not in audit,t
# P0539 removes decorative grip dots but keeps the input grip.
assert 'self.grip = grip' in p and 'bindDrag(grip)' in p and 'self.dragMarks' not in p
assert 'liveMinimapIndependentLease' in n and 'liveMinimapIndependentLease' in d
for issue in ('L-063','L-064','L-065','L-066'):
    assert f'| {issue} |' in (R/'docs/memory/investigations/ISSUE_LEDGER.md').read_text()
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0529 independent native layout, exact restoration and explicit incident audit STATIC PASS; Forever UNVERIFIED')
