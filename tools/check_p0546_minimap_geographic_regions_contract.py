#!/usr/bin/env python3
"""P0546 owner-scoped textured geographic pins, deterministic original art."""
from pathlib import Path
import runpy
import struct
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
s=read('Logres/Navigation/MinimapPreview.lua').split('-- P0544: independent native-minimap quest presentation trial.',1)[1]
# P0548 supersedes per-giver vertex-alpha art with a merged field. Preserve
# the original geographic/crop/input ownership and radial-asset provenance.
for token in ('local REGION_CAP, PIN_CAP, PIN_SIZE, MARGIN = 128,32,16,64',
              'local REGION_CUTOFF = 3*REGION_SIGMA', 'function Regions:Validate(model)',
              'function Regions:Plan(model,view)', 'view.shape~="SQUARE"', 'dx*dx+dy*dy<1',
              'u0=(l-x0)/(2*rx)', 'v0=(y1-top)/(2*ry)', 'pin:EnableMouse(false);pin:EnableMouseWheel(false)',
              'pin:SetFixedFrameLevel(true)', 'art:SetBlendMode("BLEND")',
              'pcall(button.SetPassThroughButtons,button,"RightButton")',
              'self.markerClickReady~=true', 'art.fieldCode=nil;art:Hide()',
              'renderPolicy="merged-gaussian-diamond-perimeter"'):
    assert token in s,token
# P0554 permits only the independently owned connector Line color call.
# Density remains atlas-only; all other presentation/native guards apply
# to the entire overlay, including the connector.
start='        -- Independent optional artwork; no new interactive frame or native pin access.'
end='        -- Each optional presentation capability fails independently.'
before, rest=s.split(start,1)
connector, after=rest.split(end,1)
assert connector.count('SetColorTexture(')==1
assert 'line:SetColorTexture(0.80,0.64,0.38,0.85)' in connector
assert 'layer:CreateLine(nil,"ARTWORK")' in connector
territory_start='    function Overlay:DrawTerritory(regions,view,focused)'
territory_end='    function Overlay:GroupMarkers(rows,view)'
pre,rest=before.split(territory_start,1)
territory,post=rest.split(territory_end,1)
assert territory.count('SetColorTexture(')==1
assert 'line:SetColorTexture(0.86,0.73,0.48,s.focus and 0.72 or 0.42)' in territory
assert 'self.territoryRoot:CreateLine(nil,"ARTWORK")' in territory
outline,rest=(pre+post+after).split('    function Overlay:DrawPerimeter(mesh,l,r,b,t)',1)
perimeter,rest=rest.split('    function Overlay:DrawField(view,cache)',1)
assert perimeter.count('SetColorTexture(')==1 and 'self.fieldRoot:CreateLine(nil,"ARTWORK")' in perimeter
assert 'line:SetColorTexture(.76,.56,.29,.44)' in perimeter
# P0573 adds a separately owned passive detail-label leader, not density art.
# Preserve the global color-call exclusion except for this exact Line owner.
remainder,details=(outline+rest).split('    -- P0573: independent detail layer',1)
# P0603 has a separate explicit input-mode border. Keep density atlas-only.
remainder, placement = remainder.split('    -- P0603: explicit, modifier-held waypoint input.',1)
assert 'SetColorTexture(' not in remainder
assert placement.count('SetColorTexture(')==1
assert 'local frame=CreateFrame("Button",nil,self.root)' in placement
assert 'local line=frame:CreateTexture(nil,"OVERLAY")' in placement
assert 'line:SetColorTexture(.94,.78,.45,1)' in placement
assert 'frame:SetAllPoints(Overlay.root)' in placement
assert 'self.waypointInput:Hide()' in placement
assert details.count('SetColorTexture(')==1
assert 'pin.leader:SetColorTexture(c[1],c[2],c[3],.85)' in details
assert 'pin.leader=self.root:CreateLine(nil,"ARTWORK")' in details
assert 'pin.leader:SetHitRectThickness(0)' in details
assert 'pin:EnableMouse(false);pin:EnableMouseWheel(false)' in details
assert 'pin.leader:EnableMouse(false)' in details and 'pin.leader:EnableMouseWheel(false)' in details
for token in ('SetMinimapObject', 'QuestieLoader',
              'GetChildren(', 'GetRegions(', 'Minimap:Set', 'SetParent(', 'hooksecurefunc', 'C_Timer'):
    assert token not in s,token
assert s.count('probe:CaptureQuestDensityEvidence(')==1
# Historical P0543 analytic model remains unchanged; this is display policy.
assert '0.28*(1-math.exp(-0.8*total))' in read('Logres/Navigation/NavigationSourceProbe.lua')
for field in ('regions','croppedRegions','peakDensity','fieldGrid','fieldPool','renderPolicy','markerClickReady'):
    assert '"'+field+'"' in read('Logres/Dev/Panel.lua'),field
assert 'Compass\\\\minimap_quest_region.tga' in read('Logres/Media/Theme.lua')
asset=(R/'Logres/Media/Compass/minimap_quest_region.tga').read_bytes()
generator=runpy.run_path(str(R/'tools/generate_minimap_quest_region.py'))
assert asset==generator['build_asset']()
header=struct.unpack('<BBBHHBHHHHBB',asset[:18]);assert header==(0,0,2,0,0,0,0,0,128,128,32,0x28)
assert len(asset)==18+128*128*4
p=lambda x,y:asset[18+(y*128+x)*4:18+(y*128+x+1)*4]
for y in range(128):
    for x in range(128):
        assert p(x,y)[:3]==b'\xff'*3
        assert p(x,y)==p(127-x,y)==p(x,127-y)==p(y,x)
assert p(64,64)[3]>=254 and p(64,0)[3]==0 and p(0,0)[3]==0
assert all(p(x,64)[3]<=p(x+1,64)[3] for x in range(63))
assert 135<=p(85,64)[3]<=165 # roughly one sigma, edge-subtracted Gaussian
assert 'P0546' in read('docs/memory/CURRENT.md')
assert 'P0547' in read('docs/memory/CURRENT.md')
assert 'tint = { 1.00, 0.82, 0.12 }' in read('Logres/Media/Theme.lua')
assert (R/'docs/memory/evidence/P0547_MINIMAP_REGION_GOLD.md').is_file()
assert (R/'docs/memory/evidence/P0546_MINIMAP_GEOGRAPHIC_REGIONS.md').is_file()
print('P0546 geographic clipping, original radial art and input contract (P0548 merged display) STATIC PASS; client appearance UNVERIFIED')
