#!/usr/bin/env python3
"""P0517: login provider health and strictly gated one-time recovery."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
s=read('Logres/Navigation/QuestieDBNearby.lua')
for fragment in ('self.providerStartupChecked = true', 'self.providerLoadAttempted = true',
                 'health.enabled ~= "yes" or health.loadable ~= "yes"',
                 'health.loading ~= "no" or health.loaded ~= "no"',
                 'readBoolean(_G.InCombatLockdown) ~= false',
                 'pcall(addon.LoadAddOn, "QuestieDB")',
                 'ordinary(addonName, "string") == "QuestieDB"',
                 'and not self.providerLoadInProgress', 'self:StartIndex(event)',
                 'self:WarnProviderUnavailable()', 'read(lib.RequireContract, 1) ~= true',
                 'self:Unavailable("provider-unavailable-or-incompatible")',
                 'read(lib.RequireContract, 4) == true'):
    assert fragment in s, fragment
assert s.count('pcall(addon.LoadAddOn, "QuestieDB")')==1
for forbidden in ('C_Timer','EnableAddOn(', 'DisableAddOn(', 'ReloadUI(', 'SetCVar(', 'loadstring'):
    assert forbidden not in s,forbidden
assert '## OptionalDeps: QuestieDB' in read('Logres/Logres.toc')
assert 'Logres questiedbhealth:' in read('Logres/Core/Commands.lua')
for f in ('providerHealth','providerEnabled','providerVersion','providerLoaded','providerContract','providerLoadResult'):
    assert '"'+f+'"' in read('Logres/Dev/Panel.lua'), f
assert 'P0517' in read('docs/memory/CURRENT.md')
assert 'P0517' in read('docs/memory/PRE_HANDOFF_AUDIT.md')
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
if engine:
    subprocess.run([engine,str(R/'tools/test_p0517_questiedb_health.lua'),str(R)],cwd=R,check=True)
else:
    print('P0517 actual-source fixture DEFERRED: no Lua engine')
print('P0517 provider startup and diagnostics contract STATIC PASS; client UNVERIFIED')
