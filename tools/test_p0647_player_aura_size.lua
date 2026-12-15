-- Actual-source sizing/stock lease fixture. No native payload or client proof.
local repo=assert(arg[1]);local mods={};local mode,locked,immersion=true,false,true
local secret=setmetatable({}, {__eq=function()error('secret comparison')end,__index=function()error('secret read')end})
local parent={width=1920,height=1080}
function parent:GetLeft()return 0 end;function parent:GetTop()return self.height end
function parent:GetWidth()return self.width end;function parent:GetHeight()return self.height end
function parent:GetEffectiveScale()return .8 end
local writes=0
local function frame(w,h,p)
 local f={width=w or 100,height=h or 20,scale=1,parent=p or parent}
 function f:SetSize(w,h)self.width,self.height=w,h end
 function f:EnableMouse()end;function f:ClearAllPoints()assert(not locked)end;function f:SetPoint()assert(not locked)end
 function f:RegisterEvent()end;function f:SetScript()end
 function f:IsForbidden()return self.forbid or false end;function f:IsProtected()return self.protect or false end
 function f:GetScale()assert(not locked);return self.scale end
 function f:GetParent()assert(not locked);return self.parent end
 function f:GetWidth()assert(not locked);return self.width end;function f:GetHeight()assert(not locked);return self.height end
 function f:GetEffectiveScale()assert(not locked);return self.scale*self.parent:GetEffectiveScale() end
 function f:SetScale(v)assert(not locked and not self.forbid and not self.protect);self.scale=v;writes=writes+1;if self.fail then self.fail=false;error('setter refused after write')end end
 return f
end
local L={PanelConfigs={quest={placement={point='TOP',relativePoint='TOP',x=0,y=0}}},Theme={action={buttonSize=42,buttonGap=5,artOverscan=2},playerHelpfulAuras={iconSize=36,gap=7,frameOverscan=2},nativeHarmfulAuras={iconSize=25}}}
function L:GetModule(n)return mods[n]end;function L:GetPreference(k)assert(k=='immersionEnabled');return immersion end
local env=setmetatable({UIParent=parent,CreateFrame=function()return frame()end,issecretvalue=function(v)return rawequal(v,secret)end,InCombatLockdown=function()return locked end,InputUtil={IsGamepadUIEnabled=function()return mode end}},{__index=_G});env._G=env
local function loadSource(p)assert(loadfile(repo..'/'..p,'t',env))(nil,L)end
loadSource('Logres/Integration/Layout.lua');loadSource('Logres/HUD/NativeDebuffs.lua')
local layout,N=L.Layout,L.NativeDebuffs
local buff,mirror,ordinary,harmful,target,world=frame(165,36),frame(165,423),frame(109,277),frame(109,277),frame(),frame()
local stock=frame();stock.auraFrames={frame(30,30,stock),frame(30,30,stock)}
local state={frames={player=harmful,target=target},stockPlacement={root=stock}}
mods.PlayerHelpfulAuras={root=buff,nativeHelpfulFrame=mirror};mods.StatusAuras={lanes={player={root=ordinary}},nativeDebuffs=state};env.DebuffFrame=stock
mods.HUD={worldEnemyLiveFrame=world}
local targetSize=45.885;local fit=true
L.ControllerHUDVisual={Plan=function()
 assert(not locked)
 if not fit then return nil end
 local out={};for _,k in ipairs({'primary','secondary','utility','bar4','bar5','pet'})do out[#out+1]={key=k,size=targetSize,y=920,h=100} end;return out
end}
local function eq(a,b)assert(math.abs(a-b)<1e-6,tostring(a)..' ~= '..tostring(b))end
assert(layout.SetControllerResourceLane(true));eq(buff.scale*36,targetSize);eq(mirror.scale*36,targetSize);eq(ordinary.scale*25,targetSize);eq(harmful.scale*25,targetSize);eq(stock.scale*30,targetSize);eq(target.scale,1);eq(world.scale,1.25)
eq(layout.GetControllerScaleStatus().auraTileSize,targetSize);assert(state.controllerStockScaleReason=='stock-size-requested')
local before=writes;assert(layout.ReconcileControllerScale());assert(writes==before)
-- P0645 containment: mode change while locked must not read geometry or write.
locked=true;mode=false;assert(not layout.ReconcileControllerScale());assert(writes==before);locked=false
assert(layout.SetControllerResourceLane(false));for _,f in ipairs({buff,mirror,ordinary,harmful,stock,world})do eq(f.scale,1)end
-- Mirror group rollback and one ordinary retry.
mode=true;mirror.fail=true;assert(layout.SetControllerResourceLane(true));eq(buff.scale,1);eq(mirror.scale,1);assert(layout.GetControllerScaleStatus().refused>0)
assert(layout.ReconcileControllerScale());eq(buff.scale*36,targetSize);eq(mirror.scale*36,targetSize)
-- Refused plan restores both lanes to native baseline without losing native input.
fit=false;assert(layout.ReconcileControllerScale());for _,f in ipairs({buff,mirror,ordinary,harmful,stock})do eq(f.scale,1)end;assert(layout.GetControllerScaleStatus().auraTileSize==0);fit=true
-- Inadequate width is a refusal, not clipping. Unsupported geometry must not mutate stock.
parent.width=800;assert(layout.ReconcileControllerScale());eq(buff.scale,1);eq(stock.scale,1);parent.width=1920
-- Protected or secret stock slot refuses native sizing. Owned mirrors still match.
stock.auraFrames[2].protect=true;assert(not layout.ReconcileControllerScale());eq(stock.scale,1);eq(ordinary.scale*25,targetSize);stock.auraFrames[2].protect=false
stock.auraFrames[2].width=secret;assert(not layout.ReconcileControllerScale());eq(stock.scale,1);stock.auraFrames[2].width=31;stock.auraFrames[2].height=31;assert(not layout.ReconcileControllerScale());eq(stock.scale,1);stock.auraFrames[2].width=30;stock.auraFrames[2].height=30
stock.fail=true;assert(not layout.ReconcileControllerScale());eq(stock.scale,1);assert(not state.controllerStockScale)
assert(layout.ReconcileControllerScale());eq(stock.scale*30,targetSize)
-- Stock root replacement restores old lease, admits only explicitly placed root.
local other=frame();other.auraFrames={frame(25,25,other)};env.DebuffFrame=other
assert(not layout.ReconcileControllerScale());eq(stock.scale,1);eq(other.scale,1)
state.stockPlacement={root=other};assert(layout.ReconcileControllerScale());eq(other.scale*25,targetSize)
other.scale=1.12;assert(not layout.ReconcileControllerScale());eq(other.scale,1.12);assert(not layout.ReconcileControllerScale());eq(other.scale,1.12)
mode=false;assert(layout.SetControllerResourceLane(false));eq(other.scale,1.12)
mode=true;env.DebuffFrame=nil;state.stockPlacement=nil;assert(layout.SetControllerResourceLane(true));eq(harmful.scale*25,targetSize)
-- Force keyboard restores owned roots even when controller still present.
assert(layout.SetControllerScaleSuspended(true));for _,f in ipairs({buff,mirror,ordinary,harmful})do eq(f.scale,1)end
print('P0647 actual-source player aura size parity, stock qualification/rollback/external/owner restore, combat deferral PASS')
