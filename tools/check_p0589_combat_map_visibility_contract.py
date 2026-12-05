#!/usr/bin/env python3
"""Prepared ordinary map visibility and corpse marker; client acceptance separate."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
n=read('Logres/Immersion/NativeAccess.lua');v=read('Logres/Navigation/MinimapPreview.lua');d=read('Logres/Dev/Panel.lua')
cap=n.split('function NativeAccess:CanUsePreparedMap()',1)[1].split('function NativeAccess:WritePreparedVisibility',1)[0]
for t in ('self:IsChartBuildSupported(build)','mapFrameSafe(l.frame)','mapFrameSafe(s.root)','l.frame~=MinimapCluster','l.map~=Minimap','mapLeaseParentSafe(l.map,l.independentLayout.container)','mapOrdinary(locked)'):
    assert t in cap,t
vis=n.split('function NativeAccess:WritePreparedVisibility(wanted)',1)[1].split('function NativeAccess:CanStartPreparedOverlay',1)[0]
assert vis.index('self:CanUsePreparedMap()')<vis.index('pcall(frame[method],frame)')
assert vis.index('set(l.frame,"Hide")')<vis.rindex('set(s.root,"Hide")')
for t in ('SetAlpha','SetPoint','SetParent','SetMaskTexture','SetIconScale','SetZoom','IsShown','IsVisible','SetTracking'):
    assert t not in vis,t
assert 'self.liveMapVisible=wanted' in vis and 'self.liveMapPreparedInvalid=true' in vis
request=n.split('function NativeAccess:RequestPreparedMap(wanted,source)',1)[1].split('function NativeAccess:PrepareLiveMinimap()',1)[0]
for t in ('mapUnlocked() and self.blipTrial','o.Stop,o,"chart-hidden"','self.liveMapRequested=wanted','self.liveMapShell:SetLiveProgressionWanted(false)'):
    assert t in request,t
prepare=n.split('function NativeAccess:PrepareLiveMinimap()',1)[1].split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[0]
assert 'not mapUnlocked()' in prepare and 'self.liveMapPreparing=true' in prepare
assert 'if self.liveMapPrepared then open=self.liveMapVisible==true end' in n
assert 'elseif self.liveMapPrepared or (self.liveMapCombatStock and not mapUnlocked()) then' in n
assert 'if event=="PLAYER_ENTERING_WORLD" then' in n and 'self.liveMapPrepareEnabled=true' in n
assert 'self.liveMapPrepared and not self.liveMapPreparedInvalid and self.liveMapVisible and not self.blipTrial' in n
assert 'if self.liveMapPrepared then self.liveMapLocationDeferred=true;return end' in n
assert 'if self.liveMapPrepared and (not self.liveMapVisible or self.liveMapPreparedInvalid) then return nil end' in n
stock=n.split('function NativeAccess:RequestCombatStockMap(wanted)',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
for t in ('token.shown~=true','token.frame~=MinimapCluster','mapFrameSafe(token.frame)','locked~=true','wanted and "Show" or "Hide"'):
    assert t in stock,t
assert 'SetPoint' not in stock and 'SetIconScale' not in stock
assert n.count('"SetIconScale"')==2 and 'OnUpdate' not in n and 'C_Timer' not in n
assert 'not self.built or not access or not access.CanStartPreparedOverlay' in v
for t in ('Navigation-Tombstone-Icon','pin.corpseArtAvailable','Distance: %.0f yd','row.x-view.playerX','if row.kind=="corpse" then add(row,row.kind,row.label) end','detailCorpseShown','detailCorpseArt','detailCorpseDistance','detailCorpseEdge'):
    assert t in v,t
for t in ('liveMinimapPrepared','liveMinimapVisible','liveMinimapCombatStock','liveMinimapLocationDeferred','liveMinimapVisibilityReason','liveMinimapVisibilityChanges','liveMinimapVisibilityFailures','detailCorpseShown','detailCorpseArt','detailCorpseDistance','detailCorpseEdge'):
    assert '"'+t+'"' in d,t
assert 'P0589' in read('docs/memory/CURRENT.md') and 'L-083' in read('docs/memory/investigations/ISSUE_LEDGER.md') and 'L-084' in read('docs/memory/investigations/ISSUE_LEDGER.md')
assert (R/'docs/memory/evidence/P0589_COMBAT_MAP_VISIBILITY_AND_CORPSE.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0589 prepared visibility and corpse presentation STATIC PASS; Forever runtime UNVERIFIED')
