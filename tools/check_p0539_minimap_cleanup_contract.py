#!/usr/bin/env python3
"""P0539: compact owned presentation, no terrain-covering wash, no recovery claim."""
from pathlib import Path
import subprocess, shutil
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
p=read('Logres/Navigation/MinimapPreview.lua');n=read('Logres/Immersion/NativeAccess.lua');d=read('Logres/Dev/Panel.lua')
old,chart=p.split('-- P0535: isolated',1)
assert 'height = height + 30 end -- P0539 compact footer' in old
for t in ('header:SetSize(178,32)','header:SetPoint("TOPLEFT",root,"TOPLEFT",52,-6)','name:SetJustifyH("CENTER")','name:SetFont(path,15,flags)','name:SetMaxLines(2)','self.locationName:SetTextColor(0.94,0.84,0.62,1)','self:StartDrag()','self:OpenWorldMap()','group:SetSize(VIEW_WIDTH,48)','group:SetPoint("TOP",self.viewport,"BOTTOM",0,-2)','f:SetSize(48,48)','18.4*math.sin(angle)','tick:SetSize(1.7,3.8)','self.zoomSlider:Show()','self.zoomOrnament:Hide()','viewport:SetSize(VIEW_WIDTH, viewHeight)'):
    assert t in old,t
for t in ('self.dragMarks','self.paperWash','self.footerAccents','self.footerArt'):
    assert t not in old,t
inset=old.split('-- P0539: edge-only cartographic inset',1)[1].split('-- Explicit modifier mode',1)[0]
for t in ('inset:EnableMouse(false)','inset:EnableMouseWheel(false)','for _,edge in ipairs({"TOP","BOTTOM","LEFT","RIGHT"})','horizontal and VIEW_WIDTH or 1,horizontal and 1 or viewHeight','border:SetPoint(edge,inset,edge,0,0)'):
    assert t in inset,t
assert 'CreateTexture(' not in inset and 'SetColorTexture(' not in inset
assert n.count('14/v.targetEffective')==2
for t in ('liveMinimapRenderedZoom','liveMinimapRenderedSquare','liveMinimapRenderedFit','liveMinimapTerrainOverlay'):
    assert t in n and t in d,t
assert 'GameTooltip:AddLine(m.pvp,m.r,m.g,m.b)' in n
assert 'GetPlayerAuraBySpellID,CAMP_BENEFITS_ID' in old and 'state="unknown"' in old
for token in ('ShouldAurasBeSecret','ShouldSpellAuraBeSecret,CAMP_BENEFITS_ID','ShouldUnitAuraIndexBeSecret,"player",i,"HELPFUL"','for i=1,40 do','if aura==nil then return true,"complete-helpful-list" end','absence-source-conflict','absence-scan-bounded','if absent then out.state="absent" end','chart_embers.tga','elseif state=="absent" then self.progressionEmbers:Show()'):
    assert token in old,token
assert '| L-072 |' in read('docs/memory/investigations/ISSUE_LEDGER.md')
assert 'L-072' in read('docs/memory/CURRENT.md')
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0539 compact live presentation, edge-only terrain intent and restoration STATIC PASS; L-072 runtime OPEN')
