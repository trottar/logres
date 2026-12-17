-- Exercise exact native presentation owner and restricted restore snippet.
local root=assert(arg[1]);local locked,secret=false,{};function InCombatLockdown() return locked end;function issecretvalue(v) return rawequal(v,secret) end
function GetBuildInfo() return "1.60.1","71427","date",16001 end
local secure=false;local fail,writes
local function frame(mouse,alpha)
    local f={mouse=mouse or false,alpha=alpha or 1,children={},attrs={},refs={}}
    function f:IsForbidden() return false end;function f:IsProtected() return true end
    function f:IsMouseEnabled() return self.mouse end;function f:IsMouseClickEnabled() return self.mouse end;function f:IsMouseMotionEnabled() return self.mouse end
    f.w,f.h=50,50;f.points={{"CENTER",f,"CENTER",0,0}}
    function f:GetNumPoints() return #self.points end
    function f:GetPoint(i) return table.unpack(self.points[i]) end
    function f:GetSize() return self.w,self.h end
    function f:GetEffectiveScale() return self.scale or 1 end
    function f:GetScale() return self.scale or 1 end
    function f:SetScale(v) assert(not locked);self.scale=v end
    function f:CreateTexture() assert(not locked);local t={alpha=0};function t:SetAllPoints() end;function t:SetTexture() end;function t:SetAlpha(v) assert(not locked);self.alpha=v end;return t end
    function f:ClearAllPoints() assert(not locked);self.points={} end
    function f:SetPoint(...) assert(not locked);self.points[#self.points+1]={...} end
    function f:SetSize(w,h) assert(not locked);self.w=w;self.h=h end
    function f:GetAlpha() return self.alpha end;function f:GetChildren() return table.unpack(self.children) end
    function f:SetAlpha(v) assert(not locked or secure);writes=writes+1;if fail==self then fail=nil;error("injected") end;self.alpha=v end
    function f:EnableMouse(v) assert(not locked or secure);writes=writes+1;self.mouse=v end
    function f:SetAttribute(k,v) assert(not locked or secure);self.attrs[k]=v end
    function f:GetAttribute(k) return self.attrs[k] end
    function f:SetFrameRef(k,v) assert(not locked);self.refs[k]=v end;function f:GetFrameRef(k) return self.refs[k] end
    return f
end
local driver;UIParent=frame(false);function UIParent:GetLeft() return 0 end;function UIParent:GetBottom() return 0 end
function UIParent:GetSize() return 1000,800 end;function UIParent:GetEffectiveScale() return 1 end
unpack=table.unpack
function CreateFrame(_,_,_,template) assert(not locked and template=="SecureHandlerStateTemplate");driver=frame();return driver end
function RegisterStateDriver(f,k,value) assert(f==driver and k=="logrescrossbar" and value=="[combat] combat; rest") end
function UnregisterStateDriver(f,k) assert(not locked and f==driver and k=="logrescrossbar") end
local unit={};local bars={};local buttons={};local containers={};local decor={}
local artKeys={"LeftButtonFrame","RightButtonFrame","BackgroundFocus","IdentifierIcon","BackgroundWatermark"}
for _,key in ipairs({"TopCenteredAnchor","LeftCenteredAnchor","RightCenteredAnchor","BottomCenteredAnchor"}) do
    local bar=frame(true,.8);local anchor={Bar=bar};unit[key]=anchor;function bar:GetParent() return anchor end;bars[#bars+1]=bar
    for _,k in ipairs(artKeys) do
        local t=frame(false,.6);bar[k]=t;decor[#decor+1]=t
        function t:GetObjectType() return "Texture" end;function t:GetParent() return bar end
    end
    for _,side in ipairs({"Left","Right"}) do
        local c=frame(false);bar[side]=c;bar.children[#bar.children+1]=c;containers[#containers+1]=c
        function c:GetParent() return bar end
        for i=1,4 do local b=frame(true);c["ActionButton"..i]=b;function b:GetParent() return c end;c.children[#c.children+1]=b;buttons[#buttons+1]=b end
    end
end
local Logres={controllerKeyboardYielded=true,Theme={action={assets={frame="LogresFrame"}}}}
GamepadMainActionBarFrame={PageUnit=unit}
local f=assert(io.open(root.."/Logres/Actions/Context.lua"));local source=f:read("*a");f:close()
local body=assert(source:match("(%-%- Begin P0657 normal crossbar presentation owner.-)%-%- End P0657 normal crossbar presentation owner%."))
assert(load("local Logres=...\n"..body))(Logres);local x=Logres.ControllerCrossbar
local view={groups={}}
for gi,key in ipairs({"primary","secondary","bar4","utility"}) do
    local group={tiles={}};view.groups[key]=group
    for i=1,8 do local t=frame(false);local x,y=100+gi*100+i*20,100+gi*80+(i%3)*20;function t:GetCenter() return x,y end;t.w,t.h=20,20;group.tiles[i]=t end
end
local function reconcile(wanted) return x:Reconcile(unit,wanted,function() return true end,view) end
writes=0;assert(x:Begin());assert(reconcile(true));assert(x:GetAudit().leased)
for _,b in ipairs(bars) do assert(b.alpha==.8 and not b.mouse) end;for _,b in ipairs(buttons) do assert(not b.mouse) end
for _,b in ipairs(containers) do assert(b.alpha==0) end;for _,b in ipairs(decor) do assert(b.alpha==0) end
local n=writes;assert(reconcile(true) and writes==n)
local b=buttons[1];local art=x.skinCache[b];assert(art and art.alpha==1)
b:ClearAllPoints();b:SetPoint("CENTER",bars[1],"CENTER",-92,0);b:SetSize(32,32)
assert(reconcile(true) and b.points[1][2]==bars[1] and b.w==32 and bars[1].points[1][2]==UIParent and art.alpha==1)
b:ClearAllPoints();b:SetPoint("CENTER",b,"CENTER",0,0);b:SetSize(50,50)
-- Native L1/R1 delayed fade AND next-frame restore modify root alpha.
-- No Logres write/reassertion is required; child content remains hidden.
for _,alpha in ipairs({.25,1,.25,1}) do
    for _,b in ipairs(bars) do b.alpha=alpha end
    assert(reconcile(true) and writes==n)
    for _,b in ipairs(bars) do assert(b.alpha==alpha and not b.mouse) end
    for _,b in ipairs(containers) do assert(b.alpha==0) end;for _,b in ipairs(decor) do assert(b.alpha==0) end
end
locked=true;secure=true;assert(load("local self,newstate=...\n"..driver.attrs["_onstate-logrescrossbar"]))(driver,"combat");secure=false
for _,b in ipairs(bars) do assert(b.alpha==1 and b.mouse) end;for _,b in ipairs(buttons) do assert(b.mouse) end
for _,b in ipairs(containers) do assert(b.alpha==1) end;for _,b in ipairs(decor) do assert(b.alpha==0) end
for _,b in ipairs(bars) do assert(b.points[1][2]==UIParent and b.scale>0) end;for _,b in ipairs(buttons) do assert(b.points[1][2]==b and b.w==50) end
n=writes;assert(not x:Release() and writes==n and x:GetAudit().pending)
locked=false;assert(x:Release());assert(not x:GetAudit().leased);assert(x:GetAudit().cornerGeometry)
for _,b in ipairs(bars) do assert(b.points[1][2]==UIParent and b.mouse) end
assert(x:ReturnGeometry());for _,b in ipairs(bars) do assert(b.points[1][2]==b and b.scale==1) end;for _,b in ipairs(decor) do assert(b.alpha==.6) end
local extra=frame(true);bars[1].children[#bars[1].children+1]=extra;n=writes
assert(x:Begin());assert(not reconcile(true) and writes==n and x:GetAudit().reason=="stock-unknown-interactive-child");table.remove(bars[1].children)
assert(x:Begin());fail=containers[2];assert(not reconcile(true));for _,b in ipairs(bars) do assert(b.alpha==1 and b.mouse) end;for _,b in ipairs(buttons) do assert(b.mouse) end
for _,b in ipairs(containers) do assert(b.alpha==1) end;for _,b in ipairs(decor) do assert(b.alpha==.6) end
assert(x:Begin());fail=decor[3];assert(not reconcile(true));for _,b in ipairs(containers) do assert(b.alpha==1) end;for _,b in ipairs(decor) do assert(b.alpha==.6) end
assert(x:Begin());assert(reconcile(true));assert(reconcile(false));for _,b in ipairs(bars) do assert(b.alpha==1 and b.mouse) end
-- Reproduce transient OOC display release immediately before combat.
assert(not x.token and x:GetAudit().cornerGeometry);for _,b in ipairs(bars) do assert(b.points[1][2]==UIParent and b.mouse) end
locked=true;assert(x:Release());assert(x:GetAudit().cornerGeometry);for _,b in ipairs(bars) do assert(b.points[1][2]==UIParent and b.mouse) end
assert(not x:ReturnGeometry() and x:GetAudit().cornerPending);locked=false;assert(x:ReturnGeometry());for _,b in ipairs(bars) do assert(b.points[1][2]==b and b.scale==1) end
-- Ordinary refresh may reacquire art without recapturing native geometry.
assert(x:Begin());assert(reconcile(true));local geometry=x.transport;assert(reconcile(false));assert(reconcile(true));assert(x.transport==geometry);assert(x:Release());assert(x:ReturnGeometry())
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
print("P0657/P0658/P0661 normal-bar lease, shoulder and standalone modifier decoration, combat restoration, refusal and rollback PASS")
