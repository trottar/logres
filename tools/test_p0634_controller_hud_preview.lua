-- Actual-source layout and inert preview lifecycle, no compiled-client claim.
local repo=assert(arg[1])
local function file(path) local f=assert(io.open(repo.."/"..path));local s=f:read("*a");f:close();return s end
local source=file("Logres/Integration/Layout.lua")
local layout=assert(source:match("(local ACTION_BAR_LAYOUT = .-)\n%-%- Check the authored"))
local Layout={};assert(load("local Layout=...\n"..layout))(Layout)
local style={buttonSize=42,buttonGap=5,artOverscan=2,iconInset=4,assets={frame="sample.tga"}}
local secret={}
local visible,ready,events,subscribed=true,true,0,0
local Panel={activePhase="H"}
function Panel:CloseControllerPreview() end
local Logres={Layout=Layout,Theme={action=style},ControllerFoundation={CanPreview=function() return ready end}}
function Logres:SubscribePreferences(fn) subscribed=subscribed+1;self.listener=fn;return function() subscribed=subscribed-1 end end
local objects={}
local function frame(kind,parent,template)
    assert(template==nil or template=="UIPanelButtonTemplate","native/secure frame forbidden")
    local o={kind=kind,parent=parent,shown=true,scripts={},events={},points={},alpha=1}
    objects[#objects+1]=o
    local m={}
    for _,k in ipairs({"SetAllPoints","SetFrameStrata","EnableMouse","SetColorTexture","SetTexCoord","SetTexture","SetTextColor","SetWidth","SetWordWrap","SetFont"}) do m[k]=function() end end
    function m:GetFont() return "Fonts\\FRIZQT__.TTF",12,"" end
    function m:GetFrameLevel() return self.level or 0 end
    function m:SetFrameLevel(v) self.level=v end
    function m:SetSize(w,h) self.w=w;self.h=h end
    function m:GetWidth() return self.w end
    function m:GetHeight() return self.h end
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
    function m:CreateTexture() return frame("Texture",self) end
    function m:CreateFontString() return frame("FontString",self) end
    return setmetatable(o,{__index=m})
end
Panel.frame=frame("Frame");local root=frame("UIParent");root.w,root.h=1920,1080
local p=file("Logres/Dev/Panel.lua")
local body=assert(p:match("(%-%- P0634: inert controller action layout preview.-)%-%- End P0634 controller action layout preview%."))
local plan=assert(load("local Panel,Logres,UIParent,CreateFrame,mapOrdinary=...\n"..body.."\nreturn controllerLayoutPlan"))(Panel,Logres,root,function(k,_,parent,t) return frame(k,parent,t) end,function(v) return v~=secret end)
for _,dims in ipairs({{1920,1080},{1600,900},{1917,1198},{1280,720},{2560,1440},{3440,1440}}) do
    local w,h=table.unpack(dims);local groups,why=plan(w,h,style);assert(groups,why);assert(#groups==5)
    local prior={}
    for _,g in ipairs(groups) do
        local spec=Layout.GetActionBarSpec(g.key)
        assert(g.x==w*spec.xPercent/100 and g.y==h*spec.yPercent/100,"centre drift")
        assert(g.x-g.w/2>=2.99 and g.y-g.h/2>=2.99 and g.x+g.w/2<=w-2.99 and g.y+g.h/2<=h-2.99,"bounds")
        assert(#g.tiles==(g.key=="bar5" and 6 or 8));assert(g.size>=16)
        local pts={};for _,t in ipairs(g.tiles) do
            assert(math.abs(t.x)+g.size/2+g.art<=g.w/2+.001 and math.abs(t.y)+g.size/2+g.art<=g.h/2+.001)
            for _,q in ipairs(pts) do assert(math.abs(t.x-q.x)>=g.size-.001 or math.abs(t.y-q.y)>=g.size-.001,"tile overlap") end
            pts[#pts+1]=t
        end
        for _,q in ipairs(prior) do assert(math.abs(g.x-q.x)>=(g.w+q.w)/2+1.99 or math.abs(g.y-q.y)>=(g.h+q.h)/2+1.99,"group overlap") end
        prior[#prior+1]=g
    end
end
assert(not plan(640,480,style));assert(not plan(0,0,style));assert(not plan(0/0,1080,style))
ready=false;assert(not Panel:OpenControllerLayoutPreview());ready=true
Panel.activePhase="P";assert(not Panel:OpenControllerLayoutPreview());Panel.activePhase="H"
root.w=secret;assert(not Panel:OpenControllerLayoutPreview());root.w=1920
assert(Panel:OpenControllerLayoutPreview());local v=Panel.controllerLayoutPreview;assert(v.shown and events==6 and subscribed==1)
assert(v.groups.primary.alpha==1 and v.groups.secondary.alpha==.85 and v.groups.bar4.alpha==.85)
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
print("P0634 actual-source controller preview geometry/lifecycle PASS")
