-- Exercise the exact native presentation owner and OOC mouse/alpha lifetimes.
local root=assert(arg[1]);local locked,secret=false,{};function InCombatLockdown() return locked end;function issecretvalue(v) return rawequal(v,secret) end
function GetBuildInfo() return "1.60.1",(arg[2] or "71427"),"date",16001 end
local fail,writes;local mouseWrites=0
local function frame(mouse,alpha)
    local f={mouse=mouse or false,alpha=alpha or 1,children={},attrs={},refs={}}
    function f:IsForbidden() return false end;function f:IsProtected() return true end
    function f:IsMouseEnabled() return self.mouse end;function f:IsMouseClickEnabled() return self.mouse end;function f:IsMouseMotionEnabled() return self.mouse end
    function f:GetAlpha() return self.alpha end;function f:GetChildren() return table.unpack(self.children) end
    function f:SetAlpha(v) writes=writes+1;if fail==self then fail=nil;error("injected") end;self.alpha=v end
    function f:EnableMouse(v) assert(locked==false,"protected mouse write while locked");writes=writes+1;mouseWrites=mouseWrites+1;self.mouse=v end
    function f:IsEnabled() return true end
    function f:Click(button,down) self.clicks=(self.clicks or 0)+1;self.lastButton=button;self.lastDown=down end
    return f
end
local cleanup;UIParent={}
function CreateFrame(kind,_,_,template)
    assert(locked==false and kind=="Frame" and template==nil)
    local f={events={}};cleanup=f
    function f:SetScript(k,fn) assert(k=="OnEvent");self.onEvent=fn end
    function f:RegisterEvent(k) assert(k=="PLAYER_REGEN_ENABLED");self.events[k]=true end
    function f:UnregisterEvent(k) self.events[k]=nil end
    return f
