#!/usr/bin/env python3
"""Deferred lease continuity and owned event recovery, no new stock suppression."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
n=read('Logres/Immersion/NativeAccess.lua');h=read('Logres/HUD/HUD.lua');p=read('Logres/Immersion/PlayerFrameReplacement.lua');d=read('Logres/Dev/Panel.lua')
assert 'function NativeAccess:CanRetainDeferredMinimap()' in n
for t in ('source~="binding"','source~="location-data-unavailable"','locked==true','self.liveMapClosePending','reason=="closed" and self:CanRetainDeferredMinimap()', 'liveMinimapCloseSource','liveMinimapCloseRetained'):
    assert t in n,t
for t in ('GetPlayerMenuGeometry','interaction:SetSize(w,h)','"playerReaction", "CENTER", "CENTER"','self.interactionAnchorReady == true','"*type2", "togglemenu"'):
    assert t in p,t
assert 'SetAllPoints(' not in p and 'LeaveParty(' not in p
for t in ('function HUD:RefreshPetRow(event)','"PET_UI_UPDATE"','RegisterUnitEvent("UNIT_PET", "player")','function HUD:GetPetRowIncidentStatus()', 'function HUD:GetPlayerMenuGeometry()', 'pcall(issecretvalue,exists)','row.nameText:SetText(UnitName(unit))','row.healthBar.status:SetValue(percent)'):
    assert t in h,t
for t in ('liveMinimapCloseSource','liveMinimapCloseRetained','GetMenuIncidentStatus','GetPetRowIncidentStatus'):
    assert t in d,t
assert 'P0564' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0564_MAP_MENU_PET_CONTINUITY.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for test in ('test_p0525_live_minimap.lua','test_p0564_menu_pet.lua'):
    subprocess.run([engine,str(R/'tools'/test),str(R)],cwd=R,check=True)
print('P0564 map lease, menu anchor and pet event contract PASS; Forever UNVERIFIED')
