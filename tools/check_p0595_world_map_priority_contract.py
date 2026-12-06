#!/usr/bin/env python3
"""P0595: world map presentation priority without native hierarchy mutation."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda name:(R/name).read_text()
n=read('Logres/Immersion/NativeAccess.lua');d=read('Logres/Dev/Panel.lua')
priority=n.split('-- P0595: WorldMap owns its hierarchy.',1)[1].split('BINDING_NAME_LOGRES_TOGGLE_MINIMAP',1)[0]
for token in ('self:RequestLiveMinimap(false,"world-map-priority")','self:RequestLiveMinimap(true,"world-map-resume")','self.worldMapPriorityOpen==open','self.worldMapResume=false;self.worldMapPriorityPending=false','register("WorldMapOnShow",true)','register("WorldMapOnHide",false)','self:OwnCleanup(cleanup)','mapUnlocked() and mapFrameSafe(WorldMapFrame)','pcall(WorldMapFrame.IsShown,WorldMapFrame)','mapOrdinary(shown) and shown==true','if not self:IsEnabled() then'):
    assert token in priority,token
assert priority.count('WorldMapFrame.IsShown')==1
for token in ('SetFrameStrata','SetFrameLevel','SetParent','SetAlpha','SetPoint','GetChildren','HookScript','SetScript','C_Timer','OnUpdate','WorldMapFrame:Show','WorldMapFrame:Hide','QuestMapFrame','QuestLogPopupDetailFrame'):
    assert token not in priority,token
request=n.split('function NativeAccess:RequestLiveMinimap(wanted, source)',1)[1].split('function NativeAccess:ToggleLiveMinimap',1)[0]
assert request.index('self.worldMapPriorityOpen and explicit')<request.index('self:RequestPreparedMap(wanted==true,source)')
assert 'self.worldMapResume=wanted==true' in request
assert 'if self.worldMapPriorityOpen then return self:RequestLiveMinimap(not self.worldMapResume,source) end' in n
assert 'if event=="PLAYER_REGEN_ENABLED" and self.worldMapPriorityPending then' in n
assert 'if key=="navigation" or key=="all" then self.worldMapResume=false;self.worldMapPriorityPending=false end' in n
assert 'self:InstallWorldMapPriority()' in n
for key in ('Registered','Open','Resume','PriorityPending','PriorityReason','PriorityFailures'):
    # exact exported scalars have a common WorldMap prefix, not protected reads
    field='liveMinimapWorldMap'+('Priority'+key if key in ('Registered','Open') else key)
    assert field in n and '"'+field+'"' in d,field
for name in ('CURRENT.md','investigations/ISSUE_LEDGER.md','evidence/P0595_WORLD_MAP_PRIORITY.md'):
    assert 'P0595' in read('docs/memory/'+name)
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0595 native world-map events, complete chart visibility suspension and selection restoration STATIC PASS; client UNVERIFIED')
