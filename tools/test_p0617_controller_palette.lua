-- Exercise the real P0617 palette functions, with no simulated protected action execution.
local root=assert(arg[1]);local mods={};local locked=false;local admittedBuild=arg[2] or "71309";local build=admittedBuild
local L={controllerKeyboardYielded=true}
function L:RegisterModule(name,module) mods[name]=module;return module end
local secret=setmetatable({}, {__index=function() error('secret inspected')end,__tostring=function()error('secret formatted')end})
local env=setmetatable({issecretvalue=function(v)return rawequal(v,secret)end,
    InCombatLockdown=function()return locked end,
    GetBuildInfo=function()return '1.60.1',build end}, {__index=_G});env._G=env
assert(loadfile(root..'/Logres/Actions/Context.lua','t',env))(nil,L)
local ctx=mods.ActionContext
local writes,reads=0,0;local log={};local fault,failRestore,failOnce
local function createOwner()
    local o={PageUnit={}};local records={}
    for _,anchor in ipairs({'TopCenteredAnchor','LeftCenteredAnchor','RightCenteredAnchor','BottomCenteredAnchor'}) do
        local bar={Left={},Right={}};o.PageUnit[anchor]={Bar=bar}
        for _,group in ipairs({'Left','Right'})do
            for i=1,4 do
                local b={};bar[group]['ActionButton'..i]=b
                if anchor=='TopCenteredAnchor' and group=='Right' then
                    setmetatable(b,{__index=function()error('reserved native control inspected')end})
                else
                    local specs={{'NormalTexture',group=='Left' and 'gamepad-actionbar-squareslot-border-normal' or 'gamepad-actionbar-circleslot-border-normal'},{'CircleShadow','gamepad-actionbar-circleslot-dropshadow'},{'SquareShadow','gamepad-actionbar-squareslot-dropshadow'}}
                    for _,spec in ipairs(specs)do
                        local rec={parent=b,atlas=spec[2],kind='Texture',original={0.91,0.82,0.73,0.8},color={0.91,0.82,0.73,0.8},key=spec[1]}
                        local tex={};b[spec[1]]=tex;rec.tex=tex
                        function tex:GetParent() return rec.parent end
                        function tex:GetObjectType()return rec.kind end
                        function tex:GetAtlas()return rec.atlas end
                        function tex:GetVertexColor()
                            assert(not locked,'combat native read');reads=reads+1
                            assert(not rec.changed,'post-mutation presentation read')
                            if fault==rec then return secret,1,1,1 end
                            return table.unpack(rec.color)
                        end
                        function tex:SetVertexColor(r,g,b,a)
                            assert(not locked,'combat native write');writes=writes+1;log[#log+1]=rec
                            rec.color={r,g,b,a};rec.changed=r~=0.91 or g~=0.82 or b~=0.73 or a~=0.8
                            if failOnce==rec then failOnce=nil;error('mutated then refused') end
                            if failRestore==rec and not rec.changed then error('restore refused') end
                        end
                        records[#records+1]=rec
                    end
                    -- Other artwork and gameplay state are not permissible reads.
                    setmetatable(b,{__index=function(_,key)error('unexpected native button read '..key)end})
                end
            end
        end
    end
    assert(#records==84)
    return o,records
end
local function colorsEqual(a,b)for i=1,4 do assert(math.abs(a[i]-b[i])<1e-8)end end
local function restored(records)for _,r in ipairs(records)do colorsEqual(r.color,r.original)end end
local function tinted(records)for _,r in ipairs(records)do colorsEqual(r.color,r.key=='NormalTexture' and {1,.80,.54,.8} or {.91,.82,.73,.44})end end
local function fresh()local o,rs=createOwner();env.GamepadMainActionBarFrame=o;return o,rs end
local owner,records=fresh()
local function apply()ctx:ReconcileControllerPalette(true)end
local function release()ctx:ReconcileControllerPalette(false)end
locked=true;apply();assert(writes==0 and reads==0);locked=false
build='other';apply();assert(ctx.controllerPaletteReason=='build-unverified' and reads==0);build='71347';apply();assert(reads==0);build=71346;apply();assert(reads==0);build=secret;apply();assert(reads==0);build=admittedBuild
L.controllerKeyboardYielded=false;apply();assert(reads==0 and writes==0);L.controllerKeyboardYielded=true
fault=records[20];apply();assert(ctx.controllerPaletteReason=='texture-unavailable' and writes==0);restored(records)
local n=reads;apply();assert(reads==n,'unexpected periodic reassertion');release();fault=nil
records[84].atlas='wrong-atlas';apply();assert(ctx.controllerPaletteReason=='texture-unavailable' and writes==0);release();records[84].atlas='gamepad-actionbar-squareslot-dropshadow'
local parent=records[30].parent;records[30].parent={};apply();assert(writes==0);release();records[30].parent=parent
local duplicate=records[2].parent.CircleShadow;records[2].parent.CircleShadow=records[1].tex;apply();assert(writes==0);release();records[2].parent.CircleShadow=duplicate
failOnce=records[18];apply();assert(ctx.controllerPaletteReason=='apply-refused-restored' and #ctx.controllerPaletteTokens==0);restored(records);release()
failOnce=records[18];failRestore=records[17];apply();assert(ctx.controllerPaletteReason=='apply-refused-restore-pending' and #ctx.controllerPaletteTokens==1);failRestore=nil;release();assert(ctx.controllerPaletteReason=='restored');restored(records)
apply();assert(ctx.controllerPaletteReason=='palette-requested' and ctx.controllerPaletteCaptured==84 and #ctx.controllerPaletteTokens==84);tinted(records)
n=writes;local m=reads;apply();assert(writes==n and reads==m,'native state reasserted')
-- Native changes of shape/atlas are not overwritten; release restores color only.
records[1].atlas='gamepad-actionbar-circleslot-border-normal'
locked=true;release();assert(writes==n and reads==m and #ctx.controllerPaletteTokens==84);locked=false
release();assert(ctx.controllerPaletteReason=='restored' and #ctx.controllerPaletteTokens==0);restored(records);assert(records[1].atlas=='gamepad-actionbar-circleslot-border-normal')
apply();tinted(records);local owner2,records2=fresh();apply();restored(records);tinted(records2)
-- Failed parent check must not mutate a foreign/reparented region.
parent=records2[1].parent;records2[1].parent={};n=writes;release();assert(writes==n+83 and #ctx.controllerPaletteTokens==1 and ctx.controllerPaletteReason=='restore-refused')
records2[1].parent=parent;release();restored(records2);assert(#ctx.controllerPaletteTokens==0)
-- Immersion/keyboard return is the existing ownership lease's explicit release path.
apply();tinted(records2);ctx.disableEventFrame={UnregisterEvent=function()end};ctx.ApplyPolicy=function()end;ctx.RestoreControllerKeyboardPresentation=function()return true end
assert(ctx:FinishPendingDisable());restored(records2);assert(#ctx.controllerPaletteTokens==0)
print('P0617 actual-source exact build, eligible native lease, 84 decorative regions, reserved exclusion, secret/identity/atlas refusal, idempotence, rollback, combat deferral, owner change and disable restoration PASS')
