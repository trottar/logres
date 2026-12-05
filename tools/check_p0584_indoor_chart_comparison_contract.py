#!/usr/bin/env python3
"""P0584 projection retained; P0586 explicitly supersedes the stock-only comparison."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
v=(R/'Logres/Navigation/MinimapPreview.lua').read_text();n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
for token in ('self.indoorTrialWanted==true','outdoors==false and instanced==false','not access:IsChartBuildSupported(view.build)','indoor-zone-comparison','cache.floorKey==view.floorKey','self.ordinaryIndoor==true or self.markerClickReady','UpdateCleanBlipView(nil,why,ordinaryIndoor)','access.cleanBlipsWanted~=false','self.cleanBlipOwner:UpdateCleanBlipView(view)'):
    assert token in v,token
assert 'cleanScopeEligible(o,o.view)' in n
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v
panel=(R/'Logres/Dev/Panel.lua').read_text()
assert 'command = "indoorchart"' in panel
assert '"indoorTrialWanted","indoorTrialActive","indoorTrialCueShown"' in panel
assert 'and cleanScopeEligible(o,view)' in n
engine=shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0544_live_minimap_quests.lua','test_p0525_live_minimap.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0584 projection / P0586 explicit clean trial STATIC PASS; floor evidence UNVERIFIED')
