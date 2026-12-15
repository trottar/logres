#!/usr/bin/env python3
"""Live device glyphs, native active-layer highlight, reversible owned pet handoff."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
r=lambda p:(R/p).read_text()
c=r('Logres/Actions/Context.lua');v=r('Logres/Dev/Panel.lua');p=r('Logres/HUD/PetActionExecutionProbe.lua');t=r('Logres/Immersion/PetBarVisibilityTrial.lua')
s=c.split('-- Begin P0640 live controller HUD adapter.',1)[1].split('-- End P0640 live controller HUD adapter.',1)[0]
for token in ('GetNormalActiveInputIconButtonTexture','row.glyph=glyphs[i]','glyph=glyphs[4+i]','glyph=glyphFor(row.physicalKey)','petCommandIndex','PetHasActionBar','PET_ICON_GLOBALS','controllerOrdinary(name)','pet-native-coverage','pet-partial-coverage','HasAvailablePetActions','GamepadPetActionFlyout','GamepadPetSpellFlyout','integer(spell,1,2147483647)','Logres.ControllerHUDVisual.Highlight(self.view,source.layer)','self:PetYield(petCovered==true)','self:PetYield(false)','petYieldReason'):
    assert token in s,token
assert 'ACTION_LABELS' not in s and 'GetBindingText' not in s
for token in ('tile.glyph.SetAtlas','tile.glyph:Hide()','tile.layerFocus','local function controllerHighlightLayer','Highlight=controllerHighlightLayer','selected==recipe.key','tile.cooldown:GetFrameLevel()+1'):
    assert token in v,token
lease=p.split('function Probe:RequestControllerPresentation(wanted)',1)[1].split('function Probe:GetResultState()',1)[0]
assert lease.index('if InCombatLockdown()')<lease.index('trial.ReleaseControllerActionBar')<lease.index('self:HideProbe()')
for token in ('self.controllerPetYieldInProgress=true','self.controllerPetYielded=true','self.controllerPetYielded=false','self:Arm()','button.activationFeedbackFrame:Hide()'):
    assert token in lease,token
assert 'self.controllerPetYielded == true or self.controllerPetYieldInProgress == true' in p
assert 'self.controllerPetYielded and not self.controllerPetWanted' in p
bar=t.split('function Trial:ReleaseControllerActionBar()',1)[1].split('function Trial:Release(reason)',1)[0]
assert 'InCombatLockdown()' in bar and 'NATIVE_SHOW' in bar and 'UnregisterStateDriver(bar, "visibility")' in bar and 'self.barDriver=false' in bar
assert 'unitDriver' not in bar and 'PetFrame' not in bar
for forbidden in ('SetBinding(', 'SetOverrideBinding', 'SetAttribute(', 'GetAttribute(', 'SetScript("OnUpdate"', 'C_Timer', 'NewTicker', 'GetAlpha(', 'GetPoint(', 'CastPetAction(', 'PressActionButton('):
    assert forbidden not in lease+bar+s,forbidden
assert 'P0641' in r('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0641_CONTROLLER_FEEDBACK.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for name in ('test_p0640_controller_live_hud.lua','test_p0634_controller_hud_preview.lua','test_p0641_controller_pet_yield.lua'):
    subprocess.run([lua,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0641 device glyphs, active layer and owned pet fallback contract PASS; client UNVERIFIED')
