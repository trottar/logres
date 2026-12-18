#!/usr/bin/env python3
"""Exact-build, decorative-only native controller palette and rollback."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
c=read('Logres/Actions/Context.lua')
lease=c.split('-- P0617: a narrow native decorative palette lease.',1)[1].split('function Context:FinishPendingDisable()',1)[0]
for token in ('(build == "71309" or build == "71346" or build == "71427" or build == "71542")', 'owner ~= parent', 'objectType ~= "Texture"', 'not atlases[atlas:lower()]', 'paletteUnitColor(a)', 'anchorKey ~= "TopCenteredAnchor" or groupKey ~= "Right"', '"NormalTexture", NORMAL_ATLASES', '"CircleShadow", CIRCLE_SHADOW_ATLASES', '"SquareShadow", SQUARE_SHADOW_ATLASES', 'controllerRead(InCombatLockdown) ~= false', 'Logres.controllerKeyboardYielded ~= true', 'seen[token.region]', 'self:ReleaseControllerPalette()', 'token.r, token.g, token.b, token.a', '1, 0.80, 0.54, token.a', 'token.a * 0.55', '"apply-refused-restore-pending"', '"palette-requested"'):
    assert token in lease,token
for forbidden in ('SetBinding','SetOverrideBinding','ClearOverrideBindings','SetCVar','SaveBindings','C_Timer','OnUpdate','SetAttribute','GetAttribute','SetPoint','SetAllPoints','ClearAllPoints','SetScale','SetSize','SetParent','SetAlpha','SetAtlas','SetTexture','SetNormalAtlas','SetShown','SetScript','RegisterForClicks','EnableMouse','EnableGamePad','GetActionInfo','GetAlpha','IsShown','GetEffectiveAlpha','GetButtonState','GamepadMode:','FrameControlsManager','SmartNavigation','SlotArt','ButtonIcon','SpecialActionIcon','HighlightTexture','CircleShadowFocus','SquareShadowFocus','CheckedTexture','PossessBar','StanceBar','TargetingActionBar'):
    assert forbidden not in lease,forbidden
assert lease.count('"GetVertexColor"')==1 and lease.count('"SetVertexColor"')==1
handoff=c.split('function Context:ReconcileControllerActions(reason,settled)',1)[1].split('function Context:ResolvePolicyName(state)',1)[0]
assert 'self:ReconcileControllerPalette(ok and result == "native-controller-owned" and Logres.controllerKeyboardYielded == true)' in handoff
assert 'self:ReconcileControllerPalette(false)' in c.split('function Context:FinishPendingDisable()',1)[1].split('function Context:RestoreControllerKeyboardPresentation()',1)[0]
assert 'controllerPaletteLeased = self.controllerPaletteLeased or 0' in c
panel=read('Logres/Dev/Panel.lua')
for token in ('Controller palette=', '"controllerPaletteReason"', '"controllerPaletteCaptured"', '"controllerPaletteLeased"'):
    assert token in panel,token
assert '"controllerPaletteTokens"' not in panel
assert 'P0617' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0617_CONTROLLER_PALETTE.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
subprocess.run([engine,str(R/'tools/test_p0617_controller_palette.lua'),str(R)],cwd=R,check=True)
print('P0617 native decorative palette contract PASS; actual rendering and protected-runtime compatibility UNVERIFIED')
