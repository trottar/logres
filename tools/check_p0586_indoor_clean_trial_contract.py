#!/usr/bin/env python3
"""P0586 explicit indoor extension of the existing clean lease, not a new suppression owner."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text();v=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v
assert 'RenderIndoorTrialCue' not in v and 'indoorTrialCue=self' not in v
for t in ('o.indoorTrialWanted==true and view.combat==false','not cleanScopeEligible(o,o.view)','and cleanScopeEligible(o,view)','"indoor-reacquired"','if not t.pending then self:RestoreBlipTrial("clean-context-lost") end'):
    assert t in n,t
for t in ('local hadRecovery=access and access.cleanBlipRecoveryLease~=nil','not hadRecovery and not access.blipTrial','access:ToggleCleanBlips()','self.cleanBlipOwner:UpdateCleanBlipView(view)','not access:IsChartBuildSupported(view.build)','self.ordinaryIndoor==true or self.markerClickReady'):
    assert t in v,t
assert v.count('access:ToggleCleanBlips()')==1 and 'QualifyIndoorServices' not in v
assert 'P0586' in (R/'docs/memory/CURRENT.md').read_text()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0586 indoor clean trial STATIC PASS; client alignment and coverage UNVERIFIED')
