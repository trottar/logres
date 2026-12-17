#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
r=Path(__file__).resolve().parents[1];c=(r/'Logres/Actions/Context.lua').read_text()
assert 'self:ScheduleControllerHUDStart(event,true)' in c and 'self:ScheduleControllerHUDStart("module-enable",true)' in c
assert 'self:ReconcileControllerActions(ticket.reason,true)' in c and 'if not settled and ok and result=="native-controller-owned"' in c
assert 'BINDINGS_LOADED' in c and 'VARIABLES_LOADED' in c
assert 'self:WakeControllerStartup("native-layer-ready")' in c and 'Gamepad.HideMainMenu' in c
assert 'context:ReconcileControllerActions("hud-start-request",true)' in c and 'keyboard-owner-not-yielded' in c
assert c.count('C_Timer')==1 and 'ActivateBindingContext(' not in c and 'DeactivateBindingContext(' not in c
assert 'self.controllerHUDStartTicket=nil' in c and 'controllerStartupReconciles' in (r/'Logres/Dev/Panel.lua').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for t in ('test_p0616_controller_action_handoff.lua','test_p0640_controller_live_hud.lua'):
 subprocess.run([lua,str(r/'tools'/t),str(r)],cwd=r,check=True)
print('P0672 full actual-source late controller admission contract PASS; client UNVERIFIED')
