-- Actual-source owned roots, grouped mutation and restore. Native frames untouched.
local root=assert(arg[1]);local mods={};local mode,locked,immersion=true,false,true
local secret={};local parent={width=1600,height=1200}
function parent:GetLeft() return 0 end;function parent:GetTop() return self.height end
function parent:GetWidth() return self.width end;function parent:GetHeight() return self.height end
local writes=0
local function frame(w,h,s)
 local f={width=w or 100,height=h or 20,scale=s or 1}
 function f:SetSize(w,h)self.width,self.height=w,h end
 function f:EnableMouse()end;function f:ClearAllPoints()end;function f:SetPoint()end
 function f:RegisterEvent()end;function f:SetScript()end
 function f:IsForbidden()return self.forbid or false end
 function f:GetScale()return self.scale end
 function f:GetWidth()return self.width end;function f:GetHeight()return self.height end
 function f:SetScale(v)assert(not locked);self.scale=v;writes=writes+1;if self.fail then self.fail=false;error('setter failure after write')end end
 return f
end
local L={PanelConfigs={quest={placement={point='TOP',relativePoint='TOP',x=0,y=0}}},Theme={action={buttonSize=42,buttonGap=5}}}
function L:GetModule(n)return mods[n]end;function L:GetPreference(k)assert(k=='immersionEnabled');return immersion end
local env=setmetatable({UIParent=parent,CreateFrame=function()return frame()end,issecretvalue=function(v)return rawequal(v,secret)end,InCombatLockdown=function()return locked end,InputUtil={IsGamepadUIEnabled=function()return mode end}},{__index=_G});env._G=env
local hud={resourceBar=frame(250,12),playerPvPBadge=frame(),playerCastCue=frame(),targetFrame=frame(),targetPvPBadge=frame(),worldEnemyLiveFrame=frame(),worldEnemySecondaryPool={{frame=frame(100,20,.5)}}}
hud.allyAnchor=frame(190,118);hud.petLane=frame(190,118)
local player={interaction=frame(250,12)};local dialogue={root=frame(600,500),offerActionRoot=frame(600,500)}
mods.HUD=hud;mods.PlayerFrameReplacement=player;mods.QuestDialogue=dialogue
local compass=frame(500,30,.9);env.LogresCompassFrame=compass;local untouched=frame();env.GamepadMainActionBarFrame=untouched
assert(loadfile(root..'/Logres/Integration/Layout.lua','t',env))(nil,L)
local layout=L.Layout;local function equal(a,b)assert(math.abs(a-b)<1e-8,tostring(a)..' != '..tostring(b))end
assert(layout.ReconcileControllerScale());equal(layout.GetControllerScaleFactor(),1.25)
for _,f in ipairs({hud.resourceBar,player.interaction,hud.playerPvPBadge,hud.playerCastCue,dialogue.root,dialogue.offerActionRoot})do equal(f.scale,1.25)end
equal(compass.scale,1.125);equal(hud.worldEnemySecondaryPool[1].frame.scale,.625);equal(untouched.scale,1)
equal(hud.allyAnchor.scale,1.25);equal(hud.petLane.scale,1.25)
local count=writes;assert(layout.ReconcileControllerScale());assert(writes==count)
locked=true;mode=false;assert(not layout.ReconcileControllerScale());assert(writes==count);locked=false
assert(layout.ReconcileControllerScale());equal(compass.scale,.9);equal(hud.resourceBar.scale,1);equal(hud.worldEnemySecondaryPool[1].frame.scale,.5)
equal(hud.allyAnchor.scale,1);equal(hud.petLane.scale,1)
mode=true;hud.petLane.fail=true;assert(not layout.ReconcileControllerScale());equal(hud.allyAnchor.scale,1);equal(hud.petLane.scale,1)
mode=false;assert(layout.ReconcileControllerScale())
mode=true;player.interaction.fail=true;assert(not layout.ReconcileControllerScale());equal(hud.resourceBar.scale,1);equal(player.interaction.scale,1)
assert(layout.ReconcileControllerScale());equal(player.interaction.scale,1.25)
player.interaction.forbid=true;mode=false;assert(not layout.ReconcileControllerScale());equal(player.interaction.scale,1.25);player.interaction.forbid=false
assert(layout.ReconcileControllerScale());equal(player.interaction.scale,1)
mode=true;compass.width=secret;assert(not layout.ReconcileControllerScale());equal(compass.scale,.9);compass.width=500
local trainer=frame();local trainer2=frame();assert(layout.SetControllerTrainerRoot(trainer));equal(trainer.scale,1.25)
assert(layout.SetControllerTrainerRoot(trainer2));equal(trainer.scale,1);equal(trainer2.scale,1.25)
parent.width=1155;assert(layout.ReconcileControllerScale());equal(layout.GetControllerScaleFactor(),1.05);equal(compass.scale,.9*1.05)
assert(layout.SetControllerScaleSuspended(true));equal(compass.scale,.9);assert(layout.ReconcileControllerScale());equal(trainer2.scale,1)
assert(layout.SetControllerScaleSuspended(false));equal(compass.scale,.9*1.05);immersion=false;assert(layout.ReconcileControllerScale());equal(compass.scale,.9)
assert(layout.GetControllerScaleStatus().scaled==0)
print('P0620 actual-source owned scale, group rollback, native exclusion, viewport and restoration PASS')
