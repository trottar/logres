#!/usr/bin/env python3
"""P0605: single native focus owner, bounded zone geography and owned journal."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
p=read('Logres/Quest/Progress.lua');n=read('Logres/Navigation/NavigationSourceProbe.lua');q=read('Logres/Navigation/QuestieDBNearby.lua');c=read('Logres/Navigation/Compass.lua');j=read('Logres/Navigation/CraftJournal.lua');m=read('Logres/Navigation/MinimapPreview.lua')
assert p.count('pcall(C_SuperTrack.SetSuperTrackedQuestID, nextQuestID)')==1
for t in ('QUESTS_PER_PULSE=4','TOTAL_POINT_CAP=32768','focusNative()~=Focus.autoID','Focus.intent~="auto"','self.pending','self.blockedTarget','first.distance+5','IsSuperTrackingUserWaypoint','IsSuperTrackingAnything','if not self.eventsReady','if cache.index<=#ids','idListEqual(self.cache.ids,ids)','focusUnlocked()'):
    assert t in p,t
for t in ('readObjectiveGroups(log,id)','ReadProximityNativeDestinations','ReadProximityContext','projectionOrdinary(row.isQuestStart)','ready and "zone-turn-in" or "zone-proximity"','GetNextWaypoint','info.mapType~=zone'):
    assert t in n,t
for t in ('zoneWide and 4096 or 64','quest.finishedBy','if zoneWide and ambiguous','finisher-faction-unverified','zone-point-limit','if #points<2 then','count>spawnCap'):
    assert t in q,t
assert 'pcall(Logres.QuestFocus.Pulse,Logres.QuestFocus)' in c
for t in ('local QUEST_ROW=48','questDestination','entry.id~=down','s.auto:EnableMouse','close(shell.craftJournal)','group:SetSize(96,258)','shell.progression:SetSize(96,232)','QuestJournal:Close(shell)'):
    assert t in j,t
assert 'Logres.QuestJournal.Start' in m and 'Logres.QuestJournal.Stop' in m
assert 'SetSuperTrackedQuestID' not in j and 'C_Timer' not in j and 'OnUpdate' not in j
assert 'incident.snapshot.questFocus' in read('Logres/Dev/Panel.lua') and 'incident.snapshot.questJournal' in read('Logres/Dev/Panel.lua')
# P0606: explicit preference lifecycle and scroll replaces the rejected pages.
apply=p.split('function Progress:ApplyPreferences(preferences)',1)[1].split('function Progress:BuildCurrentPreviewLines()',1)[0]
present=p.split('function Progress:PresentLines(lines, reason, completed)',1)[1].split('function Progress:Refresh(reason, forceBaseline)',1)[0]
assert 'self.proximityFocusEnabled = preferences.activeQuestEnabled == true' in apply and 'preferences.' not in present
assert 'local changedRows = self.pendingNativeRows or {}' in p
assert 'journalHeight(count,model.unknownSlots)' in j and 'journalHeight(count or 0,unknown or 0)' in j
for t in ('SetMinMaxValues(1,limit)','OnMouseWheel','SetOrientation("VERTICAL")','quest-insufficient-space','s.visibleRows','s.offset','s.syncScroll'):
    assert t in j,t
assert 'QUEST_PAGE' not in j and 'SetClampedToScreen' not in j
# P0607: both journals inherit the same chart opacity; no fixed alpha or bypass.
for builder in ('function Journal:Build(shell)', 'function QuestJournal:Build(shell)'):
    part=j.split(builder,1)[1].split('local paper=panel:CreateTexture',1)[0]
    assert 'local panel=CreateFrame("Frame",nil,shell.root)' in part
    assert 'SetIgnoreParentAlpha' not in part and 'SetAlpha(' not in part
assert 'SetIgnoreParentAlpha' not in j
# P0608: reuse the chart tracking menu's checked/unchecked text convention.
assert 'and "[x] " or "[ ] "' in m
assert 's.mode:SetText(not canAuto and "Unavailable" or model.pending and "Waiting" or model.mode=="manual" and "[ ]" or "[x]")' in j
assert 'P0605' in read('docs/memory/CURRENT.md') and 'P0606' in read('docs/memory/CURRENT.md')
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0605_proximity_focus.lua'),str(R)],cwd=R,check=True)
print('P0605 actual-source quest geography/focus/journal contract PASS; client UNVERIFIED')
