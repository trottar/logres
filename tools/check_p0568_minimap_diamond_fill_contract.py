#!/usr/bin/env python3
"""P0568 full admitted lattice with size-first grading; preserve P0567 boundary."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
s=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
body=s.split('    function Regions:Diamonds(mesh)',1)[1].split('    function Regions:ClipPerimeter',1)[0]
style=s.split('    function Regions:DiamondStyle(code)',1)[1].split('    function Regions:Diamonds',1)[0]
assert 'return .20+.80*q,.56+.44*q,.35+.51*q,.17+.35*q,.36+.27*q' in style
placement=body.split('        for id,p in pairs(nodes) do',1)[1].split('        return marks,edges',1)[0]
assert 'if ' not in placement and 'marks[id]={code=p.code' in placement
assert 'math.min(8.5,sx*1.60)*scale' in placement and 'math.min(10.5,sy*1.70)*scale' in placement
assert '4093' not in body and 'q^1.35' not in body
assert 'DIAMOND_THRESHOLD, DIAMOND_STEP, PERIMETER_CAP = 0.15,2,2592' in s
assert 1.60<2 and 1.70<2 and 1/(.20+.80*.15)>3
assert 'P0568 full low/mid/high lattice' in (R/'tools/test_p0544_live_minimap_quests.lua').read_text()
assert 'P0568' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0568_MINIMAP_DIAMOND_FILL.md').is_file()
print('P0568 full admitted independent diamonds and size gradient STATIC PASS; Forever UNVERIFIED')
