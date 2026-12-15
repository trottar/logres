#!/usr/bin/env python3
"""Pet row artwork updates never mutate admitted secure visibility."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
h=(R/'Logres/HUD/HUD.lua').read_text();n=(R/'Logres/Immersion/NativeSurfaceReplacement.lua').read_text();l=(R/'Logres/Integration/Layout.lua').read_text();p=(R/'Logres/Dev/Panel.lua').read_text()
for t in ('CreateFrame("Frame", "LogresHUDPetLane", UIParent)','Logres.Layout.Bind(petLane,"allies","CENTER","CENTER")','local rowParent = unit=="pet" and petLane or allyAnchor','CreateFrame("Frame", nil, rowParent)','row.secureVisibility=true','"[@pet,exists] show; hide"','if not petVisibilityUnlocked() then return false end','if not securePet then row.frame:Show() end','if unit~="pet" or not row.secureVisibility then row.frame:Hide() end','self:RequestPetRow(false)','if row.unit~="pet" then row.frame:Hide() end','row.healthText:SetText("--%")'):
    assert t in h,t
assert h.index('row.secureVisibility=true') < h.index('pcall(RegisterStateDriver,row.frame')
prepare=n.split('function Native:PreparePetInteraction()',1)[1].split('function Native:ReleasePetInteraction()',1)[0]
assert prepare.index('hud:SetPetRowDriver(true)') < prepare.index('CreateFrame("Button"') < prepare.index('self.petInteraction = button')
release=n.split('function Native:ReleasePetInteraction()',1)[1].split('function Native:Ready(key)',1)[0]
assert release.index('trial:Release("pet-row-withdrawal")') < release.index('self.petInteraction=nil') < release.index('hud:SetPetRowDriver(false)')
assert 'group({hud.allyAnchor,hud.petLane},.42,.64,0,26)' in l
for t in ('petRowSecure','petRowVisibilityMode','petRowDriverRefused','petRowWanted'):assert '"'+t+'"' in p,t
assert 'P0649' in (R/'docs/memory/CURRENT.md').read_text() and (R/'docs/memory/evidence/P0649_PET_ROW_COMBAT.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0649_pet_row_combat.lua'),str(R)],cwd=R,check=True)
print('P0649 pet row combat contract PASS; client UNVERIFIED')
