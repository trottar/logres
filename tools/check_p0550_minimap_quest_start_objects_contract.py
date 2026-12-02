#!/usr/bin/env python3
"""Object quest starter coverage is optional, bounded and independently eligible."""
from pathlib import Path
import hashlib,shutil,subprocess
R=Path(__file__).resolve().parents[1]
q=(R/'Logres/Navigation/QuestieDBNearby.lua').read_text()
s=(R/'Logres/Navigation/NavigationSourceProbe.lua').read_text()
v=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
p=(R/'Logres/Dev/Panel.lua').read_text()
for token in ('MAX_OBJECT_CACHED_SPAWNS = 1024','MAX_OBJECT_ELIGIBILITY_CHECKS = 32','ordinary(_G.ObjectDB, "table")','function Nearby:ScanObjectChunk()','self.objectScanned + IDS_PER_FRAME','object.questStarts','object.spawns','object.factionID','object.waypoints','spawns[self.areaID]','phaseKnown','absentPhase','self:ResetObjectIndex("disabled")','self.objectIndexStatus = self.objectTruncated and "ready-partial" or "ready"','row.npcID and self.observedNoOfferNPCIDs','out.objectChecked>=MAX_OBJECT_ELIGIBILITY_CHECKS','out.checked>=64','pairsByNPC, pairsByObject','pcall(independentlyEligible,id)'):
    assert token in q,token
for token in ('key="object:"..row.objectID','key="npc:"..row.npcID','objectRows<1024','npcRows<1024','not nativeIDs[id]','object-model-cap-npc-fallback','DENSITY_CELL, DENSITY_SIGMA, DENSITY_CAP = 32, 45, 128'):
    assert token in s,token
for token in ('objectIndexStatus','objectQualifiedRows','objectLimited','objectFailures','nearestObjectID','nearestObjectQuestID','nearestObjectReason','objectModelStatus'):
    assert token in s and token in v and '"'+token+'"' in p,token
for token in ('415107','79008','C_Timer','hooksecurefunc'):
    assert token not in q and token not in s,token
assert hashlib.sha256((R/'Logres/Media/Compass/minimap_quest_field.tga').read_bytes()).hexdigest()=='9c8d44349986e41ac356c3af817cc3be368b4188ee1ce875be01a8e9b4dc9ff2'
assert 'P0550' in (R/'docs/memory/CURRENT.md').read_text()
engine=shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0550_quest_start_objects.lua'),str(R)],cwd=R,check=True)
print('P0550 object coverage and independent source/eligibility/fallback STATIC PASS; client UNVERIFIED')
