#!/usr/bin/env python3
"""P0585 restrictive policy superseded by P0586 after observed indoor coverage failure."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
v=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
assert 'function Overlay:QualifyIndoorServices' not in v
assert 'densityReason="indoor-geography-withheld"' not in v
assert 'indoor-native-live-details' not in v
assert 'SetIconScale' not in v and n.count('"SetIconScale"')==2
assert 'P0585' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0585_INDOOR_MARKER_ELIGIBILITY.md').is_file()
assert 'P0585' in (R/'docs/memory/evidence/P0586_INDOOR_CLEAN_TRIAL.md').read_text()
print('P0585 proximity policy SUPERSEDED; P0586 historical source restored; no floor claim')
