#!/usr/bin/env python3
"""Geographic field phase stability, bounded translation and explicit edge UVs."""
from pathlib import Path
import hashlib
import shutil
import subprocess
R=Path(__file__).resolve().parents[1]
s=(R/'Logres/Navigation/MinimapPreview.lua').read_text().split('-- P0544: independent native-minimap quest presentation trial.',1)[1]
for token in ('local FIELD_GRID, ATLAS_SIZE = 64,1024','local FIELD_PAD, MOTION_INTERVAL = 4,1/30',
              'local FIELD_MESH = FIELD_GRID+2*FIELD_PAD','local FIELD_CAP = (FIELD_GRID+2)^2',
              'function Regions:MeshView(view)','local step=2*view.radius/FIELD_GRID',
              'east=math.floor(east/step+0.5)*step','south=math.floor(south/step+0.5)*step',
              'function Regions:MeshOffset(mesh,view)','mesh.generation~=view.generation',
              'mesh.instanceID~=view.instanceID','mesh.floorKey~=view.floorKey',
              'mesh.rotating~=view.rotating','mesh.facing~=view.facing','math.abs(p.x)<=view.width*FIELD_PAD/FIELD_GRID',
              'math.abs(p.y)<=view.height*FIELD_PAD/FIELD_GRID','function Regions:PrepareMesh(model,view)',
              'local n=view.grid or FIELD_GRID','function Regions:ClipTile(tile,l,r,b,t)',
              'if left==tile.left and right==tile.right and bottom==tile.bottom and top==tile.top then return tile end',
              'local offset=mesh and Regions:MeshOffset(mesh.view,view)','self.fieldMesh=mesh',
              'self.fieldRoot:SetPoint("CENTER",self.root,"CENTER",offset.x,offset.y)',
              'tiles[i]=Regions:ClipTile(tile,l,r,b,t)','art:SetPoint("TOPLEFT",self.fieldRoot,"CENTER",tile.left,tile.top)',
              'art:SetTexCoord(tile.u0,tile.u1,tile.v0,tile.v1)','self.lastDraw=nil;self.fieldMesh=nil',
              'self.elapsed>=MOTION_INTERVAL','self.elapsed=self.elapsed%MOTION_INTERVAL;self:Tick()',
              'self.driver:SetScript("OnUpdate",nil)','self.driver:UnregisterAllEvents()',
              'local ok=pcall(self.DrawField,self,view,cache)','if not ok then self.fieldReady=false;'):
    assert token in s,token
assert s.count('probe:CaptureQuestDensityEvidence(')==1 and s.count('OnUpdate')==2
for token in ('C_Timer','hooksecurefunc','Minimap:Set','GetChildren(','GetRegions(','SetParent(','SetClipsChildren('):
    assert token not in s,token
panel=(R/'Logres/Dev/Panel.lua').read_text()
for name in ('fieldMeshGrid','fieldMotionInterval','fieldRebuilds','fieldTranslations','fieldTileWrites','densityNativeRows','densityProviderRows','densityChecks','densityLimited','densityVetoed','densityWithheld','densityFailures','densityLineStatus','fieldReady','playerX','playerY'):
    assert name in s and '"'+name+'"' in panel,name
assert hashlib.sha256((R/'Logres/Media/Compass/minimap_quest_field.tga').read_bytes()).hexdigest()=='9c8d44349986e41ac356c3af817cc3be368b4188ee1ce875be01a8e9b4dc9ff2'
assert 'P0549' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0549_MINIMAP_FIELD_MOTION.md').is_file()
engine=shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0544_live_minimap_quests.lua'),str(R)],cwd=R,check=True)
print('P0549 geographic phase, bounded leased translation, preserved atlas and independent fallback STATIC PASS; client motion UNVERIFIED')
