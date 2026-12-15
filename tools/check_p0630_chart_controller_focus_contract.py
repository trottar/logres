#!/usr/bin/env python3
"""Shared chart adapter: exclusive owner, native modal handoff, scoped modeled runtime."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
r=lambda p:(R/p).read_text()
c=r('Logres/Actions/Context.lua');n=r('Logres/Immersion/NativeAccess.lua');j=r('Logres/Navigation/CraftJournal.lua');p=r('Logres/Navigation/MinimapPreview.lua')
a=c.split('-- Begin P0630 chart focus adapter.',1)[1].split('-- End P0630 chart focus adapter.',1)[0]
for t in ('chart:Begin(native,trial)','focus.token or focus.pending','token.spec.nativeRoot==nil','call(manager,"GetShownFrameCount")==0','invalidated or t.selected~=selected'):
    assert t in c,t
for t in ('IsChartFocusContext','IsOnlyCoreBindingSetActive','CanUsePreparedMap','read(IsAnyBagOpen)==false','back.lease or back.pending','focus:EndFor(root,"chart-native-handoff")','self.returnTicket~=t','self:CancelReturn(native)','native:ChartControllerUtility','ControllerChoose(shell,row,id)','ControllerScroll(shell','f.hatchSignature==id','detailIdentity(f)==id','pinIdentity(f)==id','focus:Begin({kind="chart"','back:Arm(native,trial,true)'):
    assert t in a,t
for t in ('SetOverrideBinding','ClearOverrideBindings','ActivateBindingGroup','DeactivateBindingGroup','OnUpdate','NewTicker','C_Timer','SetCVar','SetSuperTrackedQuestID','AcceptQuest(','GetQuestReward('):
    assert t not in a,t
assert 'source~="world-map-priority"' in n and 'ReturnWorldMap(self)' in n and 'mapLeaseParentSafe(t.frame,t.parent)' in n
assert 'entry.id~=down' in j and 'entry.id~=expected' in j and 'function QuestJournal:ControllerScroll' in j
assert 'chartTrackingRows' in p and 'ValidateSelection()' in p and 'sourceX=row.x,sourceY=row.y,mapID=view.mapID' in p
assert 'P0630' in r('docs/memory/CURRENT.md') and 'L-097' in r('docs/memory/investigations/ISSUE_LEDGER.md')
assert (R/'docs/memory/evidence/P0630_CHART_CONTROLLER_FOCUS.md').is_file()
lua=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0630_chart_focus.lua'),str(R)],cwd=R,check=True)
print('P0630 chart controller focus contract PASS; WoW client UNVERIFIED')
