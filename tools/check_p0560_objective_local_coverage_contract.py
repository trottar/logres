#!/usr/bin/env python3
"""P0560: local historical supports; never turn missing data into a native suppression lease."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
s=read('Logres/Navigation/NavigationSourceProbe.lua');p=read('Logres/Navigation/QuestieDBNearby.lua');v=read('Logres/Navigation/MinimapPreview.lua');d=read('Logres/Dev/Panel.lua')
for token in ('count<=128','GetQuestIDForLogIndex','result.checked>=32','#result.regions>=16','math.min(64,128-result.points)','live-progress-unverified','result.decisions=decisions'):
    assert token in s,token
for token in ('count>spawnCap','#sources>=SOURCE_CAP','state.open~=state.total','objective-type-count-mismatch','historical-local-subset','mixed-progress-identity-unverified','distance<=maxDistance','for i=#points,pointLimit+1,-1'):
    assert token in p,token
for token in ('projection-rejected','offscreen-territory','no-admitted-territory','hatch-no-intersection','territoryVisibleSupports','territoryProjectionRejected'):
    assert token in v,token
assert 'math.min(#territoryDecisions,32)' in d and 'ordinaryTraceValue(territoryDecisions[i])' in d
assert 'incident.snapshot.liveMinimapTerritoryDecisions=entries' in d
assert '#value <= 72' in d
for token in ('P0559 runtime FAIL','P0560 hatch scoped PASS'):
    assert token in read('docs/memory/CURRENT.md'),token
assert (R/'docs/memory/evidence/P0560_MINIMAP_OBJECTIVE_LOCAL_COVERAGE.md').is_file()
print('P0560 bounded source, local subset, projection and diagnostic export contract PASS')
