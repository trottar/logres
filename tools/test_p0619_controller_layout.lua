-- Actual Layout/Context source, no native protected action calls or visual proof.
local root=assert(arg[1]);local mods={};local locked,mode,core=false,true,true
local secret=setmetatable({}, {__index=function()error('secret inspected')end,__tostring=function()error('secret formatted')end,__eq=function()error('secret compared')end})
local parent={width=1536,height=960}
function parent:GetLeft()return 0 end;function parent:GetTop()return self.height end
function parent:GetWidth()return self.width end;function parent:GetHeight()return self.height end
local writes,layoutEvents=0,{}
local failure
local function frame()
 local f={points={}}
 function f:SetSize()end;function f:EnableMouse()end
 function f:ClearAllPoints()assert(not locked,'combat anchor mutation');self.points={};writes=writes+1 end
 function f:SetPoint(...)assert(not locked,'combat anchor mutation');self.points={...};writes=writes+1;if failure==self then failure=nil;error('owned mutation refused')end end
 function f:RegisterEvent(e)end;function f:SetScript(e,fn)if e=='OnEvent' then layoutEvents[#layoutEvents+1]=fn end end
 return f
end
local L={PanelConfigs={quest={placement={point='TOP',relativePoint='TOP',x=0,y=0}}},Theme={action={buttonSize=42,buttonGap=5}},controllerKeyboardYielded=true}
function L:RegisterModule(n,m)mods[n]=m;return m end
function L:GetModule(n)return mods[n] end
local env=setmetatable({UIParent=parent,issecretvalue=function(v)return rawequal(v,secret)end,CreateFrame=frame,InCombatLockdown=function()return locked end,GetBuildInfo=function()return '1.60.1','71346' end,
 InputUtil={IsGamepadUIEnabled=function()return mode end},Enum={BindingContext={GamepadModeInGameCore=9}},C_KeyBindings={IsBindingContextActive=function(i)assert(i==9);return core end},TargetFrame={},TargetFrame_OpenMenu=function()error('native menu executed by Logres')end,
 GamepadMainActionBarFrame={PageUnit={TopCenteredAnchor={Bar={Right={ActionButton2={}}}}}}}, {__index=_G});env._G=env
local function loadSource(p)assert(loadfile(root..'/'..p,'t',env))(nil,L)end
loadSource('Logres/Integration/Layout.lua');loadSource('Logres/Actions/Context.lua')
local layout,ctx=L.Layout,mods.ActionContext
local a=layout.GetAnchor('playerReaction');local other=layout.GetAnchor('contextXP')
local buff=layout.GetAnchor('passiveStatus')
local function buffAt(n)
 assert(math.abs(buff.points[4]-.836*parent.width)<1e-6,'buff horizontal anchor changed')
 assert(math.abs(buff.points[5]+n*parent.height)<1e-6,'buff lane mismatch')
end
local function y(n,h)assert(math.abs(a.points[5]+n*(h or parent.height))<1e-6,'resource lane mismatch')end
assert(layout.GetH2PlacementStatus().active);y(.9);buffAt(.78);local xp=other.points
local hud,menu=frame(),frame();assert(layout.Bind(hud,'playerReaction'));assert(layout.Bind(menu,'playerReaction'));assert(hud.points[2]==a and menu.points[2]==a)
assert(layout.SetControllerResourceLane(true));y(.973);buffAt(.65);assert(other.points==xp,'unrelated anchor moved')
local count=writes;assert(layout.SetControllerResourceLane(true));assert(writes==count)
locked=true;assert(not layout.SetControllerResourceLane(false));assert(writes==count);locked=false
parent.width,parent.height=1917,1198;layoutEvents[1]();y(.973);buffAt(.65);assert(layout.GetControllerResourceStatus()=='controller-bottom-lane')
assert(layout.SetControllerResourceLane(false));y(.9);buffAt(.78)
failure=a;assert(not layout.SetControllerResourceLane(true));y(.9);assert(layout.GetControllerResourceStatus()=='resource-move-refused-restored')
assert(layout.SetControllerResourceLane(true));y(.973);buffAt(.65);assert(layout.SetControllerResourceLane(false));y(.9);buffAt(.78)
-- Failure after the first anchor was written must roll both back.
failure=buff;assert(not layout.SetControllerResourceLane(true));y(.9);buffAt(.78)
assert(layout.GetControllerResourceStatus()=='resource-move-refused-restored')
assert(layout.SetControllerResourceLane(true));y(.973);buffAt(.65)
failure=buff;assert(not layout.SetControllerResourceLane(false));y(.973);buffAt(.65)
assert(layout.SetControllerResourceLane(false));y(.9);buffAt(.78)
-- Legend anchor lease refuses unknown/protected/custom roots before writes.
local reads,nativeWrites=0,0;local protect,forbid,bad,failSet,failClear=false,false,false,false,false
local function legend()
 local f={anchor={'TOPLEFT',parent,'TOPLEFT',5,-5}}
 function f:IsForbidden()return forbid end;function f:IsProtected()assert(not forbid);return protect end
 function f:GetObjectType()assert(not protect and not forbid);return 'Frame' end
 function f:GetParent()return parent end
 function f:GetNumPoints()assert(not locked and not protect and not forbid);reads=reads+1;return self.anchor and 1 or 0 end
 function f:GetPoint(i)assert(not locked and not protect and not forbid and i==1);reads=reads+1;if bad then return 'TOPLEFT',parent,'TOPLEFT',secret,-5 end;return table.unpack(self.anchor)end
 function f:ClearAllPoints()assert(not locked and not protect and not forbid);nativeWrites=nativeWrites+1;self.anchor=nil;if failClear then failClear=false;error('clear refused')end end
 function f:SetPoint(...)assert(not locked and not protect and not forbid);nativeWrites=nativeWrites+1;self.anchor={...};if failSet then failSet=false;error('set refused')end end
 return f
end
local f=legend();env.GamepadPersistentInputLegend=f
local function acquire()ctx:ReconcileControllerLegend(true)end
local function release()ctx:ReconcileControllerLegend(false)end
locked=true;acquire();assert(reads==0 and nativeWrites==0);locked=false
protect=true;acquire();assert(reads==0 and nativeWrites==0);release();protect=false
forbid=true;acquire();assert(reads==0 and nativeWrites==0);release();forbid=false
bad=true;acquire();assert(nativeWrites==0);release();bad=false
f.anchor[5]=-15;acquire();assert(nativeWrites==0 and ctx.controllerLegendReason=='legend-custom-anchor');release();f.anchor[5]=-5
local oldw=parent.width;parent.width=1000;acquire();assert(nativeWrites==0 and ctx.controllerLegendReason=='legend-viewport-unverified');release();parent.width=oldw
failSet=true;acquire();assert(f.anchor[5]==-5 and not ctx.controllerLegendToken and ctx.controllerLegendReason=='legend-move-refused-restored');release()
failClear=true;acquire();assert(f.anchor[5]==-5 and not ctx.controllerLegendToken);release()
acquire();assert(f.anchor[5]==-230 and ctx.controllerLegendToken and ctx.controllerLegendReason=='legend-position-requested');count=nativeWrites;local sample=reads;acquire();assert(nativeWrites==count and reads==sample)
locked=true;release();assert(nativeWrites==count and ctx.controllerLegendToken);locked=false
release();assert(f.anchor[5]==-5 and not ctx.controllerLegendToken)
acquire();f.anchor[5]=-222;count=nativeWrites;release();assert(nativeWrites==count and f.anchor[5]==-222 and ctx.controllerLegendReason=='legend-external-anchor');f.anchor[5]=-5
acquire();protect=true;release();assert(ctx.controllerLegendToken and ctx.controllerLegendReason=='legend-restore-refused');protect=false;release();assert(f.anchor[5]==-5)
acquire();local f2=legend();env.GamepadPersistentInputLegend=f2;acquire();assert(f.anchor[5]==-5 and f2.anchor[5]==-230);release();assert(f2.anchor[5]==-5)
-- Only source-approved ordinary native owner + chart + exact slot reference.
assert(not L:ControllerChartTargetMenuReady());L.MinimapLiveActive=true;assert(L:ControllerChartTargetMenuReady())
core=false;assert(not L:ControllerChartTargetMenuReady());core=true
mode=false;assert(not L:ControllerChartTargetMenuReady());mode=true
locked=true;assert(not L:ControllerChartTargetMenuReady());locked=false
L.controllerKeyboardYielded=false;assert(not L:ControllerChartTargetMenuReady());L.controllerKeyboardYielded=true
local right=env.GamepadMainActionBarFrame.PageUnit.TopCenteredAnchor.Bar.Right
right.ActionButton2=secret;assert(not L:ControllerChartTargetMenuReady());right.ActionButton2={}
env.GetBuildInfo=function()return '1.60.1','71347'end;assert(not L:ControllerChartTargetMenuReady());count=nativeWrites;acquire();assert(nativeWrites==count)
env.GetBuildInfo=function()return '1.60.1','71346'end
ctx:ReconcileControllerPresentation(true);y(.973);buffAt(.65);assert(f2.anchor[5]==-230)
ctx:ReconcileControllerPresentation(false);y(.9);buffAt(.78);assert(f2.anchor[5]==-5)
print('P0619 actual-source resource shared anchor, viewport reflow, rollback, legend ordinary capability/rollback/restore/external anchor, native chart menu gate PASS')
