#!/usr/bin/env python3
"""Independent bounded observer; never extend native action ownership."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
c=(R/'Logres/Actions/Context.lua').read_text();p=(R/'Logres/Dev/Panel.lua').read_text()
s=c.split('-- Begin P0648 independent blocked-action observer.',1)[1].split('-- End P0648 independent blocked-action observer.',1)[0]
for fragment in ('pcall(Logres.RegisterEvent','register("ADDON_ACTION_BLOCKED")','register("ADDON_ACTION_FORBIDDEN")','if not controllerOrdinary(value)','self.lastLogres or self.last','controllerRead(InCombatLockdown)','pcall(Logres.TraceEvent'):
    assert fragment in s,fragment
for forbidden in ('CreateFrame','SetScript','Unregister','hooksecurefunc','C_Timer','OnUpdate','SetAlpha','SetAttribute','GetAttribute','GetChildren','GetParent','GetAction','GetName','debugstack','tostring','SetBinding'):
    assert forbidden not in s,forbidden
# P0650 requalifies the explicitly armed comparison after P0649; observer
# lifetime must remain independent of every stop reason, not just P0645.
for fragment in ('self.policyAuditStage = "primary-feedback"','self.policyAuditStage = "pet-opacity"','self.policyAuditStage = nil','self.stopAuditStage="callback-unregister"','self.stopAuditStage=nil','self:Stop(event)','self:Hide("combat-state-unverified")'):
    assert fragment in c,fragment
assert 'incident.snapshot.controllerCombatAudit = pickTraceStatus(ownedTraceStatus(function()' in p
for fragment in ('"blockedRegistered"','"operationKind"','"hudRefreshes"','"keyboardYielded"','"rootDrivers"','"logresEvents"'):
    assert fragment in p,fragment
assert (R/'docs/memory/evidence/P0648_COMBAT_ATTRIBUTION.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0648_combat_attribution.lua'),str(R)],cwd=R,check=True)
print('P0648 independent combat attribution STATIC PASS; client UNVERIFIED')
