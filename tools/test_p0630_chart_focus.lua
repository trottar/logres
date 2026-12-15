-- P0630 actual shared focus, Back coordinator and chart adapter.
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
    for _,k in ipairs({"SetSize","SetAllPoints","SetHeight","SetWidth","SetTexture","SetRotation","SetFrameStrata","EnableMouseWheel",
        "SetVertexColor","SetTextColor","SetJustifyH","SetWordWrap","SetFormattedText","RegisterForClicks"}) do
        methods[k]=function() end
    end
    function methods:GetScript(k) return self.scripts[k] end
    function methods:GetCenter() return self.x or 0,self.y or 0 end
    function methods:GetEffectiveScale() return 1 end
    function methods:IsEnabled() return self.enabled end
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
    function methods:SetIgnoreParentAlpha(value) self.ignoreParentAlpha=value end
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
local Logres={GetPreference=function(_,key) assert(key=="immersionEnabled");return immersion end,
    NativeControllerActionsReady=function() return mode and not combat end,
    TraceEvent=function(_,domain,action,fields) trace[#trace+1]={domain,action,fields} end}
local core=true
GamepadSharedUtility={InputBindingManager={IsOnlyCoreBindingSetActive=function() return core end}}
GameTooltip={shown=false,SetOwner=function(self,f) self.owner=f end,SetText=function(self,t) self.title=t end,
    AddLine=function() end,Show=function(self) self.shown=true end,Hide=function(self) self.shown=false;self.owner=nil end,
    IsShown=function(self) return self.shown end,IsOwned=function(self,f) return self.owner==f end}
local src=assert(io.open(repo.."/Logres/Actions/Context.lua")):read("*a")
for _,mark in ipairs({"P0624 chart Back owner","P0628 shared panel focus owner","P0630 chart focus adapter"}) do
    local a=assert(src:find("-- Begin "..mark..".",1,true));local b=assert(src:find("-- End "..mark..".",a,true))
    assert(load("local _,Logres=...\n"..src:sub(a,b-1)))("Logres",Logres)
end
local F,B,C=Logres.ControllerPanelFocus,Logres.ControllerChartBack,Logres.ControllerChartFocus
local root=frame(UIParent);root:Hide()
local s={root=root,zoomStops={},chartTrackingRows={},progressionRunning=true}
local native={liveMapShell=s,liveMapPrepared=true,worldMapPriorityRegistered=true,liveMapVisible=false,liveMapRequested=false,
    CanUsePreparedMap=function() return true end,IsEnabled=function() return true end}
function native:RequestLiveMinimap(wanted)
    if not wanted then B:ReleaseFor(self,"chart-close-requested");C:CancelReturn(self) end
    self.liveMapVisible=wanted;self.liveMapRequested=wanted;root:SetShown(wanted);return true
end
local trial={native=native,automatic=true,repeatDirect=true,stage="armed"}
Logres.ControllerRadialTrial={controllerRadialTrial=trial,IsChartFocusContext=function(_,n) return n==native and not combat and mode and immersion end,
    IsChartBackContext=function(_,t) return t==trial and mode and not combat end}
local function button(parent,x,y,fn)
    local f=frame(parent);f.x=x;f.y=y;f.scripts.OnClick=fn or function() end;return f
end
local function tip(f) GameTooltip:SetOwner(f);GameTooltip:SetText("info");GameTooltip:Show() end
s.locationHeader=button(root,0,100)
s.chartTrackingButton=button(root,-30,100,function() s.chartTrackingMenu:Show() end)
s.chartTrackingMenu=frame(root);s.chartTrackingMenu:Hide()
local toggles=0
s.chartTrackingRows[1]=button(s.chartTrackingMenu,30,70,function() toggles=toggles+1 end)
s.chartTrackingRows[2]=button(s.chartTrackingMenu,30,40,function() s.chartTrackingMenu:Hide() end)
s.progressionXPPlate=button(root,100,50);s.progressionXPPlate.scripts.OnEnter=tip
s.progressionHearthPlate=button(root,100,20);s.progressionHearthPlate.scripts.OnEnter=tip
local c,q={running=true,open=false,rows={}},{running=true,open=false,rows={},visibleRows=2}
s.craftJournal=c;s.questJournal=q
c.panel=frame(root);c.panel:Hide();q.panel=frame(root);q.panel:Hide()
c.button=button(root,100,-10,function() c.open=true;c.panel:Show() end)
q.button=button(root,100,-40,function() q.open=true;q.panel:Show() end)
c.model={rows={{title="Fishing",action="Read the book"}}};c.rows[1]={frame=button(c.panel,0,-140)}
q.auto=button(q.panel,0,-120);local choices=0
q.rows[1]={id=11,frame=button(q.panel,0,-150)};q.rows[2]={id=12,frame=button(q.panel,0,-180)}
Logres.QuestFocus={eventsReady=true,Active=function() return true end}
Logres.CraftJournal={Close=function() c.open=false;c.panel:Hide() end}
Logres.QuestJournal={Close=function() q.open=false;q.panel:Hide() end,
    ControllerChoose=function(_,shell,row,id) assert(shell==s and row.id==id);choices=choices+1;return true end,
    ControllerScroll=function(_,shell,delta) assert(shell==s);q.rows[1].id=q.rows[1].id+delta;q.rows[2].id=q.rows[2].id+delta;return q.rows[delta>0 and 2 or 1].id end}
local zoom=0
s.minus=button(root,0,-100,function() zoom=zoom-1 end);s.plus=button(root,60,-100,function() zoom=zoom+1 end)
s.close=button(root,120,100,function() native:RequestLiveMinimap(false) end)
local pin=button(root,50,0);pin.scripts.OnEnter=tip;pin.choices={{questID=33}}
Logres.LiveMinimapQuests={shellRoot=root,presented=true,buttons={pin}}
local calendar=button(root,70,100);local mail=button(root,70,70);CalendarFrame=frame(UIParent);CalendarFrame:Hide()
function native:ChartControllerUtility(kind) return kind=="calendar" and calendar or kind=="mail" and mail or nil end
function calendar:Click(key)
    assert(key=="LeftButton" and bindingsCount()==0,"native input must be released")
    CalendarFrame:Show();count=1;activeFrame=CalendarFrame;core=false;trigger("UIParentPanelManager.ShowUIPanel",CalendarFrame)
end
WorldMapFrame=frame(UIParent);WorldMapFrame:Hide()
function s:OpenWorldMap()
    assert(bindingsCount()==0);WorldMapFrame:Show();count=1;activeFrame=WorldMapFrame;core=false
    trigger("WorldMapOnShow");trigger("UIParentPanelManager.ShowUIPanel",WorldMapFrame)
    native.worldMapPriorityOpen=true;native.worldMapResume=true;B:ReleaseFor(native,"chart-close-requested")
    native.liveMapVisible=false;native.liveMapRequested=false;root:Hide()
end
local function select(id)
    local t=assert(F.token);t.selected=id;assert(F:Refresh(t));assert(t.selected==id,t.selected)
end
local function active(id)
    assert(F:GetAudit().active and F:GetAudit().owner=="chart" and bindingsCount()==6 and not B.lease,F.reason)
    if id then assert(F:GetAudit().selected==id,F:GetAudit().selected) end
end
local function open()
    count=0;activeFrame=nil;core=true;bag=false;mode=true;combat=false;native:RequestLiveMinimap(true)
    assert(B:Arm(native,trial));flush();active("tracking")
end
open();local visual=F.visuals[root];assert(#visual.selectionEdges==8 and visual.mark.parent.ignoreParentAlpha)
local function outline(id)
    active(id)
    local target=F.token.current.button
    assert(visual.mark.shown and visual.mark.points[1][2]==target)
    for _,edge in ipairs(visual.selectionEdges) do
        assert(edge.shown and edge.points[1][2]==target and edge.points[2][2]==target)
    end
end
outline("tracking");for i=1,6 do press("PADLEFT");outline("tracking") end
press("PADRIGHT");outline("location");for i=1,12 do press("PADRIGHT");outline(F.token.selected) end
for i=1,12 do press("PADLEFT");outline(F.token.selected) end
select("tracking");press("PAD1");active("tracking:1");press("PAD1");assert(toggles==1);press("PAD2");assert(not s.chartTrackingMenu.shown);active()
select("experience");press("PAD1");assert(GameTooltip.shown);press("PAD2");assert(not GameTooltip.shown and root.shown)
select("zoom-in");press("PAD1");assert(zoom==1)
select("professions");press("PAD1");active("craft:1:Fishing");press("PAD1");assert(GameTooltip.title=="Fishing");press("PAD2");press("PAD2");assert(not c.open and root.shown)
select("quests");press("PAD1");active("quest:auto");press("PADDOWN");active("quest:11");press("PAD1");assert(choices==1);press("PADDOWN");active("quest:12");press("PADDOWN");active("quest:13");press("PADUP");active("quest:12");press("PADUP");active("quest:11")
q.rows[1].id=99;C:ValidateSelection();assert(F.token.invalidated);outline("quest:auto");press("PAD1");assert(choices==1 and F.reason=="stale-selection-refused");press("PAD2");assert(not q.open)
select("pin:1:33");press("PAD1");assert(GameTooltip.shown);pin.choices={{questID=34}};C:ValidateSelection();assert(not GameTooltip.shown);outline("tracking");assert(F.token.invalidated);press("PAD1");assert(F.reason=="stale-selection-refused" and not s.chartTrackingMenu.shown)
select("pin:1:34");pin:Hide();C:ValidateSelection();outline("tracking");press("PADLEFT");outline("tracking");pin:Show()
-- Missing left-hand tracking uses the fixed header, not a transient marker.
s.chartTrackingButton:Hide();select("pin:1:34");pin:Hide();C:ValidateSelection();outline("location");press("PAD1");assert(F.reason=="stale-selection-refused");s.chartTrackingButton:Show();pin:Show()
select("calendar");press("PAD1");assert(C.returnTicket and C.returnTicket.seen and bindingsCount()==0 and not F.token);CalendarFrame:Hide();count=0;core=true;activeFrame=nil;trigger("UIParentPanelManager.HideUIPanel",CalendarFrame);flush();active()
select("location");press("PAD1");assert(C.returnTicket and C.returnTicket.seen and bindingsCount()==0 and not root.shown);WorldMapFrame:Hide();native.worldMapPriorityOpen=false;native.worldMapResume=false;native:RequestLiveMinimap(true);count=0;core=true;activeFrame=nil;C:ReturnWorldMap(native);flush();active()
-- Native bag opens and releases all six; existing P0627 callback calls Back:Arm after real close.
bag=true;count=1;core=false;trigger("ContainerFrame.OpenBag");assert(not F.token and bindingsCount()==0);bag=false;count=0;core=true;assert(B:Arm(native,trial));flush();active();press("PAD2");assert(not root.shown and not F.token and bindingsCount()==0)
assert(not visual.mark.shown);for _,edge in ipairs(visual.selectionEdges) do assert(not edge.shown) end
-- No valid fixed control: a fresh or stale selection may not auto-select a map pin.
open();select("pin:1:34");local token=F.token;local oldTargets=token.spec.targets
local pinNode=token.current;assert(pinNode.transient)
token.spec.targets=function() return {pinNode} end;token.selected=nil
assert(not F:Refresh(token));token.spec.targets=oldTargets;select("tracking");press("PAD2")
-- Modal cancellation cannot resurrect focus after world/mode/bag interruption.
open();select("calendar");press("PAD1");trigger("ContainerFrame.OpenBag");assert(not C.returnTicket);CalendarFrame:Hide();count=0;core=true;trigger("UIParentPanelManager.HideUIPanel",CalendarFrame);flush();assert(not F.token and bindingsCount()==0)
native:RequestLiveMinimap(false)
-- Initial full binding refusal rolls back and falls back to old Back owner.
competingKey=GAMEPAD_DPAD_LEFT;native:RequestLiveMinimap(true);assert(B:Arm(native,trial));flush();assert(F.blocked and B.lease and bindingsCount()==1);press("PAD2");assert(not root.shown and bindingsCount()==0)
print("P0630 actual-source chart focus PASS: Back exclusivity, spatial/zoom, tracking, journals/scroll, stale row and pin refusal, calendar/world-map return, bag yield/recovery, modal cancellation and initial Back fallback")
