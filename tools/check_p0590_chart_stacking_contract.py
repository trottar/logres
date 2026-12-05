#!/usr/bin/env python3
"""P0590: LOW live chart, explicit local level order; foreground MEDIUM remains untouched."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
v=read('Logres/Navigation/MinimapPreview.lua');n=read('Logres/Immersion/NativeAccess.lua')
preview,rest=v.split('-- P0535: isolated',1)
_,overlay=rest.split('-- P0544: independent native-minimap quest presentation trial.',1)
for t in ('root:SetFrameStrata("LOW")','root:SetFrameLevel(1)','root:SetFrameStrata("FULLSCREEN_DIALOG")','{self.locationHeader,30}','{self.moveOverlay,self.root:GetFrameLevel()+80}','f:SetFrameStrata("LOW")','button:SetFrameStrata("LOW");button:SetFrameLevel(25)','cue:SetFrameStrata("LOW");cue:SetFrameLevel(25)','menu:SetFrameStrata("LOW");menu:SetFrameLevel(40)','SetFixedFrameStrata(true)'):
    assert t in preview,t
assert preview.index('root:SetFrameStrata("LOW")')<preview.index('local grip = CreateFrame')
assert 'SetFrameStrata("HIGH")' not in preview and 'SetFrameStrata("DIALOG")' not in preview
assert 'local OVERLAY_STRATA, FIELD_LEVEL, REGION_LEVEL, MARKER_LEVEL = "LOW",20,21,22' in overlay
assert 'independent-low-terrain-anchor' in overlay and 'local root=CreateFrame("Frame",nil,UIParent)' in overlay
assert 'root:SetAllPoints(Minimap)' in overlay and 'pin:SetFrameLevel(MARKER_LEVEL+1)' in overlay
assert overlay.count('SetFrameStrata(')==6 and overlay.count('SetFrameStrata(OVERLAY_STRATA)')==6
assert 'shell.root:SetFrameStrata("LOW")' in n and 'frame:SetFrameStrata("LOW")' in n
assert 'frame:SetFrameLevel(shell.root:GetFrameLevel() + 2)' in n and 'frame:SetFrameStrata(lease.strata)' in n and 'frame:SetFrameLevel(lease.level)' in n
assert 'ContainerFrameCombinedBags' not in n and 'ContainerFrameCombinedBags' not in v
assert 'P0590' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0590_CHART_STACKING.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0590 single LOW chart stratum and local layering STATIC PASS; client pixels and foreground input UNVERIFIED')
