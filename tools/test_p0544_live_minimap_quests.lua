-- Actual renderer, projection, density and focus code. A mock frame/geo client
-- checks ownership and math; no assertion about real native landmark alignment.
local root=assert(arg[1])
local modules={}
local L={Theme={mediaRoot="Interface\\AddOns\\Logres\\Media\\",
    minimapQuestField={texture="diamond-field.tga"}},MinimapLiveActive=true}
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
local refusedConnector,refusedEndpoint=false,false
local refusedFieldUV=false
local refusedServiceArt,refusedServiceUV=false,false
local refusedCorpseAtlas=false
local refusedWaypointArt,refusedHatchPlacement=false,false
local refusedHover=false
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
function frameMethods:Hide() self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self) end end
function frameMethods:IsVisible() return self.shown and (not self.parent or not self.parent.IsVisible or self.parent:IsVisible()) end
function frameMethods:IsShown() return self.shown end
function frameMethods:Show() self.shown=true end
function frameMethods:SetAllPoints(parent) self.anchor=parent end
function frameMethods:EnableMouse(on) assert(type(on)=="boolean");self.mouse=on;if not on then self.motion=false;self.click=false end end
function frameMethods:SetMouseClickEnabled(on) self.click=on end
function frameMethods:IsMouseClickEnabled() return self.click==true end
function frameMethods:SetMouseMotionEnabled(on) self.motion=on;if on and refusedHover then error("partial hover refusal") end end
function frameMethods:IsMouseMotionEnabled() return self.motion==true end
function frameMethods:SetPropagateMouseMotion(on) self.propagateMotion=on end
function frameMethods:EnableMouseWheel(on) self.wheel=on end
function frameMethods:CreateFontString(_,layer,font) local f=frame(self);f.font=font;return f end
function frameMethods:SetText(t) self.text=t end
function frameMethods:SetTextColor(...) self.textColor={...} end
function frameMethods:CreateTexture(_,layer,_,sublevel) local t=frame(self);t.drawLayer=layer;t.sublevel=sublevel;return t end
function frameMethods:CreateLine(_,layer)
    if refusedConnector then error("connector unavailable") end
    local line=frame(self);line.drawLayer=layer;return line
end
function frameMethods:SetThickness(n) self.thickness=n end
function frameMethods:SetHitRectThickness(n) self.hitThickness=n end
function frameMethods:SetStartPoint(...) if refusedEndpoint then error("line denied") end;self.start={...} end
function frameMethods:SetEndPoint(...) self.finish={...} end
function frameMethods:SetColorTexture(...) if refusedTiles then error("tile denied") end;self.color={...} end
function frameMethods:SetTexture(texture)
    if refusedTiles and texture=="diamond-field.tga" then return false end
    if refusedServiceArt and texture:find("chart_service_markers.tga",1,true) then return false end
    if refusedWaypointArt and texture:find("compass_waypoint_engraved.tga",1,true) then return false end
    self.texture=texture;return true
end
function frameMethods:SetAtlas(atlas)
    if refusedCorpseAtlas then return false end
    self.atlas=atlas;return true
