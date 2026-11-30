-- Actual source with ordinary structural button handles; no client proof.
local combat, forbidden, protected = false, false, false
local secret = setmetatable({}, {__eq=function()error('secret comparison')end})
issecretvalue=function(v) return rawequal(v,secret) end
InCombatLockdown=function() return combat end
STANDARD_TEXT_FONT='logres-font'
local function region(parent, kind)
    local r={parent=parent,kind=kind,file='native-font',size=11,flags='THICKOUTLINE',writes=0}
    function r:GetParent()return self.parent end
    function r:GetObjectType()return self.kind end
    function r:IsForbidden()return self.forbidden or false end
    function r:GetFont()if self.secretFont then return secret,11,'' end;return self.file,self.size,self.flags end
    function r:SetFont(f,s,flags)self.writes=self.writes+1;if self.fail and f==STANDARD_TEXT_FONT then return false end;if self.failRestore and f=='native-font' then return false end;self.file,self.size,self.flags=f,s,flags;return true end
    function r:Hide()self.shown=false end
    function r:Show()self.shown=true end
    function r:ClearAllPoints()end
    function r:SetPoint(...)end
    function r:SetTexture(asset)self.asset=asset end
    return r
end
local function button()
    local b={created=0}
    function b:IsProtected()return self.protected or false end
    function b:IsForbidden()return self.forbidden or false end
    function b:CreateTexture()self.created=self.created+1;self.trim=region(self,'Texture');return self.trim end
    b.Icon=region(b,'Texture');b.DebuffBorder=region(b,'Texture');b.Duration=region(b,'FontString');b.Count=region(b,'FontString')
    b.DebuffBorder.shown=true;b.Duration.shown=true;b.Count.shown=false
    return b
end
local a,b,c,d,e,f=button(),button(),button(),button(),button(),button()
b.isAuraAnchor=true;c.protected=true;d.Count.secretFont=true;e.Count.fail=true;f.Count.parent={}
local root={auraFrames={a,b,c,d,e,f,secret}}
function root:IsProtected()return protected end
function root:IsForbidden()return forbidden end
DebuffFrame=root
local logres={Theme={statusAura={assets={frame='approved-frame'}}}}
assert(loadfile('Logres/HUD/NativeDebuffs.lua'))('Logres',logres)
local N=logres.NativeDebuffs;local state={}
local function run(active,reason)N.ReconcileStockPlayerStyle(state,active,reason)end
run(true,'PLAYER_ENTERING_WORLD')
assert(state.stockStyleCount==1 and state.stockStyleReason=='stock-style-requested')
assert(a.trim.shown and a.trim.asset=='approved-frame' and a.created==1)
assert(a.Duration.file=='logres-font' and a.Count.size==8 and a.Duration.flags=='OUTLINE')
assert(a.DebuffBorder.shown and a.Duration.shown and not a.Count.shown)
assert(b.created==0 and c.created==0 and d.created==0 and f.created==0)
assert(e.created==1 and not e.trim.shown and e.Duration.file=='native-font' and e.Count.file=='native-font')
local writes=a.Duration.writes
run(true,'UNIT_AURA');assert(a.Duration.writes==writes)
run(true,'PLAYER_REGEN_ENABLED');assert(a.created==1 and a.Duration.writes==writes)
combat=true;run(false,'preference');assert(a.trim.shown and a.Duration.file=='logres-font')
combat=false;protected=true;run(false,'PLAYER_REGEN_ENABLED');assert(state.stockStylePending and a.trim.shown)
protected=false;run(false,'PLAYER_REGEN_ENABLED');assert(not state.stockStylePending and not a.trim.shown and a.Duration.file=='native-font' and a.Duration.size==11 and a.Duration.flags=='THICKOUTLINE')
run(true,'preference');assert(a.created==1 and a.trim.shown)
a.Count.failRestore=true;run(false,'preference');assert(state.stockStylePending and not a.trim.shown and a.Duration.file=='native-font')
a.Count.failRestore=false;run(true,'PLAYER_REGEN_ENABLED');assert(not state.stockStylePending and a.created==1 and a.trim.shown and a.Count.file=='logres-font')
-- Root replacement restores old presentation without changing native visibility.
local other=button();local new={auraFrames={other}};new.IsProtected=root.IsProtected;new.IsForbidden=root.IsForbidden;DebuffFrame=new
run(true,'PLAYER_ENTERING_WORLD');assert(not a.trim.shown and a.Count.file=='native-font' and other.trim.shown and state.stockStyleCount==1)
run(false,'preference');assert(not other.trim.shown and other.Duration.file=='native-font')
-- Missing methods / inaccessible slot table fail open, no guessed frame names.
DebuffFrame={};run(true,'PLAYER_ENTERING_WORLD');assert(state.stockStyleCount==0 and state.stockStyleReason=='stock-style-owner-unavailable')
DebuffFrame=root;root.auraFrames=secret;run(true,'PLAYER_ENTERING_WORLD');assert(state.stockStyleReason=='stock-style-slots-unavailable')
print('P0519 actual-source stock debuff style PASS')
