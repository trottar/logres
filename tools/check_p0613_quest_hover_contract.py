#!/usr/bin/env python3
"""Shared, explicit accepted quest ID hover; no selection or native mutations."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
j=read('Logres/Navigation/CraftJournal.lua'); m=read('Logres/Navigation/MinimapPreview.lua'); d=read('Logres/Dev/Panel.lua')
s=j.split('-- P0613:',1)[1].split('-- P0605/P0606:',1)[0]
for token in ('local HOVER_LIMIT=8','read(InCombatLockdown)~=false','read(field(C_QuestLog,"IsOnQuest"),id)~=true','query(db,"objectivesText",id)','query(db,"reputationReward",id)','read(GetQuestLogRewardXP,id)','read(GetQuestLogRewardMoney,id)','read(countFn,id,false)','pcall(itemFn,i,id)','GetNumQuestLogRewards,GetQuestLogRewardInfo,id','GetNumQuestLogChoices,GetQuestLogChoiceInfo,id','flavor=="Forever"','function QuestHover:Show','function QuestHover:Status','Some reward details unavailable'):
    assert token in s,token
for token in ('SetSelectedQuest','SelectQuestLogEntry','SetSuperTrackedQuestID','RequestLoadQuestByID','GetSelectedQuest','GetRewardXP','GetQuestReward','OnUpdate','C_Timer','GetRaw','SetCVar'):
    assert token not in s,token
assert 'QuestHover:Show(entry.frame,"ANCHOR_TOP",entry.id,entry.titleText,entry.hoverDistance)' in j
assert 'Logres.QuestHover:Show(b,"ANCHOR_RIGHT",choice.questID' in m and 'hover.questID~=b.hoverQuestID' in m and 'button.hoverQuestID=nil' in m
assert 'incident.snapshot.questHover=pickTraceStatus' in d and '"rewardPartial","xpKnown","moneyKnown"' in d
assert 'P0613' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0613_QUEST_INFORMATION_HOVER.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua')
assert engine
for name in ('test_p0613_quest_hover.lua','test_p0605_proximity_focus.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0613 actual-source shared quest hover contract PASS; Forever UNVERIFIED')