end
local unit={};local bars={};local buttons={};local containers={};local decor={}
local artKeys={"LeftButtonFrame","RightButtonFrame","BackgroundFocus","IdentifierIcon","BackgroundWatermark"}
for _,key in ipairs({"TopCenteredAnchor","LeftCenteredAnchor","RightCenteredAnchor","BottomCenteredAnchor"}) do
    local bar=frame(true,.8);unit[key]={Bar=bar};bars[#bars+1]=bar
    for _,k in ipairs(artKeys) do
        local t=frame(false,.6);bar[k]=t;decor[#decor+1]=t
        function t:GetObjectType() return "Texture" end;function t:GetParent() return bar end
    end
    for _,side in ipairs({"Left","Right"}) do
        local c=frame(false);bar[side]=c;bar.children[#bar.children+1]=c;containers[#containers+1]=c
        function c:GetParent() return bar end
        for i=1,4 do local b=frame(true);c["ActionButton"..i]=b;c.children[#c.children+1]=b;buttons[#buttons+1]=b end
    end
end
local Logres={controllerKeyboardYielded=true}
GamepadMainActionBarFrame={PageUnit=unit}
local f=assert(io.open(root.."/Logres/Actions/Context.lua"));local source=f:read("*a");f:close()
local body=assert(source:match("(%-%- Begin P0657 normal crossbar presentation owner.-)%-%- End P0657 normal crossbar presentation owner%."))
assert(load("local Logres=...\n"..body))(Logres);local x=Logres.ControllerCrossbar
local function reconcile(wanted) return x:Reconcile(unit,wanted,function() return true end) end
writes=0;assert(x:Begin());assert(reconcile(true));assert(x:GetAudit().leased)
for _,b in ipairs(bars) do assert(b.alpha==.8 and not b.mouse) end;for _,b in ipairs(buttons) do assert(not b.mouse) end
for _,b in ipairs(containers) do assert(b.alpha==0) end;for _,b in ipairs(decor) do assert(b.alpha==0) end
local n=writes;assert(reconcile(true) and writes==n)
-- Native L1/R1 delayed fade AND next-frame restore modify root alpha.
-- No Logres write/reassertion is required; child content remains hidden.
for _,alpha in ipairs({.25,1,.25,1}) do
    for _,b in ipairs(bars) do b.alpha=alpha end
    assert(reconcile(true) and writes==n)
    for _,b in ipairs(bars) do assert(b.alpha==alpha and not b.mouse) end
    for _,b in ipairs(containers) do assert(b.alpha==0) end;for _,b in ipairs(decor) do assert(b.alpha==0) end
end
-- Ordinary combat does not restore stock, reacquire mouse, inspect native
-- presentation, or shift geometry. Native root fade is independent.
local original=x.token;local mw=mouseWrites;n=writes;locked=true
assert(reconcile(true) and x.token==original and x:GetAudit().leased and writes==n and mouseWrites==mw)
for _,b in ipairs(bars) do assert(not b.mouse) end;for _,b in ipairs(buttons) do assert(not b.mouse) end
for _,b in ipairs(containers) do assert(b.alpha==0) end;for _,b in ipairs(decor) do assert(b.alpha==0) end
-- Native physical press/release is separate from pointer/alpha (native
-- MainActionBarFrame.PressActionButton only requires IsEnabled/Click).
local button=buttons[1];assert(button:IsEnabled());button:Click("LeftButton",true);button:Click("LeftButton",false);assert(button.clicks==2 and button.lastDown==false and not button.mouse)
-- Actual renderer refusal restores visual feedback, not protected mouse.
assert(x:Suspend() and x:VisualRestored() and x.token==original and not x:GetAudit().leased and mouseWrites==mw)
for _,b in ipairs(containers) do assert(b.alpha==1) end;for _,b in ipairs(decor) do assert(b.alpha==.6) end;for _,b in ipairs(buttons) do assert(not b.mouse) end
-- Full new ordinary model re-admits only alpha on the SAME mouse lease.
assert(reconcile(true) and x.token==original and x:GetAudit().leased and mouseWrites==mw)
for _,b in ipairs(containers) do assert(b.alpha==0) end
-- Genuine stop in combat: stock visible immediately, protected mouse
-- cleanup deferred by the independent regen listener. No combat acquire.
assert(x:Release() and x:GetAudit().pending and x:VisualRestored() and mouseWrites==mw)
assert(not reconcile(true) and x:GetAudit().pending)
for _,b in ipairs(containers) do assert(b.alpha==1) end;for _,b in ipairs(buttons) do assert(not b.mouse) end
locked=false;assert(cleanup.events.PLAYER_REGEN_ENABLED);cleanup.onEvent(cleanup,"PLAYER_REGEN_ENABLED")
assert(not x.token and not x:GetAudit().pending and not cleanup.events.PLAYER_REGEN_ENABLED)
for _,b in ipairs(buttons) do assert(b.mouse) end;for _,b in ipairs(decor) do assert(b.alpha==.6) end
-- A temporary unlocked refusal before combat retains the independent
-- native mouse token. It can re-admit the same presentation in combat.
assert(x:Begin());assert(reconcile(true));original=x.token;assert(x:Suspend());mw=mouseWrites;locked=true
assert(reconcile(true) and x.token==original and x:GetAudit().leased and mouseWrites==mw)
locked=false;n=writes;cleanup.onEvent(cleanup,"PLAYER_REGEN_ENABLED");assert(reconcile(true) and writes==n and x.token==original)
assert(x:Release());assert(not x.token)
-- No acquisition while already locked; real alpha failure retains mouse
-- disable until all pixels are restored, and retries only on explicit cleanup.
locked=true;mw=mouseWrites;assert(not reconcile(true) and mouseWrites==mw);locked=false
assert(x:Begin());assert(reconcile(true));fail=containers[2];locked=true;mw=mouseWrites
assert(not x:Release() and not x:VisualRestored() and x:GetAudit().pending and mouseWrites==mw)
for _,b in ipairs(buttons) do assert(not b.mouse) end
locked=false;cleanup.onEvent(cleanup,"PLAYER_REGEN_ENABLED");assert(not x.token and x:VisualRestored())
for _,b in ipairs(buttons) do assert(b.mouse) end
local extra=frame(true);bars[1].children[#bars[1].children+1]=extra;n=writes
assert(x:Begin());assert(not reconcile(true) and writes==n and x:GetAudit().reason=="stock-unknown-interactive-child");table.remove(bars[1].children)
assert(x:Begin());fail=containers[2];assert(not reconcile(true));for _,b in ipairs(bars) do assert(b.alpha==1 and b.mouse) end;for _,b in ipairs(buttons) do assert(b.mouse) end
for _,b in ipairs(containers) do assert(b.alpha==1) end;for _,b in ipairs(decor) do assert(b.alpha==.6) end
assert(x:Begin());fail=decor[3];assert(not reconcile(true));for _,b in ipairs(containers) do assert(b.alpha==1) end;for _,b in ipairs(decor) do assert(b.alpha==.6) end
assert(x:Begin());assert(reconcile(true));assert(not reconcile(false));for _,b in ipairs(bars) do assert(b.alpha==1 and b.mouse) end
locked=secret;n=writes;assert(not reconcile(true) or not x:GetAudit().leased);assert(writes==n)
locked=false
local shoulderKeys={"LeftShoulderBackground","LeftShoulderIcon","LeftShoulderHighlight","RightShoulderBackground","RightShoulderIcon","RightShoulderHighlight"}
for _,k in ipairs(shoulderKeys) do
    local t=frame(false,.65);unit[k]=t;function t:GetObjectType() return "Texture" end;function t:GetParent() return unit end
end
assert(x:Begin());assert(x:ReconcileShoulders(unit,function() return true end))
for _,k in ipairs(shoulderKeys) do assert(unit[k].alpha==0) end
local count=writes;assert(x:ReconcileShoulders(unit,function() return true end));assert(writes==count)
locked=true;assert(not x:ReleaseShoulders() and writes==count);for _,k in ipairs(shoulderKeys) do assert(unit[k].alpha==0) end
locked=false;assert(x:ReleaseShoulders());for _,k in ipairs(shoulderKeys) do assert(unit[k].alpha==.65) end
assert(x:Begin());fail=unit.LeftShoulderIcon;assert(not x:ReconcileShoulders(unit,function() return true end));for _,k in ipairs(shoulderKeys) do assert(unit[k].alpha==.65) end
local promptKeys={"LeftIcon","RightIcon","CenteredIcons"}
local promptBars={unit.LeftCenteredAnchor.Bar,unit.RightCenteredAnchor.Bar,unit.BottomCenteredAnchor.Bar}
for i,k in ipairs(promptKeys) do
    local t=frame(false,.9);unit[k]=t;local bar=promptBars[i];bar.modifierIcon=t
    function t:GetObjectType() return "Frame" end;function t:GetParent() return bar end
end
local classPrompt=frame(false,.7);unit.LeftInputPrompt=classPrompt
local parent=unit.LeftIcon.GetParent;unit.LeftIcon.GetParent=function() return unit end
assert(x:Begin());assert(not x:ReconcileModifierPrompts(unit,function() return true end));assert(x:GetAudit().modifierReason=="modifier-owner-unadmitted:LeftIcon:parent")
unit.LeftIcon.GetParent=parent;promptBars[1].modifierIcon=classPrompt
assert(x:Begin());assert(not x:ReconcileModifierPrompts(unit,function() return true end));assert(x:GetAudit().modifierReason=="modifier-owner-unadmitted:LeftIcon:parent")
promptBars[1].modifierIcon=unit.LeftIcon
assert(x:Begin());assert(x:ReconcileModifierPrompts(unit,function() return true end));for _,k in ipairs(promptKeys) do assert(unit[k].alpha==0) end
assert(classPrompt.alpha==.7)
local count=writes;assert(x:ReconcileModifierPrompts(unit,function() return true end) and writes==count)
locked=true;assert(not x:ReleaseModifierPrompts() and writes==count);locked=false
assert(x:ReleaseModifierPrompts());for _,k in ipairs(promptKeys) do assert(unit[k].alpha==.9) end
unit.CenteredIcons.children={frame(true)};count=writes;assert(x:Begin());assert(not x:ReconcileModifierPrompts(unit,function() return true end) and writes==count)
assert(x:GetAudit().modifierReason=="modifier-owner-unadmitted:CenteredIcons:child-1-type")
unit.CenteredIcons.children[1].GetObjectType=function() return "Frame" end
assert(x:Begin());assert(not x:ReconcileModifierPrompts(unit,function() return true end));assert(x:GetAudit().modifierReason=="modifier-owner-unadmitted:CenteredIcons:child-1-IsMouseEnabled-enabled")
unit.CenteredIcons.children={};local prior=unit.LeftIcon.IsMouseClickEnabled;unit.LeftIcon.IsMouseClickEnabled=false
assert(x:Begin());assert(not x:ReconcileModifierPrompts(unit,function() return true end));assert(x:GetAudit().modifierReason=="modifier-owner-unadmitted:LeftIcon:IsMouseClickEnabled-unavailable")
unit.LeftIcon.IsMouseClickEnabled=prior;assert(x:Begin());fail=unit.RightIcon;assert(not x:ReconcileModifierPrompts(unit,function() return true end));for _,k in ipairs(promptKeys) do assert(unit[k].alpha==.9) end
print("P0668 same presentation lease through combat; actual refusal alpha fallback, deferred OOC pointer return, targeting fade, modifier/pet guards PASS")


-- P0671 R1 source-backed class stance override: a fifth native bar takes
-- over the R2 anchor, including the SAME modifier frame. The existing
-- crossbar lease must cover the actual replacement rather than hiding
-- an inactive normal source and reporting a false success.
local classBar=frame(true,.8);local anchor=unit.RightCenteredAnchor;local regular=anchor.Bar
unit.actionBars={stanceBar=classBar}
function classBar:GetParent() return anchor end
function classBar:IsBarActivelyOverridingActionBar(bar) return bar==regular end
local classArt,classContainers,classButtons={},{},{}
for _,k in ipairs(artKeys) do
    local t=frame(false,.6);classBar[k]=t;classArt[#classArt+1]=t
    function t:GetObjectType() return "Texture" end;function t:GetParent() return classBar end
end
for _,side in ipairs({"Left","Right"}) do
    local c=frame(false);classBar[side]=c;classBar.children[#classBar.children+1]=c;classContainers[#classContainers+1]=c
    function c:GetParent() return classBar end
    for i=1,4 do local b=frame(true);c["ActionButton"..i]=b;c.children[#c.children+1]=b;classButtons[#classButtons+1]=b end
end
local prompt=unit.RightIcon;classBar.modifierIcon=prompt;local promptParent=classBar
function prompt:GetParent() return promptParent end
local stance={bar=classBar,anchor="RightCenteredAnchor",key="bar4",first=1200}
assert(x:Begin());assert(x:Reconcile(unit,true,function()return true end,stance))
assert(x:GetAudit().stanceCovered)
for _,b in ipairs(classContainers) do assert(b.alpha==0) end;for _,b in ipairs(classButtons) do assert(not b.mouse) end
assert(x:ReconcileModifierPrompts(unit,function()return true end));assert(prompt.alpha==0)
local retained=x.token;local count=mouseWrites;locked=true
assert(x:Reconcile(unit,true,function()return true end,stance) and x.token==retained and mouseWrites==count)
-- A different source while locked never acquires new native mouse state.
assert(not x:Reconcile(unit,true,function()return true end));assert(x:VisualRestored() and mouseWrites==count)
for _,b in ipairs(classContainers) do assert(b.alpha==1) end
locked=false;cleanup.onEvent(cleanup,"PLAYER_REGEN_ENABLED")
for _,b in ipairs(classButtons) do assert(b.mouse) end
promptParent=regular;assert(x:ReleaseModifierPrompts());assert(prompt.alpha==.9)
assert(x:Begin());function classBar:IsBarActivelyOverridingActionBar()return false end
local before=writes;assert(not x:Reconcile(unit,true,function()return true end,stance));assert(writes==before and x:GetAudit().reason=="stock-stance-owner-unadmitted")
print("P0671 R1 native class override capture, exact modifier reparent and combat refusal/restore PASS")
