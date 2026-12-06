#!/usr/bin/env python3
"""P0593: explicit native foreground owners; chart and accepted bag retained."""
from pathlib import Path
import os, subprocess, shutil
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
n=read('Logres/Immersion/NativeAccess.lua');v=read('Logres/Navigation/MinimapPreview.lua')
d=read('Logres/Quest/Dialogue.lua');f=read('Logres/Quest/FlightWindow.lua')
lease=n.split('-- P0593: chart artwork remains HIGH;',1)[1].split('-- P0591: preserve the proven',1)[0]
registry=lease.split('local CHART_FOREGROUND_ROOTS = {',1)[1].split('}',1)[0]
names=('MerchantFrame','CharacterFrame','PlayerSpellsFrame','ProfessionsFrame','QuestFrame','GossipFrame','ClassTrainerFrame','BankFrame','TradeFrame','GuildRegistrarFrame','PetitionFrame','TabardFrame','MailFrame','AuctionHouseFrame','TaxiFrame')
# P0594 explicitly removes native world-map owners after the reproduced blank
# quest list. Retain exact allowlist verification for all other P0593 roots.
registry="\n".join(line.split("--",1)[0] for line in registry.splitlines())
assert set(registry.replace('"','').replace(',',' ').split())==set(names)
for token in ('CHART_FOREGROUND_NAMES[name]==true','mapOrdinary(_G[name])','_G[name]==frame','foregroundParent(frame,UIParent)','not mapFrameSafe(frame)','mapOrdinary(current)','FOREGROUND_LIMIT=1024','depth>24','foregroundMethod(node,"GetNumChildren")','foregroundMethod(node,"GetChildren")','mapNumber(count,0,FOREGROUND_LIMIT,true)','not visit(children[i],node,depth+1)','rows[#rows+1]={frame=node,parent=parent,original=strata','target=FOREGROUND_ORDER[strata]>=FOREGROUND_ORDER[original]','not mapUnlocked()','self:IsChartBuildSupported(b)','leases[name]=t;t.acquiring=true','foregroundWrite(row.frame,row.parent,row.target)','foregroundWrite(row.frame,row.parent,row.restore)','if existing.applied and not existing.pending then return true end','external-root-preserved','restore-readback-refused','acquire-rolled-back','"OnHide"','"OnShow"','name=="TaxiFrame"','self.chartFlightRecovery~=frame'):
    assert token in lease,token
assert lease.index('leases[name]=t;t.acquiring=true')<lease.index('foregroundWrite(row.frame,row.parent,row.target)')
for bad in ('SetFrameLevel','SetPoint','SetParent','SetAlpha','SetFixedFrameStrata','EnableMouse','OnUpdate','C_Timer',':Hide()',':Show()','EnumerateFrames','SetScript('):assert bad not in lease,bad
# The new bounded panel tree is separate from the original minimap incident
# inventory; no new map or global child-enumeration call.
assert n.count('foregroundMethod(node,"GetChildren")')==1
assert n.count('GetChildren(')==1
assert 'shell.root:SetFrameStrata("MEDIUM")' in n and 'frame:SetFrameStrata("MEDIUM")' in n
assert 'local OVERLAY_STRATA, FIELD_LEVEL, REGION_LEVEL, MARKER_LEVEL = "HIGH",20,21,22' in v
assert 'root:SetFrameStrata("DIALOG")' in d and 'offerActionRoot:SetFrameStrata("DIALOG")' in d
assert 'root:EnableMouse(false)' in d and 'offerActionRoot:SetFrameLevel(ownedLevel + 8)' in d
assert 'strata = "DIALOG", mouse = false' in read('Logres/Quest/TrainerPanelConfig.lua')
assert 'frame:SetFrameStrata("DIALOG")' in read('Logres/Settings/Panel.lua')
assert 'self:SyncChartForeground(false)' in n.split('function NativeAccess:RequestPreparedMap',1)[1].split('function NativeAccess:PrepareLiveMinimap',1)[0]
assert 'self:SyncChartForeground(false)' in n.split('function NativeAccess:ReleaseLiveMinimap',1)[1].split('function NativeAccess:OpenLiveMinimap',1)[0]
assert 'self:SyncChartForeground(true)' in n.split('function NativeAccess:StartLiveMapPresentation',1)[1].split('function NativeAccess:RequestCombatStockMap',1)[0]
assert 'self.chartForegroundLeases and next(self.chartForegroundLeases)' in n
assert 'if event=="PLAYER_REGEN_ENABLED" and self.chartForegroundPending then' in n
assert 'if not hostedPins then' in f and ':SetChartFlightRecovery(root,true)' in f
assert f.index(':SetChartFlightRecovery(live.root,false)')<f.index('for i = live.applied, 1, -1 do')
for key in ('liveMinimapForegroundCount','liveMinimapForegroundPending','liveMinimapForegroundReason','liveMinimapForegroundFailures','liveMinimapForegroundRefusals'):
    assert key in n and '"'+key+'"' in read('Logres/Dev/Panel.lua')
assert 'P0592' in read('docs/memory/evidence/P0593_SHARED_CHART_FOREGROUND.md')
assert 'P0593' in read('docs/memory/investigations/ISSUE_LEDGER.md')
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0593 shared exact-owner foreground strata, native restoration, dialogue/action hierarchy and retained chart STATIC PASS; client UNVERIFIED')
