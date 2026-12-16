-- Actual-source layout and inert preview lifecycle, no compiled-client claim.
local repo=assert(arg[1])
local function file(path) local f=assert(io.open(repo.."/"..path));local s=f:read("*a");f:close();return s end
local source=file("Logres/Integration/Layout.lua")
local layout=assert(source:match("(local ACTION_BAR_LAYOUT = .-)\n%-%- Check the authored"))
local Layout={};assert(load("local Layout=...\n"..layout))(Layout)
local buffX,buffY=source:match('CONTROLLER_HELPFUL_RULE = { id = "player%-buff", x = ([%d.]+), y = ([%d.]+) }')
assert(buffX and buffY);buffX,buffY=tonumber(buffX)/100,tonumber(buffY)/100
local style={buttonSize=42,buttonGap=5,artOverscan=2,iconInset=4,assets={frame="sample.tga",checked="checked.tga",flash="flash.tga"}}
local secret={}
local combat=false
function InCombatLockdown() return combat end
local visible,ready,events,subscribed=true,true,0,0
local Panel={activePhase="H"}
function Panel:CloseControllerPreview() end
local Logres={Layout=Layout,Theme={action=style},ControllerFoundation={CanPreview=function() return ready end}}
function Logres:SubscribePreferences(fn) subscribed=subscribed+1;self.listener=fn;return function() subscribed=subscribed-1 end end
local objects={}
local function frame(kind,parent,template)
    assert(template==nil or template=="UIPanelButtonTemplate" or template=="CooldownFrameTemplate","native/secure frame forbidden")
    local o={kind=kind,parent=parent,shown=true,scripts={},events={},points={},alpha=1}
    objects[#objects+1]=o
    local m={}
    for _,k in ipairs({"SetAllPoints","SetFrameStrata","EnableMouse","SetColorTexture","SetTexCoord","SetTexture","SetTextColor","SetWidth","SetHeight","SetWordWrap","SetFont","SetVertexColor","SetDrawBling","SetDrawEdge","SetCooldownFromDurationObject"}) do m[k]=function() end end
    function m:SetTexture(v) self.texture=v end
    function m:SetAtlas(v) self.atlas=v end
    function m:SetVertexColor(...) self.color={...} end
    function m:SetCooldownFromDurationObject(v,clear) assert(combat==false or allowCombatTransfer,"unexpected combat setter");self.duration=v;assert(clear==true) end
    function m:GetFont() return "Fonts\\FRIZQT__.TTF",12,"" end
    function m:GetFrameLevel() return self.level or 0 end
    function m:SetFrameLevel(v) self.level=v end
    function m:SetSize(w,h) self.w=w;self.h=h end
    function m:GetWidth() return self.w end
    function m:GetHeight() return self.h end
    function m:GetLeft() return self.left or 0 end
    function m:GetTop() return self.top or self.h end
    function m:GetCenter() return self.cx,self.cy end
    function m:GetEffectiveScale() return (self.scale or 1)*(self.parent and self.parent:GetEffectiveScale() or 1) end
    function m:HookScript(k,fn)
        local prior=self.scripts[k];self.scripts[k]=function(...) if prior then prior(...) end;fn(...) end
    end
    function m:SetText(s) self.text=s end
    function m:SetAlpha(a) self.alpha=a end
    function m:IsShown() return self.shown end
    function m:Show() self.shown=true end
    function m:Hide() if not self.shown then return end;self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self) end end
    function m:SetShown(v) if v then self:Show() else self:Hide() end end
    function m:ClearAllPoints() self.points={} end
    function m:SetPoint(...) self.points[#self.points+1]={...} end
    function m:SetScript(k,fn) self.scripts[k]=fn end
    function m:RegisterEvent(k) if not self.events[k] then events=events+1;self.events[k]=true end end
    function m:UnregisterAllEvents() for _ in pairs(self.events) do events=events-1 end;self.events={} end
    function m:CreateTexture(_,layer,_,sublevel) local t=frame("Texture",self);t.drawLayer=layer;t.sublevel=sublevel;return t end
    function m:SetBlendMode(mode) self.blend=mode end
    function m:CreateFontString() return frame("FontString",self) end
    return setmetatable(o,{__index=m})
end
local root=frame("UIParent");root.w,root.h=1920,1080;root.scale=.8
Panel.frame=frame("Frame",root);Panel.frame.scale=1.25
local anchorKeys={secondary="secondaryActions",primary="primaryActions",bar4="bar4Actions",utility="utilityActions",bar5="bar5Actions",pet="classPet"}
local anchors={}
for _,key in pairs(anchorKeys) do anchors[key]=frame("Frame",root) end
function Layout.GetAnchor(key) return anchors[key] end
local function configure(w,h)
    root.w,root.h=w,h;root.left,root.top=17,h+23
    for key,name in pairs(anchorKeys) do
        local spec=key=="pet" and {xPercent=9,yPercent=50} or Layout.GetActionBarSpec(key)
        local a=anchors[name];a.cx=root.left+w*spec.xPercent/100;a.cy=root.top-h*spec.yPercent/100
    end
end
local p=file("Logres/Dev/Panel.lua")
local body=assert(p:match("(%-%- P0634: inert controller action layout preview.-)%-%- End P0634 controller action layout preview%."))
local plan,positions,basePlan,uniformPlan,refinedPlan=assert(load("local Panel,Logres,UIParent,CreateFrame,mapOrdinary=...\n"..body.."\nreturn controllerLayoutPlan,controllerLayoutPositions,controllerLayoutBasePlan,controllerLayoutUniformPlan,controllerLayoutRefinedPlan"))(Panel,Logres,root,function(k,_,parent,t) return frame(k,parent,t) end,function(v) return v~=secret end)
for _,dims in ipairs({{1920,1080},{1600,900},{1917,1198},{1913,1198},{1536,960},{1280,720},{2560,1440},{3440,1440}}) do
    local w,h=table.unpack(dims);configure(w,h);local pos=assert(positions());local groups,why=refinedPlan(w,h,style,pos);assert(groups,why);assert(#groups==6)
    local base=assert(basePlan(w,h,style,pos))
    local uniform=assert(uniformPlan(w,h,style,pos))
    local prior={};local moved=0
    local reference
    for _,old in ipairs(base) do if old.key=="bar5" then reference=old.size*1.15*.95 end end
    assert(reference)
    for i,g in ipairs(groups) do
        local old=base[i];local factor=g.size/old.size
        local previous=uniform[i]
        assert(previous.key==g.key and previous.anchor==g.anchor)
        assert(g.x==previous.x and g.y==previous.y and g.dx==previous.dx and g.dy==previous.dy,"P0638 centres changed")
        for _,field in ipairs({"size","w","h","gap","art"}) do
            assert(math.abs(g[field]-previous[field]*.95)<.000001,"P0639 exact 5% reduction: "..field)
        end
        for k,t in ipairs(g.tiles) do
            assert(math.abs(t.x-previous.tiles[k].x*.95)<.000001 and math.abs(t.y-previous.tiles[k].y*.95)<.000001,"P0639 tile offset")
        end
        for k,c in ipairs(g.centres) do
            assert(math.abs(c.x-previous.centres[k].x*.95)<.000001 and math.abs(c.y-previous.centres[k].y*.95)<.000001,"P0639 label offset")
        end
        assert(math.abs(g.size-reference)<.000001,"every tile must match P0637 utility strip times .95")
        assert(g.anchor==old.anchor and math.abs(g.x-old.x-g.dx)<.001 and math.abs(g.y-old.y-g.dy)<.001,"anchor or offset mismatch")
        if g.key=="utility" or g.key=="bar5" then
            assert(g.x-g.w/2>=w*.65-.001,"utility left approved lane")
            -- P0647 full action-size row including scaled legacy overscan.
            local factor=reference/36
            assert(h*buffY+reference/2+2*factor+8<=g.y-g.h/2,"helpful row overlaps controller utility envelope")
            assert(w*buffX+4*reference+3*7*factor+2*factor<=w,"helpful row offscreen")
        else assert(g.x+g.w/2<=w*.48+.001,"combat/pet left approved lane") end
        if math.abs(g.dx)+math.abs(g.dy)>.001 then moved=moved+1 end
        assert(g.keyboardW==old.keyboardW and g.keyboardH==old.keyboardH,"guide changed")
        assert(math.abs(g.w-old.w*factor)<.001 and math.abs(g.h-old.h*factor)<.001)
        assert(math.abs(g.gap-old.gap*factor)<.001 and math.abs(g.art-old.art*factor)<.001)
        assert(math.abs(g.gap-reference*style.buttonGap/style.buttonSize)<.001 and math.abs(g.art-reference*style.artOverscan/style.buttonSize)<.001)
        for k,t in ipairs(g.tiles) do
            assert(math.abs(t.x-old.tiles[k].x*factor)<.001 and math.abs(t.y-old.tiles[k].y*factor)<.001)
        end
        local spec=g.key=="pet" and {xPercent=9,yPercent=50} or Layout.GetActionBarSpec(g.key)
        assert(math.abs(g.x-g.dx-w*spec.xPercent/100)<.001 and math.abs(g.y-g.dy-h*spec.yPercent/100)<.001,"anchor drift")
        assert(g.anchor==anchors[anchorKeys[g.key]])
        assert(g.x-g.w/2>=2.99 and g.y-g.h/2>=2.99 and g.x+g.w/2<=w-2.99 and g.y+g.h/2<=h-2.99,"bounds")
        assert(#g.tiles==((g.key=="bar5" or g.key=="pet") and 6 or 8));assert(g.size>=16)
        if g.key=="pet" then
            local wanted={{0,-1},{1,-1},{1,0},{0,1},{-1,1},{-1,0}}
            for i,t in ipairs(g.tiles) do
                assert(math.abs(t.x-wanted[i][1]*(g.size+g.gap))<.001 and math.abs(t.y-wanted[i][2]*(g.size+g.gap))<.001,"pet sector order")
            end
            assert(g.centres[1].x==0 and g.centres[1].y==0)
        end
        local pts={};for _,t in ipairs(g.tiles) do
            assert(math.abs(t.x)+g.size/2+g.art<=g.w/2+.001 and math.abs(t.y)+g.size/2+g.art<=g.h/2+.001)
            for _,q in ipairs(pts) do assert(math.abs(t.x-q.x)>=g.size-.001 or math.abs(t.y-q.y)>=g.size-.001,"tile overlap") end
            pts[#pts+1]=t
        end
        for _,q in ipairs(prior) do assert(math.abs(g.x-q.x)>=(g.w+q.w)/2+1.99 or math.abs(g.y-q.y)>=(g.h+q.h)/2+1.99,"group overlap") end
        prior[#prior+1]=g
    end
    if w==1920 or w==1917 or w==1280 then assert(moved>0,"expected local displacement") end
    -- P0652 actual shared live/preview plan: validate every tile, not
    -- the deliberately intersecting bounding boxes of the three groups.
    local touch,reason=plan(w,h,style,pos);assert(touch,reason)
    local map,all={},{}
    for _,g in ipairs(touch) do
        map[g.key]=g
        assert(math.abs(g.size-reference)<.000001,"P0652 preserved aura/box size")
        assert(g.anchor==pos[g.key].anchor and math.abs(g.x-g.dx-pos[g.key].x)<.001 and math.abs(g.y-g.dy-pos[g.key].y)<.001)
        assert(g.x-g.w/2>=2.99 and g.y-g.h/2>=2.99 and g.x+g.w/2<=w-2.99 and g.y+g.h/2<=h-2.99)
        if g.key=="utility" or g.key=="bar5" then
            assert(g.x-g.w/2>=w*.65-.001)
            local factor=reference/36
            assert(h*buffY+reference/2+2*factor+8<=g.y-g.h/2,"P0652 aura clearance")
        else assert(g.x+g.w/2<=w*.48+.001) end
        if g.key=="pet" or g.key=="bar5" then
            local old;for _,o in ipairs(groups) do if o.key==g.key then old=o end end
            assert(g.w==old.w and g.h==old.h and g.art==old.art and g.gap==old.gap)
            for k,t in ipairs(g.tiles) do assert(t.x==old.tiles[k].x and t.y==old.tiles[k].y) end
        else assert(g.touchLayout and g.gap==0 and g.art==0 and #g.tiles==8) end
        for i,t in ipairs(g.tiles) do
            assert(t.index==i,"binding index changed")
            local node={x=g.x+t.x,y=g.y+t.y,art=g.art,key=g.key}
            for _,q in ipairs(all) do
                assert(math.abs(node.x-q.x)>=reference+node.art+q.art-.001 or math.abs(node.y-q.y)>=reference+node.art+q.art-.001,"P0652 rendered tile overlap:"..g.key..":"..q.key)
            end
            all[#all+1]=node
        end
    end
    local function contact(a,i,b,j)
        local u,v=map[a],map[b];local p,q=u.tiles[i],v.tiles[j]
        assert(math.abs(math.abs(u.x+p.x-v.x-q.x)-reference)<.001 and math.abs(math.abs(u.y+p.y-v.y-q.y)-reference)<.001,"P0652 exact corner contact:"..a..":"..b)
    end
    contact("secondary",8,"primary",2)
    contact("bar4",8,"primary",6)
    contact("secondary",3,"bar4",1)
    contact("bar4",3,"bar4",6)
    contact("bar4",4,"bar4",5)
    local function centre(key,i) local g=map[key];return g.x+g.centres[i].x,g.y+g.centres[i].y end
    local x,y=centre("secondary",1)
    assert(math.abs(x-1.5*reference-3)<.001,"P0653 left edge")
    assert(math.abs(y+7.5*reference-(h-3))<.001,"P0653 bottom edge")
    for _,row in ipairs({{"secondary",2,0,3},{"bar4",1,3,1},{"bar4",2,5,3},{"primary",1,1,6},{"primary",2,4,6}}) do
        local cx,cy=centre(row[1],row[2]);assert(math.abs(cx-x-row[3]*reference)<.001 and math.abs(cy-y-row[4]*reference)<.001,"P0652 fixed sketch lattice")
    end
    local secure,why=plan(w,h,style,pos,1.25);assert(secure,why)
    local secured={};for _,g in ipairs(secure) do secured[g.key]=g end
    local p=secured.pet;assert(p.radialRatio==1.25 and p.size==reference and p.radialPitch>p.size)
    assert(p.x-p.w/2>=2.99 and p.y-p.h/2>=2.99 and p.x+p.w/2<=w*.48+.001 and p.y+p.h/2<=h-2.99)
    for _,key in ipairs({"secondary","bar4","primary"}) do
        local g=secured[key];assert(g.x==map[key].x and g.y==map[key].y,"P0655 action corner changed")
        assert(math.abs(g.x-p.x)>=(g.w+p.w)/2+2.98 or math.abs(g.y-p.y)>=(g.h+p.h)/2+2.98,"P0655 pet clearance")
    end
    local ux,uy=centre("utility",1);local vx,vy=centre("utility",2)
    assert(math.abs(vx-ux-3*reference)<.001 and uy==vy)

    print(string.format("P0639 %dx%d common tile:",w,h),table.concat((function() local a={} for i,g in ipairs(groups) do a[i]=g.key.."="..string.format("%.2f (%.1f,%.1f)",g.size,g.dx,g.dy) end return a end)()," "))
end
configure(640,480);assert(not plan(640,480,style,assert(positions())));assert(not plan(0,0,style));assert(not plan(0/0,1080,style))
configure(1920,1080)
-- Move an actual owned anchor independently of its authored percent;
-- preview must follow it, not a second nominal-coordinate table.
local a=anchors.primaryActions;a.cy=a.cy+15
local pos=assert(positions());local g=assert(plan(1920,1080,style,pos));assert(math.abs(g[2].y-g[2].dy-795)<.001)
configure(1920,1080)
a.cx=secret;assert(not positions());configure(1920,1080)
a.scale=0;assert(not positions());a.scale=nil
local save=anchors.classPet;anchors.classPet=nil;assert(not positions());anchors.classPet=save
ready=false;assert(not Panel:OpenControllerLayoutPreview());ready=true
Panel.activePhase="P";assert(not Panel:OpenControllerLayoutPreview());Panel.activePhase="H"
root.w=secret;assert(not Panel:OpenControllerLayoutPreview());root.w=1920
assert(Panel:OpenControllerLayoutPreview());local v=Panel.controllerLayoutPreview;assert(v.shown and events==6 and subscribed==1)
assert(v.groups.primary.alpha==1 and v.groups.secondary.alpha==.85 and v.groups.bar4.alpha==.85 and v.groups.pet.alpha==.85)
-- Regression: panel has the real 1.25x P0620 scale; canvas must use root
-- scale; guides remain at zero and groups receive only the planned local offset.
assert(v.parent==root and v:GetEffectiveScale()==root:GetEffectiveScale())
assert(Panel.frame:GetEffectiveScale()~=v:GetEffectiveScale())
local expected=assert(plan(1920,1080,style,assert(positions())))
local byKey={};for _,g in ipairs(expected) do byKey[g.key]=g end
for key,group in pairs(v.groups) do
    local anchor=anchors[anchorKeys[key]]
    local g=byKey[key];for _,tile in ipairs(group.tiles) do assert(tile.w==g.size and tile.h==g.size and tile.w==byKey.bar5.size,"rendered tile parity") end;local pt=group.points[1];assert(pt[1]=="CENTER" and pt[2]==anchor and pt[3]=="CENTER" and pt[4]==g.dx and pt[5]==-g.dy)
    pt=v.guides[key].points[1];assert(pt[1]=="CENTER" and pt[2]==anchor and pt[3]=="CENTER" and pt[4]==0 and pt[5]==0)
end
assert(#v.groups.pet.tiles==6 and v.groups.pet.labels[1].text=="Pet")
local function checkModifierLabels(view,plan)
    local captions={secondary="L2",bar4="R2",utility="R2+L2"}
    for _,g in ipairs(plan) do
        local group=view.groups[g.key]
        if captions[g.key] then
            for i,label in ipairs(group.labels) do
                local point=label.points[1]
                assert(label.shown and label.text==captions[g.key],"P0654 modifier identity")
                assert(point[1]=="CENTER" and point[2]==group and point[3]=="CENTER" and point[4]==g.centres[i].x and point[5]==-g.centres[i].y,"P0654 centre anchor")
            end
        elseif g.key=="primary" then
            for _,label in ipairs(group.labels) do assert(not label.shown,"P0654 primary stays unlabelled") end
        end
    end
end
checkModifierLabels(v,expected)
-- Same view factory/painter accepts real model rows without mock residue.
local visual=Logres.ControllerHUDVisual;local duration={}
local live=frame("Frame",root);visual.Build(live,style);visual.ApplyPlan(live,assert(visual.Plan()),style)
checkModifierLabels(live,assert(visual.Plan()))
visual.Paint(live,{primary={{texture=123456,count="3",glyph="gamepad-ps-dpadleft-normal",duration=duration,active=true,color={.95,.28,.24}},[5]={label="Use",glyph="gamepad-ps-buttonsquare-normal"}},pet={[6]={texture=654321,active=true}}})
local first=live.groups.primary.tiles[1];assert(first.w==v.groups.primary.tiles[1].w and first.icon.texture==123456 and first.count.text=="3" and first.cooldown.duration==duration and first.cooldown.shown and first.active.shown)
combat=true;visual.Paint(live,{primary={{texture=123456,duration=duration}}});assert(not first.cooldown.shown)
local transfers=0;local opaque=setmetatable({}, {__index=function() error("inspected") end,__tostring=function() error("formatted") end})
C_ActionBar={GetActionCooldownDuration=function(slot) assert(slot==1001);transfers=transfers+1;return opaque end}
allowCombatTransfer=true
visual.Paint(live,{primary={{texture=123456,slot=1001,combatCooldown=true}}})
assert(first.cooldown.duration==opaque and first.cooldown.shown and transfers==1 and live.combatCooldownTransfers==1)
allowCombatTransfer=false
combat=false;visual.Paint(live,{primary={{texture=123456,duration=duration,count="3",glyph="gamepad-ps-dpadleft-normal",active=true,color={.95,.28,.24}},[5]={label="Use",glyph="gamepad-ps-buttonsquare-normal"}},pet={[6]={texture=654321,active=true}}})
assert(not live.groups.primary.tiles[2].shown and live.groups.primary.tiles[5].label.text=="Use")
assert(not live.groups.utility.shown and not live.groups.pet.tiles[1].shown and live.groups.pet.tiles[6].icon.texture==654321)
assert(first.glyph.shown and first.glyph.atlas=="gamepad-ps-dpadleft-normal" and first.key.text=="")
visual.Highlight(live,"bar4");assert(live.groups.bar4.tiles[1].layerFocus[1].shown and not first.layerFocus[1].shown)
visual.Highlight(live,"primary");assert(first.layerFocus[1].shown and not live.groups.bar4.tiles[1].layerFocus[1].shown)
assert(#first.layerFocus==4 and first.layerFocus[1].drawLayer=="OVERLAY" and first.layerFocus[1].shown)
assert(first.glyph.w==first.w*.68 and first.glyph.h==first.h*.68)
assert(#first.pressFeedback==5 and first.pressFeedback[1].drawLayer=="ARTWORK" and not first.pressFeedback[1].shown)
visual.Pressed(live,"primary",1,true)
for _,region in ipairs(first.pressFeedback) do assert(region.shown) end
assert(first.layerFocus[1].shown and first.active.shown and first.cooldown.shown and first.glyph.shown)
assert(not live.groups.primary.tiles[2].pressFeedback[1].shown)
visual.Highlight(live,"bar4");assert(not first.layerFocus[1].shown and first.pressFeedback[1].shown)
visual.Pressed(live,"primary",1,false);assert(not first.pressFeedback[1].shown)
visual.Pressed(live,"primary",1,true);visual.ClearPressed(live);assert(not first.pressFeedback[1].shown)
visual.Highlight(live,nil);assert(not first.layerFocus[1].shown and first.active.shown and first.glyph.shown)
visual.Paint(live,{primary={{texture=123457}}});assert(first.icon.texture==123457 and first.count.text=="" and not first.cooldown.shown and not first.active.shown and not first.glyph.shown and not live.groups.pet.shown)

local controls={};for _,f in ipairs(objects) do if f.kind=="Button" then controls[f.text]=f end end
controls.L2.scripts.OnClick();assert(v.groups.secondary.alpha==1 and v.groups.bar4.alpha==.85)
controls.R2.scripts.OnClick();assert(v.groups.bar4.alpha==1 and v.groups.secondary.alpha==.85)
controls.Both.scripts.OnClick();assert(v.groups.utility.alpha==1)
controls.Rest.scripts.OnClick();for _,g in pairs(v.groups) do assert(g.alpha==0) end
controls.Boxes.scripts.OnClick();for _,g in pairs(v.guides) do assert(g.shown) end
controls.Close.scripts.OnClick();assert(not v.shown and events==0 and subscribed==0)
local count=#objects;assert(Panel:OpenControllerLayoutPreview());assert(#objects==count and events==6 and subscribed==1)
v.scripts.OnEvent(v,"PLAYER_REGEN_DISABLED");assert(not v.shown and events==0 and subscribed==0)
assert(Panel:OpenControllerLayoutPreview());Logres.listener({immersionEnabled=false});assert(not v.shown and events==0 and subscribed==0)
assert(Panel:OpenControllerLayoutPreview());Panel.frame:Hide();assert(not v.shown and events==0 and subscribed==0)
Panel.frame:Show();assert(Panel:OpenControllerLayoutPreview());Panel:CloseControllerLayoutPreview();assert(not v.shown and events==0 and subscribed==0)
print("P0634/P0635 actual-source controller preview geometry/lifecycle/scale/pet PASS")
