-- P0628 actual shared focus, option view/session, live gossip and stock parking.
-- Hardware dispatch, native binding priority, combat/taint and pixel geometry
-- are not modeled as client PASS. Only deterministic event/input semantics.
local repo=assert(arg[1])
local events,registry,timers,bindings,trace={},{},{},{},{}
local combat,mode,secret,failKey,failRelease=false,true,{},nil,false
local state={interacting=true,interactionType=3}
local immersion=true
local activeFrame,count,focused,bag=nil,1,true,false
local selected,questSelected,closed,restoreOrder={}, {},0,{}
function issecretvalue(v) return v==secret end
function InCombatLockdown() return combat end
function GetBuildInfo() return "1.60.1",(arg[2] or "71346"),nil,16001 end
function IsAnyBagOpen() return bag end
InputUtil={IsGamepadUIEnabled=function() return mode end}
GamepadMode={FrameControlsManager={GetActiveFrame=function() return activeFrame end,
    GetShownFrameCount=function() return count end,isUIFocused=true}}
GAMEPAD_DPAD_TOP="PADUP";GAMEPAD_DPAD_BOTTOM="PADDOWN";GAMEPAD_DPAD_LEFT="PADLEFT";GAMEPAD_DPAD_RIGHT="PADRIGHT"
GAMEPAD_FACE_BOTTOM="PAD1";GAMEPAD_FACE_RIGHT="PAD2"
function GetBindingText(key) return key end
local function frame(parent,name)
    local f={parent=parent,shown=true,scripts={},hooks={},points={},enabled=true,name=name,registered={}}
    local methods={}
    for _,k in ipairs({"SetSize","SetAllPoints","SetHeight","SetWidth","SetTexture","SetRotation",
        "SetVertexColor","SetTextColor","SetJustifyH","SetJustifyV","SetWordWrap","SetFormattedText","RegisterForClicks"}) do
        methods[k]=function() end
    end
    function methods:IsShown() return self.shown end
    function methods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
    function methods:IsProtected() return false end
    function methods:Show() self.shown=true end
    function methods:Hide()
        if not self.shown then return end
        self.shown=false
        if self.scripts.OnHide then self.scripts.OnHide(self) end
        for _,fn in ipairs(self.hooks.OnHide or {}) do fn(self) end
    end
    function methods:SetShown(v) if v then self:Show() else self:Hide() end end
    function methods:EnableMouse(v) self.mouse=v end
    function methods:SetScript(k,v) self.scripts[k]=v end
    function methods:HookScript(k,v) self.hooks[k]=self.hooks[k] or {};table.insert(self.hooks[k],v) end
    function methods:SetAttribute(k,v) self[k]=v end
    function methods:RegisterEvent(k) self.registered[k]=true end
    function methods:UnregisterEvent(k) self.registered[k]=nil end
    function methods:UnregisterAllEvents() self.registered={} end
    function methods:CreateTexture() return frame(self) end
    function methods:CreateFontString() return frame(self) end
    function methods:SetText(text) self.text=text end
    function methods:ClearAllPoints() self.points={} end
    function methods:SetPoint(...)
        local p={...};self.points[#self.points+1]=p
        if self==GossipFrame then restoreOrder[#restoreOrder+1]=p[1]=="TOPRIGHT" and "park" or "restore" end
    end
    function methods:GetNumPoints() return #self.points end
    function methods:GetPoint(i) return table.unpack(self.points[i]) end
    return setmetatable(f,{__index=methods})
end
UIParent=frame();GamepadRadial=frame(UIParent);GamepadRadial:Hide()
GossipFrame=frame(UIParent);GossipFrame:SetPoint("CENTER",UIParent,"CENTER",0,0);activeFrame=GossipFrame
function CreateFrame(kind,name,parent,template)
    local f=frame(parent,name)
    if name then assert(not _G[name]);_G[name]=f end
    return f
end
function RegisterStateDriver(owner,name,condition) assert(condition=="[combat] combat; rest");assert(owner["_onstate-"..name]:find("ClearBindings",1,true)) end
function SetOverrideBindingClick(owner,priority,key,name,button)
    assert(not combat and priority and button=="LeftButton" and _G[name].mouse==false)
    if key==failKey then error("injected binding refusal") end
    bindings[key]={owner=owner,name=name}
end
local competingKey
function GetBindingAction(key,checkOverride)
    assert(checkOverride==true)
    if key==competingKey then return "CLICK NativeChoice:LeftButton" end
    return bindings[key] and ("CLICK "..bindings[key].name..":LeftButton") or ""
end
function ClearOverrideBindings(owner)
    assert(not combat)
    if failRelease then error("injected release refusal") end
    restoreOrder[#restoreOrder+1]="clear"
    for key,v in pairs(bindings) do if v.owner==owner then bindings[key]=nil end end
end
EventRegistry={RegisterCallback=function(_,event,fn,owner)
    registry[event]=registry[event] or {};registry[event][owner]=fn
end,UnregisterCallback=function(_,event,owner)
    if registry[event] then registry[event][owner]=nil end
end}
local function trigger(event,...)
    local callbacks={};for owner,fn in pairs(registry[event] or {}) do callbacks[#callbacks+1]={owner,fn} end
    for _,v in ipairs(callbacks) do v[2](v[1],...) end
end
C_Timer={After=function(delay,fn) assert(delay==0);timers[#timers+1]=fn end}
local function flush()
    local q=timers;timers={};for _,fn in ipairs(q) do fn() end
end
local function press(key)
    local binding=assert(bindings[key],"missing binding "..key)
    local b=_G[binding.name];b.scripts.OnClick(b)
end
local function bindingsCount() local n=0;for _ in pairs(bindings) do n=n+1 end;return n end
local d={root=frame(UIParent),moduleEnabled=true,immersionEnabled=true,presentationShown=false,
    completionActive=false,progressActive=false,activeDetail=false,previousButton=frame(UIParent),nextButton=frame(UIParent),goodbyeButton=frame(UIParent)}
-- Narrative controls are addon-owned children of the actual dialogue root.
d.previousButton.parent=d.root;d.nextButton.parent=d.root;d.goodbyeButton.parent=d.root
d.root:Hide()
local function model(n,long,quest)
    local options={}
    for i=1,n do options[i]={enabled=false,label="Option "..i,gossipOptionID=100+i,gossipStatus=0} end
    if quest then options[2]={enabled=false,label="Quest",questKind="available",questID=77} end
    return {previewOnly=false,title="Test NPC",start=1,gossipKind=quest and "mixed" or "gossip-only",
        questSummary={available=quest and 1 or 0,active=0},nodes={{title="Test NPC",body=long and "long" or "short",options=options}}}
end
local current=model(3,false,false)
local handoffTimers={}
local Logres={GetModule=function(_,k) assert(k=="QuestDialogue");return d end,
    GetState=function() return state end,GetPreference=function(_,k) assert(k=="immersionEnabled");return immersion end,
    TraceEvent=function(_,domain,action,fields) trace[#trace+1]={domain,action,fields} end,
    RegisterEvent=function(_,event,fn) events[event]=fn end,
    NPCGossipSource={Sample=function() return current,{status="model-ready"} end}}
local function loadSource(path) return assert(loadfile(repo.."/"..path))("Logres",Logres) end
C_GossipInfo={SelectOption=function(id)
    assert(bindingsCount()==0,"release input before native action")
    assert(Logres.NPCGossipStockParking.IsParked(),"bounded source parking retained")
    selected[#selected+1]=id
end,SelectAvailableQuest=function(id)
    assert(bindingsCount()==0);questSelected[#questSelected+1]=id
end,SelectActiveQuest=function() error("unexpected quest choice") end,CloseGossip=function()
    assert(not Logres.NPCGossipStockParking.IsParked());closed=closed+1
    events.GOSSIP_CLOSED()
end}
local src=assert(io.open(repo.."/Logres/Actions/Context.lua")):read("*a")
local code=assert(src:match("%-%- Begin P0628 shared panel focus owner%.(.-)%-%- End P0628 shared panel focus owner%."))
assert(load("local _,Logres=...\n"..code))("Logres",Logres)
local F=Logres.ControllerPanelFocus
loadSource("Logres/UI/OptionList.lua");loadSource("Logres/Quest/OptionSession.lua")
loadSource("Logres/Quest/NPCGossipChoice.lua");loadSource("Logres/Quest/NPCGossipQuestChoice.lua")
loadSource("Logres/Quest/NPCGossipStockParking.lua");loadSource("Logres/Quest/NPCGossipPresentation.lua")
local L,P=Logres.NPCGossipPresentation,Logres.NPCGossipStockParking
d.optionView=Logres.NPCOptionList.New(d.root)
d.optionSession=Logres.NPCOptionSession.New(d,d.optionView)
function d:UpdatePageControls()
    self.previousButton:SetShown(self.currentPage>1);self.nextButton:SetShown(self.currentPage<#self.pages)
end
function d:SetPage(i)
    self.currentPage=math.max(1,math.min(#self.pages,i));self:UpdatePageControls();self.optionSession:OnNarrativePageChanged();return true,"page-shown"
end
function d:PresentText(title,body,_,reason)
    self.optionView:Clear();self.pages=body=="long" and {"first","last"} or {"short"}
    self.currentPage=1;self.presentationShown=true;self.lastPresentationReason=reason;self.root:Show();self:UpdatePageControls()
    return true,"shown"
end
function d:ShowReadOnlyGossip(m) return self.optionSession:StartReadOnly(m) end
function d:HidePresentation(reason)
    assert(not P.IsParked(),"restore before hide")
    self.presentationShown=false;self.lastPresentationReason=reason;self.optionSession:Reset();self.root:Hide();return true,"hidden"
end
function d:ScheduleGossipOptionHandoff(ticket) handoffTimers[#handoffTimers+1]=ticket;return true end
function d:Goodbye() return self.optionSession:Goodbye() end
local function open(m)
    current=m or model(3,false,false);state.interacting=true;state.interactionType=3
    GossipFrame:Show();activeFrame=GossipFrame;count=1;GamepadMode.FrameControlsManager.isUIFocused=true
    events.GOSSIP_SHOW();flush()
end
local function assertActive(id)
    assert(P.IsParked() and d.presentationShown and F:GetAudit().active and bindingsCount()==6,F.reason)
    if id then assert(F:GetAudit().selected==id,F:GetAudit().selected) end
end
local function assertStock()
    assert(not P.IsParked() and not d.presentationShown and not F:GetAudit().active and bindingsCount()==0,F.reason)
end
-- Dpad navigation and exact native selection. No action on movement.
open();assertActive("option-1");press(GAMEPAD_DPAD_RIGHT);assertActive("option-2")
assert(#selected==0);press(GAMEPAD_FACE_BOTTOM);assert(#selected==1 and selected[1]==102 and bindingsCount()==0)
assert(P.IsParked());state.interactionType=5;events.PLAYER_INTERACTION_MANAGER_FRAME_SHOW();assertStock()
-- Back routes through the existing Goodbye, and next stage reuses the owner.
open();assertActive("option-1");press(GAMEPAD_FACE_RIGHT);assertStock();assert(closed==1)
-- Disabled current selection never confirms a different row.
open();assertActive("option-1");d.optionView.slots[1].optionEnabled=false;press(GAMEPAD_FACE_BOTTOM)
assert(#selected==1 and F:GetAudit().selected=="option-2" and F.reason=="stale-selection-refused")
press(GAMEPAD_FACE_BOTTOM);assert(selected[2]==102);state.interactionType=5;events.PLAYER_INTERACTION_MANAGER_FRAME_SHOW();assertStock()
-- Native quest link selection delegates to guarded quest controller, not acceptance.
open(model(3,false,true));press(GAMEPAD_DPAD_RIGHT);press(GAMEPAD_FACE_BOTTOM);assert(questSelected[1]==77)
events.QUEST_DETAIL();assertStock()
-- Narrative page forward and options paging, including >6 choices.
open(model(8,true,false));assertActive("narrative-next");press(GAMEPAD_FACE_BOTTOM);assert(d.currentPage==2);assertActive("option-1")
-- Page control is a real visible target. From row 3, Down reaches Next.
press(GAMEPAD_DPAD_RIGHT);press(GAMEPAD_DPAD_BOTTOM);press(GAMEPAD_DPAD_BOTTOM);press(GAMEPAD_DPAD_BOTTOM)
assertActive("option-next");press(GAMEPAD_FACE_BOTTOM);assert(d.optionSession.optionPage==2)
-- Rendering page 2 resets narrative page; forward again gets option 7.
assert(d.currentPage==1);assertActive("narrative-next");press(GAMEPAD_FACE_BOTTOM);assertActive("option-7")
press(GAMEPAD_FACE_RIGHT);assertStock()
-- Native modal callback restores stock before release, with no input dispatch.
open();assertActive();restoreOrder={};trigger("ContainerFrame.OpenBag",{});assertStock()
assert(restoreOrder[1]=="restore" and restoreOrder[2]=="clear")
-- Both callback orders: same native panel's ShowUIPanel is not a foreign owner.
current=model(2,false,false);state.interactionType=3;events.GOSSIP_SHOW();trigger("UIParentPanelManager.ShowUIPanel",GossipFrame);flush();assertActive()
trigger("UIParentPanelManager.ShowUIPanel",{});assertStock()
-- Stale callbacks after dismissal cannot reacquire; fail-open for nonexclusive native focus.
current=model(2,false,false);events.GOSSIP_SHOW();local stale=timers[1];events.GOSSIP_CLOSED();flush();stale();assertStock()
current=model(2,false,false);events.GOSSIP_SHOW();count=2;flush();assertStock();count=1
-- Secret/unverified native focus fails open, no game action.
current=model(2,false,false);events.GOSSIP_SHOW();activeFrame=secret;flush();assertStock();activeFrame=GossipFrame
-- Keyboard retains old mouse-owned presentation; transition returns stock.
mode=false;open();assert(P.IsParked() and d.presentationShown and not F:GetAudit().active and bindingsCount()==0)
mode=true;events.INPUT_DEVICE_INTERFACE_TRANSITION();assertStock()
-- Combat secure state clears the model binding and existing parking owner
-- retains its deferred restoration, then actual regen callback restores stock.
open();assertActive();combat=true;bindings={};F.events.scripts.OnEvent(F.events,"PLAYER_REGEN_DISABLED")
assert(not F:GetAudit().active and F.pending and P.IsParked());combat=false
F.events.scripts.OnEvent(F.events,"PLAYER_REGEN_ENABLED");assert(not F.pending)
-- Existing parking regen handler is created before first activation; here
-- its explicit Restore + OnStockRestored models that exact deferred exit.
assert(P.Restore("regen-restoration"));L.OnStockRestored();assertStock()
-- Native effective priority may beat successful override installation.
open();assertActive();competingKey=GAMEPAD_FACE_BOTTOM
F.events.scripts.OnEvent(F.events,"UPDATE_BINDINGS");assertStock();assert(F.reason=="effective-binding-lost")
competingKey=nil;open();assertActive();competingKey=GAMEPAD_DPAD_RIGHT
press(GAMEPAD_DPAD_LEFT);assertStock();assert(F.reason=="effective-binding-lost")
competingKey=GAMEPAD_FACE_BOTTOM;open();assertStock();assert(F.blocked=="focus-acquire-refused")
-- Simulate a new session for the independent partial-install failure case.
F.blocked=nil;competingKey=nil
-- In-flight binding refusal rolls back partial owner, retains stock fallback,
-- and latches for session rather than retrying native input automatically.
failKey=GAMEPAD_DPAD_LEFT;open();assertStock();assert(F.blocked=="focus-acquire-refused")
failKey=nil;open();assertStock();assert(F.blocked=="focus-acquire-refused")
print("P0628 actual-source focus PASS: directional/confirm/Back, stale selection, quest link, narrative/options pages, modal restore, stale callback, secret/refusal, keyboard transition, combat cleanup, effective binding conflict and loss, partial binding rollback")


-- P0670: the actual shared controller input owner and actual production
-- Dialogue/CompletionControl: choose reward -> focus Complete -> next X claims.
F.blocked=nil;failKey=nil;competingKey=nil;mode=true;combat=false;count=1
function GetBuildInfo()return "1.60.1",(arg[2] or "71427"),nil,16001 end
local modules={}
Logres.Theme={panelSurface={colors={}},questOfferControls={colors={},y=0,height=38}}
Logres.PanelConfigs={quest={presentation={height=330,colors={pageActive={1,1,1,1},pageInactive={1,1,1,1}}}}}
function Logres:RegisterModule(name) local m={};modules[name]=m;return m end
function Logres:GetModule(name)return modules[name] end
loadSource("Logres/Quest/CompletionControl.lua")
loadSource("Logres/Quest/Dialogue.lua")
local D=modules.QuestDialogue
QuestFrame=frame(UIParent);QuestFrameRewardPanel=frame(QuestFrame);QuestFrameCompleteQuestButton=frame(QuestFrameRewardPanel)
QuestFrameCompleteQuestButton:Hide();function QuestFrameCompleteQuestButton:IsEnabled()return true end
function GetQuestID()return 89 end
function GetNumQuestChoices()return 3 end
function GetQuestMoneyToGet()return 0 end
QuestInfoFrame={}
activeFrame=QuestFrame;GamepadMode.FrameControlsManager.isUIFocused=true
local stockRestored=true
modules.QuestOfferStockSuppression={
    CaptureOfferPresentation=function()return {frame=QuestFrame,alpha=1,mouseFrames={{frame=QuestFrame,mouseEnabled=true}}} end,
    SuppressOfferPresentation=function()stockRestored=false end,
    RestoreOfferPresentation=function()stockRestored=true end,
    EmergencyRestoreOfferPresentation=function()stockRestored=true;return true end
}
local icon=frame(UIParent);local cursor=frame(icon)
cursor.alpha=.78
function cursor:GetParent()return icon end
function cursor:GetObjectType()return "Texture" end
function cursor:IsForbidden()return false end
function cursor:GetAlpha()return self.alpha end
function cursor:SetAlpha(n)self.alpha=n end
SmartNavigation={Pointer={Icon=icon}};icon.Cursor=cursor
local hudEdges={}
Logres.ControllerHUDLive={armed=true,Refresh=function(_,why)
    hudEdges[#hudEdges+1]=F:PresentationOwned()
end}
local function target(parent,x,y,scale)
    local b=frame(parent)
    function b:GetCenter()return x/scale,y/scale end
    function b:GetEffectiveScale()return scale end
    return b
end
local q=setmetatable({root=frame(UIParent),moduleEnabled=true,immersionEnabled=true,
    presentationShown=true,completionActive=true,lastPresentationReason="QUEST_COMPLETE",lastQuestID=89,
    presentationGeneration=100,pages={"reward"},currentPage=1}, {__index=D})
q.offerActionRoot=frame(UIParent);q.acceptButton=target(q.offerActionRoot,300,100,1.25)
q.goodbyeButton=target(q.root,540,400,1)
-- Use the actual RewardVisual (same renderer as mouse hover), not a stub.
loadSource("Logres/Quest/RewardVisual.lua")
q.completionRewardCards={
    {kind="choice",name="Trousers",quantity=1,itemID=1001,nativeChoiceIndex=1},
    {kind="choice",name="Gloves",quantity=1,itemID=1002,nativeChoiceIndex=2},
    {kind="choice",name="Riding Gloves",quantity=1,itemID=1003,nativeChoiceIndex=3}}
q.rewardVisual=Logres.QuestRewardVisual.New(q.root,frame(q.root))
assert(q.rewardVisual:Present(q.completionRewardCards,"1550 XP"))
local cards=q.rewardVisual.slots
local xy={{180,280},{420,280},{180,220}}
for i=1,3 do
    local slot=cards[i];local x,y=xy[i][1],xy[i][2]
    function slot:GetCenter()return x/1.25,y/1.25 end
    function slot:GetEffectiveScale()return 1.25 end
end
local tip={shows=0,hides=0}
function tip:SetOwner(slot,anchor)assert(anchor=="ANCHOR_RIGHT");self.owner=slot end
function tip:IsOwned(slot)return self.owner==slot end
function tip:SetItemByID(id)self.itemID=id end
function tip:SetHyperlink(link)self.link=link end
function tip:Show()self.shows=self.shows+1 end
function tip:Hide()self.hides=self.hides+1;self.owner=nil end
GameTooltip=tip
q.rewardVisual:SetLiveChoiceHandler(function(index)q:HandleLiveRewardChoice(index)end,nil)
function q:SetOfferActionFeedback(v)assert(v==nil) end
function q:BeginNativeQuestHandoff()error("unexpected post-claim hold") end
q.completionControl=Logres.QuestCompletionControl.New(q,q.offerActionRoot)
local claims=0
function QuestRewardCompleteButton_OnClick()
    assert(stockRestored and bindingsCount()==0 and cursor.alpha==.78 and QuestInfoFrame.itemChoice==3)
    claims=claims+1;q.presentationGeneration=q.presentationGeneration+1
end
assert(q.completionControl:Activate());assert(q:BeginQuestControllerFocus("quest-completion"));flush()
assert(F:GetAudit().selected=="reward:1" and cursor.alpha==0 and hudEdges[#hudEdges]==true)
assert(tip.owner==cards[1] and tip.itemID==1001 and tip.shows==1 and F:GetAudit().inspectionIssued)
assert(not F:SelectFor(q.root,"complete")) -- no choice yet, no hidden action
press(GAMEPAD_DPAD_BOTTOM);assert(F:GetAudit().selected=="reward:3")
assert(tip.owner==cards[3] and tip.itemID==1003 and tip.shows==2)
press(GAMEPAD_FACE_BOTTOM)
assert(tip.owner==cards[3] and tip.shows==2,"keep selected reward's tooltip at Complete, no reassert")
assert(claims==0 and q.completionControl.selectedChoiceIndex==3 and F:GetAudit().selected=="complete")
assert(F:GetAudit().advances==1 and F:GetAudit().lastTarget=="reward:3")
press(GAMEPAD_FACE_BOTTOM);assert(claims==1 and stockRestored and not F.token and cursor.alpha==.78)
assert(hudEdges[#hudEdges]==false and tip.owner==nil)
-- Native mouse hover uses exactly the same renderer; unrelated later
-- tooltip owners must survive focus cleanup.
cards[2].scripts.OnEnter(cards[2]);assert(tip.owner==cards[2] and tip.itemID==1002)
cards[2].scripts.OnLeave(cards[2]);assert(tip.owner==nil)
assert(q.rewardVisual:InspectControllerTarget(cards[1]))
tip.owner=UIParent;local priorHides=tip.hides
q.rewardVisual:ClearControllerInspection();assert(tip.owner==UIParent and tip.hides==priorHides)
-- Actual follow-up offer after the confirmed claim. Source-qualified hidden
-- mouse buttons can be disabled during native text animation; no read of
-- their enabled state is permitted at either ownership or focus admission.
loadSource("Logres/Quest/OfferStockSuppression.lua")
local offerStock=modules.QuestOfferStockSuppression
QuestFrameDetailPanel=frame(QuestFrame)
QuestFrameAcceptButton=frame(QuestFrameDetailPanel);QuestFrameAcceptButton:Hide()
QuestFrameDeclineButton=frame(QuestFrameDetailPanel);QuestFrameDeclineButton:Hide()
function QuestFrameAcceptButton:IsEnabled()error("native mouse fade state must not gate Logres") end
function QuestFrameDeclineButton:IsEnabled()error("native mouse state must not gate Logres") end
function GetQuestID()return 98386 end
function QuestGetAutoAccept()return false end
function QuestFlagsPVP()return false end
assert(offerStock:CheckSupportedOffer());offerStock.appliedEnabled=true
local o=setmetatable({root=frame(UIParent),moduleEnabled=true,immersionEnabled=true,presentationShown=true,
    presentationGeneration=102,lastQuestID=98386,lastPresentationReason="QUEST_DETAIL",
    activeDetail={questID=98386,title="Alther's Mill"},offerActionsEnabled=true,
    stockOfferSuppressionApplied=true,pages={"follow-up"},currentPage=1,offerActionClickCount=0}, {__index=D})
o.goodbyeButton=target(o.root,540,400,1);o.acceptButton=target(o.root,180,100,1);o.declineButton=target(o.root,420,100,1)
local accepted=0
modules.QuestOfferActionProbe={TriggerProductionAction=function(_,kind,id,title)
    assert(kind=="accept" and id==98386 and title=="Alther's Mill" and bindingsCount()==0)
    accepted=accepted+1;o.presentationGeneration=o.presentationGeneration+1;return true,"fixture-dispatched"
end}
assert(o:BeginQuestControllerFocus("quest-offer"));flush();assert(F:GetAudit().selected=="accept")
press(GAMEPAD_FACE_BOTTOM);assert(accepted==1 and not F.token)
print("P0671 actual shared Focus/Dialogue/CompletionControl/RewardVisual: item hover, choose/advance/claim, ownership-safe cleanup, next hidden-fading offer focus and accept PASS")
