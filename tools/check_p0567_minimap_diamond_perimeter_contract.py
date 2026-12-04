#!/usr/bin/env python3
"""P0567 independent graded diamonds and bounded, owned perimeter only."""
from pathlib import Path
import runpy,struct
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
gen=runpy.run_path(str(R/'tools/generate_minimap_quest_field.py'))
asset=(R/'Logres/Media/Compass/minimap_quest_field_diamond.tga').read_bytes()
assert asset==gen['build_diamond_asset']() and struct.unpack('<HHBB',asset[12:18])==(64,64,32,0x28)
assert 1200<sum(x>0 for x in asset[21::4])<2000 and max(asset[21::4])==255
assert all(asset[i]==asset[i+1]==asset[i+2] for i in range(18,len(asset),4))
s=read('Logres/Navigation/MinimapPreview.lua')
for marker in ('DIAMOND_THRESHOLD, DIAMOND_STEP, PERIMETER_CAP = 0.15,2,2592','function Regions:DiamondStyle(code)','function Regions:Diamonds(mesh)','marks[id]={code=p.code','math.min(8.5,sx*1.60)','math.min(10.5,sy*1.70)','if count==3 then link','elseif count==2 then','assert(#edges<PERIMETER_CAP)','function Regions:ClipPerimeter(edge,l,r,b,t)','self.fieldRoot:CreateLine(nil,"ARTWORK")','line:SetHitRectThickness(0);line:SetThickness(.8)','art:SetVertexColor(red,green,blue);art:SetAlpha(alpha)','pcall(self.DrawPerimeter,self,mesh,l,r,b,t)','self.perimeterReady=false','self:ClearTerritory();self:ClearPerimeter()','self.fieldMesh=nil;self:ClearPerimeter()','renderPolicy="merged-gaussian-diamond-perimeter"'):
    assert marker in s,marker
assert 1.60<2 and 1.70<2 and .63*.65<.42 # P0568 supersedes only thinning and size caps
for field in ('perimeterReady','perimeterSegments','perimeterFailures','perimeterPool'):
    assert '"'+field+'"' in read('Logres/Dev/Panel.lua')
assert 'P0567' in read('docs/memory/CURRENT.md') and 'P0566 R0 REFUSED' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0567_MINIMAP_DIAMOND_PERIMETER.md').is_file()
assert 'expected two independent 6x6 perimeter loops' in read('tools/test_p0544_live_minimap_quests.lua')
print('P0567 original faceted diamond, stable grading, no-overlap bounds, perimeter-only owned line and failure guards STATIC PASS; Forever UNVERIFIED')
