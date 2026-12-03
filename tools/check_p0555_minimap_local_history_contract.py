#!/usr/bin/env python3
"""Chart-local history completeness, not compass history or native suppression."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
q=read('Logres/Navigation/QuestieDBNearby.lua')
s=read('Logres/Navigation/NavigationSourceProbe.lua')
v=read('Logres/Navigation/MinimapPreview.lua')
p=read('Logres/Dev/Panel.lua')
scan=q.split('function Nearby:ScanChunk()',1)[1].split('function Nearby:ScanObjectChunk()',1)[0]
query=q.split('function Nearby:QueryQuestGeography(',1)[1].split('function Nearby:GetDebugStatus()',1)[0]
assert 'local MAX_QUEST_IDS_PER_NPC = 32' in q and 'local MAX_GEOGRAPHY_QUEST_IDS_PER_NPC = 256' in q
for token in ('geographyQuestIDs = geographyIDs','geographyHistoryComplete = historyComplete','questIDs = questIDs','validQuestID(quests[qi])','self.geographyHistoryUnlocated = true'):
    assert token in scan,token
for token in ('snapshot.spawnTruncated','snapshot.historyUnlocated','out.localHistoryIncomplete>0','local-history-complete','local-history-incomplete','snapshot.status="index-partial"','out.checked>=64','batch.passes<MAX_GEOGRAPHY_PASSES'):
    assert token in query,token
for token in ('densityCompletenessReason','densityLocalHistoryIncomplete'):
    assert token in s and token in v and '"'+token+'"' in p,token
assert 'P0555 actual-source history separation' in read('tools/test_p0550_quest_start_objects.lua')
assert 'P0555' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0555_MINIMAP_LOCAL_HISTORY.md').is_file()
assert 'P0555' in read('docs/memory/PRE_HANDOFF_AUDIT.md')
print('P0555 local chart completeness, retained compass cap, diagnostics and bounded generation contract STATIC PASS; client UNVERIFIED')
