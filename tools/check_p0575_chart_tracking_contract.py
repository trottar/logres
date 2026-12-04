#!/usr/bin/env python3
"""P0575: chart tracking refinements, bounded historical source and native fallback."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
p=read('Logres/Core/Preferences.lua');n=read('Logres/Navigation/QuestieDBNearby.lua');v=read('Logres/Navigation/MinimapPreview.lua');s=read('Logres/Navigation/NavigationSourceProbe.lua')
for fragment in ('GetChartTrackingPolicy()', 'UncheckChartTracking(reason)', 'CHART_TRACKING_KEYS', 'CHART_SHARED_ROLES', 'shared and "ambient" or "chart"'):
    assert fragment in p,fragment
for fragment in ('function Nearby:IndexChartMailbox(object,id)', 'canonicalTitle(object,id,"name")~="Mailbox"', 'self:IndexChartMailbox(object,id)', 'self.mailboxRows>=256', 'phaseOK and restricted==false', 'chartTrainerKind = trainerKind', 'enabled[selected]==true', 'mailboxReady', 'seen[row.npcID]', '#result.rows>=64'):
    assert fragment in n,fragment
for fragment in ('"Uncheck All"','"Mailbox"','"Class Trainer"','"Profession Trainers"','"Low-Level Quests"','"Other Services"','Logres:UncheckChartTracking(', 'cache.includeTrivial==includeTrivial', 'prev.mailboxes==provider.mailboxRows','prev.objectStatus==provider.objectIndexStatus'):
    assert fragment in v,fragment
assert 'scratch.includeTrivial==false and not result.densityPending' in s
assert 'projectionOrdinary(value) and value==true' in s
for forbidden in ('SetTracking(', 'SetCVar(', 'SetIconScale(', 'C_Timer.'):
    assert forbidden not in n and forbidden not in p,forbidden
assert 'P0575' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0575_CHART_TRACKING.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0575_chart_tracking.lua'),str(R)],cwd=R,check=True)
print('P0575 complete chart tracking controls STATIC PASS; live classifications and source coverage UNVERIFIED')
