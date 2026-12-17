#!/usr/bin/env python3
"""Same normal renderer through combat; no protected native mutation in lockdown."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
c=(R/'Logres/Actions/Context.lua').read_text()
b=c.split('-- Begin P0657 normal crossbar presentation owner.',1)[1].split('-- End P0657 normal crossbar presentation owner.',1)[0]
assert 'transportPlan' not in b and 'ReturnGeometry' not in c and 'skinNativeRoot' not in b
for forbidden in ('SetPoint(', 'SetScale(', 'SetSize(', 'SetParent(', 'RegisterStateDriver', 'SetAttribute(', 'hooksecurefunc', 'C_Timer', ':Click('):assert forbidden not in b,forbidden
assert 'local ok,result=pcall(row.alphaSetter,obj,value)' in b
mouse=b.split('local function restoreMouse(token)',1)[1].split('function Crossbar:VisualRestored()',1)[0]
assert 'if not unlocked() then return false end' in mouse and 'write(row.frame,"EnableMouse",row.enabled)' in mouse
capture=b.split('local function capture(unit,stance)',1)[1].split('local function restoreVisual',1)[0]
assert 'alphaSetter=setter' in capture and 'IsMouseClickEnabled' in capture
assert 'if token.hidden and token.mouseHeld then self.wanted=true;return true end' in b
assert 'if locked or not unlocked() then self.reason="stock-no-unlocked-lease";return false end' in b
assert 'if reason=="PLAYER_REGEN_DISABLED" and locked==false then' in c and 'earlyCombatRetained' in c
assert 'local replicate=admitted==true or not stock:VisualRestored()' in c
assert 'local admitted=stock:Reconcile(source.unit,self.armed\n' in c
assert 'P0668' in (R/'docs/memory/CURRENT.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for f in ('test_p0657_crossbar.lua','test_p0640_controller_live_hud.lua'):
    subprocess.run([lua,str(R/'tools'/f),str(R)],cwd=R,check=True)
print('P0668 correct persistent controller visual owner; actual refusal restores native artwork and OOC mouse; client UNVERIFIED')
