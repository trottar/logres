-- Actual owned secure button geometry, no native actions or protected inspection.
local root=assert(arg[1]);local p=assert(io.open(root.."/Logres/HUD/PetActionExecutionProbe.lua")):read("*a")
local classifier=assert(p:match("(local function hasSecretChecker.-)\nlocal function safePetHasActionBar"))
local body=assert(p:match("(%-%- Begin P0655 secure pet radial layout.-)%-%- End P0655 secure pet radial layout%."))
local combat,secret=false,{};function InCombatLockdown() return combat end;function issecretvalue(v) return rawequal(v,secret) end
UIParent={GetEffectiveScale=function() return 1 end}
local anchor={};local cluster={GetEffectiveScale=function() return 1.25 end};local writes=0;local fail
local Probe={cluster=cluster,buttons={},moduleEnabled=true,armed=true,configured=true,layoutAnchor="classPet",contextAlpha=0}
local Logres={controllerKeyboardYielded=true,Theme={action={buttonSize=42,buttonGap=5}},Layout={GetAnchor=function(k) assert(k=="classPet");return anchor end}}
function Logres:GetPreference() return true end
function Probe:RefreshBindingLabels() end;function Probe:ApplyContextOpacity() end
for i=1,10 do
    local b={slot=i};Probe.buttons[i]=b
    function b:SetSize(w,h) assert(combat==false);writes=writes+1;if fail==i then fail=nil;error("injected") end;self.w,self.h=w,h end
    function b:ClearAllPoints() assert(combat==false);self.point=nil end
    function b:SetPoint(...) assert(combat==false);self.point={...} end
end
assert(load("local Probe,Logres=...;local MAX_PET_SLOTS,COLUMNS=10,5\n"..classifier.."\n"..body))(Probe,Logres)
local plan={anchor=anchor,size=45,radialRatio=1.25,radialPitch=52,dx=10,dy=-20}
local slots={1,2,3,6,7,8}
combat=true;assert(not Probe:RequestControllerRadial(plan,slots) and writes==0)
combat=secret;assert(not Probe:RequestControllerRadial(plan,slots) and writes==0)
combat=false;assert(Probe:RequestControllerRadial(plan,slots));assert(Probe.controllerPetRadialActive and writes==10)
local used={};for i,b in ipairs(Probe.buttons) do
    assert(b.slot==i and b.w==36 and b.h==36 and b.point[1]=="CENTER" and b.point[2]==cluster)
    local k=b.point[4]..":"..b.point[5];assert(not used[k]);used[k]=true
end
assert(Probe.buttons[4].point[4]==(10-1.5*52)/1.25 and Probe.buttons[4].point[5]==-(-20-52)/1.25)
combat=true;assert(not Probe:RequestControllerRadial(nil));assert(Probe.controllerPetRadialActive and writes==10 and not Probe.controllerRadialWanted)
combat=false;assert(Probe:RequestControllerRadial(nil));assert(not Probe.controllerPetRadialActive and writes==20)
for i,b in ipairs(Probe.buttons) do assert(b.w==42 and b.point[1]=="TOPLEFT" and b.point[4]==((i-1)%5)*47 and b.point[5]==-math.floor((i-1)/5)*47) end
fail=4;assert(not Probe:RequestControllerRadial(plan,slots));assert(not Probe.controllerPetRadialActive and not Probe.controllerRadialRestorePending)
for i,b in ipairs(Probe.buttons) do assert(b.w==42 and b.point[1]=="TOPLEFT") end
print("P0655 ten original secure buttons, missing slot retained, OOC gates, deferred restoration and setter rollback PASS")
