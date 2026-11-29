-- P0515 actual-source fixture; models anchor APIs, not client visibility.
local combat, protected, forbidden, failMove = false, false, false, false
local secret = setmetatable({}, {__eq=function()error('secret comparison')end})
issecretvalue = function(v) return rawequal(v, secret) end
InCombatLockdown = function() return combat end
UIParent = {}
local lane, external = {}, {}
local original = {"TOPRIGHT", UIParent, "TOPRIGHT", -260, -95}
local owned = {"BOTTOM", lane, "CENTER", 0, 0}
local root = {points={original}, writes=0, reads=0}
function root:IsProtected() return protected end
function root:IsForbidden() return forbidden end
function root:GetNumPoints() self.reads=self.reads+1; return #self.points end
function root:GetPoint(i) self.reads=self.reads+1; return table.unpack(self.points[i],1,5) end
function root:ClearAllPoints() self.writes=self.writes+1; self.points={} end
function root:SetPoint(...)
    self.writes=self.writes+1
    local p={...}
    if failMove and p[2]==lane then error('fixture move refusal') end
    self.points[#self.points+1]=p
end
DebuffFrame=root
local logres={Layout={GetAnchor=function(k)assert(k=='playerHarmful');return lane end},GetPreferences=function()return {screenSpaceEnemyFrameEnabled=false}end}
assert(loadfile('Logres/HUD/NativeDebuffs.lua'))('Logres',logres)
local N=logres.NativeDebuffs
local function newState(p)
    root.points={p or original}; root.writes=0; root.reads=0
    local f={SetEnabled=function(s,v)s.enabled=v end,SetShown=function(s,v)s.shown=v end,UpdateAllAuras=function()end}
    return {frames={player=f},active=false}
end
local function same(p,q) for i=1,5 do assert(p[i]==q[i],i) end end
local function initial(p)
    local s=newState(p)
    assert(N.SetActive(s,true,'PLAYER_ENTERING_WORLD'))
    same(root.points[1],owned)
    assert(s.stockPlacementReason=='stock-player-lane-requested' and not s.frames.player.shown)
    return s
end
local s=initial()
local w=root.writes
N.ReconcileStockPlayerHarmful(s,'PLAYER_REGEN_ENABLED')
assert(root.writes==w and s.stockPlacementReason=='stock-player-lane-retained')
root.points={original}
N.ReconcileStockPlayerHarmful(s,'UNIT_AURA')
assert(root.writes==w)
combat=true
local reads=root.reads
N.ReconcileStockPlayerHarmful(s,'ADDON_RESTRICTION_STATE_CHANGED')
assert(root.reads==reads and root.writes==w)
combat=false
assert(N.SetActive(s,true,'PLAYER_REGEN_ENABLED'))
same(root.points[1],owned)
assert(s.stockPlacementRecoveries==1 and s.stockPlacementLastEvent=='PLAYER_REGEN_ENABLED')
root.points={original}
N.ReconcileStockPlayerHarmful(s,'ADDON_RESTRICTION_STATE_CHANGED')
assert(s.stockPlacementRecoveries==2 and s.stockPlacementReason=='stock-player-lane-recovery-requested')
assert(N.SetActive(s,false,false)); same(root.points[1],original)
assert(not s.stockPlacement and not s.frames.player.shown)
-- A different anchor or offset is not the captured native layout.
s=initial(); root.points={{'TOPRIGHT',UIParent,'TOPRIGHT',-100,-95}}; w=root.writes
N.ReconcileStockPlayerHarmful(s,'PLAYER_ENTERING_WORLD')
assert(root.writes==w and not s.stockPlacement and s.stockPlacementReason=='stock-placement-external-anchor')
N.SetActive(s,false,false); assert(root.writes==w)
-- Protected, forbidden and secret points do not lead to mutation.
s=initial(); root.points={original}; w=root.writes; reads=root.reads; protected=true
N.ReconcileStockPlayerHarmful(s,'PLAYER_REGEN_ENABLED'); assert(root.writes==w and root.reads==reads)
protected=false; forbidden=true
N.ReconcileStockPlayerHarmful(s,'PLAYER_REGEN_ENABLED'); assert(root.writes==w and root.reads==reads)
forbidden=false; root.points={{'TOPRIGHT',UIParent,'TOPRIGHT',secret,-95}}
N.ReconcileStockPlayerHarmful(s,'PLAYER_REGEN_ENABLED'); assert(root.writes==w)
root.points={original}; failMove=true
N.ReconcileStockPlayerHarmful(s,'PLAYER_REGEN_ENABLED'); same(root.points[1],original)
assert(not s.stockPlacement and s.stockPlacementReason=='stock-recovery-refused')
failMove=false
-- A captured secret restoration token cannot qualify a recovery.
s=initial({'TOPRIGHT',UIParent,'TOPRIGHT',secret,-95}); root.points={original}; w=root.writes
N.ReconcileStockPlayerHarmful(s,'PLAYER_REGEN_ENABLED'); assert(root.writes==w and s.stockPlacementReason=='stock-placement-original-unknown')
-- A replaced root is never mutated by the recovery path.
s=initial(); DebuffFrame=external; w=root.writes
N.ReconcileStockPlayerHarmful(s,'PLAYER_REGEN_ENABLED'); assert(root.writes==w and s.stockPlacementReason=='stock-placement-owner-changed')
DebuffFrame=root
-- Deferred OFF cannot replace the original restore token on a later ON.
s=initial(); protected=true; w=root.writes
assert(N.SetActive(s,false,false)); assert(s.stockPlacement and s.stockPlacementAttempted and root.writes==w)
protected=false
assert(N.SetActive(s,true,'preference')); assert(root.writes==w and s.stockPlacement.points[1][2]==UIParent)
assert(N.SetActive(s,false,false)); same(root.points[1],original)
-- OFF with a different global owner never touches the obsolete root.
s=initial(); DebuffFrame=external; w=root.writes
assert(N.SetActive(s,false,false)); assert(root.writes==w and not s.stockPlacement)
DebuffFrame=root
print('P0515 actual-source stock debuff anchor recovery PASS')
