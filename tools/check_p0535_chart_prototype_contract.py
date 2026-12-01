#!/usr/bin/env python3
"""P0535: independent geographic preview, no native write or automatic aura scan."""
from pathlib import Path
import hashlib, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
s=read('Logres/Navigation/MinimapPreview.lua')
original,chart=s.split('-- P0535: isolated',1)
# P0538 extends only the native-backed shell: reconstruct the exact P0535
# original-controller bytes, without rebasing its historical digest.
original,progression=original.split('-- P0538: native-backed shell progression only.',1)
height='    if self.liveGeometry then height = height + 68 end -- P0538 progression row, viewport unchanged.\n'
new_hide='    root:SetScript("OnHide", function() self:CancelMoveMode(); if self.liveGeometry then self:StopLiveProgression() end end)\n    if self.liveGeometry then root:SetScript("OnShow",function() self:StartLiveProgression() end) end\n'
assert original.count(height)==1 and original.count(new_hide)==1
original=original.replace(height,'',1).replace(new_hide,'    root:SetScript("OnHide", function() self:CancelMoveMode() end)\n',1)
assert hashlib.sha256(original.encode()).hexdigest()== '22588418b109b13d937d49f13028c69bb7ac982982c497310a11c6abf09dc174'
for token in ('Logres.AdventurersChart = Chart','MAX_TILES = 328, 164, 256','C_Map.GetMapArtLayers','C_Map.GetMapArtLayerTextures','C_Map.GetMapWorldSize','C_Map.GetPlayerMapPosition','(row-1)*m.cols+col','function Chart:Project','function Chart:Unproject','generation~=m.generation','self.root:UnregisterAllEvents()','self.unsubscribe()','ReadChartSample()','function Chart:ProbeHearth(emit)','C_Secrets.ShouldUnitAuraIndexBeSecret','for i=1,40 do','Native','RegisterForDrag("LeftButton")','if not permitted() then'):
    assert token in chart,token
for token in ('Minimap:Set','Minimap:Hide','Minimap:Show','MinimapCluster','GetChildren(', 'GetRegions(', 'SetCVar(', 'GetPoint(', 'OnUpdate', 'C_Timer', 'SetBinding(', 'SetParent(', 'SetUserWaypoint(', 'ClearUserWaypoint(', 'SetSuperTrackedUserWaypoint('):
    assert token not in chart,token
assert chart.count('GetAuraDataByIndex')==1
assert chart.count('ProbeHearth(')==1
assert 'chartauraprobe' in read('Logres/Core/Commands.lua') and 'self.AdventurersChart:GetDebugStatus()' in read('Logres/Dev/Panel.lua')
assert 'function XP:ReadChartSample()' in read('Logres/Quest/XP.lua')
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0535_chart_prototype.lua'),str(R)],cwd=R,check=True)
print('P0535 isolated geographic chart contract STATIC PASS; Forever UNVERIFIED')
