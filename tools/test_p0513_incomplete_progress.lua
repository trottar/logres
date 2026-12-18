-- Actual production Dialogue, narrative pager, and native suppression adapter.
local root = arg[0]:gsub('tools/test_p0513_incomplete_progress.lua$', '')
local modules, journal = {}, {}
local Logres = {
    Theme={panelSurface={colors={}},questOfferControls={colors={},y=0,height=38}},
    PanelConfigs={quest={presentation={height=330, colors={pageActive={1,1,1,1},pageInactive={1,1,1,1}}}}},
}
function Logres:RegisterModule(name) local m={};modules[name]=m;return m end
function Logres:GetModule(name) return modules[name] end
function Logres:TraceEvent(domain, action, fields) journal[#journal+1]={action=action,fields=fields} end
local secret = {}
function issecretvalue(value) return value == secret end
local combat, ready, questID, missing, secretRow, money, quantity = false,false,92742,false,false,0,1
local continueCalls, closeCalls, bags = 0,0,0
function InCombatLockdown() return combat end
function GetQuestID() return questID end
function GetTitleText() return 'Testing the Wells' end
function GetProgressText() return 'Did you collect the samples?' end
function IsQuestCompletable() return ready end
function GetNumQuestItems() return 3 end
function GetQuestMoneyToGet() return money end
function GetQuestItemInfo(kind,index)
    assert(kind=='required')
    if secretRow and index==2 then return secret, nil, 1 end
    if missing and index==2 then return nil end
    return ({'Jansen Stead Water Sample','Molsen Farm Water Sample','Well Water Sample Kit'})[index],nil,quantity,nil,nil,400+index
end
function GetItemCount(id, bank, uses)
    assert(id>=401 and id<=403 and bank==false and uses==false)
    return bags
end
function CloseQuest()
    assert(QuestFrame.alpha==0.8 and QuestFrame.mouse, 'stock restored before native close')
    closeCalls=closeCalls+1
end
function QuestProgressCompleteButton_OnClick() continueCalls=continueCalls+1 end
local timers={}
C_Timer={After=function(n,fn) timers[#timers+1]=fn end}
local function frame()
    local f={shown=true,alpha=0.8,mouse=true,protected=false,level=5,children={}}
    function f:IsShown()return self.shown end
    function f:IsEnabled()return self.enabled end
    function f:IsProtected()return self.protected end
    function f:GetChildren()return table.unpack(self.children) end
    function f:GetAlpha()return self.alpha end
    function f:SetAlpha(a)self.alpha=a end
    function f:IsMouseEnabled()return self.mouse end
    function f:EnableMouse(v)self.mouse=v end
    function f:Hide()self.shown=false end
    function f:Show()self.shown=true end
    function f:SetHeight(v)self.height=v end
    function f:GetFrameLevel()return self.level end
    function f:SetFrameLevel(v)self.level=v end
    function f:ClearAllPoints()end
    function f:SetPoint(...)self.point={...} end
    function f:ClearText()self.text=nil end
    function f:SetText(v)self.text=v end
    function f:SetFormattedText(fmt,...)self.text=fmt:format(...) end
    function f:SetVertexColor(...)end
    return f
end
QuestFrame=frame();QuestFrameProgressPanel=frame();QuestFrameCompleteButton=frame()
local extra=frame();extra.mouse=false
QuestFrame.children={QuestFrameProgressPanel,QuestFrameCompleteButton,extra}
QuestFrameCompleteButton.enabled=false
assert(loadfile(root..'Logres/UI/NarrativePages.lua'))('Logres',Logres)
assert(loadfile(root..'Logres/Quest/OfferStockSuppression.lua'))('Logres',Logres)
assert(loadfile(root..'Logres/Quest/Dialogue.lua'))('Logres',Logres)
local Dialogue=modules.QuestDialogue
local stock=modules.QuestOfferStockSuppression
local function fresh()
    QuestFrame.alpha=0.8;QuestFrame.mouse=true;QuestFrame.shown=true
    QuestFrameProgressPanel.mouse=true;QuestFrameProgressPanel.shown=true
    QuestFrameCompleteButton.mouse=true;QuestFrameCompleteButton.shown=true
    QuestFrameCompleteButton.enabled=ready;extra.mouse=false;extra.protected=false
    local d=setmetatable({moduleEnabled=true,immersionEnabled=true,progressEventCount=0,
        progressSkippedCount=0,progressShownCount=0,presentationCount=0,suppressedCount=0,
        presentationGeneration=0,progressContinueSerial=0,goodbyeClicks=0,
        eventRegistration={QUEST_LOG_UPDATE=true,PLAYER_REGEN_DISABLED=true},
        pages={},currentPage=0,root=frame(),offerActionRoot=frame(),acceptButton=frame(),declineButton=frame(),
        pageIndicator=frame(),previousButton=frame(),nextButton=frame(),previousTexture=frame(),nextTexture=frame(),
        titleText=frame(),bodyText=frame(),objectiveHeader=frame(),objectiveText=frame(),offerActionFeedback=frame(),
        RequestStockOfferSuppression=function()return false,'fixture-stock-offer-unowned' end,
    },{__index=Dialogue})
    d.acceptButton.label=frame()
    return d
end
local function assertNative()
    assert(QuestFrame.alpha==0.8 and QuestFrame.mouse and QuestFrameProgressPanel.mouse and QuestFrameCompleteButton.mouse)
    assert(extra.mouse==false, 'original false input token preserved')
end
local d=fresh();d:HandleQuestProgress()
assert(d.progressActive and d.progressOwned and d.progressReadOnly and d.presentationShown)
assert(d.lastProgressReason=='logres-incomplete-progress-owned')
assert(QuestFrame.alpha==0 and not QuestFrame.mouse and not QuestFrameCompleteButton.mouse)
local text=table.concat(d.pages,' ')
assert(text:find('Testing the Wells',1,true)==nil) -- title rendered separately
assert(d.titleText.text=='Testing the Wells')
assert(text:find('Did you collect the samples?',1,true))
assert(text:find('1 x Jansen Stead Water Sample (bags: 0)',1,true))
assert(text:find('1 x Molsen Farm Water Sample (bags: 0)',1,true))
assert(text:find('1 x Well Water Sample Kit (bags: 0)',1,true))
assert(text:find('Not ready to turn in.',1,true))
d:SetPage(#d.pages)
assert(not d.acceptButton.shown and not d.offerActionRoot.shown and not d.offerActionRoot.mouse and not d.declineButton.shown)
-- The ordinary pager is centered; no footer action is visible on any page.
assert(d.pageIndicator.point[1]=='BOTTOM')
d.pages={'page one','page two'};d:SetPage(1)
assert(not d.offerActionRoot.shown and not d.offerActionRoot.mouse)
d:SetPage(2)
assert(not d.acceptButton.shown and not d.offerActionRoot.shown and not d.offerActionRoot.mouse)
assert(not d.progressContinuePending and #timers==0)
d:CheckIncompleteProgressChanged('QUEST_LOG_UPDATE')
assert(d.progressOwned and QuestFrame.alpha==0, 'unchanged event cannot dismiss/recapture')
local acted, why=d:HandleProgressContinue()
assert(not acted and why=='incomplete-progress-read-only')
assert(d.presentationShown and d.progressReadOnly and d.progressOwned and QuestFrame.alpha==0)
assert(d:HidePresentation('fixture-native-restore'));assertNative();assert(not d.presentationShown and not d.progressReadOnly)
assert(continueCalls==0 and closeCalls==0 and #timers==0)
-- Goodbye invokes the existing native cancel/close API only after restoration.
d=fresh();d:HandleQuestProgress();assert(d:Goodbye());assertNative();assert(closeCalls==1 and continueCalls==0)
-- Ready/changed/combat or unknown requirement sources fail open, never dispatch Continue.
d=fresh();d:HandleQuestProgress();ready=true;QuestFrameCompleteButton.enabled=true
d:CheckIncompleteProgressChanged('QUEST_LOG_UPDATE');assertNative();assert(not d.progressReadOnly)
ready=false
d=fresh();d:HandleQuestProgress();bags=2;d:CheckIncompleteProgressChanged('BAG_UPDATE_DELAYED');assertNative();assert(not d.presentationShown)
bags=0
d=fresh();d:HandleQuestProgress();combat=true;d:CheckIncompleteProgressChanged('PLAYER_REGEN_DISABLED');assertNative();combat=false
missing=true;d=fresh();d:HandleQuestProgress();assertNative();assert(not d.presentationShown and not d.progressOwned);missing=false
secretRow=true;d=fresh();d:HandleQuestProgress();assertNative();assert(not d.presentationShown and not d.progressOwned);secretRow=false
ready=secret;d=fresh();d:HandleQuestProgress();assertNative();assert(not d.presentationShown and not d.progressOwned);ready=false
money=124;d=fresh();d:HandleQuestProgress();assert(table.concat(d.pages,' '):find('Required money: 0g 1s 24c.',1,true));d:HidePresentation('fixture');assertNative();money=0
-- A protected descendant prevents suppression even with valid source data.
d=fresh();extra.protected=true;d:HandleQuestProgress();assertNative();assert(not d.presentationShown and not d.progressOwned)
-- Ready path still owns Continue and enters its original single native handoff.
ready=true;d=fresh();d:HandleQuestProgress();assert(d.progressOwned and not d.progressReadOnly)
assert(d.acceptButton.label.text=='Continue' and QuestFrame.alpha==0)
assert(d:HandleProgressContinue());assert(continueCalls==1 and d.progressContinuePending and #timers==1)
timers[1]();assertNative();assert(not d.presentationShown)
print('P0513 actual-source incomplete progress: PASS (requirements, ownership, fallback, Goodbye, secret/protected, changes, original Continue)')


-- P0669: controller-hidden native button still has ordinary stage readiness.
-- The actual shared Focus binding/lifecycle is independently tested by P0628.
-- This stub captures the real adapter spec and executes its owned callbacks.
local mode,build=true,(arg[2] or "71427")
InputUtil={IsGamepadUIEnabled=function() return mode end}
function GetBuildInfo() return "1.60.1",build,"",16001 end
local F={refuse=false}
function F:Mode() return mode end
function F:Begin(spec)
    if self.refuse then return false end
    assert(not self.token and spec.nativeRoot==QuestFrame and spec.buildReady() and spec.ready()==true)
    self.token={spec=spec};return true
end
function F:EndFor(r)
    assert(self.token and self.token.spec.root==r)
    self.token=nil;return true
end
Logres.ControllerPanelFocus=F
local function controllerFresh()
    local obj=fresh();obj.goodbyeButton=frame();QuestFrameCompleteButton.shown=false
    return obj
end
local function node(id)
    for _,target in ipairs(F.token.spec.targets()) do if target.id==id then return target end end
end
timers={};continueCalls=0;ready=true
d=controllerFresh();d:HandleQuestProgress()
assert(d.progressOwned and F.token.spec.kind=="quest-progress" and QuestFrame.alpha==0)
assert(node("continue") and node("goodbye"))
assert(node("continue").run());assert(not F.token and continueCalls==1 and d.progressContinuePending)
timers[1]();assertNative()
-- Unknown/secret visibility must never be treated as controller-hidden.
d=controllerFresh();QuestFrameCompleteButton.shown=secret;d:HandleQuestProgress()
assertNative();assert(not F.token and not d.presentationShown)
-- Exact build and controller mode are mandatory; preserve keyboard guard.
build="99999";d=controllerFresh();d:HandleQuestProgress();assertNative();assert(not F.token)
build=(arg[2] or "71427");mode=false;d=controllerFresh();d:HandleQuestProgress();assertNative();assert(not F.token)
mode=true;F.refuse=true;d=controllerFresh();d:HandleQuestProgress()
assertNative();assert(not F.token and not d.presentationShown);F.refuse=false
-- Incomplete progress never acquires a confirm transaction.
ready=false;d=controllerFresh();d:HandleQuestProgress()
assert(d.progressOwned and d.progressReadOnly and not node("continue"))
local backCalls=0
function QuestGoodbyeButton_OnClick() assertNative();backCalls=backCalls+1 end
local oldCloseCalls=closeCalls
assert(F.token.spec.back());assertNative();assert(not F.token and closeCalls==oldCloseCalls+1 and backCalls==0)
ready=true;d=controllerFresh();d:HandleQuestProgress()
local old=F.token.spec;assert(old.fallback("native-modal"));assertNative();assert(not F.token)
-- Old generation fallback cannot dismiss a newer stage.
d=controllerFresh();d:HandleQuestProgress();assert(old.fallback("late"));assert(F.token and d.progressOwned)
d:HidePresentation("test");assertNative();assert(not F.token)

-- Same source-qualified exception for the next reward stage, with actual
-- existing completion controller and explicit reward ordinal selection.
assert(loadfile(root..'Logres/Quest/CompletionControl.lua'))('Logres',Logres)
local Control=Logres.QuestCompletionControl
QuestFrameRewardPanel=frame();QuestFrameCompleteQuestButton=frame()
QuestFrameCompleteQuestButton.shown=false;QuestFrameCompleteQuestButton.enabled=true
local rewardRoot=QuestFrameRewardPanel
local rewardBtn=QuestFrameCompleteQuestButton
QuestFrame.children={rewardRoot,rewardBtn}
QuestInfoFrame={}
local choices=2
function GetNumQuestChoices()return choices end
local claims=0
function QuestRewardCompleteButton_OnClick()
    assert(QuestFrame.alpha==0.8 and QuestFrame.mouse and rewardRoot.mouse and rewardBtn.mouse)
    assert(QuestInfoFrame.itemChoice==2);claims=claims+1
end
d=fresh();d.goodbyeButton=frame();d.lastQuestID=questID;d.lastPresentationReason="QUEST_COMPLETE"
d.presentationShown=true;d.completionActive=true;d.pages={"reward"};d.currentPage=1
d.completionRewardCards={{nativeChoiceIndex=1},{nativeChoiceIndex=2}}
d.completionControl=Control.New(d,d.offerActionRoot)
local slot1,slot2=frame(),frame();slot1.nativeChoiceIndex=1;slot2.nativeChoiceIndex=2
d.rewardVisual={slots={slot1,slot2},SetLiveChoiceHandler=function()end,Reset=function()end}
QuestFrameCompleteQuestButton.shown=secret;assert(not d.completionControl:Gate())
QuestFrameCompleteQuestButton.shown=false;QuestFrameCompleteQuestButton.enabled=false
assert(not d.completionControl:Gate());QuestFrameCompleteQuestButton.enabled=true
assert(d.completionControl:Activate());assert(d:BeginQuestControllerFocus("quest-completion"))
assert(node("reward:1") and node("reward:2") and not node("complete"))
assert(node("reward:2").run());assert(node("complete"))
assert(node("complete").run());assert(claims==1 and not F.token and not d.completionControl.applied)

-- Same exact native Init hides offer buttons. Check the real stock gate,
-- retain the confirmation/autoaccept/mixed/disabled qualifications.
QuestFrameDetailPanel=frame();QuestFrameAcceptButton=frame();QuestFrameDeclineButton=frame()
QuestFrameAcceptButton.shown=false;QuestFrameDeclineButton.shown=false
QuestFrameAcceptButton.enabled=true;QuestFrameDeclineButton.enabled=true
local auto,pvp=false,false
function QuestGetAutoAccept()return auto end
function QuestFlagsPVP()return pvp end
assert(stock:CheckSupportedOffer());mode=false;assert(not stock:CheckSupportedOffer());mode=true
QuestFrameDeclineButton.shown=true;assert(not stock:CheckSupportedOffer());QuestFrameDeclineButton.shown=false
QuestFrameDeclineButton.enabled=false;QuestFrameAcceptButton.enabled=false
assert(stock:CheckSupportedOffer(),"both hidden controls may be disabled by native text animation")
QuestFrameDeclineButton.enabled=true;QuestFrameAcceptButton.enabled=true
pvp=true;assert(not stock:CheckSupportedOffer());pvp=false;auto=true;assert(not stock:CheckSupportedOffer());auto=false
local function offerFresh()
    local o=fresh();o.goodbyeButton=frame();o.lastQuestID=questID;o.lastPresentationReason="QUEST_DETAIL"
    o.presentationShown=true;o.activeDetail={questID=questID,title="Offer"};o.pages={"offer"};o.currentPage=1
    o.offerActionsEnabled=true;o.stockOfferSuppressionApplied=true;o.offerActionClickCount=0
    stock.appliedEnabled=true
    o.RequestStockOfferSuppression=function(_,wanted) if not wanted then stock.appliedEnabled=false end;return wanted end
    return o
end
for _,kind in ipairs({"accept","decline"}) do
    d=offerFresh()
    modules.QuestOfferActionProbe={TriggerProductionAction=function(_,actual,id,title)
        assert(not F.token and actual==kind and id==questID and title=="Offer")
        d.presentationGeneration=d.presentationGeneration+1;return true,"fixture-dispatched"
    end}
    assert(d:MaybeBeginOfferControllerFocus() and F.token.spec.kind=="quest-offer")
    assert(node("accept") and node("decline") and node(kind).run() and not F.token)
end
d=offerFresh();F.refuse=true;assert(d:MaybeBeginOfferControllerFocus());assert(not d.presentationShown);F.refuse=false

-- Greeting uses the shared existing OptionList target contract and its
-- model identity across pagination, not the changing narrative generation.
QuestFrameGreetingPanel=frame()
d=fresh();d.goodbyeButton=frame();d.presentationShown=true;d.lastQuestID=questID;d.pages={"menu"};d.currentPage=1
local greeting={};local session={active=true,questGreeting=true,model=greeting,Gate=function()return true end}
d.optionSession=session;local parked=true
Logres.QuestGreetingControl={IsParked=function()return parked end}
local row=frame();local selected=0
d.optionView={ControllerTargets=function()return {{id="option-1",button=row,x=10,y=12,run=function()selected=selected+1;return true end}} end}
assert(d:BeginQuestControllerFocus("quest-greeting"));assert(node("option-1").run() and selected==1)
d.presentationGeneration=d.presentationGeneration+1;assert(F.token.spec.ready())
session.model={};assert(not F.token.spec.ready());assert(F.token.spec.fallback("old-model"));F:EndFor(d.root)
print("P0669 actual quest adapter: hidden controller progress, incomplete, choice/claim, offer gate/action, greeting models, secret/build/mode/refusal, restore, stale generation PASS")


-- P0670: click Goodbye on a READY progress page or completion; the same
-- existing guarded stock restoration/native close path is used by Back.
Logres.QuestGreetingControl=nil
QuestFrame.children={QuestFrameProgressPanel,QuestFrameCompleteButton,extra}
ready=true;mode=true;QuestFrameCompleteButton.enabled=true
d=controllerFresh();d:HandleQuestProgress()
assert(d.progressOwned and d:Goodbye());assertNative();assert(backCalls==1 and not F.token)
d=controllerFresh();d:HandleQuestProgress()
assert(d.progressOwned and F.token.spec.back());assertNative();assert(backCalls==2 and not F.token)
print("P0670 shared mouse Goodbye and controller Back restore stock then native close PASS")
