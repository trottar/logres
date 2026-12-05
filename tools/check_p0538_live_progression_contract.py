#!/usr/bin/env python3
"""P0538: extend live shell only; preserve native leases, XP pulse and rejected prototype."""
from pathlib import Path
import shutil
import subprocess

R=Path(__file__).resolve().parents[1]
read=lambda path:(R/path).read_text()
n=read('Logres/Immersion/NativeAccess.lua')
p=read('Logres/Navigation/MinimapPreview.lua')
a='        self.liveMapShell:SetLiveProgressionWanted(false)\n'
b='    shell:SetLiveProgressionWanted(true)\n'
# P0589 separates prepared visibility from actual lease release. Both
# close paths must stop progression; preparation alone must not start it.
assert n.count(a)==2 and n.count(b)==1
release=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
assert release.count(a)==1
assert release.index('self.liveMapLease = nil')<release.index(a)<release.index('self.liveMapShell.root:Hide()')
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:StartLiveMapPresentation()',1)[0]
assert opening.index('if not applied then')<opening.index('if self.liveMapPreparing then')<opening.index('self:StartLiveMapPresentation()')
assert 'return true' in opening.split('if self.liveMapPreparing then',1)[1].split('self:StartLiveMapPresentation()',1)[0]
assert b not in opening
presentation=n.split('function NativeAccess:StartLiveMapPresentation()',1)[1].split('function NativeAccess:RequestCombatStockMap',1)[0]
assert presentation.count(b)==1
visibility=n.split('function NativeAccess:RequestPreparedMap(wanted,source)',1)[1].split('function NativeAccess:PrepareLiveMinimap()',1)[0]
assert visibility.count(a)==1
assert visibility.index('self:WritePreparedVisibility(wanted)')<visibility.index('if wanted then')<visibility.index('self:StartLiveMapPresentation()')<visibility.index(a)
assert 'function XP:ReadChartSample()' in read('Logres/Quest/XP.lua')
original,chart=p.split('-- P0535: isolated',1)
old,new=original.split('-- P0538: native-backed shell progression only.',1)
for token in ('if self.liveGeometry then width,height = 460,405 end','root:SetSize(width, height)','viewport:SetSize(VIEW_WIDTH, viewHeight)','self:StopLiveProgression()','self:StartLiveProgression()'):
    assert token in old,token
for token in ('CAMP_BENEFITS_ID = 1229741','GetPlayerAuraBySpellID,CAMP_BENEFITS_ID','if not ordinary(aura)','if not ordinary(id)','id~=CAMP_BENEFITS_ID','out.state="active"','state="unknown"','ReadChartSample()','result.earned~=nil','x.reserve~=nil','math.min(1,x.earned+x.reserve)','self.progressionRunning=false','group.RegisterEvent,group,event','self.progression.UnregisterAllEvents','if not self.progressionRunning then return end','group:SetPoint("TOPLEFT",self.viewport,"TOPRIGHT",8,-48)','group:EnableMouse(false)','group:EnableMouseWheel(false)','f:RegisterForDrag("LeftButton")','self.progressionFire:Hide();self.progressionEmbers:Hide();self.progressionUnknown:Hide()'):
    assert token in new,token
for token in ('OnUpdate','C_Timer','Minimap:Set','MinimapCluster','SetParent(','SetCVar(','GetMapArt','SetUserWaypoint(','baselineXP','HidePulse','ClearBaseline','state="expiring"','SetTexture(1229741'):
    assert token not in new,token
assert new.count('out.state="active"')==1
assert new.count('out.state="absent"')==1
assert 'if absent then out.state="absent" end' in new
assert new.count('GetAuraDataByIndex')==2 and 'local function verifyHearthAbsence()' in new
assert new.count('GetPlayerAuraBySpellID')==2
for name in ('chart_medallion.tga','chart_campfire.tga'):
    asset=(R/'Logres/Media/Compass'/name).read_bytes()
    assert len(asset)>128*128*4 and asset[2]==2 and int.from_bytes(asset[12:14],'little')==128 and int.from_bytes(asset[14:16],'little')==128 and asset[16]==32
    assert name in new
panel=read('Logres/Dev/Panel.lua')
assert 'incident.snapshot.liveMinimapProgression=pickTraceStatus' in panel and 'shell:GetLiveProgressionStatus()' in panel
for key in ('"hearthState"','"hearthReason"','"hearthSpellID"','"xpReason"','"restReason"','"earned"','"reserve"'):
    assert key in panel.split('incident.snapshot.liveMinimapProgression=',1)[1].split('local chartFields',1)[0],key
assert '| L-071 |' in read('docs/memory/investigations/ISSUE_LEDGER.md')
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0538 live shell progression and positive aura and gated negative evidence STATIC PASS; Forever UNVERIFIED')
