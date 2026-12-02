#!/usr/bin/env python3
"""P0554 optional owned turn-in placement; historical fixtures execute actual source."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding="utf-8")
s=read("Logres/Navigation/NavigationSourceProbe.lua")
v=read("Logres/Navigation/MinimapPreview.lua")
p=read("Logres/Dev/Panel.lua")
for token in ("captureTurnInPlacement == true", "pcall(C_QuestLog.ReadyForTurnIn, questID)", "classified and restricted == false", "row.readyForTurnIn = true"):
    assert token in s,token
for token in ("local TURN_IN_OFFSET = 24", "function Overlay:PlaceTurnIns", "g.turnInVeto", "row.readyForTurnIn~=true", "for _,other in ipairs(groups)", "for _,other in ipairs(placed)", "layer:EnableMouse(false)", "layer:EnableMouseWheel(false)", "layer:CreateLine", "line:SetHitRectThickness(0)", "line:EnableMouse(false)", "self.connectorReady=false", "displaced and g.displayX or g.x", "button.turnInLine:Hide()", "captureTurnInPlacement=true"):
    assert token in v,token
for token in ("connectorReady", "offsetMarkers"):
    assert token in v and '"'+token+'"' in p,token
assert "P0554" in read("docs/memory/CURRENT.md")
assert (R/"docs/memory/evidence/P0554_MINIMAP_TURN_IN_PLACEMENT.md").is_file()
engine=shutil.which("lua5.4") or shutil.which("lua") or shutil.which("texlua")
assert engine,"Lua fixture required"
for name in ("test_p0542_minimap_projection.lua", "test_p0544_live_minimap_quests.lua"):
    subprocess.run([engine,str(R/"tools"/name),str(R)],cwd=R,check=True)
print("P0554 actual-source readiness and placement contract PASS; client UNVERIFIED")
