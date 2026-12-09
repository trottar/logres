#!/usr/bin/env python3
"""Read-only controller probe and inert focus lifecycle; no live input ownership."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
panel=read('Logres/Dev/Panel.lua')
model=panel.split('-- P0614: read-only controller capability boundary',1)[1].split('local function ensureDiagnosticsDB()',1)[0]
view=panel.split('-- P0614 one-shot read-only transition sample.',1)[1].split('-- Native-control labels report',1)[0]
for token in ('IsGamepadUIEnabled','IsUsingGamepad','GamepadModeInGameCore','IsBindingContextActive','GetBindingContextForAction','IsBindingForGamePad','read(GetBindingText,k,1)','ButtonBindingToIndex','GetAllDeviceIDs','GetBindingKey, command','combat-or-unverified','Focus:Replace','Focus:Confirm(generation,id)','generation==self.generation','count>64','self:Cancel()'):
    assert token in model, token
for token in ('INPUT_DEVICE_INTERFACE_TRANSITION','GAME_PAD_DISCONNECTED','PLAYER_REGEN_DISABLED','PLAYER_ENTERING_WORLD','UnregisterAllEvents','SubscribePreferences','unsubscribe()','OnHide','focus:Confirm(focus.generation,focus.selected)','controller:CanPreview()','ArmControllerObservation','StopControllerObservation','controller:TransitionLabel(newMode,oldMode)','BeginDiagnosticRun("controllercheck transition")'):
    assert token in view, token
for token in ('SetOverrideBinding','SetBinding','SaveBindings','SetCVar','EnableGamePadButton','EnableGamePadStick','EnableKeyboard','SetPropagateKeyboardInput','OnGamePadButtonDown','OnUpdate','ActivateBindingContext','DeactivateBindingContext','SetAttribute(','GetAttribute(','SetSuperTrackedQuestID','SmartNavigation:','FrameControlsManager:','GetDeviceMappedState)'):
    assert token not in model+view, token
assert (model+view).count('C_Timer.After(0,deferred)')==1 and (model+view).count('C_Timer')==1
assert 'label="Controller Check"' in panel and 'label="Controller Preview"' in panel
assert 'incident.snapshot.controller=pickTraceStatus' in panel
assert 'P0614' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0614_CONTROLLER_FOUNDATION.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
subprocess.run([engine,str(R/'tools/test_p0614_controller_foundation.lua'),str(R)],cwd=R,check=True)
print('P0614 controller foundation contract PASS; native gameplay UNVERIFIED')
