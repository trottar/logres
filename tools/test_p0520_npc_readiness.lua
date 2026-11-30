-- Actual production Dialogue, narrative pager, and native suppression adapter.
local root = arg[0]:gsub('tools/test_p0520_npc_readiness.lua$', '')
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
        eventRegistration={QUEST_LOG_UPDATE=true,PLAYER_REGEN_DISABLED=true,QUEST_ITEM_UPDATE=true,QUEST_FINISHED=true,GOSSIP_SHOW=true,GOSSIP_CLOSED=true,ITEM_DATA_LOAD_RESULT=true,GET_ITEM_INFO_RECEIVED=true},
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
-- Replay the real item reader and owner with an ordinary missing name, known item ID.
local original = GetQuestItemInfo
local missingKind = 'name'
function GetQuestItemInfo(kind,index)
    if index==2 then
        if missingKind=='name' then return nil,nil,1,nil,nil,402 end
        if missingKind=='quantity' then return 'Molsen Farm Water Sample',nil,nil,nil,nil,402 end
        if missingKind=='unknown-id' then return nil end
        if missingKind=='secret' then return secret,nil,1,nil,nil,402 end
        if missingKind=='invalid' then return 'bad',nil,-1,nil,nil,402 end
        if missingKind=='error' then error('fixture read failed') end
    end
    return original(kind,index)
end
local requested=0
C_Item={RequestLoadItemDataByID=function(id) assert(id==402);requested=requested+1 end}
local d=fresh();d:HandleQuestProgress();assertNative()
assert(d.pendingIncompleteProgress and d.lastIncompleteItemReason=='item-name-missing' and requested==1)
assert(not d.presentationShown and continueCalls==0)
missingKind=nil;d:RecoverIncompleteProgress('ITEM_DATA_LOAD_RESULT',403,true);assertNative()
d:RecoverIncompleteProgress('ITEM_DATA_LOAD_RESULT',402,false);assertNative()
d:RecoverIncompleteProgress('ITEM_DATA_LOAD_RESULT',secret,true);assertNative()
d:RecoverIncompleteProgress('ITEM_DATA_LOAD_RESULT',402,true)
assert(d.progressOwned and d.progressReadOnly and d.lastIncompleteRecovery=='recovered')
assert(not d.pendingIncompleteProgress and QuestFrame.alpha==0 and continueCalls==0)
assert(d:Goodbye());assertNative()
missingKind='quantity';d=fresh();d:HandleQuestProgress();assert(d.pendingIncompleteProgress and d.lastIncompleteItemReason=='item-quantity-missing');missingKind=nil
d:RecoverIncompleteProgress('QUEST_ITEM_UPDATE');assert(d.progressOwned and d.progressReadOnly);d:HidePresentation('fixture');assertNative()
missingKind='unknown-id';d=fresh();d:HandleQuestProgress();assert(d.pendingIncompleteProgress and not d.pendingIncompleteProgress.itemID);missingKind=nil
d:RecoverIncompleteProgress('ITEM_DATA_LOAD_RESULT',402,true);assertNative();d:RecoverIncompleteProgress('QUEST_ITEM_UPDATE');assert(d.progressOwned);d:HidePresentation('fixture')
for _,k in ipairs({'secret','invalid','error'}) do missingKind=k;d=fresh();d:HandleQuestProgress();assertNative();assert(not d.pendingIncompleteProgress) end
missingKind='name';d=fresh();d:HandleQuestProgress();for i=1,3 do d:RecoverIncompleteProgress('QUEST_ITEM_UPDATE');assertNative() end
assert(not d.pendingIncompleteProgress and d.incompleteRecoveryAttempts==3)
for _,change in ipairs({'identity','combat','close','generation','ready','hide'}) do
    missingKind='name';d=fresh();d:HandleQuestProgress();assert(d.pendingIncompleteProgress)
    missingKind=nil
    if change=='identity' then questID=123 end
    if change=='combat' then combat=true end
    if change=='close' then QuestFrameProgressPanel.shown=false end
    if change=='generation' then d.presentationGeneration=d.presentationGeneration+1 end
    if change=='ready' then ready=true;QuestFrameCompleteButton.enabled=true end
    if change=='hide' then d:HidePresentation('fixture') end
    d:RecoverIncompleteProgress('QUEST_ITEM_UPDATE');assertNative();assert(not d.pendingIncompleteProgress and not d.presentationShown)
    questID=92742;combat=false;ready=false
end
-- Execute the exact production QUEST_ACCEPTED branch, not a reimplemented predicate.
local file=assert(io.open(root..'Logres/Quest/Dialogue.lua'));local source=file:read('*a');file:close()
local first=assert(source:find('local function ordinaryAcceptedEventQuestID',1,true))
local last=assert(source:find('-- P0520: a newer ordinary gossip',first,true))
local a=assert(source:find('if event == "QUEST_ACCEPTED" then',last,true))
local b=assert(source:find('if event == "QUEST_TURNED_IN" then',a,true))
local env=setmetatable({Logres=Logres},{__index=_G})
local event=assert(load(source:sub(first,last-1)..'\nreturn function(self,event,...)\n'..source:sub(a,b-1)..'\nend','actual accepted branch','t',env))()
local parked,pending,active,restorePending=true,true,true,false
Logres.NPCGossipStockParking={IsParked=function()return parked end,GetAudit=function()return{pending=restorePending}end}
Logres.NPCGossipPresentation={GetAudit=function()return{active=active,pending=pending}end}
local function gossip()
    local g=fresh();g.acceptedEventCount=0;g.pendingAcceptedOfferQuestID=96392;g.presentationShown=true
    g.lastPresentationReason='npc-options-read-only';g.optionSession={liveReadOnly=true,questGreeting=false}
    g.ClearActiveDetail=function(self,reason)assert(reason=='QUEST_ACCEPTED');self.presentationShown=false;self.cleared=true end
    return g
end
local g=gossip();event(g,'QUEST_ACCEPTED',96392);assert(g.presentationShown and not g.cleared and not g.pendingAcceptedOfferQuestID)
g=gossip();event(g,'QUEST_ACCEPTED',7,96392);assert(g.presentationShown and not g.cleared)
for _,kind in ipairs({'wrong','secret','missing','unparked','inactive','not-pending','restore-pending','preview'}) do
    parked,pending,active,restorePending=true,true,true,false;g=gossip();local id=96392
    if kind=='wrong' then id=1 elseif kind=='secret' then id=secret elseif kind=='missing' then id=nil
    elseif kind=='unparked' then parked=false elseif kind=='inactive' then active=false elseif kind=='not-pending' then pending=false
    elseif kind=='restore-pending' then restorePending=true elseif kind=='preview' then g.lastPresentationReason='npc-options-preview' end
    event(g,'QUEST_ACCEPTED',id);assert(g.cleared and not g.presentationShown,kind)
end
assert(continueCalls==0 and #timers==0)
print('P0520 actual-source incomplete readiness and accepted gossip: PASS')
