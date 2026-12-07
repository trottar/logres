#!/usr/bin/env python3
"""P0597: exact catalog mirror, guarded read-only resolver, independent chart lifecycle."""
from pathlib import Path
import json
import hashlib
import os
import shutil
import subprocess
R=Path(__file__).resolve().parents[1]
read=lambda name:(R/name).read_text()
c=json.loads(read('docs/design/navigation/P0596_CRAFT_JOURNAL_CATALOG.json'))
def lua(v):
    if isinstance(v,dict):return '{'+','.join('['+lua(k)+']='+lua(x) for k,x in v.items())+'}'
    if isinstance(v,list):return '{'+','.join(lua(x) for x in v)+'}'
    if isinstance(v,str):return json.dumps(v,ensure_ascii=False)
    if isinstance(v,bool):return str(v).lower()
    if v is None:return 'nil'
    return str(v)
lines=['-- Generated from docs/design/navigation/P0596_CRAFT_JOURNAL_CATALOG.json.', '-- Rank policy only; no database coordinates or copied entity records.', 'local _, Logres = ...','Logres.CraftJournalCatalog = {']
for prof in c['professions']:
    lines.append('    ['+str(prof['skillID'])+']='+lua({k:v for k,v in prof.items() if k not in ('source','skillID','category')})+',')
lines+=['}','']
assert len(c['professions'])==12 and sum(len(p['ranks']) for p in c['professions'])==48
assert read('Logres/Navigation/CraftJournalCatalog.lua')=='\n'.join(lines),'catalog mirror drift'
j=read('Logres/Navigation/CraftJournal.lua');p=read('Logres/Navigation/MinimapPreview.lua');q=read('Logres/Navigation/QuestieDBNearby.lua');r=read('Logres/Quest/TrainerProfessionContext.lua')
for x in ('issecretvalue','pcall(fn,...)','entry.baseRank','entry.baseCap','rank.requiredSkill','rank.requiredCharacterLevel','npcFlags','friendlyToFaction','"vendors"','"startedBy"','"requiredSkill"','"requiredLevel"','"requiredRaces"','"preQuestGroup"','"preQuestSingle"','GetItemCount','IsQuestFlaggedCompleted','IsOnQuest','context.currentArea','instance-name-only','Seek further guidance','SKILL_LINES_CHANGED','BAG_UPDATE_DELAYED','ADDON_RESTRICTION_STATE_CHANGED','refresh-events-unavailable','s.driver.UnregisterAllEvents','s.panel:Hide()','hideTooltip(s)','Logres.NPCTrainerProfessionContext.Read()'):
    assert x in j,x
for x in ('OnUpdate','C_Timer','SetParent(','SetFrameStrata(','SetFrameLevel(','Minimap:','MinimapCluster','BuyTrainerService','AcceptQuest(','UseItem','SetUserWaypoint','GetChildren(','GetRegions(','GetRaw','loadstring'):
    assert x not in j,x
for x in ('skillID=id','modifier=bonus','baseRank=base','baseCap=baseCap','unknownSlots','C_SkillInfo.GetSkillLineInfoByID'):
    assert x in r,x
provider=q.split('function Nearby:GetCraftJournalContext()',1)[1].split('function Nearby:StopIndex()',1)[0]
for x in ('read(lib.RequireContract,4)','flavor~="Forever"','readAreaMap(lib)','getCurrentZone(mapping)'):
    assert x in provider,x
stop=p.split('function Preview:StopLiveProgression(reason)',1)[1].split('function Preview:StartLiveProgression()',1)[0]
start=p.split('function Preview:StartLiveProgression()',1)[1].split('function Preview:SetLiveProgressionWanted(wanted)',1)[0]
assert 'pcall(Logres.CraftJournal.Stop,Logres.CraftJournal,self)' in stop
assert start.index('group:Show()')<start.index('pcall(Logres.CraftJournal.Start,Logres.CraftJournal,self)')
paths=[l.strip() for l in read('Logres/Logres.toc').splitlines() if l.strip().endswith('.lua')]
added=[r"Navigation\CraftJournalCatalog.lua",r"Navigation\CraftJournal.lua"]
assert len(paths)==99 and len(set(paths))==99 and paths[-2:]==added
assert hashlib.sha256(json.dumps(paths[:-2],separators=(',',':')).encode()).hexdigest()=='209d4d8a4f81366962f1acaa80f9c2646899509996aa7fd153149d8fdbb9f7f0'

# P0600: locality supplements the existing verified zone; instance and source guards remain.
location=j.split('local function location(context,area,hint)',1)[1].split('local function resolveNPC',1)[0]
assert 'GetMapInfo' in location and 'if not name then return nil end' in location
assert 'if locality~=name then return locality..", "..name end' in location
assert location.index('instance-name-only')<location.index('GetMapInfo')
# P0599: same owned atlas and semantic crop as the minimap, no stock icon.
build=j.split('function Journal:Build(shell)',1)[1].split('function Journal:Start(shell)',1)[0]
assert 'Logres.Theme.minimapServiceArt' in build and 'policy.coords.Pt' in build
assert 'icon:SetTexture(policy.texture)' in build and 'icon:SetTexCoord(coords[1],coords[2],coords[3],coords[4])' in build
assert 'icon:SetSize(30,24)' in build and 'Trade_BlackSmithing' not in j
assert 'icon:SetSize(30,24)' in build and 'label(button,theme.ambientFont,"Pt","CENTER",0,0)' in build
assert 'incident.snapshot.craftJournal=' in read('Logres/Dev/Panel.lua')
assert 'P0597' in read('docs/memory/CURRENT.md') and 'L-025' in read('docs/memory/evidence/P0597_CRAFT_JOURNAL.md')
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua')
assert engine,'Lua engine required'
subprocess.run([engine,str(R/'tools/test_p0597_craft_journal.lua'),str(R)],cwd=R,check=True)
print('P0597 complete Craft Journal static/actual-source contract PASS; Forever client UNVERIFIED')
