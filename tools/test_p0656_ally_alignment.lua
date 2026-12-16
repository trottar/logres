-- Actual layout helper: align shared semantic anchor, preserve x/scale/rows.
local root=assert(arg[1]);local f=assert(io.open(root.."/Logres/Integration/Layout.lua"));local p=f:read("*a");f:close()
local body=assert(p:match("(%-%- Begin P0656 controller ally row alignment.-)%-%- End P0656 controller ally row alignment%."))
local locked,secret=false,{};function InCombatLockdown() return locked end
local Layout,anchors={},{};local viewport={width=1536,height=960};UIParent={GetEffectiveScale=function() return .8 end}
local writes,failed=0,false;local a={}
function a:ClearAllPoints() assert(locked==false) end
function a:SetPoint(point,parent,relative,x,y)
    assert(locked==false and point=="CENTER" and parent==UIParent and relative=="TOPLEFT")
    writes=writes+1;if failed then failed=false;error("injected") end;self.x,self.y=x,y
end
anchors.allies=a
local sa,sp=1,1
local hud={allyAnchor={GetEffectiveScale=function() return sa end,GetHeight=function() return 118 end},petLane={GetEffectiveScale=function() return sp end,GetHeight=function() return 118 end}}
local Logres={GetModule=function(_,k) assert(k=="HUD");return hud end}
local function read(_,fn,...) if not fn then return end;local ok,v=pcall(fn,...);if ok and v~=secret then return v end end
local function scaleRead(fn,...) return read(nil,fn,...) end
local function number(v) return type(v)=="number" and v==v end
local h2={active=true};local rules={allies={x=24,y=50}}
assert(load("local Layout,anchors,readAddonRect,Logres,scaleRead,scaleNumber,ordinaryGeometryNumber,h2Placement,H2_APPROVED_ANCHORS=...\n"..body))(Layout,anchors,function() return viewport end,Logres,scaleRead,function(v) return number(v) and v>0 end,number,h2,rules)
for _,dims in ipairs({{1920,1080},{1600,900},{1917,1198},{1913,1198},{1536,960},{1280,720},{2560,1440},{3440,1440}}) do
    viewport.width,viewport.height=dims[1],dims[2]
    local top=viewport.height*.32;assert(Layout.SetControllerAlliesTop(top))
    assert(math.abs(a.x-viewport.width*.24)<.001 and math.abs(-a.y-118*sa/.8/2-top)<.001)
    local count=writes;assert(Layout.ReconcileControllerAllies());assert(writes==count)
    locked=true;assert(not Layout.SetControllerAlliesTop(nil));assert(writes==count);locked=false
    assert(Layout.ReconcileControllerAllies());assert(a.y==-viewport.height*.5)
end
assert(Layout.SetControllerAlliesTop(400));sa,sp=.8,.8;assert(Layout.ReconcileControllerAllies());assert(a.y==-(400+59))
failed=true;assert(not Layout.SetControllerAlliesTop(410));assert(a.y==-(400+59))
assert(Layout.SetControllerAlliesTop(410));assert(a.y==-(410+59))
sp=secret;assert(Layout.ReconcileControllerAllies());assert(a.y==-viewport.height*.5)
sp=.8;assert(Layout.ReconcileControllerAllies(true));assert(a.y==-(410+59))
print("P0656 shared ally row exact top, unchanged x, scale, 8 viewports, deferred restoration and refusal PASS")
