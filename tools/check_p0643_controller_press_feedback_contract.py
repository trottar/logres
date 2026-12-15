#!/usr/bin/env python3
"""Native pressed-style observation and legible independent device glyphs."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
r=lambda p:(R/p).read_text()
s=r('Logres/Actions/Context.lua').split('-- Begin P0640 live controller HUD adapter.',1)[1].split('-- End P0640 live controller HUD adapter.',1)[0]
p=r('Logres/Dev/Panel.lua')
observer=s.split('function HUD:InstallPressObservers(unit)',1)[1].split('function HUD:Hide(reason)',1)[0]
for token in ('read(InCombatLockdown)~=false','nativeBuild()','self.pressAttempted=true','seen[owner]','GetActionButtonByIndex','pcall(hooksecurefunc,entry.owner,"ApplyPressedStyle"','self.pressHooks==32','self.pressReady=false','self.pressFault=true'):
    assert token in observer,token
assert observer.count('pcall(hooksecurefunc,')==1
for token in ('bool(pressed)==nil','owner~=entry.owner','source.page~=self.page','source.layer~=entry.key','self:ClearPresses()','self:InstallPressObservers(source.unit)','pressDowns','pressUps'):
    assert token in s,token
for token in ('SetScript("OnUpdate"','GetButtonState(','IsKeyDown(','GetAttribute(','SetAttribute(','SetBinding(','PressActionButton(','CastPetAction(','C_Timer','NewTicker'):
    assert token not in s,token
for token in ('line:SetColorTexture(1,.79,.32,.96)','tile.glyph:SetSize(item.size*.68,item.size*.68)','tile.pressFeedback','wash:SetColorTexture(1,.96,.78,.30)','Pressed=controllerPressed,ClearPressed=controllerClearPressed','"pressReason","pressHooks","pressDowns","pressUps"'):
    assert token in p,token
assert 'aura:SetAlpha(.32)' not in p
assert 'P0643' in r('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0643_CONTROLLER_PRESS_FEEDBACK.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for name in ('test_p0640_controller_live_hud.lua','test_p0634_controller_hud_preview.lua','test_p0641_controller_pet_yield.lua'):
    subprocess.run([lua,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0643 exact native style observer, distinct press feedback and larger device glyphs PASS; client UNVERIFIED')
