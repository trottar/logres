#!/usr/bin/env python3
"""Controller-aware owned layout, bounded native legend lease, foreground menu fallback."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda path:(R/path).read_text(encoding='utf-8')
l=read('Logres/Integration/Layout.lua');c=read('Logres/Actions/Context.lua');t=read('Logres/Immersion/TargetFrameReplacement.lua');n=read('Logres/Immersion/NativeAccess.lua');p=read('Logres/Dev/Panel.lua')
for token in ('playerReaction = { id = "resource", x = 50.0, y = 90.0 }','CONTROLLER_RESOURCE_RULE = { id = "resource", x = 50.0, y = 97.3 }','resourceLaneRule(key, rule)','function Layout.SetControllerResourceLane(wanted)','local anchor = anchors.playerReaction','resource-move-refused-restored','GetControllerResourceStatus'):
    assert token in l, token
assert 'Logres.Layout.Bind(resourceBar, "playerReaction", "CENTER", "CENTER")' in read('Logres/HUD/HUD.lua')
assert '"playerReaction", "CENTER", "CENTER") == true' in read('Logres/Immersion/PlayerFrameReplacement.lua')
lease=c.split('-- P0619: source-identified passive persistent legend',1)[1].split('-- A normal UNIT_AURA/PLAYER_REGEN callback',1)[0]
for token in ('"IsForbidden"','"IsProtected"','"GetObjectType"','"GetNumPoints"','"GetPoint"','controllerRead(InCombatLockdown) ~= false','legendSame(original,{"TOPLEFT",UIParent,"TOPLEFT",5,-5})','moved={"TOPLEFT",UIParent,"TOPLEFT",5,-230}','legend-external-anchor','token.partial = true','self.controllerLegendAttempted == frame','paletteBuildReady()','self:NativeControllerActionsReady()','"ActionButton2"','TargetFrame_OpenMenu'):
    assert token in lease,token
for token in ('SetBinding(', 'SetOverrideBinding', 'ClearOverrideBindings', 'SetCVar(', 'SetAttribute(', 'GetAttribute(', 'SetScale(', 'SetAlpha(', 'SetFrameStrata(', 'SetParent(', 'SetScript(', 'RegisterForClicks(', 'C_Timer', 'OnUpdate', 'TargetFrame_OpenMenu(', 'SetUseCompactLayout(', 'GamepadMainActionBarFrame:', 'GamepadMode:', 'SmartNavigation'):
    assert token not in lease,token
assert lease.index('"IsProtected"') < lease.index('"GetPoint"')
assert 'button:SetFrameStrata("LOW")' in t
assert 'return self:HidePlayerMenu("controller-chart-native-menu")' in t
assert 'target.playerMenuChartYielded' in t and 'if not playerMenuUnlocked() then return end' in t
assert 'Logres.MinimapLiveActive=wanted\n    if not wanted and Logres.RefreshControllerChartPlayerMenu' in n
assert n.count('Logres:RefreshControllerChartPlayerMenu()')==3
for token in ('Controller resource=','controllerResourceReason','controllerLegendReason','controllerLegendLeased'):
    assert token in p,token
assert 'L-094' in read('docs/memory/investigations/ISSUE_LEDGER.md') and 'P0619' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0619_CONTROLLER_LAYOUT.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
for file in ('test_p0619_controller_layout.lua','test_p0609_player_menu_group_probe.lua'):
    subprocess.run([engine,str(R/'tools'/file),str(R)],cwd=R,check=True)
print('P0619 controller resource/legend/selected-player layout contract PASS; client UNVERIFIED')
