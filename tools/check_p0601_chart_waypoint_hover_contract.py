#!/usr/bin/env python3
"""P0601: shared waypoint art and optional motion-only identity at actual X marks."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding="utf-8")
v=read("Logres/Navigation/MinimapPreview.lua")
s=read("Logres/Navigation/NavigationSourceProbe.lua")
d=read("Logres/Dev/Panel.lua")
a=v.split("-- P0601: bounded, motion-only hit areas",1)[1].split("function Overlay:GroupMarkers",1)[0]
for token in ("for i=1,HATCH_CAP/2", "assert(prepareChartMarkerHover(frame,hatchTooltip))", "frame:EnableMouse(false);frame:EnableMouseWheel(false)", "SetFrameLevel(MARKER_LEVEL-1)", "for id in pairs(mark.quests)", "table.sort(ids)", "self:ClearTerritoryHover()", "hideChartMarkerTooltip(frame)", "self:DrawTerritoryHover(marks or {},regions,view)", "self.territoryHoverReady=false;self:ClearTerritoryHover()"):
    assert token in a,token
for token in ("OnUpdate", "OnClick", "OnMouseDown", "OnMouseUp", "EnableMouse(true)", "EnableMouseWheel(true)", "C_Timer", "Minimap:"):
    assert token not in a,token
assert "quests[p.questID]=true" in v and "questID=region.questID" in v
assert "self:BuildTerritoryHover()" in v and "territoryHoverCount=self.territoryHoverCount or 0" in v
for token in ("hoverText(read(log.GetTitleForQuestID,id),160)", "if projectionOrdinary(value)", "hoverText(label,160)", "name=name,objectives=objectives"):
    assert token in s,token
assert "compassAssets.manualWaypoint" in read("Logres/Navigation/Compass.lua")
assert 'style.assets.manualWaypoint' in v and 'pin.waypointArt:SetSize(WAYPOINT_W,WAYPOINT_H)' in v and 'pin.waypointArt:SetTexture(texture)' in v
assert 'addDetail(rows,"waypoint","W",pos)' in v and 'C_Map.GetUserWaypointPositionForMap' in v
assert 'row.kind=="waypoint" and pin.waypointArtAvailable' in v and 'pin.waypointArt:Hide()' in v
for key in ("territoryHoverReady","territoryHoverCount","territoryHoverShows","detailWaypointShown","detailWaypointArt","detailWaypointEdge"):
    assert '"'+key+'"' in d
assert "P0601" in read("docs/memory/CURRENT.md") and (R/"docs/memory/evidence/P0601_CHART_WAYPOINT_HOVER.md").is_file()
engine=os.environ.get("LOGRES_LUA") or shutil.which("lua5.4") or shutil.which("lua") or shutil.which("texlua")
assert engine,"Lua engine required"
for name in ("test_p0559_objective_territory.lua","test_p0544_live_minimap_quests.lua"):
    subprocess.run([engine,str(R/"tools"/name),str(R)],cwd=R,check=True)
print("P0601 waypoint and admitted-X tooltip STATIC PASS; client UNVERIFIED")
