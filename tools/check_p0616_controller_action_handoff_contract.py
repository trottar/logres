#!/usr/bin/env python3
"""Native controller owner coexistence, bounded OOC keyboard presentation lease."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda path:(R/path).read_text(encoding='utf-8')
c=read('Logres/Actions/Context.lua')
lease=c.split('function Context:RestoreControllerKeyboardPresentation()',1)[1].split('function Context:ResolvePolicyName(state)',1)[0]
assert 'GamepadMainActionBarFrame' in c and 'GamepadModeInGameCore' in c
assert 'controllerRead(InCombatLockdown) ~= false' in lease
assert lease.index('main:Release()')<lease.index('primary.cluster:Hide()')
assert lease.index('stock:RequestEnabled(false)')<lease.index('primary.cluster:Hide()')
assert lease.index('keyboardRouteClear(primary)')<lease.index('primary.cluster:Hide()')
assert lease.index('self:RestoreControllerKeyboardPresentation() then')<lease.index('main:Reconcile(reason)')
for forbidden in ('SetBinding(', 'SetOverrideBinding', 'ClearOverrideBindings', 'SetCVar(', 'SaveBindings(', 'C_Timer', 'OnUpdate', 'SetAttribute(', 'GetAttribute(', 'GamepadMainActionBarFrame:', 'GamepadMode:', 'GetActionInfo(', 'GetAlpha(', 'IsShown('):
    assert forbidden not in lease,forbidden
for path in ('Logres/Actions/MainReplacement.lua','Logres/Actions/StockReplacement.lua','Logres/Immersion/Controller.lua'):
    assert 'Logres:ControllerActionYield()' in read(path),path
for path in ('Logres/Actions/Primary.lua','Logres/Actions/SecondaryUtility.lua'):
    assert 'if enabled == true and Logres.controllerKeyboardYielded == true then return false end' in read(path),path
panel=read('Logres/Dev/Panel.lua')
for token in ('"GAMEPADACTIONBUTTON",8,native','"GAMEPADLEFTMOD"','"GAMEPADRIGHTMOD"','"OPENRADIAL"','"TOGGLEUIFOCUS"','"Native controller context"','"controllerKeyboardYielded"'):
    assert token in panel,token
assert (R/'docs/memory/evidence/P0616_CONTROLLER_ACTION_HANDOFF.md').is_file()
assert 'P0616' in read('docs/memory/CURRENT.md')
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
subprocess.run([engine,str(R/'tools/test_p0616_controller_action_handoff.lua'),str(R)],cwd=R,check=True)
print('P0616 controller action handoff contract PASS; native runtime UNVERIFIED')
