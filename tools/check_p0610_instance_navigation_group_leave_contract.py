#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
P=read('Logres/Navigation/NavigationSourceProbe.lua'); M=read('Logres/Navigation/MinimapPreview.lua'); N=read('Logres/Immersion/NativeAccess.lua'); H=read('Logres/HUD/HUD.lua'); D=read('Logres/Dev/Panel.lua'); C=read('Logres/Immersion/Controller.lua')
for x in ('local function instanceLocalMap','result.instanceLocalMap=instanceLocalMap','if not instanceLocalMap(map,info) then return nil end'):assert x in P,x
for x in ('view.surfaceScope="instance-local-map"','view.floorKey="instance-map:"..view.instanceID..":"..view.mapID','view.floorKey~=prior.floorKey','instance-stock-restore-pending','projectionReason=self.projectionReason'):assert x in M,x
assert 'view.surfaceScope=="instance-local-map" then return false end' in N
click=H.split('function HUD:GroupLeaveClick',1)[1].split('function HUD:GetGroupLeaveIncidentStatus',1)[0]
for x in ('groupRead(InCombatLockdown)~=false','groupRead(IsInGroup)~=true','mode~=self.groupLeaveMode','pcall(C_PartyInfo.LeaveParty)','pcall(ConfirmOrLeaveParty)','pcall(UnitPopup_OpenMenu,"SELF"','native-requested-unconfirmed'):assert x in click,x
assert 'partyFrameSuppressionDesired = false' in C
assert 'nameplateShowFriends = "0", nameplateShowFriendlyPlayers = "0"' in C
assert 'probe:SampleGroupAnchors()' in D and 'groupLeave' in D
assert 'instance-destination-unverified' in read('Logres/Quest/Progress.lua')
assert 'P0610' in read('docs/memory/CURRENT.md')
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
subprocess.run([engine,str(R/'tools/test_p0610_instance_compass.lua'),str(R)],cwd=R,check=True)
print('P0610 instance navigation and group exit contract PASS; client UNVERIFIED')
