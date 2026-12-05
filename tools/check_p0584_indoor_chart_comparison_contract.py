#!/usr/bin/env python3
"""Passive indoor comparison must never replace native controls or consume outdoor recovery."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
v=(R/'Logres/Navigation/MinimapPreview.lua').read_text();n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
for token in ('self.indoorTrialWanted==true','outdoors==false and instanced==false','view.build~="71139"','indoor-zone-comparison','cache.floorKey==view.floorKey','self.ordinaryIndoor==true or self.markerClickReady','UpdateCleanBlipView(nil,"surface-context-unavailable",true)','access.blipTrial or access.cleanBlipsWanted==false','self:ClearIndoorTrialCue()'):
    assert token in v,token
assert 'or o.ordinaryIndoor==true or not o.presented' in n
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v
panel=(R/'Logres/Dev/Panel.lua').read_text()
assert 'command = "indoorchart"' in panel
assert '"indoorTrialWanted","indoorTrialActive","indoorTrialCueShown"' in panel
assert 'and o.ordinaryIndoor~=true and view.surfaceScope~="indoor-zone-comparison"' in n
engine=shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0544_live_minimap_quests.lua','test_p0525_live_minimap.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0584 indoor comparison STATIC PASS; indoor alignment and floor evidence UNVERIFIED')
