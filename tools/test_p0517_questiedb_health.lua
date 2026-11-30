-- Exercise actual source: provider load gates, late load, index and warning.
local root=arg[1] or '.'
local f=assert(io.open(root..'/Logres/Navigation/QuestieDBNearby.lua','rb'))
local source=f:read('*a');f:close()
local secret={}
local function fixture(opts)
    local Nearby={}; local warnings, attempts, ids, traces=0,0,0,0
    local Logres={RegisterModule=function()return Nearby end,
        TraceEvent=function()traces=traces+1 end}
    local loaded=opts.loaded or false
    local loading=opts.loading or false
    local provider=opts.provider or false
    local areaMap={'return {'}
    for i=1,45 do areaMap[#areaMap+1]='['..(1400+i)..']='..i..',' end
    areaMap[#areaMap+1]='}'
    local env={issecretvalue=function(v)return rawequal(v,secret)end,
        UnitName=function()return 'Player'end,
        InCombatLockdown=function()return opts.combat or false end,
        C_Map={GetBestMapForUnit=function()return 1433 end,GetMapInfo=function()return nil end},
        CreateFrame=function()return {RegisterEvent=function(self,e)self[e]=true end,
            SetScript=function(self,k,cb)self[k]=cb end}end,
        print=function()warnings=warnings+1 end}
    env._G=env;setmetatable(env,{__index=_G})
    local function install()
        env.LibQuestieDB={readMode='baked',contractVersion=5,minSupportedContract=1,
            RequireContract=function(v)if opts.contractError then error('broken')end
                if opts.contractSecret then return secret end
                return not opts.reject and v<=5,'fixture-contract' end,
            Support={Get=function()return {private={uiMapIdToAreaId=table.concat(areaMap,'\n')}}end}}
        env.NpcDB={GetAllIds=function()ids=ids+1;return {10}end,
            zoneID=function()return 33 end,questStarts=function()return {35}end,
            spawns=function()return {[33]={{50,50}}}end,name=function()return 'NPC'end}
        env.QuestDB={Get=function()return nil end}
        loaded=true;loading=false;provider=true
    end
    env.C_AddOns={GetAddOnInfo=function()return opts.missing and nil or 'QuestieDB','Title','',not opts.notLoadable,opts.notLoadable and 'INCOMPATIBLE' or nil end,
        GetAddOnEnableState=function()return opts.enabled==nil and 2 or opts.enabled end,
        IsAddOnLoaded=function()return loaded or loading,loaded end,
        GetAddOnMetadata=function(_,k)return ({Version='1.1.7',['X-Flavor']='Forever',['X-Mode']='baked'})[k]end,
        LoadAddOn=function()attempts=attempts+1;if opts.refuse then return false,'DISABLED'end
            install();Nearby.frame.OnEvent(nil,'ADDON_LOADED','QuestieDB');return true end}
    if opts.missing then env.C_AddOns.GetAddOnInfo=function()error('not registered')end end
    if provider then install() end
    assert(load(source,'QuestieDBNearby','t',env))(nil,Logres)
    Nearby:OnInitialize();Nearby:OnEnable()
    local function event(e,name)Nearby.frame.OnEvent(nil,e,name)end
    local function debug()return Nearby:GetDebugStatus()end
    local function counts()return attempts,warnings,ids,traces end
    return Nearby,debug,event,install,counts
end
local n,d,e,install,counts=fixture({})
assert(d().providerLoadAttempted and d().providerLoadResult=='loaded')
assert(d().providerHealth=='compatible' and d().providerVersion=='1.1.7')
assert(d().providerContractVersion==5 and d().providerMinContract==1)
assert(d().providerLoaded=='yes' and d().providerLoading=='no')
assert(d().state=='indexing' and d().map==1433)
assert(select(3,counts())==1,'synchronous event caused duplicate index')
n:ScanChunk();assert(d().state=='ready' and d().zoneNPCs==1 and d().spawns==1)
e('PLAYER_ENTERING_WORLD');e('ZONE_CHANGED_NEW_AREA');assert(select(3,counts())==1)
n:OnDisable();n:OnEnable();assert(counts()==1,'re-enable loaded again')
local function blocked(opts,reason)
    local x,a,b,c,k=fixture(opts)
    assert(a().providerHealth==reason,a().providerHealth)
    assert(a().providerLoadAttempted==false and k()==0)
    b('PLAYER_ENTERING_WORLD');b('ZONE_CHANGED_NEW_AREA');assert(select(2,k())==1)
    b('ADDON_LOADED','OtherAddon');assert(k()==0)
    return x,a,b,c,k
end
blocked({enabled=0},'disabled')
blocked({missing=true},'registration-unverified')
blocked({notLoadable=true},'not-loaded')
blocked({combat=true},'not-loaded')
blocked({loading=true},'loading')
blocked({loaded=true},'library-unavailable')
blocked({provider=true,reject=true},'contract-rejected')
blocked({provider=true,contractError=true},'contract-call-failed')
blocked({provider=true,contractSecret=true},'contract-unknown')
local x,a,b,c,k=blocked({loading=true},'loading')
c();b('ADDON_LOADED','QuestieDB');assert(a().providerHealth=='compatible' and a().state=='indexing')
x:ScanChunk();assert(a().state=='ready' and a().spawns==1 and a().providerWarning==nil)
local y,g,h,j,m=fixture({refuse=true});assert(g().providerLoadAttempted and g().providerLoadResult=='refused-or-unknown')
h('PLAYER_ENTERING_WORLD');h('PLAYER_ENTERING_WORLD');y:OnDisable();y:OnEnable();assert(m()==1)
print('P0517 actual provider health fixture PASS: startup, blocked, refusal, late load, warning dedup, index')
