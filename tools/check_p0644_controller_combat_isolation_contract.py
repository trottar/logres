#!/usr/bin/env python3
"""P0643 combat failure isolation; native controls retained."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
s=(R/'Logres/Actions/Context.lua').read_text().split('-- Begin P0640 live controller HUD adapter.',1)[1].split('-- End P0640 live controller HUD adapter.',1)[0]
p=(R/'Logres/Dev/Panel.lua').read_text()
assert 'hooksecurefunc' not in s and 'InstallPressObservers' not in s and 'ObservePressed' not in s
assert 'if read(InCombatLockdown)==false then\n        local duration=api(C_ActionBar,"GetActionCooldownDuration",id)' in s
assert 'if row.duration and ok and mapOrdinary(combat) and combat==false then' in p
assert 'view.paintOperation="cooldown-duration"' in p and 'if view.paintAbort then return glyphRequests end' in p
for k in ('blockedAddon','blockedOperation','blockedStage','blockedWidget'):
    assert k in s and ('"'+k+'"') in p
assert 'self.blocked=true' in s and 'self:Stop(event)' in s
assert 'controllerOrdinary(value) and type(value)=="string"' in s
assert 'P0644' in (R/'docs/memory/CURRENT.md').read_text() and (R/'docs/memory/evidence/P0644_COMBAT_BLOCK.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for name in ('test_p0640_controller_live_hud.lua','test_p0634_controller_hud_preview.lua','test_p0641_controller_pet_yield.lua'):
    subprocess.run([lua,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0644 combat isolation, no native hooks, OOC cooldown guard, blocked attribution PASS; client UNVERIFIED')
