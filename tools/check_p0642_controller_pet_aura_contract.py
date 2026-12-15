#!/usr/bin/env python3
"""Separate pet display/route evidence and subdued held-layer aura."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
r=lambda p:(R/p).read_text()
s=r('Logres/Actions/Context.lua').split('-- Begin P0640 live controller HUD adapter.',1)[1].split('-- End P0640 live controller HUD adapter.',1)[0]
p=r('Logres/Dev/Panel.lua')
pet=s.split('local function petCommandIndex',1)[1].split('function HUD:Source()',1)[0]
assert pet.index('if PET_INDEX[name] then')<pet.index('local spellKnown=controllerOrdinary(spell)')
assert 'if not petClass() then return' not in pet
for token in ('bool(token)==true and name or nil','icon==key','if owners and canonical and field(nativeCommands,canonical)','covered=owners','table.concat(states)','covered and count>0','petSlotClasses','petNativeOwners'):
    assert token in (s if token.startswith('petSlot') or token.startswith('petNative') else pet),token
assert 'self:PetYield(petCovered==true)' in s
for token in ('tile:CreateTexture(nil,"BACKGROUND",nil,-2)','aura:SetTexture(style.assets.flash)','aura:SetBlendMode("ADD")','aura:SetAlpha(.32)','aura:Hide();tile.layerFocus[1]=aura','"petSlotClasses","petNativeOwners"'):
    assert token in p,token
assert 'line:SetColorTexture(1,.79,.32,.96)' not in p
assert (R/'docs/memory/evidence/P0642_CONTROLLER_PET_AURA.md').is_file() and 'P0642' in r('docs/memory/CURRENT.md')
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for name in ('test_p0640_controller_live_hud.lua','test_p0634_controller_hud_preview.lua','test_p0641_controller_pet_yield.lua'):
    subprocess.run([lua,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0642 independent pet presentation, native coverage fallback and exterior aura PASS; client UNVERIFIED')
