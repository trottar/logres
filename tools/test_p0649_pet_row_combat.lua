-- Actual-source pet row visibility/interaction lifecycle, not client proof.
local root=assert(arg[1])
local function read(p)local f=assert(io.open(root..'/'..p));local s=f:read('*a');f:close();return s end
local function slice(s,a,b)local i=assert(s:find(a,1,true));local j=assert(s:find(b,i+#a,1,true));return s:sub(i,j-1) end
local H=read('Logres/HUD/HUD.lua');local N=read('Logres/Immersion/NativeSurfaceReplacement.lua')
local secret=setmetatable({},{__tostring=function() error('secret formatted') end,__index=function() error('secret inspected') end})
local locked,immersion,exists,actualExists,failValue,failDriver,failCreate,failStock=false,true,true,true,false,false,false,false
local writes,registrations,creates,notifies,updates=0,0,0,0,0
local order={}
local function frame()
 local f={shown=false,attrs={}}
 function f:Show() assert(not locked or not self.secure,'protected show');writes=writes+1;self.shown=true end
 function f:Hide() assert(not locked or not self.secure,'protected hide');writes=writes+1;self.shown=false end
 function f:IsShown()return self.shown end
 function f:SetAllPoints(parent)assert(not locked and parent==self.parent)end
 function f:SetFrameStrata()assert(not locked)end
 function f:RegisterForClicks(v)assert(not locked and v=='AnyUp')end
 function f:SetAttribute(k,v)assert(not locked);if failCreate and k=='*type2' then error('setup refusal') end;self.attrs[k]=v end
 function f:EnableMouse(v)assert(not locked);self.mouse=v end
 return f
end
local function newRow()
 local r={frame=frame()}
 r.nameText={SetText=function(_,v)if rawequal(v,secret) and failValue then error('consumer refusal') end;r.name=v end}
 r.healthBar={status={SetValue=function(_,v)r.health=v;updates=updates+1 end}}
 r.healthText={SetFormattedText=function(_,fmt,v)assert(fmt=='%.0f%%' and rawequal(v,secret));r.text=v end,SetText=function(_,v)r.text=v end}
 return r
end
local row=newRow();local HUD={root=frame(),allyRowsByUnit={pet=row},petLaneReady=true,petRowWanted=true}
HUD.root.shown=true;function HUD:IsEnabled()return true end
local Native={snapshots={},manual={}};function Native:IsEnabled()return true end
local trial={barDriver=false,unitDriver=false}
function trial:IsEnabled()return true end
function trial:Reconcile(reason)assert(reason=='pet-unit-interaction-ready' and Native.petInteraction and row.petVisibilityMode=='pet-exists');notifies=notifies+1 end
function trial:Release(reason)assert(not locked and reason=='pet-row-withdrawal');order[#order+1]='stock';if failStock then return false end;self.barDriver=false;self.unitDriver=false;return true end
local L={};function L:GetModule(name)return assert(({HUD=HUD,NativeSurfaceReplacement=Native,PetBarVisibilityTrial=trial})[name])end
function L:GetPreference(key)assert(key=='immersionEnabled');return immersion end
local lastButton
local function driver(f,kind,condition)
 assert(locked==false and f==row.frame and kind=='visibility');registrations=registrations+1
 f.secure=true;order[#order+1]=condition
 if failDriver then return false end
 f.condition=condition;f.shown=condition=='[@pet,exists] show; hide' and actualExists or false
end
local env=setmetatable({Logres=L,HUD=HUD,Native=Native,issecretvalue=function(v)return rawequal(v,secret)end,
 UnitExists=function(unit)assert(unit=='pet');return exists end,UnitName=function(unit)assert(unit=='pet');return secret end,
 UnitHealthPercent=function(unit)assert(unit=='pet');return secret end,InCombatLockdown=function()return locked end,
 RegisterStateDriver=driver,CreateFrame=function(kind,name,parent,template)
  assert(locked==false and kind=='Button' and name=='LogresSecurePetUnitInteraction' and parent==row.frame and template=='SecureUnitButtonTemplate');creates=creates+1
  lastButton=frame();lastButton.secure=true;lastButton.parent=parent;return lastButton
 end},{__index=_G});env._G=env
assert(load(slice(H,'local function petVisibilityUnlocked()','-- Read only the size of the owned resource artwork.'),'HUD pet source','t',env))()
assert(load(slice(N,'local function secureReadiness','local function getStock')..slice(N,'function Native:PreparePetInteraction()','function Native:Ready(key)'),'native interaction source','t',env))()
-- Reconcile actual source, with unrelated native aura/stock owners stubbed.
function Native:Restore()end;function Native:RefreshNativeAuras()end;function Native:UpdateButtons()end
function Native:ManualOpen()return false end;function Native:Ready()return false end
assert(load('local ORDER={}\n'..slice(N,'local function secureReadiness','local function getStock')..slice(N,'function Native:Reconcile(reason)','function Native:Toggle(domain)'),'native reconcile source','t',env))()
assert(Native:PreparePetInteraction());assert(creates==1 and registrations==1 and notifies==1 and row.frame.shown)
assert(lastButton.attrs.unit=='pet' and lastButton.attrs['*type1']=='target' and lastButton.attrs['*type2']=='togglemenu' and lastButton.mouse)
assert(Native:PreparePetInteraction() and registrations==1 and creates==1)
local before=writes;local count=updates
locked=true
for i=1,4 do HUD:RefreshPetRow('UNIT_HEALTH') end
assert(writes==before and updates==count+4 and rawequal(row.health,secret))
assert(HUD:GetPetRowIncidentStatus().petRowVisibilityMode=='pet-exists')
exists=secret;HUD:RefreshPetRow('UNIT_PET');assert(row.name=='Pet' and row.text=='--%' and row.health==0 and writes==before)
exists=false;actualExists=false;row.frame.shown=false -- secure predicate, not Lua caller
HUD:RefreshPetRow('PET_UI_UPDATE');assert(not row.frame.shown and writes==before)
exists=true;actualExists=true;row.frame.shown=true -- secure predicate on summon
failValue=true;HUD:RefreshPetRow('UNIT_HEALTH');assert(row.frame.shown and row.name=='Pet' and row.text=='--%' and writes==before)
failValue=false;HUD:RefreshPetRow('UNIT_NAME_UPDATE');assert(rawequal(row.health,secret) and row.frame.shown and writes==before)
assert(not HUD:SetPetRowDriver(false) and registrations==1)
-- OFF during combat retains visible secure interaction until stock restoration.
trial.barDriver=true;trial.unitDriver=true;immersion=false;HUD:RequestPetRow(false);HUD.root.shown=false
assert(Native.pending and Native.petInteraction and row.frame.shown and registrations==1 and writes==before)
HUD:RefreshPetRow('UNIT_HEALTH');assert(rawequal(row.health,secret) and writes==before)
locked=false;Native:Reconcile('PLAYER_REGEN_ENABLED')
assert(order[#order-1]=='stock' and order[#order]=='hide' and not row.frame.shown and not Native.petInteraction and not trial.unitDriver)
immersion=true;HUD.root.shown=true;HUD:RequestPetRow(true)
assert(Native.petInteraction==lastButton and row.frame.shown and creates==1 and registrations==3 and notifies==2)
-- Stock release failure retains the safe visible owner. Once restored, a
-- refused hide cannot advertise readiness to a later stock suppression.
trial.unitDriver=true;failStock=true;immersion=false;HUD:RequestPetRow(false)
assert(Native.pending and Native.petInteraction and row.frame.shown and registrations==3)
failStock=false;failDriver=true;Native:Reconcile('PLAYER_REGEN_ENABLED')
assert(Native.pending and not Native.petInteraction and not trial.unitDriver and row.petDriverRefused)
failDriver=false;Native:Reconcile('UNIT_PET');assert(not Native.pending and not row.frame.shown and row.petVisibilityMode=='hidden')
immersion=true;HUD:RequestPetRow(true);assert(not Native.petInteraction and not row.frame.shown)
-- Missing/secret/failed capability cannot install or advertise mouse ownership.
local function reset()
 row=newRow();HUD.allyRowsByUnit.pet=row;HUD.petRowWanted=true;HUD.petLaneReady=true
 Native.petInteraction=nil;Native.petInteractionButton=nil;Native.petInteractionSetupFailed=nil
 locked=false;immersion=true;exists=true;actualExists=true;failDriver=false;failCreate=false;env.RegisterStateDriver=driver
end
reset();HUD.petLaneReady=false;local c=creates;assert(not Native:PreparePetInteraction() and creates==c and not row.secureVisibility)
reset();env.RegisterStateDriver=false;assert(not Native:PreparePetInteraction() and not row.secureVisibility and creates==c)
reset();locked=secret;assert(not HUD:SetPetRowDriver(true) and not row.secureVisibility)
reset();failDriver=true;assert(not Native:PreparePetInteraction() and row.secureVisibility and row.petDriverRefused and not Native.petInteraction and creates==c)
local d=registrations;before=writes;locked=true;HUD:RefreshPetRow('UNIT_HEALTH');assert(writes==before);locked=false;assert(not Native:PreparePetInteraction() and registrations==d)
reset();failCreate=true;assert(not Native:PreparePetInteraction() and Native.petInteractionSetupFailed and not lastButton.mouse and not lastButton.shown and not row.frame.shown and not Native.petInteraction)
assert(not Native:PreparePetInteraction() and creates==c+1)
print('P0649 actual-source secure row visibility, opaque updates, existence/consumer fallback, deferred stock-first OFF/ON, refusal and interaction reuse PASS')
