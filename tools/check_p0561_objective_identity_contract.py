#!/usr/bin/env python3
"""P0561: exact name identity and bounded direct-drop sources; keep native fallback."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding="utf-8")
p=read("Logres/Navigation/QuestieDBNearby.lua");s=read("Logres/Navigation/NavigationSourceProbe.lua")
for t in ("local function identifyOpen", "known(entity.name,tuple[1])", 'if found then return nil,"ambiguous" end', "used[found]", "#selected~=state.open", "local SOURCE_CAP=64", "item-source-shape", "item-source-limit", "count>spawnCap", "historical-identified-progress"):
    assert t in p,t
for t in ("projectionOrdinary(row.text)", "tonumber(fulfilled)==row.numFulfilled", "tonumber(required)==row.numRequired", "label=label,finished=row.finished"):
    assert t in s,t
assert "P0560 hatch scoped PASS" in read("docs/memory/CURRENT.md")
assert (R/"docs/memory/evidence/P0561_OBJECTIVE_IDENTITY_AND_ITEM_SOURCES.md").is_file()
engine=os.environ.get("LOGRES_LUA") or shutil.which("lua5.4") or shutil.which("lua") or shutil.which("texlua")
assert engine,"Lua engine required"
subprocess.run([engine,str(R/"tools/test_p0559_objective_territory.lua"),str(R)],cwd=R,check=True)
print("P0561 identity and direct-source contract PASS; client UNVERIFIED")