end
function frameMethods:SetBlendMode(mode) self.blend=mode end
function frameMethods:SetTexCoord(...) if refusedFieldUV and self.texture=="diamond-field.tga" then error("field UV denied") end;if refusedServiceUV and self.texture and self.texture:find("chart_service_markers.tga",1,true) then error("service UV denied") end;self.coords={...} end
function frameMethods:SetFixedFrameLevel(on) self.fixedLevel=on end
function frameMethods:SetTexelSnappingBias(n) self.snapBias=n end
function frameMethods:SetSnapToPixelGrid(on) self.snap=on end
function frameMethods:SetPassThroughButtons(name) if refusedPassThrough then error("passthrough refused") end;self.passThrough=name end
function frameMethods:SetVertexColor(...) self.vertex={...} end
function frameMethods:SetSize(w,h) self.width,self.height=w,h end
function frameMethods:GetWidth() return self.anchor and self.anchor.width or self.width end
function frameMethods:GetHeight() return self.anchor and self.anchor.height or self.height end
function frameMethods:ClearAllPoints() self.point=nil end
function frameMethods:SetPoint(...) if refusedHatchPlacement and self.hatchSignature then error("hatch placement refused") end;self.point={...} end
function frameMethods:SetFrameStrata(strata) if refuseLayer then error("layer refused") end;self.strata=strata end
function frameMethods:SetFixedFrameStrata(fixed) self.fixedStrata=fixed end
function frameMethods:SetFrameLevel(level) self.level=level end
function frameMethods:GetFrameStrata() return self.strata end
function frameMethods:GetFrameLevel() return self.level end
function frameMethods:SetAlpha(alpha) assert(alpha>=0 and alpha<=1);self.alpha=alpha end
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
local authored={}
assert(loadfile(root.."/Logres/Media/Theme.lua"))(nil,authored)
L.Theme.minimapServiceArt=authored.Theme.minimapServiceArt
L.Theme.compass=authored.Theme.compass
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
assert(O.running and O.root.shown and d.regions==1 and d.tiles>0 and d.peakDensity>0.99 and d.peakDensity<=1 and d.fieldGrid==64 and d.fieldPool<=4356,d.reason)
assert(d.markers==1 and d.overlapGroups==1 and d.acceptedRows==3 and queried==1)
assert(O.root.parent==env.UIParent and O.root.anchor==native and O.root.mouse==false and O.root.wheel==false)
assert(d.layerPolicy=="independent-high-terrain-anchor" and d.overlayStrata=="HIGH" and d.overlayLevel==20 and d.overlayShown==true)
assert(d.markerStrata=="HIGH" and d.markerLevel==22 and O.root.fixedStrata and O.root.fixedLevel and d.markerClickReady)
local first=O.buttons[1];assert(first.mouse and first.shown and #first.choices==2 and first.passThrough=="RightButton")
assert(#O.field<=4356 and d.renderPolicy=="merged-gaussian-diamond-perimeter")
assert(O.fieldRoot.alpha==.65 and O.fieldRoot.parent==O.root and O.fieldRoot.mouse==false and O.fieldRoot.wheel==false and O.fieldRoot.level==21)
local R=L.MinimapQuestRegions
-- P0567 actual material planner: separated compact clusters, non-overlap,
-- boundary-only connections, deterministic grading and clipped segments.
do
    local v={grid=72,width=360,height=360,radius=180,x=0,y=0,rotating=false}
    local m={view=v,tiles={}}
    for _,cx in ipairs({10,40}) do
        for y=10,20,2 do
            for x=cx,cx+10,2 do m.tiles[y*72+x+1]={code=65535,span=1} end
        end
    end
    local marks,edges=R:Diamonds(m)
    local count=0
    for id,a in pairs(marks) do
        count=count+1
        for other,b in pairs(marks) do if other>id then
            assert(a.right+1<=b.left or b.right+1<=a.left or a.top+1<=b.bottom or b.top+1<=a.bottom,"diamond footprints overlap")
        end end
    end
    assert(count==72 and #edges==40,"expected two independent 6x6 perimeter loops")
    for _,e in ipairs(edges) do
        local a,b=assert(marks[e.a]),assert(marks[e.b]);local ax,ay=(e.a-1)%72,math.floor((e.a-1)/72)
        local bx,by=(e.b-1)%72,math.floor((e.b-1)/72)
        assert(math.abs(ax-bx)+math.abs(ay-by)==2 and (ax<30)==(bx<30))
        local cx=ax<30 and 10 or 40
        assert(ax==cx or ax==cx+10 or ay==10 or ay==20)
        assert(bx==cx or bx==cx+10 or by==10 or by==20)
        assert(math.abs(e.x1-(a.left+a.right)/2)<1e-9 and math.abs(e.y2-(b.top+b.bottom)/2)<1e-9)
    end
    local low={R:DiamondStyle(0x3333)};local high={R:DiamondStyle(0xFFFF)}
    for i=1,5 do assert(high[i]>low[i],"nonmonotone diamond style") end
    assert(high[1]/low[1]>2 and high[4]-low[4]>.2)
    local x1,y1,x2,y2=R:ClipPerimeter({x1=-10,y1=-10,x2=10,y2=10},-5,5,-4,4)
    assert(x1==-4 and y1==-4 and x2==4 and y2==4)
    assert(not R:ClipPerimeter({x1=-10,y1=8,x2=10,y2=8},-5,5,-4,4))
    -- P0568: mixed low/mid/high density, all samples remain occupied,
    -- outline endpoints and topology unchanged; no extra marks in holes.
    for _,cx in ipairs({10,40}) do
        for y=10,20,2 do
            for x=cx,cx+10,2 do
                local d=math.min(x-cx,cx+10-x,y-10,20-y)
                m.tiles[y*72+x+1].code=({[0]=0x3333,[2]=0x8888,[4]=0xFFFF})[d]
            end
        end
    end
    local filled,outline=R:Diamonds(m)
    local occupied=0
    for id,mark in pairs(filled) do
        occupied=occupied+1
        assert(m.tiles[id] and mark.code==m.tiles[id].code)
        for other,b in pairs(filled) do if other>id then
            assert(mark.right<b.left or b.right<mark.left or mark.top<b.bottom or b.top<mark.bottom)
        end end
    end
    assert(occupied==72 and #outline==#edges,"P0568 must fill low and medium density nodes")
    for i,e in ipairs(outline) do
        local old=edges[i];assert(e.a==old.a and e.b==old.b and e.x1==old.x1 and e.y2==old.y2)
    end
    local rim,mid,core=filled[10*72+11],filled[12*72+13],filled[14*72+15]
    local function width(a) return a.right-a.left end
    assert(width(core)>width(mid) and width(mid)>width(rim) and width(core)/width(rim)>2.5)
    assert(not filled[10*72+13+10]) -- no admitted sample outside the first island
    print("P0568 full low/mid/high lattice, size gradient, disjoint marks, unchanged perimeter PASS")
    -- A diagonal pair alone must never bridge the empty saddle.
    m.tiles={[10*72+11]={code=65535,span=1},[12*72+13]={code=65535,span=1}}
    local _,isolated=R:Diamonds(m);assert(#isolated==0)
    print("P0567 independent diamond non-overlap, two perimeter loops, no interior/diagonal bridge, color/size gradient and segment clipping PASS")
end
local function assertPlan(p,view)
    assert(p.width>0 and p.height>0 and p.x>=-view.width/2-1e-9 and p.x+p.width<=view.width/2+1e-9)
    assert(p.y<=view.height/2+1e-9 and p.y-p.height>=-view.height/2-1e-9)
    assert(p.u0>=-1e-9 and p.u1<=1+1e-9 and p.u0<p.u1)
    assert(p.v0>=-1e-9 and p.v1<=1+1e-9 and p.v0<p.v1)
end
local n=64
local function quantize(s) return math.floor(15*(1-math.exp(-math.max(0,s-.10)))+.5) end
local function corners(code)
    return {code%16,math.floor(code/16)%16,math.floor(code/256)%16,math.floor(code/4096)%16}
end
local function verifyVisible(O)
    local count=0
    local dx,dy=O.fieldRoot.point[4],O.fieldRoot.point[5]
    for i,art in pairs(O.fieldActive) do
        assert(art.shown and art.parent==O.fieldRoot and art.point[1]=="TOPLEFT" and art.point[2]==O.fieldRoot and art.point[3]=="CENTER")
        assert(art.drawLayer=="OVERLAY" and art.texture=="diamond-field.tga" and art.blend=="BLEND")
        local l,t=art.point[4]+dx,art.point[5]+dy
        assert(art.width>0 and art.height>0 and l>=-O.lastDraw.width/2-1e-9 and l+art.width<=O.lastDraw.width/2+1e-9)
        assert(t<=O.lastDraw.height/2+1e-9 and t-art.height>=-O.lastDraw.height/2-1e-9)
        local u0,u1,v0,v1=0,1,0,1
        assert(art.alpha>=.36 and art.alpha<=.63 and art.alpha*O.fieldRoot.alpha<.42 and art.vertex[1]>=.56 and art.vertex[2]>=.35)
        assert(art.coords[1]>=u0-1e-12 and art.coords[2]<=u1+1e-12 and art.coords[1]<art.coords[2])
        assert(art.coords[3]>=v0-1e-12 and art.coords[4]<=v1+1e-12 and art.coords[3]<art.coords[4])
        local tile=assert(O.fieldMesh.diamonds[i]);local w,h=tile.right-tile.left,tile.top-tile.bottom
        assert(math.abs(art.coords[1]-(u0+(u1-u0)*(art.point[4]-tile.left)/w))<1e-12)
        assert(math.abs(art.coords[2]-(u0+(u1-u0)*(art.point[4]+art.width-tile.left)/w))<1e-12)
        assert(math.abs(art.coords[3]-(v0+(v1-v0)*(tile.top-art.point[5])/h))<1e-12)
        assert(math.abs(art.coords[4]-(v0+(v1-v0)*(tile.top-art.point[5]+art.height)/h))<1e-12)
        count=count+1
    end
    assert(count==O.tiles)
    local lineCount=0
    for _,line in ipairs(O.perimeterLines) do
        if line.shown then
            assert(line.parent==O.fieldRoot and line.mouse==false and line.wheel==false and line.hitThickness==0)
            for _,p in ipairs({line.start,line.finish}) do
                assert(p[2]==O.fieldRoot and math.abs(p[3]+dx)<=O.lastDraw.width/2 and math.abs(p[4]+dy)<=O.lastDraw.height/2)
            end
            lineCount=lineCount+1
        end
    end
    assert(lineCount==O.perimeterSegments and #O.perimeterLines<=2592)
end
verifyVisible(O);assert(#O.field==O.tiles and O.perimeterSegments>0 and O.perimeterReady)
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
assert(#mp==2 and mpeak>1 and me[32*n+33][1]==quantize(2*math.exp(-32^2/(2*28^2))))
local crowded={cells={{x=view.x,y=view.y,weight=1.5},{x=view.x,y=view.y,weight=1.5}}}
local cp,cc,cpeak,ce,ct=verifyField(crowded,view)
assert(#cp==2 and math.abs(cpeak-3)<1e-10 and ce[32*n+33][1]==quantize(3) and quantize(3)>quantize(1.538))
local ccount=0;for _ in pairs(ct) do ccount=ccount+1 end;assert(ccount<n*n,"uniform color runs not coalesced")
assert(not R:Validate({cells={{x=secret,y=0,weight=1}}}))
local many={cells={}};for i=1,129 do many.cells[i]={x=0,y=0,weight=1} end;assert(not R:Validate(many))
-- Maximum ordinary source count: a dense field must still be
-- bounded, coalesced and carry only one palette response per sample.
local dense={cells={}}
for i=1,128 do dense.cells[i]={x=view.x+((i-1)%16-7.5)*32,y=view.y+(math.floor((i-1)/16)-3.5)*32,weight=1.5} end
local dp=R:Plan(dense,view);local dt,dpeak=R:Field(dp,view)
assert(#dp<=128 and dpeak>1);expand(dt)
-- Reproduce a dense city peak of the recorded order; preserve contrast.
assert(quantize(.573)<quantize(1.538) and quantize(1.538)<15 and quantize(1)>0)
assert(math.abs(sp[1].rx-view.width/2*84/view.radius)<1e-9)
local oldCount,newCount=0,0
for i=-100,100 do for j=-100,100 do
    local a=(i*i+j*j)
    if math.floor(math.max(0,math.min(15,(math.exp(-a/(2*45^2))-.12)*32+.5)))>0 then oldCount=oldCount+1 end
    if quantize(math.exp(-a/(2*28^2)))>0 then newCount=newCount+1 end
end end
assert(newCount<oldCount*.5 and newCount>0,"single region did not contract")
local edge={cells={{x=view.x+view.radius+50,y=view.y,weight=1}}}
local ep,ec,epeak,ee=verifyField(edge,view);assert(#ep==1 and ep[1].u1<0.5 and ec==1);assertPlan(ep[1],view)
assert(epeak>0 and next(ee))
view.shape="ROUND";assert(#R:Plan(edge,view)==0);view.shape="SQUARE"
-- Stable lattice: shared world sample points retain the same palette
-- indices after a padded-window recenter, including a fixed rotated basis.
local function copy(v) local out={};for k,x in pairs(v) do out[k]=x end;return out end
local function sampleCorners(mesh)
    local out={};local v=mesh.view;local step=2*v.radius/v.grid
    local c,s=1,0;if v.rotating then c,s=math.cos(v.facing),math.sin(v.facing) end
    local ex,sy=v.x*c-v.y*s,v.x*s+v.y*c
    local x0,y0=math.floor(ex/step+0.5)-v.grid/2,math.floor(sy/step+0.5)-v.grid/2
    local function put(x,y,q)
        local key=x..":"..y
        assert(out[key]==nil or out[key]==q,"inconsistent shared corner")
        out[key]=q
    end
    for i,tile in pairs(mesh.tiles) do
        local j,row=(i-1)%v.grid,math.floor((i-1)/v.grid)
        local q=corners(tile.code)
        for k=0,tile.span-1 do
            put(x0+j+k,y0+row,q[1]);put(x0+j+k+1,y0+row,q[2])
            put(x0+j+k,y0+row+1,q[3]);put(x0+j+k+1,y0+row+1,q[4])
        end
    end
    return out
end
for _,theta in ipairs({0,0.73}) do
    local v=copy(view);v.rotating=theta~=0;v.facing=theta
    local m1=R:PrepareMesh(merged,v)
    assert(m1.view.grid==72 and math.abs(m1.view.radius*64/72-v.radius)<1e-10)
    assert(R:MeshOffset(m1.view,v))
    local u=copy(v);u.x=u.x+0.5;u.y=u.y+0.25
    local off=assert(R:MeshOffset(m1.view,u));local prior=assert(R:MeshOffset(m1.view,v))
    local dx=0.5*math.cos(theta)-0.25*math.sin(theta)
    local dy=0.5*math.sin(theta)+0.25*math.cos(theta)
    assert(math.abs(off.x-prior.x+dx*v.width/(2*v.radius))<1e-8)
    assert(math.abs(off.y-prior.y-dy*v.height/(2*v.radius))<1e-8)
    u.x=u.x+50;assert(not R:MeshOffset(m1.view,u))
    local m2=R:PrepareMesh(merged,u);assert(R:MeshOffset(m2.view,u))
    local a,b=sampleCorners(m1),sampleCorners(m2);local matched=0
    for k,q in pairs(a) do if b[k]~=nil then assert(q==b[k],"world sample changed on recenter");matched=matched+1 end end
    assert(matched>100)
    local function globalMarks(m)
        local out={};local v=m.view;local step=2*v.radius/v.grid
        local c,s=1,0;if v.rotating then c,s=math.cos(v.facing),math.sin(v.facing) end
        local x0=math.floor((v.x*c-v.y*s)/step+0.5)-v.grid/2
        local y0=math.floor((v.x*s+v.y*c)/step+0.5)-v.grid/2
        local count=0
        for i,tile in pairs(R:Diamonds(m)) do
            local x,y=x0+(i-1)%v.grid,y0+math.floor((i-1)/v.grid)
            assert(y%2==0 and x%2==0)
            assert(tile.right>tile.left and tile.top>tile.bottom and tile.u0==0 and tile.u1==1)
            assert(tile.right-tile.left<=8.5+1e-9 and tile.top-tile.bottom<=10.5+1e-9)
            out[string.format("%d:%d",x,y)]=tile.code;count=count+1
        end
        assert(count>0 and count<=1296)
        return out,x0,y0,v.grid
    end
    local marks1,x1,y1,n1=globalMarks(m1)
    local marks2,x2,y2,n2=globalMarks(m2)
    local shared=0
    for key,code in pairs(marks1) do
        local x,y=key:match("^(-?%d+):(-?%d+)$");x,y=tonumber(x),tonumber(y)
        if x>=math.max(x1,x2)+2 and x<math.min(x1+n1,x2+n2)-2 and y>=math.max(y1,y2)+2 and y<math.min(y1+n1,y2+n2)-2 then
            assert(marks2[key]==code,"diamond phase changed after recenter");shared=shared+1
        end
    end
    for key,code in pairs(marks2) do
        local x,y=key:match("^(-?%d+):(-?%d+)$");x,y=tonumber(x),tonumber(y)
        if x>=math.max(x1,x2)+2 and x<math.min(x1+n1,x2+n2)-2 and y>=math.max(y1,y2)+2 and y<math.min(y1+n1,y2+n2)-2 then assert(marks1[key]==code) end
    end
    assert(shared>0)
    u.facing=u.facing+0.1;if v.rotating then assert(not R:MeshOffset(m2.view,u)) end
end
-- Original driver now samples at 30 Hz while leased. No catch-up loop.
local originalTick=O.Tick;local ticks=0;O.Tick=function() ticks=ticks+1 end
O.elapsed=0;local driver=O.driver.scripts.OnUpdate
for _=1,60 do driver(O.driver,1/60) end
assert(ticks==30,"motion driver cadence")
driver(O.driver,1);assert(ticks==31,"no catch-up redraw")
O.Tick=originalTick;O.elapsed=0
local before=O.renderCount
local mesh=O.fieldMesh;local rebuilds=O.fieldRebuilds;local tileWrites=O.fieldTileWrites;local translations=O.fieldTranslations
O:Tick();assert(queried==1 and O.renderCount==before and O.fieldTileWrites==tileWrites,"stationary view mutated or queried")
px=0.501;O:Tick();assert(queried==1 and O.renderCount>before and O.fieldMesh==mesh and O.fieldRebuilds==rebuilds)
assert(O.fieldTranslations==translations+1 and O.fieldTileWrites-tileWrites<O.tiles/2,"pan should not rewrite interior tiles")
verifyVisible(O)
px=0.505;O:Tick();assert(queried==1 and O.fieldRebuilds==rebuilds,"small pan resampled density")
verifyVisible(O)
px=0.530;O:Tick();assert(queried==1 and O.fieldRebuilds==rebuilds+1,"padded window recenter must not query")
verifyVisible(O)
px=0.505;O:Tick();assert(queried==1);verifyVisible(O)
local active,free=0,0
for _,art in pairs(O.fieldActive) do assert(art.shown);active=active+1 end
for _,art in ipairs(O.fieldFree) do assert(not art.shown);free=free+1 end
assert(active+free==#O.field and active==O.tiles and #O.field<=4356)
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
assert(O.root.shown and not first.mouse);first.scripts.OnClick(first);assert(writes==1)
O:Tick();assert(O.root.shown and O.tiles>0 and O.markers>0 and queried==1 and not first.mouse)
assert(O:GetDebugStatus().combatPresentation and not O:GetDebugStatus().markerInputEnabled)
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
refusedFieldUV=true;local savedRadius,savedZoom=radius,zoom;radius,zoom=70,3;O.driver.scripts.OnEvent(O.driver,"MINIMAP_UPDATE_ZOOM");O:Tick()
assert(O.running and O.tiles==0 and O.markers>0 and not O.fieldReady and O.fieldFailures==1)
for _,art in ipairs(O.field) do assert(not art.shown) end
refusedFieldUV=false;O:Stop();radius,zoom=savedRadius,savedZoom
-- Contour capability failure keeps diamonds and accepted-marker fallback.
refusedEndpoint=true;O=fresh();O:Start(shell)
assert(O.tiles>0 and O.markers>0 and O.fieldReady and not O.perimeterReady and O.perimeterFailures==1 and O.perimeterSegments==0)
for _,line in ipairs(O.perimeterLines) do assert(not line.shown) end
O:Stop();refusedEndpoint=false
questieLoaded=true;O=fresh();O:Start(shell);assert(O.running and O.regions>0 and O.markers>0 and O.questieState=="loaded-or-loading")
local beforeForeign=writes;O.buttons[1].scripts.OnClick(O.buttons[1]);assert(writes==beforeForeign+1,"owned focus should not depend on foreign addon load state")
O:Stop();questieLoaded=false
unknownQuestie=true;O=fresh();O:Start(shell);assert(O.running and O.regions>0 and O.markers>0 and O.questieState=="unknown");O:Stop();unknownQuestie=false
O=fresh();O:Start(shell);assert(O.markers>0);O.driver.scripts.OnEvent(O.driver,"ADDON_LOADED","Questie");O:Tick();assert(O.regions>0 and O.markers>0);O:Stop()
refuseLayer=true;O=fresh();O:Start(shell);assert(not O.running and not O.root.shown);refuseLayer=false
refusedEvent="QUEST_LOG_UPDATE";O=fresh();O:Start(shell);assert(not O.running and not O.root.shown);refusedEvent=nil
refusedPassThrough=true;O=fresh();O:Start(shell);assert(O.running and O.regions>0 and O.markers>0 and not O.markerClickReady)
assert(not O.buttons[1].mouse and O:GetDebugStatus().markerReason=="right-click-pass-through-unavailable");O:Stop();refusedPassThrough=false
-- P0553: pending generations use the existing driver, preserve markers,
-- commit only a complete field, and cancel on source/context transitions.
local originalCapture=probe.CaptureQuestDensityEvidence
local batchCalls=0
local batchGoal=2
function probe:CaptureQuestDensityEvidence(scratch,result)
    local model,accepted=originalCapture(self,scratch,result)
    local job=assert(scratch.densityBatch);job.calls=(job.calls or 0)+1;batchCalls=batchCalls+1
    if job.calls<batchGoal then
        result.densityStatus="query-partial";result.densityLimited=true;result.densityPending=true
        result.densityPasses=job.calls;result.densityTotalChecks=job.calls*64
        model={status="pending",cells={}}
    else result.densityPending=false;result.densityPasses=job.calls;result.densityTotalChecks=(job.calls-1)*64+1 end
    return model,accepted
end
O=fresh();O:Start(shell);assert(O.cache.pending and O.tiles==0 and O.markers>0 and O.buttons[1].mouse and batchCalls==1)
local firstJob=O.cache.batch;local firstX=O.cache.playerX
px=px+0.001;O:Tick();assert(firstJob.calls==2 and O.cache.playerX==firstX and not O.cache.pending and O.cache.batch==nil and O.tiles>0 and O.markers>0 and batchCalls==2)
O:Tick();assert(batchCalls==2,"stationary completed generation queried again")
O:Stop();assert(not O.cache)
-- A revision invalidates the prior pending job before any further work.
batchGoal=4;O=fresh();O:Start(shell);firstJob=O.cache.batch
provider.questGeographyRevision=provider.questGeographyRevision+1;O:Tick();assert(O.cache.batch~=firstJob and firstJob.calls==1 and O.cache.pending and O.tiles==0)
local oldJob=O.cache.batch;locked=true;O:Tick()
assert(O.root.shown and O.markers>0 and not O.buttons[1].mouse and not O.cache.pending and O.cache.batch==nil and oldJob.calls==1)
assert(O.tiles==0 and O.cache.densityReason=="combat-continuation-deferred")
locked=false;O:Tick();assert(O.cache.batch~=oldJob and O.cache.pending and O.markers>0)
O:Stop();assert(not O.cache and not O.driver.scripts.OnUpdate)
-- P0556: only an explicitly validated terminal budget subset draws.
for _,variant in ipairs({"budget","pending","invalidated","incomplete","failed","native-unavailable","model-cap","no-proof"}) do
    function probe:CaptureQuestDensityEvidence(scratch,result)
        local model,accepted=originalCapture(self,scratch,result)
        result.densityStatus="query-partial";result.densityLimited=true;result.densityPending=false
        result.densityBudgetSubset=variant~="no-proof";result.densityBatchReason="bounded-limit"
        if variant=="pending" then result.densityPending=true end
        if variant=="invalidated" then result.densityBatchReason="generation-invalidated" end
        if variant=="incomplete" then result.densityStatus="index-partial" end
        if variant=="failed" then result.densityFailures=1 end
        if variant=="native-unavailable" then result.densityMapStatus="restricted" end
        if variant=="model-cap" then model.status="model-partial" end
        return model,accepted
    end
    O=fresh();O:Start(shell)
    assert((O.tiles>0)==(variant=="budget"),variant)
    assert(O.markers>0 and O.buttons[1].mouse,variant)
    if variant=="budget" then assert(O:GetDebugStatus().densityReason=="qualified-budget-subset" and not O.cache.pending) end
    O:Stop()
end
probe.CaptureQuestDensityEvidence=originalCapture
-- P0563: fresh acquisition is still OOC-only; an existing lease can take
-- one bounded source read when its footprint/revision changes in combat.
O=fresh();locked=true;O:Start(shell);assert(not O.running and not O.root)
locked=false;O:Start(shell);assert(O.running and O.root.shown)
local combatReads=0
function probe:CaptureQuestDensityEvidence(scratch,result)
    assert(locked==true and scratch.densityBatch==nil)
    combatReads=combatReads+1
    local model,accepted=originalCapture(self,scratch,result)
    result.densityStatus="query-partial";result.densityLimited=true;result.densityPending=true
    return model,accepted
end
locked=true;O.driver.scripts.OnEvent(O.driver,"PLAYER_REGEN_DISABLED")
O.driver.scripts.OnEvent(O.driver,"ADDON_RESTRICTION_STATE_CHANGED");O:Tick()
assert(O.root.shown and O.markers>0 and not O.buttons[1].mouse and O.tiles==0 and not O.cache.pending and combatReads==1)
O:Tick();assert(combatReads==1)
locked=secret;O:Tick();assert(not O.root.shown and not O.cache and O.reason=="combat-state-unverified" and combatReads==1)
locked=false;probe.CaptureQuestDensityEvidence=originalCapture;O:Tick();assert(O.root.shown and O.buttons[1].mouse)
O:Stop();assert(not O.root.shown and not O.driver.scripts.OnUpdate)
print("P0563 combat cache, fresh bounded pass, deferred continuation, unknown-state withdrawal and recovery PASS")
print("P0556 terminal subset, refusal variants, narrower kernel, non-saturating observed-range palette PASS")
print("P0553 actual overlay finite continuation, accepted focus availability, complete field, revision/combat/close cancel PASS")
print("P0549 actual-source stable geographic mesh, recenter invariance, bounded clipped translation, 30 Hz driver, merged palette, source cache, accepted focus, combat/OFF/close PASS; live motion UNVERIFIED")

-- P0554: actual owned draw/placement with existing focus and lifecycle.
px,py,radius,zoom=.5,.5,100,2
rows={{questID=101,x=.5,y=.5,readyForTurnIn=true},{questID=202,x=.5,y=.5,readyForTurnIn=true},
      {questID=303,x=.5,y=.55}}
O=fresh();O:Start(shell)
assert(O.connectorReady and O.offsetMarkers==1 and O.markers==2)
local b=O.buttons[1];assert(b.point[4]==24 and b.point[5]==0 and b.mouse and b.shown and #b.choices==2)
assert(b.turnInLine.shown and b.turnInLine.parent.mouse==false and b.turnInLine.parent.wheel==false)
assert(b.turnInLine.mouse==false and b.turnInLine.wheel==false and b.turnInLine.hitThickness==0)
assert(b.turnInLine.start[3]==7 and b.turnInLine.finish[3]==15)
assert(O.buttons[2].point[4]==0 and math.abs(O.buttons[2].point[5]+70)<1e-6 and not O.buttons[2].turnInLine.shown)
local clickBefore=writes;local previousFocus=focused
b.scripts.OnClick(b);assert(writes==clickBefore+1 and focused~=previousFocus)
px=.501;O:Tick();assert(math.abs(b.point[4]-22.6)<1e-6 and b.turnInLine.shown)
-- Map edges: all candidates fit or fail open, with exact 24-unit displacement.
local function group(id,x,y,ready)
    return {x=x,y=y,choices={{questID=id,x=x/1000,y=y/1000,readyForTurnIn=ready}}}
end
local v={width=280,height=280}
for _,xy in ipairs({{132,0},{-132,0},{0,132},{0,-132},{132,132},{-132,132},{132,-132},{-132,-132}}) do
    local g=group(101,xy[1],xy[2],true);O:PlaceTurnIns({g},v)
    assert(g.direction and math.abs(g.displayX)<=132 and math.abs(g.displayY)<=132)
    assert(math.abs((g.displayX-g.x)^2+(g.displayY-g.y)^2-576)<1e-6)
end
local g=group(101,0,0,true);local obstacle=group(202,24,0,false)
O:PlaceTurnIns({g,obstacle},v);assert(g.direction==2 and obstacle.displayX==nil)
local h=group(101,0,0,true);O:PlaceTurnIns({h},v);assert(h.direction==2,"valid retained direction")
local left,right=group(401,84,0,true),group(402,132,0,true)
O:PlaceTurnIns({left,right},v);assert(left.direction==1 and right.direction==3,"reserve already displaced buttons")
local crowded={group(101,0,0,true)}
for i,xy in ipairs({{24,0},{-24,0},{0,24},{0,-24},{17,17},{-17,17},{17,-17},{-17,-17}}) do crowded[#crowded+1]=group(300+i,xy[1],xy[2],false) end
O:PlaceTurnIns(crowded,v);assert(not crowded[1].direction)
-- Mixed and duplicate ambiguous group: original position, original choices.
rows[2].readyForTurnIn=nil;O.driver.scripts.OnEvent(O.driver,"QUEST_LOG_UPDATE");O:Tick()
assert(O.offsetMarkers==0 and #b.choices==2 and not b.turnInLine.shown)
rows[2].readyForTurnIn=true;rows[#rows+1]={questID=101,x=.5,y=.5};O.driver.scripts.OnEvent(O.driver,"QUEST_LOG_UPDATE");O:Tick()
assert(O.offsetMarkers==0 and #b.choices==2);rows[#rows]=nil
O.driver.scripts.OnEvent(O.driver,"QUEST_LOG_UPDATE");O:Tick();assert(O.offsetMarkers==1)
locked=true;O:Tick();assert(b.turnInLine.shown and not b.mouse and O.offsetMarkers==1)
locked=false;O:Tick();assert(O.offsetMarkers==1 and b.turnInLine.shown and b.mouse)
refusedEndpoint=true;O.markerDirty=true;O:Tick();assert(not O.connectorReady and O.offsetMarkers==0 and O.markers==2 and b.mouse and not b.turnInLine.shown)
refusedEndpoint=false;O:Stop();assert(not b.turnInLine.shown)
refusedConnector=true;O=fresh();O:Start(shell);assert(not O.connectorReady and O.markers==2 and O.buttons[1].mouse and O.offsetMarkers==0);O:Stop();refusedConnector=false
print("P0554 actual owned marker placement, mixed/shared groups, edge/collision, focus, reuse/combat/close and capability fallback PASS; live UNVERIFIED")

-- P0559: independent hatched geography + focused pennon halo, no changes to density or input.
px,py,radius,zoom,focused=.5,.5,100,2,101
rows={{questID=101,x=.5,y=.5},{questID=202,x=.55,y=.5}}
local territoryReads=0
local r1={questID=101,name="First",objectives={"Collect supplies: 1/10"},points={{x=.49,y=.5},{x=.51,y=.5}}}
local r2={questID=202,name="Second",objectives={"Defeat raiders: 2/10"},points={{x=.51,y=.5},{x=.53,y=.5}}}
local territories={r1,r2}
function probe:ReadObjectiveTerritories(m,accepted)
    territoryReads=territoryReads+1;assert(m==map and #accepted==2)
    return {status='historical-partial',regions=territories,points=4,checked=2,withheld=0}
end
O=fresh();O:Start(shell);assert(O.running and O.territoryReady and O.territoryStrokes>0 and O.tiles>0 and O.markers==2)
assert(O.territoryRoot.mouse==false and O.territoryRoot.wheel==false and O.territoryRoot.level==22)
assert(O.focusHaloReady and O.buttons[1].focusHalo.shown and not O.buttons[2].focusHalo.shown)
local T=L.MinimapObjectiveTerritory;local v=O.lastDraw;local strokes=T:Plan(territories,v,101)
local empty,reason,stats=T:Plan({{questID=101,points={{x=.95,y=.95}}}},v,101)
assert(#empty==0 and reason=='offscreen-territory' and stats.offscreen==1)
local bad={};for k,value in pairs(v)do bad[k]=value end;bad.generation=nil
empty,reason,stats=T:Plan({r1},bad,101)
assert(#empty==0 and reason=='projection-rejected' and stats.rejected==2)
assert(O.territoryProjection.visible==4 and O.territoryProjection.rejected==0)
-- P0601: all admitted contributors, motion-only, exact visible glyph hit area.
;(function()
    local shown,owner,title,lines=false,nil,nil,{}
    env.GameTooltip={SetOwner=function(_,f)owner=f end,IsOwned=function(_,f)return f==owner end,
        SetText=function(_,t)title=t;lines={}end,AddLine=function(_,t)lines[#lines+1]=t end,
        Show=function()shown=true end,Hide=function()shown=false end}
    assert(O.territoryHoverReady and #O.territoryHoverFrames==192 and O.territoryHoverCount==#strokes/2)
    local single,overlap
    for i,f in ipairs(O.territoryHoverFrames) do
        assert(f.chartHoverReady and f.motion and not f.click and not f.wheel and f.propagateMotion)
        assert(not f.scripts.OnClick and not f.scripts.OnMouseDown and f.level==21)
        if i<=O.territoryHoverCount then
            local s=strokes[2*i-1]
            assert(f.shown and f.hatchTitle and math.abs(f.point[4]-(s.x1+s.x2)/2)<1e-8 and math.abs(f.point[5]-(s.y1+s.y2)/2)<1e-8)
            assert(f.width<=8.4+1e-8 and f.height<=8.4+1e-8)
            if f.hatchTitle=="First" then single=f elseif f.hatchTitle=="Quest objectives" then overlap=f end
        else assert(not f.shown and f.hatchTitle==nil) end
    end
    assert(single and overlap)
    single.scripts.OnEnter(single);assert(shown and title=="First" and lines[1]=="Unfinished objectives:" and lines[2]=="Collect supplies: 1/10")
    overlap.scripts.OnEnter(overlap);assert(shown and title=="Quest objectives" and lines[1]=="First" and lines[2]=="Second" and #lines==2)
    single.scripts.OnLeave(single);assert(shown)
    O:DrawTerritory({r1},v,101);assert(not shown and O.territoryHoverCount==O.territoryStrokes/2)
    for _,f in ipairs(O.territoryHoverFrames) do assert(not f.shown or f.hatchTitle=="First") end
    O:DrawTerritory(territories,v,101)
    local f=O.territoryHoverFrames[1];f.scripts.OnEnter(f);assert(shown)
    O:ClearTerritoryHover();assert(not shown and O.territoryHoverCount==0)
    for _,f in ipairs(O.territoryHoverFrames) do assert(not f.shown and not f.hatchTitle) end
    O:DrawTerritory(territories,v,101);assert(O.territoryHoverCount==#strokes/2)
    env.GameTooltip=nil
    local d=O:GetDebugStatus();assert(d.territoryHoverReady and d.territoryHoverCount==#strokes/2)
end)()
local high,low=0,0
local function validateCrosses(lines,view)
    assert(#lines%2==0 and #lines<=384)
    local centers={}
    for i=1,#lines,2 do
        local a,b=lines[i],lines[i+1]
        local x,y=(a.x1+a.x2)/2,(a.y1+a.y2)/2
        local radius=(a.x2-a.x1)/2
        assert(radius>=1-1e-8 and radius<=3.2+1e-8 and a.focus==b.focus)
        assert(math.abs(a.y2-a.y1-2*radius)<1e-8 and math.abs(b.y1-b.y2-2*radius)<1e-8)
        assert(a.x1==b.x1 and a.x2==b.x2 and a.y1==b.y2 and a.y2==b.y1)
        for _,l in ipairs({a,b}) do
            assert(math.abs(l.x1)<=view.width/2-1+1e-8 and math.abs(l.x2)<=view.width/2-1+1e-8)
            assert(math.abs(l.y1)<=view.height/2-1+1e-8 and math.abs(l.y2)<=view.height/2-1+1e-8)
        end
        for _,c in ipairs(centers) do assert(math.abs(x-c.x)>=radius+c.r or math.abs(y-c.y)>=radius+c.r,"cross footprints overlap") end
        centers[#centers+1]={x=x,y=y,r=radius}
    end
    return centers
end
local centers=validateCrosses(strokes,v)
for _,s in ipairs(strokes) do if s.focus then high=high+1 else low=low+1 end end
assert(high>0 and low>0 and O.territoryStrokes==#strokes)
for _,line in ipairs(O.territoryLines) do assert(line.mouse==false and line.wheel==false and line.hitThickness==0) end
-- Duplicate and reversed support order leave the same non-additive marks.
local a=T:Plan({r1},v,101);local c=T:Plan({r1,r1},v,101);assert(#a==#c)
local function equal(a,b) assert(#a==#b);for i=1,#a do for _,k in ipairs({'x1','y1','x2','y2'}) do assert(math.abs(a[i][k]-b[i][k])<1e-7) end;assert(a[i].focus==b[i].focus) end end
equal(a,c);equal(strokes,T:Plan({r2,r1},v,101))
-- World-phase translation keeps shared samples in place relative to terrain.
local moved={};for k,value in pairs(v)do moved[k]=value end;moved.x=v.x+1
local shifted=validateCrosses(T:Plan(territories,moved,101),moved)
local dx=v.width/(2*v.radius)
local shared=0
for _,a in ipairs(centers) do for _,b in ipairs(shifted) do if math.abs(a.x-dx-b.x)<1e-7 and math.abs(a.y-b.y)<1e-7 then shared=shared+1 end end end
assert(shared>0)
-- Dense entire-map coverage must coarsen, not exceed the physical line cap.
local dense={questID=101,points={}}
for ix=0,10 do for iy=0,10 do dense.points[#dense.points+1]={x=.4+ix*.02,y=.4+iy*.02} end end
local full,why=T:Plan({dense},v,101);assert(why=='historical-hatch' and #full>100 and #full<=384)
validateCrosses(full,v)
print('P0571 world-phased separated X marks, focus priority, duplicate/reorder invariance, viewport bounds and dense coarsening PASS')
focused=202;O:Tick();assert(not O.buttons[1].focusHalo.shown and O.buttons[2].focusHalo.shown and territoryReads==1)
px=.501;O:Tick();assert(territoryReads==1 and O.territoryStrokes>0)
locked=true;O.driver.scripts.OnEvent(O.driver,"PLAYER_REGEN_DISABLED");O:Tick()
assert(O.territoryStrokes>0 and O.buttons[2].focusHalo.shown and O.root.shown and not O.buttons[1].mouse and territoryReads==1)
px=.502;O:Tick();assert(O.territoryStrokes>0 and territoryReads==1)
-- A real quest update invalidates the cache even in combat; the fresh pass
-- may use only ordinary sources and cannot begin a density continuation.
O.driver.scripts.OnEvent(O.driver,"QUEST_LOG_UPDATE");O:Tick()
assert(territoryReads==2 and O.territoryStrokes>0 and O.root.shown and not O.buttons[1].mouse and not O.cache.pending)
-- Restricted/mismatched projection withdraws rather than reusing stale art.
basis="player-world-unavailable";O:Tick();assert(not O.root.shown and O.territoryStrokes==0 and not O.cache)
basis="ordinary-world-basis-candidate";O:Tick();assert(O.territoryStrokes>0 and not O.buttons[1].mouse and territoryReads==3)
locked=false;O.driver.scripts.OnEvent(O.driver,"PLAYER_REGEN_ENABLED");O:Tick();assert(territoryReads==4 and O.territoryStrokes>0 and O.buttons[1].mouse)
refusedEndpoint=true;O.markerDirty=true;O:Tick();assert(O.running and not O.territoryReady and O.territoryStrokes==0 and O.tiles>0 and O.markers==2 and O.buttons[1].mouse)
refusedEndpoint=false;O:Stop();for _,line in ipairs(O.territoryLines)do assert(not line.shown)end
for _,f in ipairs(O.territoryHoverFrames) do assert(not f.shown and not f.hatchTitle) end
-- Hover capability failure must not withdraw the admitted Xs or normal pins.
refusedHover=true;O=fresh();O:Start(shell)
assert(O.running and O.territoryStrokes>0 and O.markers==2 and not O.territoryHoverReady and O.territoryHoverCount==0)
for _,f in ipairs(O.territoryHoverFrames) do assert(not f.shown and not f.click and not f.wheel) end
O:Stop();refusedHover=false
refusedHatchPlacement=true;O=fresh();O:Start(shell)
assert(O.running and O.territoryReady and O.territoryStrokes>0 and O.markers==2 and not O.territoryHoverReady and O.territoryHoverCount==0)
for _,f in ipairs(O.territoryHoverFrames) do assert(not f.shown and not f.hatchTitle) end
O:Stop();refusedHatchPlacement=false
print("P0601 admitted X identity, deterministic overlap, motion-only hit area, cleanup and optional failure isolation PASS")
print('P0559 actual owned hatching, capped overlap, focus halo, source cache, combat/close and independent failure PASS')

-- P0572: the existing finite renderer driver reports its ordinary view to
-- the clean-mode owner, including actual invalidation; transient zoom/source
-- redraws do not request withdrawal. No new native writes in the renderer.
locked=false;basis="ordinary-world-basis-candidate";outdoors=true;inInstance=false
O=fresh();O:Start(shell);assert(O.running and O.view)
local seen,lost,indoors=0,0,0
local owner={UpdateCleanBlipView=function(_,view,why,ordinaryIndoor)
    if view then assert(view.mapID==map);seen=seen+1 else
        lost=lost+1
        if ordinaryIndoor then assert(why=="surface-context-unavailable");indoors=indoors+1 end
    end
end}
O.cleanBlipOwner=owner
O:Tick();assert(seen==1 and lost==0)
O:Clear("zoom-transition");assert(lost==0)
O:Tick();assert(seen==2 and lost==0)
basis="player-world-unavailable";O:Tick();assert(lost==1 and indoors==0)
outdoors=false;O:Tick();assert(lost==2 and indoors==1)
inInstance=true;O:Tick();assert(lost==3 and indoors==1)
inInstance=false;outdoors=nil;O:Tick();assert(lost==4 and indoors==1)
outdoors=true;basis="ordinary-world-basis-candidate";O:Tick();assert(seen==3)
O.cleanBlipOwner=nil;O:Stop();assert(not O.ordinaryIndoor)
outdoors=false;inInstance=false;O=fresh();O:Start(shell);assert(O.running and O.ordinaryIndoor and not O.view)
inInstance=true;O:Tick();assert(not O.ordinaryIndoor)
inInstance=false;outdoors=nil;O:Tick();assert(not O.ordinaryIndoor)
outdoors=false;O:Tick();assert(O.ordinaryIndoor)
outdoors=true;O:Tick();assert(not O.ordinaryIndoor and O.view);O:Stop();assert(not O.ordinaryIndoor)
print("P0572 actual leased view callback and context-loss path PASS")

-- P0573: actual owned chart details, no native pin reads or writes.
basis="ordinary-world-basis-candidate";locked=false;outdoors=true;inInstance=false
O=fresh();O:Start(shell);assert(O.running and O.view)
local function vec(x,y)return {GetXY=function()return x,y end}end
local waypoint={uiMapID=map};local dead=false;local raid=false;local grouped=true;local otherMap=map
local pos=vec(.535,.465);local calls=0;local serviceCalls=0
local wpPos=vec(.99,.5);local corpsePos=vec(.5,.52)
env.C_Map={GetUserWaypoint=function()calls=calls+1;return waypoint end,
 GetUserWaypointPositionForMap=function()return wpPos end,
 GetBestMapForUnit=function(unit)return otherMap end,
 GetPlayerMapPosition=function(_,unit)assert(unit=="party1");return pos end}
env.UnitIsDeadOrGhost=function(unit)assert(unit=="player");return dead end
env.C_DeathInfo={GetCorpseMapPosition=function()return corpsePos end}
env.IsInRaid=function()return raid end;env.IsInGroup=function()return grouped end
env.GetNumSubgroupMembers=function()return 1 end;env.UnitExists=function()return true end;env.UnitIsConnected=function()return true end
local rev=1
function L:GetPreferences()return {revision=rev}end
function L:GetAmbientNPCPolicy()return {enabled={flight=true,inn=true,repair=true}}end
provider.serviceRows={};provider.serviceStatus="ready"
function provider:QueryChartServices(m,x,y,w,h,r,enabled)
    assert(m==map and enabled.flight and r>=radius);serviceCalls=serviceCalls+1
    return {status="historical-service-index",rows={{x=.47,y=.46,kind="flight",name="Historical flight master"},{x=.47,y=.46,kind="inn",name="Historical innkeeper"},{x=.9,y=.9,kind="repair"}}}
end
assert(O:UpdateDetails(O.view,true));assert(O.detailLiveCount==2 and O.detailEdgeCount==1 and O.detailServiceCount==2)
assert(calls==1 and serviceCalls==1 and #O.detailPins==24)
assert(O.detailPins[1].label.text=="W" and O.detailPins[2].label.text=="P1" and O.detailPins[3].label.text=="F")
assert(not O.detailPins[1].label.shown and not O.detailPins[1].bg.shown and O.detailPins[2].bg.shown)
assert(O.detailPins[1].waypointArt.shown and O.detailPins[1].waypointArt.texture==L.Theme.compass.assets.manualWaypoint)
assert(O.detailPins[1].waypointArt.width==18 and O.detailPins[1].waypointArt.height==28
    and O.detailPins[1].width==20 and O.detailPins[1].height==28)
assert(O:GetDebugStatus().detailWaypointShown and O:GetDebugStatus().detailWaypointArt and O:GetDebugStatus().detailWaypointEdge)
assert(O.detailPins[3].art.shown and not O.detailPins[3].label.shown and not O.detailPins[3].bg.shown)
assert(O.detailArtCount==3 and O.detailArtFallbackCount==0 and O.detailServiceCollisionOffsetCount==1)
assert(O.detailPins[4].label.text=="I" and O.detailPins[4].leader.shown)
for i,pin in ipairs(O.detailPins)do assert(not pin.mouse and not pin.wheel and pin.shown==(i<=4) and not pin.leader.mouse and not pin.leader.wheel)end
;(function()
    local shown,owner,title,lines=false,nil,nil,{}
    env.GameTooltip={SetOwner=function(_,f)owner=f end,IsOwned=function(_,f)return f==owner end,
        SetText=function(_,t)title=t;lines={} end,AddLine=function(_,t)lines[#lines+1]=t end,
        Show=function()shown=true end,Hide=function()shown=false end}
    for _,pin in ipairs(O.detailPins) do
        assert(pin.chartHoverReady and pin.motion and not pin.click and pin.propagateMotion and not pin.wheel)
        assert(not pin.scripts.OnClick and not pin.scripts.OnMouseDown)
    end
    local p=O.detailPins[3]
    p.scripts.OnEnter(p);assert(shown and title=="Historical flight master" and lines[1]=="Flight master" and #lines==1)
    local q=O.detailPins[1];q.scripts.OnEnter(q);assert(shown and title=="Waypoint" and lines[1]=="Direction only - outside chart")
    p.scripts.OnLeave(p);assert(shown);q.scripts.OnLeave(q);assert(not shown)
    local member=O.detailPins[2];member.scripts.OnEnter(member);assert(shown and title=="Party member 1")
    member.scripts.OnLeave(member)
    O.detailPins[5].scripts.OnEnter(O.detailPins[5]);assert(not shown)
    local status=O:GetDebugStatus();assert(status.detailHoverReadyCount==24 and status.detailHoverShows==3)
    env.GameTooltip=nil
    print("P0581/P0582 chart service name, concise role, live labels, hover-only inputs and owner cleanup PASS")
end)()
-- Stationary samples don't rescan the service index, moving units resample on the existing cadence.
for i=1,5 do assert(O:UpdateDetails(O.view,false)) end;assert(calls==1 and serviceCalls==1)
pos=vec(.54,.46);assert(O:UpdateDetails(O.view,false));assert(calls==2 and serviceCalls==1)
rev=2;assert(O:UpdateDetails(O.view,true));assert(serviceCalls==2)
-- Same-coordinate live labels displace, never obscure the central cue or each other.
wpPos=vec(O.view.playerX,O.view.playerY);pos=wpPos;dead=true;corpsePos=wpPos
assert(O:UpdateDetails(O.view,true));assert(O.detailLiveCount==3 and O.detailPins[1].leader.shown)
for i=1,3 do for j=i+1,3 do local a,b=O.detailPins[i].point,O.detailPins[j].point
 assert(math.abs(a[4]-b[4])>=22 or math.abs(a[5]-b[5])>=18)end end
-- Unknown and secret data withdraw rather than inventing coordinates; cross-map and offline party omitted.
for _,change in ipairs({function()raid=true end,function()pos=secret end,function()dead=secret end,function()waypoint=secret end})do
 change();local ok=O:UpdateDetails(O.view,true);assert(not ok and O.detailCount==0)
 for _,pin in ipairs(O.detailPins)do assert(not pin.shown and not pin.leader.shown)end
 raid=false;pos=vec(.54,.46);dead=false;waypoint={uiMapID=map}
end
otherMap=map+1;assert(O:UpdateDetails(O.view,true));assert(O.detailLiveCount==1)
waypoint=nil;grouped=false;assert(O:UpdateDetails(O.view,true));assert(O.detailLiveCount==0)
assert(not O:GetDebugStatus().detailWaypointShown and not O.detailPins[1].waypointArt.shown)
-- P0601: waypoint texture refusal and on-chart reuse retain existing fallback.
;(function()
    local prior=O;refusedWaypointArt=true
    O=fresh();O:Start(shell);waypoint={uiMapID=map};wpPos=vec(.55,.5)
    assert(O:UpdateDetails(O.view,true))
    local p=O.detailPins[1];local d=O:GetDebugStatus()
    assert(d.detailWaypointShown and not d.detailWaypointArt and not d.detailWaypointEdge and d.detailArtFallbackCount>=1)
    assert(p.label.shown and p.label.text=="W" and p.bg.shown and not p.waypointArt.shown)
    O:Stop();refusedWaypointArt=false
    O=fresh();O:Start(shell);assert(O:UpdateDetails(O.view,true));d=O:GetDebugStatus()
    assert(d.detailWaypointShown and d.detailWaypointArt and not d.detailWaypointEdge)
    O.driver.scripts.OnEvent(O.driver,"USER_WAYPOINT_UPDATED");assert(not O:GetDebugStatus().detailWaypointShown)
    assert(not O.detailPins[1].shown and O.detailPins[1].detailRow==nil)
    O:Stop();waypoint=nil;O=prior;assert(O:UpdateDetails(O.view,true))
end)()
-- P0602: use a real projected off-chart point; crossing a higher priority
-- reservation changes the conflict diagnostic, not its position or visibility.
;(function()
    local v=O.view
    local row={kind="waypoint",label="W",x=.99,y=v.playerY}
    local saved=O.detailReservations;O.detailReservations={}
    local first,n,_,edges,missing=O:PlanDetails(v,{row},{})
    assert(n==1 and edges==1 and missing==0 and not first[1].edgeConflict)
    local at=first[1];assert(at.edge and at.x==at.ax and at.y==at.ay)
    O.detailReservations={{x=at.x,y=at.y}}
    local second,count,_,e,m=O:PlanDetails(v,{row},{})
    assert(count==1 and e==1 and m==0 and second[1].edgeConflict)
    assert(second[1].x==at.x and second[1].y==at.y)
    local shifted={kind="waypoint",label="W",x=row.x,y=row.y+.0001}
    local third=O:PlanDetails(v,{shifted},{})
    assert(third[1].edge and third[1].edgeConflict and third[1].x==third[1].ax and third[1].y==third[1].ay)
    assert(math.abs(third[1].x-at.x)<1 and math.abs(third[1].y-at.y)<1)
    waypoint={uiMapID=map};wpPos=vec(row.x,row.y)
    assert(O:UpdateDetails(v,true));local pin=O.detailPins[1]
    assert(pin.level==21 and not pin.leader.shown and O:GetDebugStatus().detailWaypointEdgeConflict)
    -- In-map reuse, then non-waypoint reuse, restore footprint and level.
    O.detailReservations={};wpPos=vec(.55,.5);assert(O:UpdateDetails(v,true))
    assert(pin.level==23 and pin.height==28 and not O:GetDebugStatus().detailWaypointEdgeConflict)
    waypoint=nil;grouped=true;otherMap=map;pos=vec(.54,.46);assert(O:UpdateDetails(v,true))
    assert(pin.label.text=="P1" and pin.height==16 and pin.width==20 and pin.level==23 and not pin.waypointArt.shown)
    grouped=false;O.detailReservations=saved;assert(O:UpdateDetails(v,true))
end)()
print("P0602 shared engraved waypoint art, true edge bearing under conflict, role footprint and reuse PASS")
O.driver.scripts.OnEvent(O.driver,"GROUP_ROSTER_UPDATE");assert(O.detailCount==0)
-- P0576: a historical mailbox remains visible on approach to the player.
-- The underlying geographic point stays fixed, and the owned leader is
-- withdrawn when the label can return to its true position.
;(function()
    local v=O.view
    local mailbox={x=v.playerX,y=v.playerY,kind="mailbox",objectID=142075}
    local far={x=v.playerX+30*v.radius/(v.width/2)/v.mapWidth,y=v.playerY,kind="mailbox",objectID=142075}
    O.detailReservations={}
    local p,liveN,serviceN,_,missing=O:PlanDetails(v,{}, {far})
    assert(serviceN==1 and liveN==0 and missing==0 and p[1].x==p[1].ax and p[1].y==p[1].ay)
    p,liveN,serviceN,_,missing=O:PlanDetails(v,{}, {mailbox})
    assert(serviceN==1 and missing==0 and p[1].label=="M")
    local mark=p[1]
    assert(math.abs(mark.ax)<1e-7 and math.abs(mark.ay)<1e-7)
    assert(math.abs(mark.x)>=24 or math.abs(mark.y)>=22)
    -- P0579: service-only collisions retain both locations via bounded
    -- displacement, but direct anchors have priority over deferred hints.
    local overlap={x=far.x,y=far.y,kind="inn"}
    do
    local nCollision,nOmitted
    p,_,serviceN,_,missing,nCollision,nOmitted=O:PlanDetails(v,{}, {far,overlap})
    assert(serviceN==2 and missing==0 and nCollision==1 and nOmitted==0)
    assert(p[1].label=="M" and p[2].label=="I" and p[2].ax==p[1].ax and p[2].ay==p[1].ay)
    assert(math.abs(p[2].x-p[2].ax)<=24 and math.abs(p[2].y-p[2].ay)<=24)
    local function at(dx,dy,kind)
        return {x=v.playerX+dx*v.radius/(v.width/2)/v.mapWidth,
            y=v.playerY-dy*v.radius/(v.height/2)/v.mapHeight,kind=kind}
    end
    local direct=at(30,24,"banker")
    p,_,serviceN,_,missing,nCollision=O:PlanDetails(v,{}, {far,overlap,direct})
    assert(serviceN==3 and missing==0 and nCollision==1 and p[2].label=="B" and p[2].x==p[2].ax and p[2].y==p[2].ay)
    for i=1,#p do for j=i+1,#p do
        assert(math.abs(p[i].x-p[j].x)>=22 or math.abs(p[i].y-p[j].y)>=18)
    end end
    local repeatPlan=O:PlanDetails(v,{}, {far,overlap,direct})
    for i,row in ipairs(p) do assert(repeatPlan[i].x==row.x and repeatPlan[i].y==row.y) end
    -- Higher priority reservations still veto noncentral optional hints.
    O.detailReservations={{x=p[1].ax,y=p[1].ay}}
    p,_,serviceN,_,missing,nCollision=O:PlanDetails(v,{}, {far,overlap})
    assert(serviceN==0 and missing==0 and nCollision==0)
    O.detailReservations={}
    local crowd={far};for i=1,30 do crowd[#crowd+1]=overlap end
    p,_,serviceN,_,missing,nCollision,nOmitted=O:PlanDetails(v,{},crowd)
    assert(serviceN<=9 and missing==0 and nCollision==serviceN-1 and nOmitted==31-serviceN and nOmitted>0)
    print("P0579 service collision offsets, direct priority, bounded saturation and deterministic plan PASS")
    end
    -- A saturated reservation set does not convert optional hints into a
    -- required-live-data failure or cover a higher-priority destination.
    for _,xy in ipairs({{0,24},{24,0},{0,-24},{-24,0},{24,24},{24,-24},{-24,24},{-24,-24}}) do
        O.detailReservations[#O.detailReservations+1]={x=xy[1],y=xy[2]}
    end
    p,_,serviceN,_,missing=O:PlanDetails(v,{}, {mailbox});assert(serviceN==0 and missing==0)
    O.detailReservations={}
    local query=provider.QueryChartServices
    function provider:QueryChartServices()return {status="historical-service-index",rows={far,overlap}}end
    rev=rev+1;assert(O:UpdateDetails(v,true))
    assert(O.detailServiceCollisionOffsetCount==1 and O.detailServiceCollisionOmittedCount==0)
    do
    local pin2=O.detailPins[2];assert(pin2.art.shown and pin2.leader.shown)
    assert(pin2.leader.start[3]==pin2.detailRow.ax and pin2.leader.start[4]==pin2.detailRow.ay)
    O:ClearDetails();assert(O.detailServiceCollisionOffsetCount==0 and O.detailServiceCollisionOmittedCount==0 and not pin2.leader.shown)
    end
    local target=mailbox
    function provider:QueryChartServices()return {status="historical-service-index",rows={target}}end
    rev=rev+1;assert(O:UpdateDetails(v,true))
    assert(O.detailMailboxCount==1 and O.detailMailboxOffsetCount==1)
    assert(O.detailPins[1].label.text=="M" and O.detailPins[1].leader.shown)
    assert(math.abs(O.detailPins[1].leader.start[3])<1e-7 and math.abs(O.detailPins[1].leader.start[4])<1e-7)
    target=far;rev=rev+1;assert(O:UpdateDetails(v,true))
    assert(O.detailMailboxCount==1 and O.detailMailboxOffsetCount==0 and not O.detailPins[1].leader.shown)
    assert(O.detailPins[1].art.shown and not O.detailPins[1].label.shown and O.detailArtCount==1)
    O:ClearDetails();assert(O.detailMailboxCount==0 and O.detailMailboxOffsetCount==0 and O.detailArtCount==0)
    -- Reuse same owned slot across every approved role and a live label;
    -- no stale art or plate when switching between service categories.
    local cases={{"auction","A"},{"banker","B"},{"battle","Pv"},{"inn","I"},{"mailbox","M"},
        {"classTrainer","Ct"},{"professionTrainer","Pt"},{"repair","R"},{"stable","St"},{"flight","F"},{"guide","G"},
        {"vendor","V"},{"trainer","T"},{"healer","H"},{"tabard","Tb"},{"petition","Pe"},{"barber","Ba"},{"reforge","Rf"},{"transmog","Tm"}}
    for _,case in ipairs(cases) do
        target={x=far.x,y=far.y,kind=case[1]};rev=rev+1;assert(O:UpdateDetails(v,true))
        local pin=O.detailPins[1];assert(pin.art.shown and not pin.label.shown and not pin.bg.shown and pin.label.text==case[2])
        for i,uv in ipairs(L.Theme.minimapServiceArt.coords[case[2]]) do assert(pin.art.coords[i]==uv) end
    end
    -- Test a missing role mapping explicitly, not a formerly unmapped role.
    local savedVendor=L.Theme.minimapServiceArt.coords.V
    L.Theme.minimapServiceArt.coords.V=nil
    target={x=far.x,y=far.y,kind="vendor"};rev=rev+1;assert(O:UpdateDetails(v,true))
    local pin=O.detailPins[1];assert(not pin.art.shown and pin.label.shown and pin.bg.shown and pin.label.text=="V" and O.detailArtCount==0)
    L.Theme.minimapServiceArt.coords.V=savedVendor
    O:ClearDetails() -- fresh slot binding; policy is not hot-reloaded in production
    rev=rev+1;assert(O:UpdateDetails(v,true));assert(pin.art.shown and not pin.label.shown and not pin.bg.shown)
    target=mailbox;rev=rev+1;refusedServiceUV=true;assert(O:UpdateDetails(v,true))
    assert(not pin.art.shown and pin.label.shown and pin.bg.shown and O.detailArtCount==0 and O.detailArtFallbackCount==1 and pin.leader.shown)
    refusedServiceUV=false
    -- Simulate an unavailable atlas for a fresh bounded pool, not a native write.
    O:ClearDetails();O.detailReady=nil;O.detailPins=nil;refusedServiceArt=true
    rev=rev+1;assert(O:UpdateDetails(v,true));refusedServiceArt=false
    pin=O.detailPins[1];assert(not pin.art.shown and pin.bg.shown and pin.label.shown and pin.label.text=="M" and O.detailArtFallbackCount==1)
    O:ClearDetails();assert(O.detailArtCount==0 and O.detailArtFallbackCount==0)
    print("P0578 all 19 service UVs, transparent art, role reuse, label fallback and owned leader PASS")
    provider.QueryChartServices=query
    print("P0576 mailbox approach, bounded displacement, saturated fallback and leader withdrawal PASS")
end)()
;(function()
    local shown,owner,title=false,nil,nil
    env.GameTooltip={SetOwner=function(_,f)owner=f end,IsOwned=function(_,f)return owner==f end,
        SetText=function(_,t)title=t end,AddLine=function()end,Show=function()shown=true end,Hide=function()shown=false end}
    local v=O.view;local prior=provider.QueryChartServices
    local row={kind="vendor",x=v.playerX-.02,y=v.playerY-.02,name="Vendor one"}
    function provider:QueryChartServices()return {status="historical-service-index",rows={row}}end
    O:ClearDetails();assert(O:UpdateDetails(v,true));local pin=O.detailPins[1]
    pin.scripts.OnEnter(pin);assert(shown and title=="Vendor one")
    row.name="Vendor two";O.detailServiceCache=nil;assert(O:UpdateDetails(v,true));assert(not shown)
    pin.scripts.OnEnter(pin);assert(shown and title=="Vendor two")
    O:ClearDetails("stock-mode");assert(not shown)
    row.name=secret;assert(O:UpdateDetails(v,true));pin=O.detailPins[1];pin.scripts.OnEnter(pin);assert(shown and title=="Vendor")
    O:ClearDetails();assert(not shown)
    O.detailReady=nil;O.detailPins=nil;refusedHover=true
    assert(O:UpdateDetails(v,true));assert(O.detailCount==1 and O.detailPins[1].shown)
    for _,p in ipairs(O.detailPins)do assert(not p.chartHoverReady and not p.motion and not p.click and not p.wheel)end
    refusedHover=false;provider.QueryChartServices=prior;env.GameTooltip=nil
    print("P0581 reused tooltip identity, secret name fallback, stock cleanup and partial hover refusal PASS")
end)()
O:Stop();for _,pin in ipairs(O.detailPins)do assert(not pin.shown and not pin.leader.shown)end
print("P0573 actual live/edge/service detail rendering, secret/raid refusal, bounded cadence, collisions, and clear PASS")

-- P0586: restore P0584 geographic projection; the one shared native clean
-- owner owns the player cue. Explicit toggle may acquire once, not on ticks.
do
    locked=false;outdoors=false;inInstance=false;basis="ordinary-world-basis-candidate"
    local policy={}
    local policyNS={RegisterModule=function(_,name) assert(name=="NativeAccess");return policy end,
        RegisterEvent=function(_,event) assert(event=="PLAYER_REGEN_ENABLED") end}
    assert(loadfile(root..'/Logres/Immersion/NativeAccess.lua','t',env))(nil,policyNS)
    local access={liveMapLease={},liveMapRequested=true,cleanBlipsWanted=true,
        IsChartBuildSupported=assert(policy.IsChartBuildSupported)}
    modules.NativeAccess=access
    local projection=probe.ReadMinimapProjection
    local trialBuild="71139"
    function probe:ReadMinimapProjection(...)
        local v=projection(self,...);v.build=trialBuild;return v
    end
    local acquisitions=0
    function access:ToggleCleanBlips() acquisitions=acquisitions+1;return false end
    local priorQuery=provider.QueryChartServices
    function provider:QueryChartServices() return {status="historical-service-index",rows={
        {x=px+.002,y=py,kind="inn",npcID=17,name="Nearby innkeeper"},
        {x=px+.02,y=py,kind="repair",npcID=18,name="Far repair"},
        {x=px,y=py+.002,kind="vendor",npcID=19},
        {x=px,y=py,kind="mailbox",objectID=17}}} end
    O=fresh();assert(O:GetDebugStatus().indoorTrialWanted,"P0587 fresh UI defaults ON")
    O:Start(shell);assert(O.view and O.presented and O.ordinaryIndoor and O.detailServiceCount>1)
    assert(acquisitions==0,"initial acquisition belongs to native map-open path")
    assert(not O:ToggleIndoorTrial());assert(not O.view and not O.presented)
    O:Stop();O:Start(shell);assert(not O.view and O.ordinaryIndoor and not O:GetDebugStatus().indoorTrialWanted)
    local beforeQueries=queried
    assert(O:ToggleIndoorTrial());assert(O.view and O.view.surfaceScope=="indoor-zone-comparison" and O.ordinaryIndoor)
    assert(O:GetDebugStatus().indoorTrialActive and not O:GetDebugStatus().indoorTrialCueShown and O.detailServiceCount>1)
    assert(O.cache.result.densityMapStatus=="ordinary-list" and queried>beforeQueries and acquisitions==1)
    assert(not O.lastClickable and O.cache.floorKey==O.view.floorKey)
    for i=1,5 do O:Tick() end;assert(acquisitions==1)
    local indoorCallbacks,outdoorCallbacks,losses=0,0,0
    access.blipTrial={clean=true};O.cleanBlipOwner=access
    function access:UpdateCleanBlipView(view,why,indoor)
        if view then
            if view.surfaceScope=="indoor-zone-comparison" then indoorCallbacks=indoorCallbacks+1
            else assert(view.surfaceScope=="outdoor-zone-trial");outdoorCallbacks=outdoorCallbacks+1 end
            O:UpdateDetails(view,false)
        else losses=losses+1 end
    end
    O:Tick();assert(indoorCallbacks==1 and O:GetDebugStatus().indoorTrialCueShown and O.detailServiceCount>1)
    local w=writes;for _,b in ipairs(O.buttons) do assert(not b.mouse);b.scripts.OnClick(b) end;assert(writes==w)
    local generation=O.cache.generation
    access.blipTrial.pending=true;O:Tick();assert(not O.presented and not O:GetDebugStatus().indoorTrialCueShown)
    access.blipTrial.pending=false;O:Tick();assert(O.presented)
    access.cleanBlipsWanted=false;O:Tick();assert(not O.presented and losses>0)
    access.cleanBlipsWanted=true;O:Tick();assert(O.presented)
    locked=true;O:Tick();assert(not O.presented);locked=false
    inInstance=true;O:Tick();assert(not O.presented and not O.ordinaryIndoor);inInstance=false
    trialBuild="other";O:Tick();assert(not O.presented and O.ordinaryIndoor)
    trialBuild=secret;O:Tick();assert(not O.presented and O.ordinaryIndoor)
    trialBuild="71309";O:Tick();assert(O.presented and O.ordinaryIndoor and O.detailServiceCount>1)
    trialBuild="71346";O:Tick();assert(O.presented and O.ordinaryIndoor and O.detailServiceCount>1)
    trialBuild="71347";O:Tick();assert(not O.presented and O.ordinaryIndoor)
    trialBuild="71139"
    basis="player-world-mismatch";O:Tick();assert(not O.presented);basis="ordinary-world-basis-candidate"
    O:Tick();assert(O.presented)
    local before=O.cache.generation;outdoors=true;O:Tick()
    assert(O.view.surfaceScope=="outdoor-zone-trial" and O.cache.generation>before and outdoorCallbacks==1)
    outdoors=false;O:Tick();assert(O:GetDebugStatus().indoorTrialCueShown and O.cache.generation>generation)
    assert(not O:ToggleIndoorTrial());assert(not O.view and not O:GetDebugStatus().indoorTrialCueShown)
    O:Stop();assert(not O.running)
    probe.ReadMinimapProjection=projection;modules.NativeAccess=nil;provider.QueryChartServices=priorQuery
end
print("P0586/P0587 default-on indoor geography, explicit OFF across reopen, one explicit acquire, shared cue, context and scope transition PASS")

-- P0589: prepared combat start only after actual OOC frame construction;
-- corpse atlas, ordinary geographic distance, edge cue, fallback and reuse.
;(function()
    locked=false;outdoors=true;inInstance=false;basis="ordinary-world-basis-candidate"
    prefs.immersionEnabled=true;L.MinimapLiveActive=true;shell:Show()
    O=fresh();O:Build();assert(O.built and not O.running and not O.root.shown)
    local originalRoot=O.root
    locked=true;O:Start(shell);assert(not O.running and O.reason=="start-deferred")
    local access={CanStartPreparedOverlay=function(_,root)return root==shell end}
    modules.NativeAccess=access
    O:Start(shell);assert(O.running and O.root==originalRoot and O.view.combat and not O.lastClickable)
    for _,pin in ipairs(O.buttons) do assert(not pin.mouse) end
    O:Stop("chart-hidden");assert(not O.running and not O.root.shown and not next(O.driver.events) and not O.driver.scripts.OnUpdate)
    O:Start(shell);assert(O.running and O.root==originalRoot and O.view.combat);O:Stop()
    local unbuilt=fresh();unbuilt:Start(shell);assert(not unbuilt.built and not unbuilt.running)
    modules.NativeAccess=nil;locked=false
    px,py=.5,.5;radius=100;zoom=2;dead=true;waypoint=nil;grouped=false;raid=false;corpsePos=vec(.55,.5)
    O=fresh();O:Start(shell);assert(O.running and O.view)
    assert(O:UpdateDetails(O.view,true));local p=O.detailPins[1]
    assert(p.detailRow.kind=="corpse" and p.corpseArt.atlas=="Navigation-Tombstone-Icon" and p.corpseArt.shown)
    assert(not p.label.shown and not p.bg.shown and not p.art.shown and not p.click and not p.wheel)
    local d=O:GetDebugStatus();assert(d.detailCorpseShown and d.detailCorpseArt and math.abs(d.detailCorpseDistance-50)<1e-6 and not d.detailCorpseEdge)
    local title,lines,shown,owner=nil,{},false,nil
    env.GameTooltip={SetOwner=function(_,f)owner=f end,IsOwned=function(_,f)return owner==f end,
        SetText=function(_,v)title=v;lines={}end,AddLine=function(_,v)lines[#lines+1]=v end,
        Show=function()shown=true end,Hide=function()shown=false end}
    p.scripts.OnEnter(p);assert(shown and title=="Corpse" and lines[1]=="Distance: 50 yd")
    p.scripts.OnLeave(p);assert(not shown)
    corpsePos=vec(.9,.5);assert(O:UpdateDetails(O.view,true));d=O:GetDebugStatus()
    assert(d.detailCorpseEdge and math.abs(d.detailCorpseDistance-400)<1e-6)
    p=O.detailPins[1];p.scripts.OnEnter(p);assert(lines[1]=="Distance: 400 yd" and lines[2]=="Direction only - outside chart")
    -- Resurrection and pooled service reuse remove the corpse art/tooltip.
    dead=false;assert(O:UpdateDetails(O.view,true));d=O:GetDebugStatus();assert(not d.detailCorpseShown and d.detailCorpseDistance==nil and not shown)
    assert(not p:IsVisible() or not p.corpseArt.shown)
    O:Stop();env.GameTooltip=nil
    refusedCorpseAtlas=true;dead=true;corpsePos=vec(.55,.5);O=fresh();O:Start(shell)
    assert(O:UpdateDetails(O.view,true));p=O.detailPins[1];d=O:GetDebugStatus()
    assert(d.detailCorpseShown and not d.detailCorpseArt and d.detailArtFallbackCount>=1 and p.label.shown and p.label.text=="C")
    assert(not p.corpseArt.shown);dead=secret;assert(not O:UpdateDetails(O.view,true));assert(not O:GetDebugStatus().detailCorpseShown)
    O:Stop();refusedCorpseAtlas=false;dead=false
    print("P0589 actual prepared combat renderer restart, corpse atlas/distance/edge, resurrection, reuse and restricted/fallback PASS")
end)()

-- P0610: instance membership alone is not a refusal. The exact local map
-- and corroborated basis are required; no global native blip suppression.
;(function()
    locked=false;outdoors=false;inInstance=true;basis="ordinary-world-basis-candidate"
    px,py=.5,.5;radius=100;zoom=2;map=1436;sourceStatus="home-zone-index"
    local original=probe.ReadMinimapProjection
    local kind,localMap,identity,physical=4,true,"world-corroborated-without-minimap-id",33
    function probe:ReadMinimapProjection(emit,diagnostic)
        local v=original(self,emit,diagnostic);v.mapType=kind;v.instanceLocalMap=localMap
        v.mapIdentityEvidence=identity;v.instanceID=physical;return v
    end
    O=fresh();O:Start(shell);assert(O.running and O.view and O.view.surfaceScope=="instance-local-map")
    assert(O.markers>0 and O.view.floorKey=="instance-map:33:1436")
    local generation=O.cache.generation;map=1437;O:Tick()
    assert(O.view.floorKey=="instance-map:33:1437" and O.cache.generation>generation)
    generation=O.cache.generation;physical=34;O:Tick();assert(O.cache.generation>generation)
    localMap=false;O:Tick();assert(not O.view and O.reason=="instance-floor-unverified" and O.markers==0)
    localMap=true;identity="unknown";O:Tick();assert(not O.view)
    identity="matched-minimap-map";basis="player-world-unavailable";O:Tick()
    assert(not O.view and O.reason=="player-world-unavailable" and O:GetDebugStatus().projectionReason==basis)
    basis="ordinary-world-basis-candidate";kind=5;O:Tick();assert(O.view and O.markers>0)
    kind=3;O:Tick();assert(O.view and O.markers>0)
    -- Pending native restore must not project a replacement over hidden stock.
    local restored=0;modules.NativeAccess={blipTrial={clean=true,pending=false}}
    O.cleanBlipOwner={UpdateCleanBlipView=function(_,view)
        if view then assert(view.surfaceScope=="instance-local-map");restored=restored+1;modules.NativeAccess.blipTrial.pending=true end
    end}
    O:Tick();assert(restored==1 and not O.view and O.reason=="instance-stock-restore-pending")
    O:Tick();assert(restored==1 and not O.view)
    modules.NativeAccess.blipTrial=nil;O.cleanBlipOwner=nil;O:Tick();assert(O.view and O.markers>0)
    inInstance=false;outdoors=true;physical=0;O:Tick();assert(O.view.surfaceScope=="outdoor-zone-trial")
    O:Stop();modules.NativeAccess=nil;probe.ReadMinimapProjection=original
    print("P0610 exact instance chart, map/instance transition, restricted fallback and restore-pending PASS")
end)()

-- P0612: marker-only publication from the existing bounded generation.
;(function()
    locked=false;outdoors=true;inInstance=false;basis="ordinary-world-basis-candidate"
    px,py=.5,.5;radius=100;zoom=2;map=1436;sourceStatus="home-zone-index"
    local F=L.QuestFocus;local oldRead=F.ReadTurnInRows;local generation=nil
    function F:ReadTurnInRows(m,instanced)assert(m==map and instanced==false);return generation end
    local oldRows=rows;rows={};O=fresh();O:Start(shell)
    assert(O.running and O.markers==0 and O:GetDebugStatus().turnInAdded==0)
    local queries=queried;local mesh=O.cache.model;local cacheGeneration=O.cache.generation
    generation={{questID=101,role="quest",readyForTurnIn=true,source="historical-turn-in",historicalTurnIn=true,x=.53,y=.5,name="Ready"}}
    O:Tick();assert(O.running and O.markers==1 and O:GetDebugStatus().turnInAdded==1 and O.buttons[1].choices[1]==generation[1])
    assert(queried==queries and O.cache.model==mesh and O.cache.generation==cacheGeneration)
    local renders=O.renderCount;O:Tick();assert(queried==queries and O.renderCount==renders)
    generation=nil;O:Tick();assert(O.markers==0 and O:GetDebugStatus().turnInAdded==0 and not O.buttons[1].mouse)
    assert(queried==queries and O.cache.model==mesh)
    rows={{questID=101,role="quest",readyForTurnIn=true,x=.51,y=.51,name="Native"}}
    generation={{questID=101,role="quest",readyForTurnIn=true,source="historical-turn-in",historicalTurnIn=true,x=.53,y=.5,name="Ready"}}
    O.dirty=true;O:Tick();assert(O.markers==1 and O:GetDebugStatus().turnInAdded==0 and O.buttons[1].choices[1]==rows[1])
    O:Stop();F.ReadTurnInRows=oldRead;rows=oldRows
    print("P0612 real chart marker-only fallback publication, native precedence, steady cache and withdrawal PASS")
end)()

-- P0613: real accepted pin uses the shared reader with existing overlap choice.
;(function()
    assert(loadfile(root..'/Logres/Navigation/CraftJournal.lua','t',env))(nil,L)
    local oldRows=rows;rows={{questID=101,role="quest",x=.52,y=.52,name="First"},{questID=202,role="quest",x=.522,y=.522,name="Second"}}
    locked=false;outdoors=true;inInstance=false;modifier=false;chat=nil;focused=101;px,py=.5,.5;radius=100;map=1436
    env.C_QuestLog.IsOnQuest=function(id)assert(id==101 or id==202);return true end
    env.C_QuestLog.GetTitleForQuestID=function(id)return "Quest "..id end
    env.GetQuestLogRewardXP=function(id)return id end
    env.GetQuestLogRewardMoney=function(id)return 0 end
    env.GetNumQuestLogRewards=function(id)return 0 end
    env.GetNumQuestLogChoices=function(id,inc)assert(inc==false);return 0 end
    local owner,shown,title,lines=nil,false,nil,{}
    env.GameTooltip={SetOwner=function(_,f,anchor)owner=f;lines={};assert(anchor=="ANCHOR_RIGHT")end,IsOwned=function(_,f)return owner==f end,
        SetText=function(_,t)title=t end,AddLine=function(_,v)lines[#lines+1]=v end,Show=function()shown=true end,Hide=function()shown=false;owner=nil end}
    O=fresh();O:Start(shell);local b=O.buttons[1];assert(#b.choices==2 and b.mouse)
    local before=writes;b.scripts.OnEnter(b)
    assert(shown and title=="Quest 202" and b.hoverQuestID==202 and L.QuestHover:Status().questID==202 and writes==before)
    assert(table.concat(lines,"|"):find("202 experience",1,true) and table.concat(lines,"|"):find("Click: focus next overlapping quest",1,true))
    focused=202;O:Tick();assert(not shown and b.hoverQuestID==nil,"stale hover after focus change")
    b.scripts.OnEnter(b);assert(shown and title=="Quest 101")
    b.scripts.OnLeave(b);assert(not shown and b.hoverQuestID==nil)
    b.scripts.OnEnter(b);assert(shown);O:Stop();assert(not shown and b.hoverQuestID==nil and writes==before)
    rows=oldRows;env.GameTooltip=nil
    print("P0613 actual chart accepted pin shared hover, overlap identity, focus change, leave and close PASS")
end)()
