-- Exercise actual keyboard pet lease and existing stock driver release.
local root=assert(arg[1]);local function src(path) local f=assert(io.open(root.."/"..path));local s=f:read("*a");f:close();return s end
local p=src("Logres/HUD/PetActionExecutionProbe.lua")
local t=src("Logres/Immersion/PetBarVisibilityTrial.lua")
local request=assert(p:match("(function Probe:RequestControllerPresentation.-)\nfunction Probe:GetResultState"))
local release=assert(t:match("(function Trial:ReleaseControllerActionBar.-)\nfunction Trial:Release%(reason%)"))
local reconcile=assert(t:match("(function Trial:Reconcile.-)\nfunction Trial:Request%(enabled%)"))
local nativeMode=assert(t:match("(local function nativePetStockMode.-)\n%-%- A constant secure visibility"))
local combat,immersion,failRelease,failHide=false,true,false,false
local secret={};function issecretvalue(v) return rawequal(v,secret) end
local classifier=assert(p:match("(local function hasSecretChecker.-)\nlocal function safePetHasActionBar"))
local onRelease
function InCombatLockdown() return combat end
local trace={};local function mark(s) trace[#trace+1]=s end
PetActionBar={OnEvent=function() error("P0659 synthetic native event forbidden") end}
PetFrame={}
function RegisterStateDriver(bar,k,v)
    assert(not combat and bar==PetActionBar and k=="visibility" and v=="show")
    if failRelease then error("injected stock refusal") end
    mark("stock-show")
end
function UnregisterStateDriver(bar,k) assert(not combat and bar==PetActionBar and k=="visibility");mark("stock-release");if onRelease then onRelease() end end
local function obj() return {Hide=function(self) self.shown=false;mark("feedback-hide") end,Show=function(self) self.shown=true end,shown=true} end
local Probe={moduleEnabled=true,armed=true,configured=true,buttons={{activationFeedbackFrame=obj(),activationPressedOverlay=obj(),activationAnimation={Stop=function() mark("feedback-stop") end}}}}
local Trial={barDriver=true,unitDriver=true,armed=true,failures=0,readinessWakeups=0}
local native={petInteraction={},IsEnabled=function() return true end}
local Logres={controllerKeyboardYielded=true}
function Logres:GetModule(k) assert(k=="PetBarVisibilityTrial");return Trial end
function Logres:GetPreference() return immersion end
function Probe:HideProbe() assert(not combat and not Trial.barDriver,"must restore stock before removing interaction");mark("keyboard-hide");if failHide then error("injected hide failure") end;self.armed=false;return true end
function Probe:Arm() assert(not combat and not self.controllerPetYielded);mark("keyboard-show");self.armed=true;for _,b in ipairs(self.buttons) do b.activationFeedbackFrame:Show() end;self.controllerPetFeedbackHidden=false;Trial:Reconcile("pet-probe-armed");return true end
function Trial:Arm() assert(Probe.armed and not Probe.controllerPetYielded);mark("stock-reacquire");self.barDriver=true;self.armed=true end
function Trial:Release() mark("full-release");self.barDriver=false;self.unitDriver=false;self.armed=false;return true end
assert(load("local Trial,Logres,getProbe,getNative=...\nlocal NATIVE_SHOW='show'\n"..nativeMode.."\n"..release.."\n"..reconcile))(Trial,Logres,function() return Probe end,function() return native end)
assert(load("local Probe,Logres=...\n"..classifier.."\n"..request))(Probe,Logres)
combat=secret;assert(not Probe:RequestControllerPresentation(true));assert(#trace==0 and Probe.armed and Trial.barDriver)
combat=true;assert(not Probe:RequestControllerPresentation(true));assert(#trace==0 and Probe.armed and Trial.barDriver)
combat=false;failRelease=true;assert(not Probe:RequestControllerPresentation(true));assert(Probe.armed and not Probe.controllerPetYielded and Trial.barDriver and Trial.unitDriver)
failRelease=false;trace={};onRelease=function() Probe:RequestControllerPresentation(false);Trial:Reconcile("PET_BAR_UPDATE") end
assert(not Probe:RequestControllerPresentation(true));assert(Probe.armed and not Probe.controllerPetYielded and not Trial.barDriver)
onRelease=nil;Trial:Reconcile("PET_BAR_UPDATE");assert(Trial.barDriver)
trace={};assert(Probe:RequestControllerPresentation(true));assert(Probe.controllerPetYielded and not Probe.armed and not Trial.barDriver and Trial.unitDriver and not Probe.buttons[1].activationFeedbackFrame.shown)
assert(trace[1]=="stock-show" and trace[2]=="stock-release" and trace[3]=="keyboard-hide")
local count=#trace;Trial:Reconcile("PET_BAR_UPDATE");assert(#trace==count and not Trial.barDriver and Trial.unitDriver)
assert(Probe:RequestControllerPresentation(true));assert(#trace==count)
combat=true;assert(not Probe:RequestControllerPresentation(false));assert(Probe.controllerPetYielded and not Probe.controllerPetWanted and #trace==count)
combat=false;assert(Probe:RequestControllerPresentation(false));assert(not Probe.controllerPetYielded and Probe.armed and Trial.barDriver and Trial.unitDriver and Probe.buttons[1].activationFeedbackFrame.shown)
assert(trace[count+1]=="keyboard-show" and trace[count+2]=="stock-reacquire")
failHide=true;assert(not Probe:RequestControllerPresentation(true));assert(Probe.armed and Trial.barDriver and not Probe.controllerPetYielded);failHide=false
Trial.manualOpen=true;assert(not Probe:RequestControllerPresentation(true));assert(Probe.armed and not Probe.controllerPetYielded);Trial.manualOpen=false
assert(Probe:RequestControllerPresentation(true));immersion=false;Trial:Reconcile("preferences");assert(not Trial.barDriver and not Trial.unitDriver)
assert(Probe:RequestControllerPresentation(false));assert(not Probe.controllerPetYielded and not Probe.armed)
-- Actual native-mode arm leaves legacy pet action bar untouched, then
-- keyboard return reinstates the established visibility driver.
local arm=assert(t:match("(function Trial:Arm.-)\n%-%- UnregisterStateDriver alone"))
assert(load("local Trial,Logres=...;local NATIVE_HIDE='hide'\n"..nativeMode.."\n"..arm))(Trial,Logres)
function Trial:Ready() return true,"ready" end
Logres.ControllerCrossbar={preferNativePet=true};Logres.controllerKeyboardYielded=true
Trial.armed=false;Trial.barDriver=false;Trial.unitDriver=true;Trial.activations=0;Trial.lastEvent="mode"
local writes=0;function RegisterStateDriver(bar,k,v) assert(bar==PetActionBar and k=="visibility" and v=="hide");writes=writes+1 end
assert(Trial:Arm() and not Trial.barDriver and Trial.unitDriver and writes==0)
Logres.controllerKeyboardYielded=false;InputUtil={IsGamepadUIEnabled=function() return false end}
Trial.armed=false;assert(Trial:Arm() and Trial.barDriver and writes==1)
print("P0641/P0659 actual pet lease: stock-first, native event authority, native-mode stock untouched, keyboard return, refusal and restoration PASS")
