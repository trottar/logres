#!/usr/bin/env python3
"""P0545 independent terrain anchor and coexistence; P0548 uses one independent interpolated field frame."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
s=(R/'Logres/Navigation/MinimapPreview.lua').read_text().split('-- P0544: independent native-minimap quest presentation trial.',1)[1]
for t in ('local OVERLAY_STRATA, FIELD_LEVEL, REGION_LEVEL, MARKER_LEVEL = "HIGH",20,21,22','local root=CreateFrame("Frame",nil,UIParent)','root:SetAllPoints(Minimap)','root:SetFrameStrata(OVERLAY_STRATA)','root:SetFrameLevel(FIELD_LEVEL)','button:SetFrameLevel(MARKER_LEVEL)','root:EnableMouse(false)','self:GroupMarkers(cache.accepted,view)','self.questieState="loaded-or-loading";self.markerDirty=true','pin:SetFrameLevel(REGION_LEVEL)','local REGION_SIGMA = 45','local REGION_CUTOFF = 3*REGION_SIGMA','local REGION_CAP, PIN_CAP, PIN_SIZE, MARGIN = 128,32,16,64'):
    assert t in s,t
for t in ('self.questieState=="not-loaded"','self.questieState~="not-loaded"','foreign-pins-or-unknown','Minimap:Set','SetParent(','hooksecurefunc','GetChildren(','GetRegions('):
    assert t not in s,t
for t in ('layerPolicy','overlayStrata','overlayLevel','overlayShown','markerStrata','markerLevel'):
    assert t in s and t in (R/'Logres/Dev/Panel.lua').read_text(),t
assert 'P0545' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0545_MINIMAP_OVERLAY_LAYERS.md').is_file()
print('P0545 owned layering and independent marker coexistence contract STATIC PASS; Forever UNVERIFIED')
