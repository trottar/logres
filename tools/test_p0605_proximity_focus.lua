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
 UnitFactionGroup=function()return "Alliance" end,IsInInstance=function()return instance end,InCombatLockdown=function()return locked end,GetLocale=function()return "enUS" end,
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
P.moduleEnabled=true;P.immersionEnabled=true;P.proximityFocusEnabled=true;P.focusEventsReady=true
A.moduleEnabled=true;A.immersionEnabled=true;A.activeQuestEnabled=true;A.cycleAttempts=0;function A:Refresh()return true end
local function pulse() F:Pulse() end
local function complete() for _=1,math.ceil(#ids/4)+1 do pulse()end end
local function near(a,b)assert(math.abs(a-b)<1e-6, tostring(a).." != "..tostring(b))end
local context=assert(probe:ReadProximityContext());assert(context.w==1000 and context.h==2000)
local points,why=probe:ReadProximityQuest(map,101,{});assert(#points==2 and why=="historical-zone-objectives")
points,why=probe:ReadProximityQuest(map,303,{});assert(#points==1 and points[1].x==.6 and why=="historical-turn-in")
points,why=probe:ReadProximityQuest(map,505,{});assert(#points==1 and points[1].x==.9,"completed spawn included")
assert(not probe:ReadProximityQuest(map,404,{}));assert(probe:ReadProximityNativeDestinations(map)[404]==nil)
F:Start();pulse();assert(not F.rank and #writes==0,"partial generation selected")
complete();assert(focused==101 and F.mode=="auto" and F.autoID==101 and not F.pending)
local m=F:ReadModel();assert(#m.rows==6 and m.localCount==5 and m.rows[1].id==101 and m.rows[6].id==404);near(m.rows[1].distance,20)
assert(m.rows[2].id==303 and m.rows[3].id==606,"stable tie by ID")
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
P.proximityFocusEnabled=false;before=#writes;x=.4;complete();assert(#writes==before);P.proximityFocusEnabled=true
-- Confirmed owned clear when there is no verified local destination.
map=1437;N.mapID=1437;N.areaID=41;F:Invalidate("map-change");complete();assert(focused==0 and F.autoID==nil and P:ReadActiveQuestID()==nil)
-- Same-map source recovery, refusal and no repeated mutation.
map=1436;N.mapID=1436;N.areaID=40;x=.51;F:Invalidate("map-change");fail=true;before=#writes;complete();assert(focused==0);local attempts=mutationAttempts;for i=1,5 do pulse()end;assert(#writes==before and mutationAttempts==attempts)
fail=false;assert(F:Auto());complete();assert(focused==101)
-- Delayed native confirmation is not falsely promoted or reissued.
lag=true;x=.79;before=#writes;pulse();assert(#writes==before+1 and F.pending and focused==101);pulse();assert(#writes==before+1);focused=202;F:OnNativeEvent();lag=false;assert(F.autoID==202 and not F.pending)
-- Invalid membership, unknown context, and restricted geometry must not write.
ids={0,101,secret};F:Invalidate("log");before=#writes;complete();assert(#writes==before and not F.rank)
ids={0,101,202,303,404,505,606};F:Invalidate("log");instance=true;complete();assert(#writes==before and not F.rank);instance=false
x=secret;complete();assert(#writes==before and not F.rank);x=.51
F:Invalidate("log");complete();assert(focused==101)
-- Event registration capability gate, and manual fallback under missing geography.
P.focusEventsReady=false;F:Start();focused=0;F:OnNativeEvent();before=#writes;complete();assert(#writes==before and not F:Auto())
P.focusEventsReady=true;F:Start();complete()
print("P0605 zone-wide nearest verified sources, progress/turn-in, generation budgets, manual/auto, cycle, external tracking, combat/secret/refusal, no reassertion PASS")
-- Owned journal lifecycle and all accepted rows (including beyond first page).
load("Media/Theme.lua");load("Navigation/CraftJournal.lua")
local methods={}
local function widget(parent)return setmetatable({parent=parent,scripts={},shown=true,events={}}, {__index=methods})end
for _,k in ipairs({"SetPoint","ClearAllPoints","SetAllPoints","SetTextColor","SetTexture","EnableMouseWheel","RegisterForClicks","SetWidth","SetHeight","SetJustifyH","SetJustifyV","SetWordWrap"}) do methods[k]=function()end end
function methods:EnableMouse(v)self.mouse=v end
function methods:SetSize(w,h)self.width=w;self.height=h end
function methods:SetText(t)self.text=t end
function methods:CreateTexture()return widget(self)end
function methods:CreateFontString()return widget(self)end
function methods:Show()self.shown=true end
function methods:Hide()self.shown=false;if self.scripts.OnHide then self.scripts.OnHide()end end
function methods:SetScript(n,f)self.scripts[n]=f end
env.CreateFrame=function(_,_,parent)return widget(parent)end
local craft={running=true,built=true,open=true,button=widget(),caption=widget(),panel=widget()}
local shell={root=widget(),progression=widget(),progressionXPPlate=widget(),progressionHearthPlate=widget(),progressionXPCaption=widget(),progressionHearthCaption=widget(),progressionDivider=widget(),progressionRunning=true,craftJournal=craft}
local Q=L.QuestJournal;Q:Start(shell);local j=shell.questJournal;assert(j.running and j.button.shown and not j.panel.shown and shell.progression.height==258)
for i=7,20 do ids[#ids+1]=700+i end;F:Invalidate("log");complete();j.button.scripts.OnClick();assert(j.open and not craft.open and j.panel.shown and #j.model.rows==20 and j.page==1)
j.next.scripts.OnClick();assert(j.page==2 and j.rows[1].id);local picked=j.rows[1].id;j.rows[1].frame.scripts.OnMouseDown(nil,"LeftButton");j.rows[1].frame.scripts.OnClick();assert(focused==picked and F.manualID==picked)
j.rows[1].frame.scripts.OnMouseDown(nil,"LeftButton");j.next.scripts.OnClick();assert(j.page==3 and j.rows[4].id and j.rows[5].id==nil);before=#writes;j.rows[1].frame.scripts.OnClick();assert(#writes==before);j.prev.scripts.OnClick();assert(j.page==2)
j.auto.scripts.OnClick();assert(F.mode=="auto");locked=true;F:Invalidate("combat");assert(not j.rows[1].frame.mouse);before=#writes;j.rows[1].frame.scripts.OnClick();assert(#writes==before);locked=false
Q:Stop(shell);assert(not j.running and not j.panel.shown and not j.button.shown and not F.shell and shell.progression.height==232)
print("P0605 fourth medallion, all-log pagination, manual row, auto, combat refusal and close PASS")
