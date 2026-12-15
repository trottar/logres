#!/usr/bin/env python3
"""Native pressed-style observation and legible independent device glyphs."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
r=lambda p:(R/p).read_text()
s=r('Logres/Actions/Context.lua').split('-- Begin P0640 live controller HUD adapter.',1)[1].split('-- End P0640 live controller HUD adapter.',1)[0]
p=r('Logres/Dev/Panel.lua')
# P0644 withdrew the P0643 observer after an actual combat block.
# Preserve the visual contracts; require no native hook installation.
assert 'function HUD:InstallPressObservers' not in s and 'hooksecurefunc' not in s
assert 'combat-failure-observer-withdrawn' in s and 'self:ClearPresses()' in s
for token in ('SetScript("OnUpdate"','GetButtonState(','IsKeyDown(','GetAttribute(','SetAttribute(','SetBinding(','PressActionButton(','CastPetAction(','C_Timer','NewTicker'):
    assert token not in s,token
for token in ('line:SetColorTexture(1,.79,.32,.96)','tile.glyph:SetSize(item.size*.68,item.size*.68)','tile.pressFeedback','wash:SetColorTexture(1,.96,.78,.30)','Pressed=controllerPressed,ClearPressed=controllerClearPressed','"pressReason","pressHooks","pressDowns","pressUps"'):
    assert token in p,token
assert 'aura:SetAlpha(.32)' not in p
assert 'P0643' in r('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0643_CONTROLLER_PRESS_FEEDBACK.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for name in ('test_p0640_controller_live_hud.lua','test_p0634_controller_hud_preview.lua','test_p0641_controller_pet_yield.lua'):
    subprocess.run([lua,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0643 distinct press art and larger glyphs PASS (native observer withdrawn by P0644); client UNVERIFIED')
