#!/usr/bin/env python3
"""Native exact-name command coverage, stock-first OOC yield, classified refusal."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
c=(R/'Logres/Actions/Context.lua').read_text();p=(R/'Logres/Dev/Panel.lua').read_text()
s=c.split('-- Begin P0640 live controller HUD adapter.',1)[1].split('-- End P0640 live controller HUD adapter.',1)[0]
t=s.split('local function petToken(token)',1)[1].split('local function petCommandIndex',1)[0]
assert 'controllerOrdinary(token) and (token==true or type(token)=="number")' in t
for marker in ('petToken(token) and name or nil','if owners and canonical and field(nativeCommands,canonical)','integer(spell,1,2147483647)','covered and count>0','petSlotEvidence','table.concat(evidence)'):
    assert marker in s, marker
r=s.split('function HUD:Refresh(reason)',1)[1].split('function HUD:Modal(event)',1)[0]
assert r.index('self.view:Show()')<r.index('if not locked and combat==false and read(InCombatLockdown)==false then')<r.index('self:PetYield(petCovered==true)')
assert 'elseif not petCovered then self:PetYield(false) end' in r
assert '"petSlotEvidence"' in p
assert 'hooksecurefunc' not in s and 'C_Timer' not in s
assert 'P0651' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0651_CONTROLLER_PET_HANDOFF.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for name in ('test_p0640_controller_live_hud.lua','test_p0641_controller_pet_yield.lua'):
    subprocess.run([lua,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0651 numeric native tokens, unknown-slot fallback, OOC stock-first handoff and combat continuity PASS; client UNVERIFIED')
