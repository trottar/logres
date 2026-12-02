-- Actual renderer, projection, density and focus code. A mock frame/geo client
-- checks ownership and math; no assertion about real native landmark alignment.
local root=assert(arg[1])
local modules={}
local L={Theme={mediaRoot="Interface\\AddOns\\Logres\\Media\\",
    minimapQuestField={texture="original-field.tga"}},MinimapLiveActive=true}
function L:RegisterModule(name,options)
    local m={enabled=true};function m:IsEnabled() return self.enabled end
    modules[name]=m;return m
end
function L:GetModule(name) return modules[name] end
local prefs={immersionEnabled=true,activeQuestEnabled=true}
function L:GetPreference(name) return prefs[name] end
local locked,outdoors,inInstance,modifier,chat=false,true,false,false,nil
local refusedClicks,refusedTiles,refusedEvent=false,false,nil
local refusedPassThrough=false
local refusedFieldUV=false
local questieLoaded=false
local refuseLayer=false
local unknownQuestie=false
local secret=setmetatable({}, {__index=function() error("secret read") end,__tostring=function() error("secret formatted") end})
local failedClass=false
local function ordinary(v) if failedClass and v==202 then error("classification refused") end;return rawequal(v,secret) end
local frameMethods={}
local function frame(parent)
    return setmetatable({parent=parent,scripts={},shown=true,events={},width=280,height=280},{__index=frameMethods})
end
function frameMethods:Hide() self.shown=false end
function frameMethods:IsShown() return self.shown end
function frameMethods:Show() self.shown=true end
function frameMethods:SetAllPoints(parent) self.anchor=parent end
function frameMethods:EnableMouse(on) assert(type(on)=="boolean");self.mouse=on end
function frameMethods:EnableMouseWheel(on) self.wheel=on end
function frameMethods:CreateTexture(_,layer,_,sublevel) local t=frame(self);t.drawLayer=layer;t.sublevel=sublevel;return t end
function frameMethods:SetColorTexture(...) if refusedTiles then error("tile denied") end;self.color={...} end
function frameMethods:SetTexture(texture)
    if refusedTiles and texture=="original-field.tga" then return false end
    self.texture=texture;return true
