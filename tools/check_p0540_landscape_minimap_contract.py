#!/usr/bin/env python3
"""P0540 live folio layout and reversible, source-matched utility artwork."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
p=read('Logres/Navigation/MinimapPreview.lua');n=read('Logres/Immersion/NativeAccess.lua');d=read('Logres/Dev/Panel.lua')
old,chart=p.split('-- P0535: isolated',1)
for t in ('width,height = 460,405','viewport:SetSize(VIEW_WIDTH, viewHeight)','viewport:SetPoint("TOPLEFT",root,"TOPLEFT",16,-43)','local LIVE_VIEW_HEIGHT = VIEW_WIDTH','header:SetSize(230,32)','group:SetSize(96,232)','group:SetPoint("TOPLEFT",self.viewport,"TOPRIGHT",8,-48)','self.zoomLabel:SetPoint("BOTTOM",self.root,"BOTTOM",-50,20)','self:OpenWorldMap()','self.locationName:SetTextColor(0.94,0.84,0.62,1)'):
    assert t in old,t
assert 'local headerW=280/scale' in n and 'local labelW=230/scale' in n
cap=n.split('local function captureMapUtilityArt(lease)',1)[1].split('local function restoreMapUtilityArt(t)',1)[0]
for t in ('mapLeaseParentSafe(frame,parent)','mapLeaseParentSafe(region,frame)','frame:GetObjectType()','mapOrdinary(atlas)','atlas:lower()~=expected','mapNumber(a,0,1)','lease.frame.Tracking','t.Button','GameTimeFrame','indicator.MailFrame','mail.NewMailAnim,mail.MailReminderAnim','ui-hud-minimap-tracking-button','ui-hud-minimap-calendar-button','ui-hud-minimap-mail-icon'):
    assert t in cap,t
for t in ('SetVertexColor(',':Hide()',':Show()',':SetScript(',':CreateTexture(',':SetTexture('):assert t not in cap,t
apply=n.split('local function applyMapUtilityArt(owner,t)',1)[1].split('-- P0533: ordinary left drag',1)[0]
assert 'cached and cached.frame~=t.frame' in apply
assert apply.index('if not mapOrdinary(loaded) or loaded~=true then return end')<apply.index('t.art:Show()')<apply.index('v.region:SetVertexColor(v.r,v.g,v.b,0)')
assert apply.index('v.touched=true')<apply.index('v.region:SetVertexColor(v.r,v.g,v.b,0)')
restore=n.split('local function restoreMapUtilityArt(t)',1)[1].split('local function applyMapUtilityArt',1)[0]
assert restore.index('pcall(v.region.SetVertexColor,v.region,v.r,v.g,v.b,v.a)')<restore.index('if not success then error("utility-restore-failed") end')<restore.index('t.art:Hide()')
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
assert opening.index('captureMapUtilityArt(lease)')<opening.index('self.liveMapLease = lease')<opening.index('applyMapUtilityArt(self,t)')
release=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
assert release.index('restoreMapUtilityArt(t)')<release.index('self.liveMapLease = nil')<release.index('self.liveMapShell.root:Hide()')
for t in ('SetScript(', 'SetParent(', 'SetAtlas(', 'RegisterEvent(', 'C_Timer','OnUpdate','GetChildren(', 'GetRegions(', 'SetMaskTexture(', 'SetCVar('):assert t not in cap+apply+restore,t
for t in ('Minimap:SetSize(', 'Minimap:SetScale(', 'SetBlipTexture(', 'SetPlayerTexture('):assert t not in n,t
assert 'TimeManagerClockButton,TimeManagerClockTicker' in n
for key in ('Tracking','Calendar','Mail'):
    assert 'liveMinimapUtility'+key in n and 'liveMinimapUtility'+key in d
for name in ('chart_tracking.tga','chart_calendar.tga','chart_mail.tga'):
    assert name in cap
    asset=(R/'Logres/Media/Compass'/name).read_bytes()
    assert len(asset)>128*128*4 and asset[2]==2 and int.from_bytes(asset[12:14],'little')==128 and int.from_bytes(asset[14:16],'little')==128 and asset[16]==32
assert '| L-072 |' in read('docs/memory/investigations/ISSUE_LEDGER.md') and '| L-073 |' in read('docs/memory/investigations/ISSUE_LEDGER.md')
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua');assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0540 landscape folio and bounded reversible native utility artwork STATIC PASS; Forever UNVERIFIED')
