#!/usr/bin/env python3
"""Rotating player arrow and optional owned motion-only hover; preserve lease/atlas."""
from pathlib import Path
from hashlib import sha256
import os, shutil, struct, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
raw=(R/'Logres/Media/Compass/chart_player_arrow.tga').read_bytes()
svg=(R/'docs/design/navigation/P0581_PLAYER_ARROW.svg').read_bytes()
assert sha256(raw).hexdigest()=='aae65a0dd56dbd1135a7102776eeeddf15c407b03a64ea998f38519712e2032a'
assert sha256(svg).hexdigest()=='f499822f0b20db266a4117343886536894019a7b4c36e79355f458cca9ce1bb1'
i,c,t,_,_,_,x0,y0,w,h,bits,desc=struct.unpack('<BBBHHBHHHHBB',raw[:18])
assert (i,c,t,x0,y0,w,h,bits)==(0,0,2,0,0,64,64,32) and desc&15==8 and not desc&16
filled=0
for y in range(64):
    for x in range(64):
        sy=y if desc&32 else 63-y
        alpha=raw[18+(sy*64+x)*4+3]
        if alpha:
            assert (x+.5-32)**2+(y+.5-32)**2<=31**2
        filled+=alpha>128
assert 500<filled<2000
assert sha256((R/'Logres/Media/Compass/chart_service_markers.tga').read_bytes()).hexdigest()=='4c53b8e03d5e366f61708e56e65e0d852b2d6b8819599953d6eea23ae0a4af39'
v=read('Logres/Navigation/MinimapPreview.lua');n=read('Logres/Immersion/NativeAccess.lua');p=read('Logres/Navigation/QuestieDBNearby.lua');d=read('Logres/Dev/Panel.lua')
helper=v.split('local function prepareChartMarkerHover(frame,describe)',1)[1].split('-- P0572: a visible stock-blip fallback',1)[0]
for token in ('frame:SetMouseClickEnabled(false)','frame:SetMouseMotionEnabled(true)','frame:SetPropagateMouseMotion(true)', 'ordinary(click) and click==false and ordinary(motion) and motion==true','pcall(frame.EnableMouse,frame,false)','frame:SetScript("OnEnter"','frame:SetScript("OnLeave",hideChartMarkerTooltip)','frame:SetScript("OnHide",hideChartMarkerTooltip)','not f.chartHoverReady','not ordinary(visible)','f.chartHoverShows'):
    assert token in helper,token
for token in ('OnClick','OnMouseDown','OnMouseUp','OnDrag','EnableMouseWheel(true)','C_Timer','OnUpdate','Minimap:','SetParent('):
    assert token not in helper,token
cue=v.split('function Preview:BuildCleanBlipControls(owner)',1)[1].split('-- P0535: isolated',1)[0]
for token in ('cue:SetSize(24,24)','cue:EnableMouse(false);cue:EnableMouseWheel(false)','art:SetTexture(policy.texture)','art:SetRotation(angle)','self.cleanBlipArtAvailable=false','self.cleanBlipRim:Show();self.cleanBlipDot:Show()','prepareChartMarkerHover(cue','if view.rotating then angle=0','cue:SetPoint("CENTER",map,"CENTER",0,0)'):
    assert token in cue,token
assert 'Compass\\\\chart_player_arrow.tga' in read('Logres/Media/Theme.lua')
a=v.split('-- P0573: independent detail layer',1)[1]
for token in ('used={{x=0,y=0,w=24,h=24}}','prepareChartMarkerHover(pin,detailTooltip)','ordinary(row.name) and type(row.name)=="string"','prior.name~=row.name','Historical service location','Direction only - outside chart','hideChartMarkerTooltip(pin);pin:Hide()'):
    assert token in a,token
assert 'npcID=row.npcID,name=row.name,kind=kind,distance=d2' in p
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v and 'OnUpdate' not in n
for key in ('playerCueArt','playerCueHoverReady','playerCueHoverShows','detailHoverReadyCount','detailHoverShows'):
    assert '"'+key+'"' in d
assert 'P0581_PLAYER_MARKER_HOVER.md' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0581_PLAYER_MARKER_HOVER.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for f in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua','test_p0559_objective_territory.lua'):
    subprocess.run([engine,str(R/'tools'/f),str(R)],cwd=R,check=True)
print('P0581 rotating arrow, passive fallback, hover identity/cleanup and preserved art STATIC PASS; Forever UNVERIFIED')
