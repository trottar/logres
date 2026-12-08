local root=assert(arg[1])
local f=assert(io.open(root..'/Logres/Navigation/Compass.lua'));local source=f:read('*a');f:close()
local function section(a,b) local start=assert(source:find(a,1,true));local finish=assert(source:find(b,start+1,true));return source:sub(start,finish-1) end
local Compass={moduleEnabled=true,frame={SetScript=function()error('hidden visual driver')end}}
local state,prefs,pulses={context='instance'},{immersionEnabled=true},0
local Logres={GetPreferences=function()return prefs end,GetState=function()return state end,QuestFocus={Pulse=function()pulses=pulses+1 end}}
local env=setmetatable({Compass=Compass,Logres=Logres,UPDATE_INTERVAL=0.05,WAYPOINT_UPDATE_INTERVAL=0.15},{__index=_G})
Compass.motionDriver={SetScript=function(self,key,value)assert(key=='OnUpdate');self.update=value end}
Compass.onUpdateHandler=function(_,elapsed)Compass:OnUpdate(elapsed)end
for _,name in ipairs({'RefreshHeading','RefreshWaypointBearing','RefreshCorpseBearing','RefreshAvailableQuestPOIs','ClearWaypointPresentation','ClearPresentation'}) do Compass[name]=function()end end
assert(load(section('function Compass:SetUpdateActive','function Compass:SetWaypointMarkerShown'),'driver','t',env))()
assert(load(section('function Compass:ReconcilePolicy','function Compass:GetDebugStatus'),'policy','t',env))()
Compass:ReconcilePolicy('instance-entry');assert(Compass.policyEligible and Compass.motionDriver.update)
Compass.motionDriver:update(0.16);assert(pulses==1)
state.context='world';Compass:ReconcilePolicy('exit');assert(Compass.policyEligible and Compass.motionDriver.update)
prefs.immersionEnabled=false;Compass:ReconcilePolicy('off');assert(not Compass.policyEligible and not Compass.motionDriver.update)
prefs.immersionEnabled=true;state.context='unknown';Compass:ReconcilePolicy('unverified');assert(not Compass.motionDriver.update)
print('P0610 hidden compass driver and instance focus cadence PASS')
