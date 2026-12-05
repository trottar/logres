#!/usr/bin/env python3
"""P0587 default ON, no new native writer or retry; keep explicit fallback."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
v=(R/'Logres/Navigation/MinimapPreview.lua').read_text();n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
assert 'local Overlay={indoorTrialWanted=true}' in v
assert v.count('indoorTrialWanted=true')==1 and v.count('self.indoorTrialWanted=self.indoorTrialWanted~=true')==1
assert 'self.indoorTrialWanted=self.indoorTrialWanted~=true' in v
assert 'access.cleanBlipsWanted~=false' in v and 'cleanScopeEligible(o,o.view)' in n
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v
assert 'P0587' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0587_INDOOR_DEFAULT_ON.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0587 default indoor clean chart STATIC PASS; client UNVERIFIED')
