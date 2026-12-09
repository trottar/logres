-- Actual provider, probe, shared native focus writer and journal. Offline only.
local root=assert(arg[1]);local L,modules={},{}
function L:RegisterModule(name,def) modules[name]=def;function def:IsEnabled()return true end;return def end
function L:GetModule(name)return modules[name]end
local secret=setmetatable({},{__index=function()error("secret indexed")end,__tostring=function()error("secret formatted")end})
local map,x,y,locked,instance,focused,other=1436,.5,.5,false,false,0,false
local ids={0,101,202,303,404,505,606};local ready={[303]=true,[606]=true};local writes,queries,logReads={},0,0
local spawns={[11]={{5,50},{52,50}},[22]={{80,50}},[33]={{60,50}},[44]={{99,99,1}},[55]={{49,50}},[66]={{90,50}},[77]={{40,50}}}
local objectives={[101]={[1]={{11}}},[202]={[1]={{22}}},[404]={[1]={{44}}},[505]={[1]={{55},{66}}}}
local live={};for _,id in ipairs({101,202,404}) do live[id]={{type="monster",finished=false,numRequired=1,numFulfilled=0,text="0/1 Wolf slain"}} end
live[505]={{type="monster",finished=true,numRequired=1,numFulfilled=1,text="1/1 Complete slain"},{type="monster",finished=false,numRequired=1,numFulfilled=0,text="0/1 Unfinished slain"}}
local fail,lag=false,false
local mutationAttempts=0
local nativeRows={{questID=606,mapID=1436,x=.4,y=.5,isQuestStart=false},{questID=404,mapID=1436,x=.501,y=.5,isQuestStart=true}}
local env={issecretvalue=function(v)return rawequal(v,secret)end,Enum={UIMapType={Zone=3}},
 C_Map={GetBestMapForUnit=function()return map end,GetMapInfo=function()return {mapType=3}end,GetPlayerMapPosition=function()return {GetXY=function()return x,y end}end,GetMapWorldSize=function()return 1000,2000 end},
 UnitFactionGroup=function(unit)assert(unit=="player","UnitFactionGroup requires player");return "Alliance" end,IsInInstance=function()return instance end,InCombatLockdown=function()return locked end,GetLocale=function()return "enUS" end,
 C_QuestLog={GetNumQuestLogEntries=function()logReads=logReads+1;return #ids end,GetQuestIDForLogIndex=function(i)return ids[i]end,
 IsOnQuest=function(id)for _,v in ipairs(ids)do if v==id then return true end end;return false end,
 ReadyForTurnIn=function(id)return ready[id]==true end,GetQuestObjectives=function(id)return live[id]end,GetQuestsOnMap=function()return nativeRows end,
 GetTitleForQuestID=function(id)return "Quest title "..id end,GetSelectedQuest=function()return 999 end},
 C_SuperTrack={GetSuperTrackedQuestID=function()return focused end,IsSuperTrackingUserWaypoint=function()return other end,
 IsSuperTrackingAnything=function()return other or focused~=0 end,IsSuperTrackingQuest=function()return focused~=0 and not other end,
 SetSuperTrackedQuestID=function(id) assert(not locked and not other);mutationAttempts=mutationAttempts+1;if fail then error("refused")end;writes[#writes+1]=id;if not lag then focused=id;L.QuestFocus:OnNativeEvent()end end},
 LibQuestieDB={readMode="source",flavor={name="Forever"},RequireContract=function(v)return v<=5 end,
 Quest={objectives=function(id)queries=queries+1;return objectives[id]end,extraObjectives=function()end,triggerEnd=function()end,finishedBy=function(id)if id==303 then return {{33}} end end},
 Npc={friendlyToFaction=function()return "AH" end,spawns=function(id)return {[40]=spawns[id]}end,name=function(id)return id==55 and "Complete" or id==66 and "Unfinished" or "Wolf" end}}}
env._G=env;setmetatable(env,{__index=_G})
local function load(path)return assert(loadfile(root.."/Logres/"..path,"t",env))(nil,L)end
load("Navigation/QuestieDBNearby.lua");load("Navigation/NavigationSourceProbe.lua");load("Quest/Progress.lua");load("Quest/ActiveQuest.lua")
local N,P,F,A,probe=modules.QuestieDBNearby,modules.QuestObjectiveProgress,L.QuestFocus,modules.ActiveQuest,modules.NavigationSourceProbe
N.moduleEnabled=true;N.mapID=1436;N.areaID=40;N.areaMapping={[1436]=40,[1437]=41};N.questGeographyRevision=1
A.moduleEnabled=true;A.immersionEnabled=true;A.activeQuestEnabled=true;A.cycleAttempts=0;function A:Refresh()return true end
local methods={}
local function widget(parent)return setmetatable({parent=parent,scripts={},shown=true,events={},bottom=340,top=745,scale=1}, {__index=methods})end
for _,k in ipairs({"SetAllPoints","SetTextColor","SetTexture","EnableMouseWheel","RegisterForClicks","SetJustifyH","SetJustifyV","SetWordWrap","SetFrameStrata","SetOrientation","SetValueStep","SetVertexColor"}) do methods[k]=function()end end
function methods:SetPoint(...)self.anchor={...}end
function methods:ClearAllPoints()self.anchor=nil end
function methods:SetIgnoreParentAlpha(v)self.ignoreParentAlpha=v end
function methods:GetEffectiveAlpha()
    return (self.alpha or 1)*((self.parent and not self.ignoreParentAlpha) and self.parent:GetEffectiveAlpha() or 1)
end
function methods:EnableMouse(v)self.mouse=v end
function methods:SetSize(w,h)self.width=w;self.height=h end
function methods:SetHeight(h)self.height=h end
function methods:SetWidth(w)self.width=w end
function methods:GetBottom()return self.bottom end
function methods:GetTop()return self.top end
function methods:GetEffectiveScale()return self.scale end
function methods:SetText(t)self.text=t end
function methods:CreateTexture()return widget(self)end
function methods:CreateFontString(_,_,font)local f=widget(self);f.font=font;return f end
function methods:Show()self.shown=true end
function methods:Hide()self.shown=false;if self.scripts.OnHide then self.scripts.OnHide()end end
function methods:SetScript(n,f)self.scripts[n]=f end
function methods:RegisterEvent(e)self.events[e]=true;return true end
function methods:SetMinMaxValues(a,b)self.min=a;self.max=b end
function methods:SetValue(v)self.value=v;if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self,v) end end
function methods:SetThumbTexture()self.thumb=widget(self)end
function methods:GetThumbTexture()return self.thumb end
env.CreateFrame=function(_,_,parent)return widget(parent)end
env.UIParent=widget();env.UIParent.bottom=0;env.UIParent.top=1080
L.ContextVisual={Create=function()return {root=widget(),text=widget()}end,SetComplete=function(surface,complete)surface.complete=complete end}
L.Layout={Bind=function()end}
env.C_Timer={After=function(_,fn)env.pulseTimeout=fn end}
local prefs={immersionEnabled=true,activeQuestEnabled=true}
function L:GetPreferences()return prefs end
function P:SubscribePreferences(fn)self.preferenceListener=fn end
local function updatePreferences(immersion,active)
    prefs={immersionEnabled=immersion,activeQuestEnabled=active};P.preferenceListener(prefs)
end
P:OnInitialize()
assert(not P.moduleEnabled and not F:Active())
P:OnEnable()
assert(P.moduleEnabled and P.immersionEnabled and P.proximityFocusEnabled==true and F:Active() and F.eventsReady,"real preference lifecycle did not enable focus")
local function pulse() F:Pulse() end
local function complete() for _=1,math.ceil(#ids/4)+1 do pulse()end end
local function near(a,b)assert(math.abs(a-b)<1e-6, tostring(a).." != "..tostring(b))end
local context=assert(probe:ReadProximityContext());assert(context.w==1000 and context.h==2000)
local points,why=probe:ReadProximityQuest(map,101,{});assert(#points==2 and why=="historical-zone-objectives")
points,why=probe:ReadProximityQuest(map,303,{});assert(#points==1 and points[1].x==.6 and why=="historical-turn-in")
points,why=probe:ReadProximityQuest(map,505,{});assert(#points==1 and points[1].x==.9,"completed spawn included")
assert(not probe:ReadProximityQuest(map,404,{}));assert(probe:ReadProximityNativeDestinations(map)[404]==nil)
pulse();assert(not F.rank and #writes==0,"partial generation selected")
complete();assert(focused==101 and F.mode=="auto" and F.autoID==101 and not F.pending)
local m=F:ReadModel();assert(#m.rows==6 and m.localCount==5 and m.rows[1].id==101 and m.rows[6].id==404);near(m.rows[1].distance,20)
-- P0612: no native POI for 303, but ready and same-map friendly finisher.
-- Native 606 is still authoritative; offered quest rows cannot veto turn-ins.
do
    local generation=assert(F:ReadTurnInRows(map,false))
    assert(#generation==2 and generation[1].questID==303 and generation[1].historicalTurnIn and generation[1].readyForTurnIn
        and generation[1].source=="historical-turn-in" and generation[2].questID==606 and generation[2].source=="native-turn-in")
    local native={{questID=606,role="quest",x=.4,y=.5},{questID=303,role="poi",x=.8,y=.8}}
    local merged,added=F:MergeTurnInRows(native,generation)
    assert(#merged==3 and added==1 and merged[1]==native[1] and merged[3]==generation[1] and #native==2)
    assert(F:ReadTurnInRows(map+1,false)==nil and F:ReadTurnInRows(map,true)==nil)
    local oldRevision=N.questGeographyRevision;N.questGeographyRevision=oldRevision+1
    assert(F:ReadTurnInRows(map,false)==nil);N.questGeographyRevision=oldRevision
    local beforeQueries,beforeReads=queries,logReads
    for i=1,20 do assert(F:ReadTurnInRows(map,false)==generation) end
    assert(queries==beforeQueries and logReads==beforeReads)
    local reasons=table.concat(F:TurnInDecisions(),"|")
    assert(reasons:find("303:ready:historical-turn-in",1,true) and reasons:find("606:ready:native-turn-in",1,true))
    -- Native accepted row takes precedence over provider even if displaced.
    local points,reason,done=probe:ReadProximityQuest(map,303,{[303]={{x=.12,y=.15}}})
    assert(reason=="native-turn-in" and done==true and points[1].x==.12)
    local oldFaction=env.UnitFactionGroup
    env.UnitFactionGroup=function(unit)assert(unit=="player");return secret end
    points,reason,done=probe:ReadProximityQuest(map,303,{})
    assert(not points and reason=="finisher-faction-unverified" and done==true)
    env.C_QuestLog.GetNextWaypoint=function(id)assert(id==303);return map+1,.2,.3 end
    env.C_QuestLog.GetNextWaypointForMap=function(id,m)assert(id==303 and m==map);return .22,.33 end
    local providerReason
    points,reason,done,providerReason=probe:ReadProximityQuest(map,303,{})
    assert(reason=="native-turn-in-map-waypoint" and done and providerReason=="finisher-faction-unverified" and points[1].x==.22)
    env.C_QuestLog.GetNextWaypointForMap=function()return secret,.33 end
    assert(not probe:ReadProximityQuest(map,303,{}))
    env.C_QuestLog.GetNextWaypoint=nil;env.C_QuestLog.GetNextWaypointForMap=nil;env.UnitFactionGroup=oldFaction
    local oldReady=env.C_QuestLog.ReadyForTurnIn;env.C_QuestLog.ReadyForTurnIn=function(id)if id==303 then return secret end;return oldReady(id) end
    points,reason,done=probe:ReadProximityQuest(map,303,{})
    assert(not points and reason=="acceptance-or-progress-unverified" and done==nil)
    env.C_QuestLog.ReadyForTurnIn=oldReady
    -- Accepted/ready -> no longer ready, and then ordinary recovery.
    ready[303]=false;F:Invalidate("QUEST_LOG_UPDATE");assert(F:ReadTurnInRows(map,false)==nil)
    complete();assert(#F:ReadTurnInRows(map,false)==1)
    ready[303]=true;F:Invalidate("QUEST_LOG_UPDATE");complete();assert(#F:ReadTurnInRows(map,false)==2)
    print("P0612 actual-source turn-in publication, native precedence, ordinary-only map fallback, refusal, event withdrawal and recovery PASS")
end

assert(m.rows[2].id==303 and m.rows[3].id==606,"stable tie by ID")
-- Real objective-event presentation after activation; no globals standing in
-- for preferences or changedRows. Verify the matching owned native-pulse rows.
assert(P:Refresh("fixture-baseline",true))
local old=live[101][1]
live[101][1]={type="monster",finished=true,numRequired=1,numFulfilled=1,text="1/1 Wolf slain"}
P.eventFrame.scripts.OnEvent(P.eventFrame,"QUEST_LOG_UPDATE")
assert(P.pulseShown and P.nativePulseQuestID==101 and #P.nativePulseRows==1 and P.nativePulseRows[1].finished==true and P.contextSurface.complete)
assert(P.pendingNativeRows==nil)
live[101][1]=old;assert(P:Refresh("fixture-baseline",true));complete()
local n=queries;local reads=logReads;for i=1,20 do pulse()end;assert(queries==n and logReads==reads and #writes==1,"steady broad source polling or reassertion")
x=.505;pulse();assert(focused==101 and queries==n)
x=.79;pulse();assert(focused==202 and F.autoID==202)
assert(A:FocusQuestID(101) and F.mode=="manual" and focused==101)
x=.89;pulse();assert(focused==101,"manual overridden")
assert(F:Auto());pulse();assert(focused==505 and F.mode=="auto")
assert(A:CycleFocusedQuest("binding") and focused==202 and F.mode=="manual")
-- External native change, including an unexplained game-driven selection,
-- is conservatively manual. Native zero explicitly resumes auto.
focused=606;F:OnNativeEvent();x=.51;pulse();assert(F.manualID==606 and focused==606)
focused=0;F:OnNativeEvent();pulse();assert(focused==101 and F.mode=="auto")
-- Preference and combat refusal. User waypoint tracking never overwritten.
locked=true;x=.81;local before=#writes;pulse();assert(#writes==before);assert(not F:Auto());locked=false;other=true;complete();assert(#writes==before)
other=false;complete();assert(focused==202)
updatePreferences(true,false);assert(not F:Active() and not F.rank and not F.cache)
before=#writes;x=.4;complete();assert(#writes==before)
updatePreferences(false,true);assert(not F:Active() and not P.pulseShown);complete();assert(#writes==before)
updatePreferences(true,true);assert(F:Active())
-- Confirmed owned clear when there is no verified local destination.
map=1437;N.mapID=1437;N.areaID=41;F:Invalidate("map-change");complete();assert(focused==0 and F.autoID==nil and P:ReadActiveQuestID()==nil)
-- Same-map source recovery, refusal and no repeated mutation.
map=1436;N.mapID=1436;N.areaID=40;x=.51;F:Invalidate("map-change");fail=true;before=#writes;complete();assert(focused==0);local attempts=mutationAttempts;for i=1,5 do pulse()end;assert(#writes==before and mutationAttempts==attempts)
fail=false;assert(F:Auto());complete();assert(focused==101)
-- Delayed native confirmation is not falsely promoted or reissued.
lag=true;x=.79;before=#writes;pulse();assert(#writes==before+1 and F.pending and focused==101);pulse();assert(#writes==before+1);focused=202;F:OnNativeEvent();lag=false;assert(F.autoID==202 and not F.pending)
-- Invalid membership, unknown context, and restricted geometry must not write.
ids={0,101,secret};F:Invalidate("log");before=#writes;complete();assert(#writes==before and not F.rank)
ids={0,101,202,303,404,505,606};F:Invalidate("log");instance=true;complete();assert(#writes==before and not F.rank)
-- Positive native local map identity, not blanket instance exclusion.
local oldInfo=env.C_Map.GetMapInfo
local localKind=4
local infoMap=map
function env.C_Map.GetMapInfo()return {mapID=infoMap,mapType=localKind}end
assert(probe:ReadProximityContext().instanced==true)
localKind=3;assert(probe:ReadProximityContext().instanced==true)
localKind=5;assert(probe:ReadProximityContext().instanced==true)
localKind=2;assert(not probe:ReadProximityContext());localKind=4
infoMap=map+1;assert(not probe:ReadProximityContext());infoMap=map
complete();assert(F.rank and F.rank.context.instanced==true and #F.rank.ids>0)
local beforeInstance=#writes
map=1437;N.mapID=1437;N.areaID=41;infoMap=map;F:Invalidate("instance-floor");complete()
assert(F.rank and #F.rank.ids==0 and #writes==beforeInstance and F.reason=="instance-destination-unverified")
map=1436;N.mapID=1436;N.areaID=40;env.C_Map.GetMapInfo=oldInfo;instance=false
F:Invalidate("instance-exit");before=#writes
x=secret;complete();assert(#writes==before and not F.rank);x=.51
F:Invalidate("log");complete();assert(focused==101)
-- Event registration capability gate, and manual fallback under missing geography.
P.focusEventsReady=false;F:Start();focused=0;F:OnNativeEvent();before=#writes;complete();assert(#writes==before and not F:Auto())
P.focusEventsReady=true;F:Start();complete()
print("P0605 zone-wide nearest verified sources, progress/turn-in, generation budgets, manual/auto, cycle, external tracking, combat/secret/refusal, no reassertion PASS")
-- Owned journal lifecycle, actual same-size Craft model, scrolling entire log.
load("Media/Theme.lua");load("Navigation/CraftJournal.lua")
local professionCount,unknownSlots=5,0
L.NPCTrainerProfessionContext={Read=function()
    local owned={};for i=1,professionCount do owned[i]={name="Skill "..i,level=50,cap=75,baseRank=50} end
    return {owned=owned,unknownSlots=unknownSlots,status="owned-skill-lines"}
end}
local craft={running=true,built=true,open=true,button=widget(),caption=widget(),panel=widget(),events={}}
local shell={root=widget(),progression=widget(),progressionXPPlate=widget(),progressionHearthPlate=widget(),progressionXPCaption=widget(),progressionHearthCaption=widget(),progressionDivider=widget(),progressionRunning=true,craftJournal=craft}
local Q=L.QuestJournal;Q:Start(shell);local j=shell.questJournal;assert(j.running and j.button.shown and not j.panel.shown and shell.progression.height==258)
for i=7,20 do ids[#ids+1]=700+i end;F:Invalidate("log");complete();j.button.scripts.OnClick()
assert(j.open and not craft.open and j.panel.shown and #j.model.rows==20 and j.offset==1 and j.visibleRows==4 and j.panel.height==296 and j.preferredHeight==296 and j.panel.width==460)
assert(j.placement=="below" and j.panel.anchor[3]=="BOTTOM" and not j.panel.ignoreParentAlpha and j.rows[1].title.font==L.Theme.activeQuest.titleFont)
-- Exercise both real builders, not only the journal model stub. The mock
-- reproduces inherited alpha, including later parent-alpha changes.
local comparison={root=shell.root,progression=widget()}
local realCraft=assert(L.CraftJournal:Build(comparison))
assert(j.panel.parent==realCraft.panel.parent and not realCraft.panel.ignoreParentAlpha)
for _,alpha in ipairs({.75,.45,1}) do
    shell.root.alpha=alpha
    near(j.panel:GetEffectiveAlpha(),realCraft.panel:GetEffectiveAlpha())
    near(j.panel:GetEffectiveAlpha(),alpha)
    near(j.rows[1].title:GetEffectiveAlpha(),alpha)
    near(j.scroll:GetEffectiveAlpha(),alpha)
end
shell.root.alpha=.75
assert(j.scroll.shown and j.scroll.max==17 and j.scroll.value==1 and j.rows[5].id==nil)
-- P0613: actual journal row enters shared hover, scroll reuse hides it.
do
    local owner,shown,title,lines=nil,false,nil,{}
    env.GameTooltip={SetOwner=function(_,f,anchor)owner=f;lines={};assert(anchor=="ANCHOR_TOP")end,IsOwned=function(_,f)return f==owner end,
        SetText=function(_,t)title=t end,AddLine=function(_,line)lines[#lines+1]=line end,Show=function()shown=true end,Hide=function()shown=false;owner=nil end}
    env.LibQuestieDB.Quest.objectivesText=function(id)return {"Summary "..id}end
    env.GetQuestLogRewardXP=function(id)return id end
    env.GetQuestLogRewardMoney=function(id)return 0 end
    env.GetNumQuestLogRewards=function(id)return 0 end
    env.GetNumQuestLogChoices=function(id,inc)assert(inc==false);return 0 end
    local row=j.rows[1];local id=row.id;local prior=#writes
    row.frame.scripts.OnEnter();assert(shown and owner==row.frame and title=="Quest title "..id and L.QuestHover:Status().questID==id)
    assert(table.concat(lines,"|"):find("Summary "..id,1,true) and table.concat(lines,"|"):find(id.." experience",1,true) and #writes==prior)
    row.frame.scripts.OnLeave();assert(not shown)
    row.frame.scripts.OnEnter();assert(shown)
    j.scroll:SetValue(2);assert(not shown and j.rows[1].id~=id);j.scroll:SetValue(1)
    env.GameTooltip=nil
    print("P0613 actual journal row shared tooltip, unchanged focus and scroll owner cleanup PASS")
end
j.rows[1].frame.scripts.OnMouseWheel(j.rows[1].frame,-1);assert(j.offset==2 and j.scroll.value==2)
j.scroll:SetValue(8);assert(j.offset==8 and j.rows[1].id)
local picked=j.rows[1].id;j.rows[1].frame.scripts.OnMouseDown(nil,"LeftButton");j.rows[1].frame.scripts.OnClick();assert(focused==picked and F.manualID==picked)
assert(j.rows[1].mark.shown and j.rows[1].distance.text:find("Focused",1,true))
assert(j.mode.text=="[ ]","manual focus must leave Automatic focus unchecked")
j.rows[1].frame.scripts.OnMouseDown(nil,"LeftButton");j.scroll:SetValue(17);assert(j.offset==17 and j.rows[4].id==j.model.rows[20].id and j.rows[5].id==nil);before=#writes;j.rows[1].frame.scripts.OnClick();assert(#writes==before)
j.scroll.scripts.OnMouseWheel(j.scroll,1);assert(j.offset==16)
-- Auto remains fixed and available at any offset. Combat refuses selection.
j.auto.scripts.OnClick();assert(F.mode=="auto" and j.mode.text=="[x]","Automatic focus must use tracker checkbox")
-- Pending state must not misrepresent an unconfirmed native mutation.
F.pending={id=101,previous=focused,mode="auto"};Q:Refresh(shell);assert(j.mode.text=="Waiting");F.pending=nil;Q:Refresh(shell);assert(j.mode.text=="[x]")
locked=true;F:Invalidate("combat");assert(not j.rows[1].frame.mouse and j.mode.text=="Unavailable");before=#writes;j.rows[1].frame.scripts.OnClick();assert(#writes==before);locked=false
Q:Refresh(shell);assert(j.mode.text=="[x]")
-- Same preferred craft height, but cap below the chart rather than clamping over the footer.
shell.root.bottom=220;shell.root.top=625;Q:Refresh(shell);assert(j.panel.height==221 and j.placement=="below" and j.visibleRows==2)
shell.root.bottom=50;shell.root.top=455;Q:Refresh(shell);assert(j.panel.height==296 and j.placement=="above" and j.panel.anchor[3]=="TOP")
-- Coordinate units include effective scale, including non-1 scale and offset screen origin.
shell.root.scale=.5;env.UIParent.scale=1;shell.root.bottom=300;shell.root.top=705;Q:Refresh(shell);assert(j.panel.height==296 and j.placement=="below")
shell.root.scale=1;shell.root.bottom=50;shell.root.top=1000;Q:Refresh(shell);assert(not j.open and not j.panel.shown and j.reason=="quest-insufficient-space" and not j.scroll.shown)
shell.root.bottom=340;shell.root.top=745;j.button.scripts.OnClick();assert(j.open and j.offset==1 and j.panel.height==296)
professionCount=2;L.CraftJournal:Refresh(shell,"SKILL_LINES_CHANGED");assert(j.panel.height==152 and j.visibleRows==1 and j.scroll.max==20)
professionCount=1;L.CraftJournal:Refresh(shell,"SKILL_LINES_CHANGED");assert(j.panel.height==146 and j.visibleRows==1)
-- List shrinking clamps offset and removes stale inputs.
ids={0,101};F:Invalidate("log-shrink");complete();assert(j.offset==1 and not j.scroll.shown and j.rows[1].id==101 and not j.rows[2].frame.shown)
Q:Stop(shell);assert(not j.running and not j.panel.shown and not j.button.shown and not F.shell and shell.progression.height==232)
P:OnDisable();assert(not F:Active() and not P.moduleEnabled)
P:OnEnable();assert(F:Active());P:OnDisable()
print("P0606 real preference lifecycle, progress event, compact same-size journal, entire-log scroll, manual/auto, geometry and close PASS")
