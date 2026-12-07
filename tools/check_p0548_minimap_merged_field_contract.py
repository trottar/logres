#!/usr/bin/env python3
"""Approved gold/bronze merged field and original interpolated atlas contract."""
from pathlib import Path
import hashlib
import runpy
import struct
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
s=read('Logres/Navigation/MinimapPreview.lua').split('-- P0544: independent native-minimap quest presentation trial.',1)[1]
for token in ('local FIELD_GRID, ATLAS_SIZE = 64,1024','local FIELD_CAP = (FIELD_GRID+2)^2',
              'function Regions:Field(plans,view)','sums[k]=(sums[k] or 0)+xs[j]*ey',
              'math.floor(15*(1-math.exp(-math.max(0,value-.10)))+0.5)',
              'local code=a+16*b+256*c+4096*d','tiles[i*n+j+1]={code=code,span=span}',
              'function Regions:UV(code)','(x+1.5)/ATLAS_SIZE','(x+2.5)/ATLAS_SIZE',
              'art:SetTexCoord(tile.u0,tile.u1,tile.v0,tile.v1)','assert(#self.field<FIELD_CAP)',
              'self.fieldFree[#self.fieldFree+1]=art','table.remove(self.fieldFree) or self:NewFieldArt()',
              'local ok=pcall(self.DrawField,self,view,cache)','if not ok then self.fieldReady=false;',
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
for token in ('Minimap:Set', 'GetChildren(', 'GetRegions(', 'SetParent(',
              'SetMinimapObject', 'QuestieLoader','C_Timer','hooksecurefunc','pin.art:SetVertexColor'):
    assert token not in s,token
assert s.count('probe:CaptureQuestDensityEvidence(')==1 and s.count('OnUpdate')==2
# P0566 changes the active material, not the merged density/atlas reference.
# All historical palette/geometry invariants below remain intact.
assert 'Compass\\\\minimap_quest_field_diamond.tga' in read('Logres/Media/Theme.lua')
for field in ('peakDensity','fieldGrid','fieldPool','fieldFailures','renderPolicy'):
    assert '"'+field+'"' in read('Logres/Dev/Panel.lua'),field
asset=(R/'Logres/Media/Compass/minimap_quest_field.tga').read_bytes()
gen=runpy.run_path(str(R/'tools/generate_minimap_quest_field.py'))
assert asset==gen['build_asset']()
assert struct.unpack('<BBBHHBHHHHBB',asset[:18])==(0,0,2,0,0,0,0,0,1024,1024,32,0x28)
assert len(asset)==18+1024*1024*4
palette=[gen['palette'](i) for i in range(16)]
assert palette[0][3]==0 and 115<=palette[-1][3]<=140
assert max(c[3] for c in palette)<=round(.53*255)
assert palette[-1][2]>=250 and palette[-1][1]>=225 and palette[-1][0]>=150
assert palette[5][2]<115 and palette[5][3]>110 # warm dark falloff
assert all(r>=g>=b for b,g,r,a in palette)
# Verify every atlas block, including gutters and exact corner placement.
for code in range(65536):
    a,b,c,d=((code>>shift)&15 for shift in (0,4,8,12))
    x,y=4*(code%256),4*(code//256)
    top=palette[a]*2+palette[b]*2;bot=palette[c]*2+palette[d]*2
    for i,row in enumerate((top,top,bot,bot)):
        start=18+4*((y+i)*1024+x)
        assert asset[start:start+16]==row
concept=(R/'docs/design/navigation/P0548_APPROVED_MINIMAP_FIELD.png').read_bytes()
assert hashlib.sha256(concept).hexdigest()=='301bad83c77192088cfc5e89ae63adba654fc9d806661a10127d6f56129b6c57'
assert 'P0548' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0548_MINIMAP_MERGED_FIELD.md').is_file()
print('P0548 merged scalar field, bounded pooled atlas, approved concept and original palette asset STATIC PASS; client UNVERIFIED')
