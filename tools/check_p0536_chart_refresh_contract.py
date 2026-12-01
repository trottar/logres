#!/usr/bin/env python3
"""P0536: event-driven chart revalidation, stale-model rejection and scoped diagnostic history."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
s=(R/'Logres/Navigation/MinimapPreview.lua').read_text().split('-- P0535: isolated',1)[1].split('-- P0544: independent native-minimap quest presentation trial.',1)[0]
for token in ('local function sameSample(a,b)', 'a.ids[i]~=b.ids[i]', 'sameSample(self.model,m)', 'self.refreshReused=', 'self.lastGood={', 'self.refreshFailures=', 'self.lastMapEvent=event', 'self:Refresh(event)', 'self.controlLost=true', 'self.controlLost=false', 'self.moving or self.controlLost', 'self:ClearMap("Restriction changed")', 'd["lastGood_"..key]=value', 'for i=1,72 do'):
    assert token in s,token
assert 'Map changed - refresh' not in s
assert 'self.model=self.lastGood' not in s
for token in ('OnUpdate','C_Timer','Minimap:Set','SetUserWaypoint(','GetChildren('): assert token not in s,token
fixture=(R/'tools/test_p0535_chart_prototype.lua').read_text()
for token in ('P0536: irrelevant events','c.model==stable and c.generation==generation','c.lastGood==successful','PLAYER_CONTROL_GAINED','Rejected tile write'.lower()):
    assert token.lower() in fixture.lower(),token
panel=(R/'Logres/Dev/Panel.lua').read_text()
assert 'chartFields[#chartFields+1]="lastGood_"..key' in panel and '"lastFailureReason","refreshAttempts"' in panel
print('P0536 chart refresh contract STATIC PASS; behavioral tests run by P0535 contract; Forever UNVERIFIED')
