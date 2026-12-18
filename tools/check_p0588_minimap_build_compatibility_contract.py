#!/usr/bin/env python3
"""P0588: source-audited build admission, same fail-open lease."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text();v=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
policy=n.split('function NativeAccess:IsChartBuildSupported(build)',1)[1].split('local function mapNumber',1)[0]
assert 'mapOrdinary(build) and type(build)=="string"' in policy
assert '(build=="71139" or build=="71309" or build=="71346" or build=="71427" or build=="71542")' in policy
assert n.count('"71309"')==1 and '"71309"' not in v
assert 'not NativeAccess:IsChartBuildSupported(build)' in n
assert 'not self:IsChartBuildSupported(o.view.build)' in n
assert 'not access:IsChartBuildSupported(view.build)' in v
assert 'version ~= "1.60.1"' in n and 'interface ~= 16001' in n
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v
assert 'local Overlay={indoorTrialWanted=true}' in v
assert 'P0588' in (R/'docs/memory/CURRENT.md').read_text()
assert 'L-082' in (R/'docs/memory/investigations/ISSUE_LEDGER.md').read_text()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0588 exact build gates and preserved native fallback STATIC PASS; 71309 runtime UNVERIFIED')
