#!/usr/bin/env python3
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
T=read('Logres/Immersion/TargetFrameReplacement.lua');P=read('Logres/HUD/WorldTargetProbe.lua');D=read('Logres/Dev/Panel.lua')
menu=T.split('-- P0609:',1)[1].split('function TargetFrameReplacement:EnableInteraction()',1)[0]
for x in ('SecureUnitButtonTemplate,SecureHandlerStateTemplate','"*type2", "togglemenu"','"unit", "target"','"targetFallback"','if newstate == "hide" then self:Hide() end','[combat] hide; [@target,noexists] hide; ready','playerMenuUnlocked()','self.playerMenuName:SetText(UnitName("target"))','Player actions  ·  Right-click','PlayerMenuFailOpen','DisableReplacement, self, "player-menu-fail-open"'):
    assert x in menu,x
assert menu.index('if not playerMenuUnlocked()') < menu.index('self.playerMenu:Show()')
assert T.index('and not self:BuildPlayerMenu()') < T.index('local snapshot, captureError = self:CaptureStock()')
probe=P.split('-- P0609:',1)[1].split('-- P0441:',1)[0]
for x in ('readBoolean(UnitInParty, unit)','callOrdinary(UnitInRaid, unit)','raid and 40 or 4','readEventNameplate(unit)','readBoolean(anchor.IsForbidden,anchor)','SampleGroupAnchors','ObserveGroupAnchorEvent'):
    assert x in probe,x
for x in ('SetAlpha(', 'SetPoint(', 'SetCVar(', 'GetNamePlates(', 'CreateFrame(', 'C_Timer', 'OnUpdate'):
    assert x not in probe,x
assert 'nameplateShowFriends = "0", nameplateShowFriendlyPlayers = "0"' in read('Logres/Immersion/Controller.lua')
assert 'selectedPlayerMenu' in D and 'groupAnchorProbe' in D
assert 'P0609' in read('docs/memory/CURRENT.md') and 'L-091' in read('docs/memory/investigations/ISSUE_LEDGER.md')
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
subprocess.run([engine,str(R/'tools/test_p0609_player_menu_group_probe.lua'),str(R)],cwd=R,check=True)
print('P0609 menu and anchor audit PASS; client UNVERIFIED; green world renderer deferred')