end
function frameMethods:SetBlendMode(mode) self.blend=mode end
function frameMethods:SetTexCoord(...) if refusedFieldUV and self.texture=="original-field.tga" then error("field UV denied") end;self.coords={...} end
function frameMethods:SetFixedFrameLevel(on) self.fixedLevel=on end
function frameMethods:SetTexelSnappingBias(n) self.snapBias=n end
function frameMethods:SetSnapToPixelGrid(on) self.snap=on end
function frameMethods:SetPassThroughButtons(name) if refusedPassThrough then error("passthrough refused") end;self.passThrough=name end
function frameMethods:SetVertexColor(...) self.vertex={...} end
function frameMethods:SetSize(w,h) self.width,self.height=w,h end
function frameMethods:GetWidth() return self.anchor and self.anchor.width or self.width end
function frameMethods:GetHeight() return self.anchor and self.anchor.height or self.height end
function frameMethods:ClearAllPoints() self.point=nil end
function frameMethods:SetPoint(...) self.point={...} end
function frameMethods:SetFrameStrata(strata) if refuseLayer then error("layer refused") end;self.strata=strata end
function frameMethods:SetFixedFrameStrata(fixed) self.fixedStrata=fixed end
function frameMethods:SetFrameLevel(level) self.level=level end
function frameMethods:GetFrameStrata() return self.strata end
function frameMethods:GetFrameLevel() return self.level end
function frameMethods:SetAlpha(alpha) assert(alpha>=0 and alpha<=0.28);self.alpha=alpha end
function frameMethods:RegisterForClicks() if refusedClicks then error("click capability denied") end end
function frameMethods:SetScript(event,fn) self.scripts[event]=fn end
function frameMethods:RegisterEvent(event) if event==refusedEvent then return false end;self.events[event]=true end
function frameMethods:UnregisterAllEvents() self.events={} end
local native={width=280,height=280,IsProtected=function()return false end,IsForbidden=function()return false end}
setmetatable(native,{__newindex=function() error("native mutation") end})
local ids={0,101,202,303};local focused=101;local writes=0
local env={Logres=L,issecretvalue=ordinary,InCombatLockdown=function()return locked end,IsOutdoors=function()return outdoors end,
    IsInInstance=function()return inInstance end,IsModifierKeyDown=function()return modifier end,ChatEdit_GetActiveWindow=function()return chat end,
    Minimap=native,UIParent=frame(),CreateFrame=function(_,_,parent)return frame(parent) end,
    C_AddOns={IsAddOnLoaded=function(name)assert(name=="Questie");if unknownQuestie then return secret,secret end;return questieLoaded,questieLoaded end},
    C_QuestLog={GetNumQuestLogEntries=function()return #ids end,GetQuestIDForLogIndex=function(i)return ids[i] end,GetSelectedQuest=function()return 0 end},
    C_SuperTrack={GetSuperTrackedQuestID=function()return focused end,SetSuperTrackedQuestID=function(id)writes=writes+1;focused=id end}}
env._G=env;setmetatable(env,{__index=_G})
assert(loadfile(root..'/Logres/Navigation/NavigationSourceProbe.lua','t',env))(nil,L)
assert(loadfile(root..'/Logres/Navigation/MinimapPreview.lua','t',env))(nil,L)
assert(loadfile(root..'/Logres/Quest/Progress.lua','t',env))(nil,L)
assert(loadfile(root..'/Logres/Quest/ActiveQuest.lua','t',env))(nil,L)
local O=L.LiveMinimapQuests
local probe=modules.NavigationSourceProbe
local provider={rows={},state="ready",questGeographyRevision=1}
modules.QuestieDBNearby=provider
local A,P=modules.ActiveQuest,modules.QuestObjectiveProgress
A.moduleEnabled=true;A.immersionEnabled=true;A.activeQuestEnabled=true
local trackerRefresh=0
function A:Refresh(reason) assert(reason=="minimap-focus");trackerRefresh=trackerRefresh+1 end
local map,px,py,radius,zoom,rotating,facing=1436,0.5,0.5,100,2,false,0
local basis="ordinary-world-basis-candidate"
function probe:ReadMinimapProjection(emit,diagnostic)
    assert(not diagnostic and emit==nil)
    return {reason=basis,mapID=map,instanceID=0,mapType=3,playerX=px,playerY=py,mapWidth=1000,mapHeight=1000,
        radius=radius,zoom=zoom,rotating=rotating,facing=facing,shape="SQUARE"}
end
local queried=0
local shell=frame()
local sourceStatus="home-zone-index"
local rows={{questID=101,x=0.52,y=0.52,name="First"},{questID=202,x=0.522,y=0.522,name="Second"},
    {questID=303,x=0.599,y=0.5,name="Off edge"}}
function probe:CaptureQuestDensityEvidence(scratch,result)
    queried=queried+1;assert(result.radius>=radius+64 and scratch.currentMapID==map)
    result.densityStatus=sourceStatus;result.densityMapStatus="ordinary-list";result.densityLineStatus="ordinary-list"
    result.densityLimited=false;result.densityFailures=0
    local model=L.QuestOpportunityDensity:Build(map,1000,1000,px,py,result.radius,
        {{mapID=map,npcID=4,x=0.52,y=0.5,questIDs={333}}},{})
    return model,rows
end
-- Both fresh model and native accepted rows are visible; density has no input.
O:Start(shell);local d=O:GetDebugStatus()
assert(O.running and O.root.shown and d.regions==1 and d.tiles>0 and d.peakDensity>0.99 and d.peakDensity<=1 and d.fieldGrid==64 and d.fieldPool<=4096,d.reason)
assert(d.markers==1 and d.overlapGroups==1 and d.acceptedRows==3 and queried==1)
assert(O.root.parent==env.UIParent and O.root.anchor==native and O.root.mouse==false and O.root.wheel==false)
assert(d.layerPolicy=="independent-high-terrain-anchor" and d.overlayStrata=="HIGH" and d.overlayLevel==20 and d.overlayShown==true)
assert(d.markerStrata=="HIGH" and d.markerLevel==22 and O.root.fixedStrata and O.root.fixedLevel and d.markerClickReady)
local first=O.buttons[1];assert(first.mouse and first.shown and #first.choices==2 and first.passThrough=="RightButton")
assert(#O.field<=4096 and d.renderPolicy=="merged-gaussian-palette-field")
assert(O.fieldRoot.parent==O.root and O.fieldRoot.mouse==false and O.fieldRoot.wheel==false and O.fieldRoot.level==21)
local R=L.MinimapQuestRegions
local function assertPlan(p,view)
    assert(p.width>0 and p.height>0 and p.x>=-view.width/2-1e-9 and p.x+p.width<=view.width/2+1e-9)
    assert(p.y<=view.height/2+1e-9 and p.y-p.height>=-view.height/2-1e-9)
    assert(p.u0>=-1e-9 and p.u1<=1+1e-9 and p.u0<p.u1)
    assert(p.v0>=-1e-9 and p.v1<=1+1e-9 and p.v0<p.v1)
end
local n=64
local function quantize(s) return math.max(0,math.min(15,math.floor((s-.12)*32+.5))) end
local function corners(code)
    return {code%16,math.floor(code/16)%16,math.floor(code/256)%16,math.floor(code/4096)%16}
end
local count=0
for i,art in pairs(O.fieldActive) do
    assert(art.shown and art.parent==O.fieldRoot and art.point[1]=="TOPLEFT" and art.point[2]==O.root and art.point[3]=="CENTER")
    assert(art.drawLayer=="OVERLAY" and art.texture=="original-field.tga" and art.blend=="BLEND")
    assert(art.width>0 and art.height>0 and art.point[4]>=-O.lastDraw.width/2-1e-9 and art.point[4]+art.width<=O.lastDraw.width/2+1e-9)
    assert(art.point[5]<=O.lastDraw.height/2+1e-9 and art.point[5]-art.height>=-O.lastDraw.height/2-1e-9)
    local u0,u1,v0,v1=R:UV(art.fieldCode)
    assert(art.coords[1]==u0 and art.coords[2]==u1 and art.coords[3]==v0 and art.coords[4]==v1)
    assert(u1-u0==1/1024 and v1-v0==1/1024)
    count=count+1
end
assert(count==d.tiles and #O.field==count)
-- Validate unchanged projection/crop and the new display's summed density.
local view=O.lastDraw
local model={cells={{x=view.x+80,y=view.y+40,weight=1.0},{x=view.x+180,y=view.y,weight=1.5},
    {x=view.x+600,y=view.y+600,weight=1.0}}}
local single={cells={{x=view.x,y=view.y,weight=1}}}
local function expand(tiles)
    local expanded={}
    for i,tile in pairs(tiles) do
        assert(i>=1 and i<=n*n and tile.span>=1 and (i-1)%n+tile.span<=n and tile.code>=0 and tile.code<65536)
        local q=corners(tile.code)
        if tile.span>1 then assert(q[1]==q[2] and q[2]==q[3] and q[3]==q[4]) end
        for j=0,tile.span-1 do assert(not expanded[i+j]);expanded[i+j]=q end
    end
    return expanded
end
local function verifyField(model,v)
    local plans,crops=R:Plan(model,v)
    local tiles,peak=R:Field(plans,v)
    local expanded=expand(tiles)
    local function expected(x,y)
        local total=0
        for _,p in ipairs(plans) do
            local d2=((x-p.cx)/p.rx)^2+((y-p.cy)/p.ry)^2
            if d2<=1 then total=total+p.weight*math.exp(-4.5*d2) end
        end
        return quantize(total)
    end
    -- Every tile corner must equal the independently evaluated geographic
    -- density. Neighboring tiles consequently share edge RGBA exactly.
    for i=0,n-1 do for j=0,n-1 do
        local q=expanded[i*n+j+1] or {0,0,0,0}
        for k=1,4 do
            local x=-v.width/2+(j+(k-1)%2)*v.width/n
            local y=v.height/2-(i+math.floor((k-1)/2))*v.height/n
            assert(q[k]==expected(x,y),"sample mismatch at "..i..","..j)
        end
    end end
    return plans,crops,peak,expanded,tiles
end
local sp,sc,peak,exp,st=verifyField(single,view)
assert(#sp==1 and sc>=0 and math.abs(peak-1)<1e-10)
local half={cells={{x=view.x,y=view.y,weight=0.5}}}
local hp,hc,hpeak=verifyField(half,view);assert(#hp==1 and math.abs(hpeak-.5)<1e-10)
for _,theta in ipairs({0,math.pi/2,-0.4}) do
    view.rotating=true;view.facing=theta
    local plans,crops=verifyField(model,view)
    assert(#plans>=1 and #plans<=2 and crops>=1)
    for _,p in ipairs(plans) do
        assertPlan(p,view)
        local cell=model.cells[p.cellIndex]
        local projected=L.MinimapProjection:Project(view,{mapID=view.mapID,instanceID=view.instanceID,
            floorKey=view.floorKey,generation=view.generation,x=cell.x,y=cell.y})
        local w,h=p.width/(p.u1-p.u0),p.height/(p.v1-p.v0)
        assert(math.abs(p.x+(0.5-p.u0)*w-projected.x)<1e-8)
        assert(math.abs(p.y-(0.5-p.v0)*h-projected.y)<1e-8)
    end
end
view.rotating=false;view.facing=0
-- Nearby sources sum BEFORE palette selection. Their midpoint stays gold,
-- not a pair of internal bronze rims. Coincident sources retain weights.
local merged={cells={{x=view.x-32,y=view.y,weight=1},{x=view.x+32,y=view.y,weight=1}}}
local mp,mc,mpeak,me,mt=verifyField(merged,view)
assert(#mp==2 and mpeak>1 and me[32*n+33][1]==15)
local crowded={cells={{x=view.x,y=view.y,weight=1.5},{x=view.x,y=view.y,weight=1.5}}}
local cp,cc,cpeak,ce,ct=verifyField(crowded,view)
assert(#cp==2 and math.abs(cpeak-3)<1e-10 and ce[32*n+33][1]==15)
local ccount=0;for _ in pairs(ct) do ccount=ccount+1 end;assert(ccount<n*n,"uniform color runs not coalesced")
assert(not R:Validate({cells={{x=secret,y=0,weight=1}}}))
local many={cells={}};for i=1,129 do many.cells[i]={x=0,y=0,weight=1} end;assert(not R:Validate(many))
-- Maximum ordinary source count: a broad saturated field must still be
-- bounded, coalesced and carry only one palette response per sample.
local dense={cells={}}
for i=1,128 do dense.cells[i]={x=view.x+((i-1)%16-7.5)*32,y=view.y+(math.floor((i-1)/16)-3.5)*32,weight=1.5} end
local dp=R:Plan(dense,view);local dt,dpeak=R:Field(dp,view)
assert(#dp<=128 and dpeak>1);expand(dt)
local edge={cells={{x=view.x+view.radius+50,y=view.y,weight=1}}}
local ep,ec,epeak,ee=verifyField(edge,view);assert(#ep==1 and ep[1].u1<0.5 and ec==1);assertPlan(ep[1],view)
assert(epeak>0 and next(ee))
view.shape="ROUND";assert(#R:Plan(edge,view)==0);view.shape="SQUARE"
local before=O.renderCount
O:Tick();assert(queried==1 and O.renderCount==before,"stationary view mutated or queried")
px=0.505;O:Tick();assert(queried==1 and O.renderCount>before,"movement must only reproject cached data")
local active,free=0,0
for _,art in pairs(O.fieldActive) do assert(art.shown);active=active+1 end
for _,art in ipairs(O.fieldFree) do assert(not art.shown);free=free+1 end
assert(active+free==#O.field and active==O.tiles and #O.field<=4096)
-- Native focus click and reverse sync; overlap cycles rather than guessing.
first=O.buttons[1];first.scripts.OnClick(first);assert(writes==1 and focused==202 and trackerRefresh==1)
assert(O.focusResult=="cycle-confirmed" and O.focusQuestID==202)
focused=101;O.driver.scripts.OnEvent(O.driver,"SUPER_TRACKING_CHANGED");O:Tick();assert(O.lastFocus==101 and queried==1)
modifier=true;O.driver.scripts.OnEvent(O.driver,"MODIFIER_STATE_CHANGED");assert(not first.mouse);first.scripts.OnClick(first);assert(writes==1)
modifier=false;O.driver.scripts.OnEvent(O.driver,"MODIFIER_STATE_CHANGED");assert(first.mouse)
chat={};O:Tick();assert(not first.mouse);first.scripts.OnClick(first);assert(writes==1);chat=nil;O:Tick()
-- Direct focus rejects unaccepted, restricted, classifier failure and combat.
assert(not P:RequestFocus(999) and not P:RequestFocus(secret) and writes==1)
failedClass=true;assert(not P:RequestFocus(101) and writes==1);failedClass=false
locked=true;assert(not P:RequestFocus(101));O.driver.scripts.OnEvent(O.driver,"PLAYER_REGEN_DISABLED")
assert(not O.root.shown and not first.mouse);O:Tick();assert(not O.root.shown and queried==1)
locked=false;O.driver.scripts.OnEvent(O.driver,"PLAYER_REGEN_ENABLED");O:Tick();assert(O.root.shown and queried==2)
-- Zoom within cached coverage does not query; increased radius or move does.
radius=70;zoom=3;O.driver.scripts.OnEvent(O.driver,"MINIMAP_UPDATE_ZOOM");O:Tick();assert(queried==2)
radius=233;zoom=0;O.driver.scripts.OnEvent(O.driver,"MINIMAP_UPDATE_ZOOM");O:Tick();assert(queried==3)
provider.questGeographyRevision=2;O:Tick();assert(queried==4)
sourceStatus="index-partial";provider.questGeographyRevision=3;O:Tick();assert(queried==5 and O.regions==0 and O.markers>0)
assert(O:GetDebugStatus().densityReason=="withheld-incomplete-source")
map=1437;local old=O.buttons[1];old.scripts.OnClick(old);assert(writes==1,"stale map click")
map=1436;outdoors=false;O:Tick();assert(not O.root.shown and O.markers==0)
outdoors=true;inInstance=true;O:Tick();assert(not O.root.shown);inInstance=false
basis="player-world-mismatch";O:Tick();assert(not O.root.shown);basis="ordinary-world-basis-candidate"
O:Tick();assert(O.root.shown);prefs.immersionEnabled=false;O:Tick();assert(not O.root.shown);prefs.immersionEnabled=true
shell:Hide();O:Tick();assert(not O.root.shown);shell:Show();O:Tick();assert(O.root.shown)
O:Stop("closed");assert(not O.running and not O.root.shown and not O.driver.scripts.OnUpdate and not next(O.driver.events))
-- Native map remains unmodified; independent density/marker capability failure.
local function fresh()
    assert(loadfile(root..'/Logres/Navigation/MinimapPreview.lua','t',env))(nil,L);return L.LiveMinimapQuests
end
sourceStatus="home-zone-index"
refusedClicks=true;O=fresh();O:Start(shell);assert(O.running and O.regions>0 and O.markers==0 and not O.markerReady);O:Stop();refusedClicks=false
refusedTiles=true;O=fresh();O:Start(shell);assert(O.running and O.regions==0 and O.markers>0 and not O.fieldReady);O:Stop();refusedTiles=false
-- A runtime UV refusal after acquisition withdraws only the density layer.
O=fresh();O:Start(shell);assert(O.tiles>0 and O.markers>0)
refusedFieldUV=true;px=px+.015;O:Tick()
assert(O.running and O.tiles==0 and O.markers>0 and not O.fieldReady and O.fieldFailures==1)
for _,art in ipairs(O.field) do assert(not art.shown) end
refusedFieldUV=false;O:Stop();px=px-.015
questieLoaded=true;O=fresh();O:Start(shell);assert(O.running and O.regions>0 and O.markers>0 and O.questieState=="loaded-or-loading")
local beforeForeign=writes;O.buttons[1].scripts.OnClick(O.buttons[1]);assert(writes==beforeForeign+1,"owned focus should not depend on foreign addon load state")
O:Stop();questieLoaded=false
unknownQuestie=true;O=fresh();O:Start(shell);assert(O.running and O.regions>0 and O.markers>0 and O.questieState=="unknown");O:Stop();unknownQuestie=false
O=fresh();O:Start(shell);assert(O.markers>0);O.driver.scripts.OnEvent(O.driver,"ADDON_LOADED","Questie");O:Tick();assert(O.regions>0 and O.markers>0);O:Stop()
refuseLayer=true;O=fresh();O:Start(shell);assert(not O.running and not O.root.shown);refuseLayer=false
refusedEvent="QUEST_LOG_UPDATE";O=fresh();O:Start(shell);assert(not O.running and not O.root.shown);refusedEvent=nil
refusedPassThrough=true;O=fresh();O:Start(shell);assert(O.running and O.regions>0 and O.markers>0 and not O.markerClickReady)
assert(not O.buttons[1].mouse and O:GetDebugStatus().markerReason=="right-click-pass-through-unavailable");O:Stop();refusedPassThrough=false
print("P0548 actual-source clipped merged Gaussian palette field, cache/zoom/movement/eligibility, independent capabilities, accepted focus/overlap, modifiers, combat/OFF/close and stale-context PASS; live appearance UNVERIFIED")
