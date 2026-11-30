-- Actual source, ordinary scalar API and addon-owned mock widgets only.
local root = arg[1] or "."
local Logres = {}
local frames, methods = {}, {}
local function widget(parent)
    local w = setmetatable({parent=parent, shown=true, scripts={}}, {__index=methods})
    frames[#frames+1] = w
    return w
end
function methods:Hide() self.shown=false; if self.scripts.OnHide then self.scripts.OnHide(self) end end
function methods:Show() self.shown=true end
function methods:IsShown() return self.shown end
function methods:SetSize(w,h) self.width,self.height=w,h end
function methods:SetPoint(...) self.point={...} end
function methods:SetAllPoints(...) self.allPoints={...} end
function methods:SetFrameStrata(s) self.strata=s end
function methods:SetAlpha(v) self.alpha=v end
function methods:SetMovable(v) self.movable=v end
function methods:SetClampedToScreen(v) self.clamped=v end
function methods:SetTexture(t) self.texture=t end
function methods:SetTexCoord(...) self.coords={...} end
function methods:SetText(t) self.text=t end
function methods:SetTextColor(...) self.color={...} end
function methods:SetScript(event,fn) self.scripts[event]=fn end
function methods:SetEnabled(v) self.enabled=v end
function methods:RegisterForDrag(v) self.dragButton=v end
function methods:StartMoving() self.moving=true end
function methods:StopMovingOrSizing() self.moving=false end
function methods:EnableMouse(v) self.mouse=v end
function methods:EnableMouseWheel(v) self.wheel=v end
function methods:CreateTexture(...) return widget(self) end
function methods:CreateFontString(...) return widget(self) end
UIParent=widget()
function CreateFrame(_,_,parent) return widget(parent) end
local touched=0
local secret={}
function issecretvalue(value) return rawequal(value,secret) end
Minimap=setmetatable({}, {__index=function(_,key)
    local getters={GetZoom=function() touched=touched+1;return 2 end,
        GetZoomLevels=function() touched=touched+1;return 6 end,
        GetEffectiveScale=function() touched=touched+1;return 0.8 end}
    assert(getters[key],"native mutation or unexpected read: "..key)
    return getters[key]
end})
GetBuildInfo=function() touched=touched+1;return "1.60.1","71139" end
C_Map={GetBestMapForUnit=function(unit) assert(unit=="player");touched=touched+1;return 1436 end}
C_Minimap={GetViewRadius=function() touched=touched+1;return 50 end,
    GetNumTrackingTypes=function() touched=touched+1;return 8 end}
C_CVar={GetCVarBool=function(key) assert(key=="rotateMinimap");touched=touched+1;return false end}
assert(loadfile(root.."/Logres/Media/Theme.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/UI/PanelSurface.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/Navigation/MinimapPreview.lua"))("Logres",Logres)
local p=Logres.MinimapPreview
assert(#frames==1 and touched==0 and not p.root)
assert(p:Toggle())
assert(p.root.shown and p.root.alpha==0.75 and p.root.clamped and p.root.movable)
assert(#p.surface==10 and p.viewport.wheel and p.viewport.mouse and p.zoom==0)
assert(p.title.text=="Map preview" and p.note.text:find("not live navigation"))
assert(not p.minus.enabled and p.plus.enabled and p.terrain.coords[1]==0)
assert(not p:Render({kind="live",texture=p.terrain.texture,zoom=1}))
assert(not p:Render({kind="fixture",texture=p.terrain.texture,zoom=99}))
local before=#frames
for i=1,10 do p.viewport.scripts.OnMouseWheel(p.viewport,1) end
assert(p.zoom==4 and p.terrain.coords[1]==0.25 and not p.plus.enabled)
for i=1,10 do p.minus.scripts.OnClick() end
assert(p.zoom==0 and p.terrain.coords[1]==0 and not p.minus.enabled)
local grip
for _,f in ipairs(frames) do if f.dragButton then grip=f end end
assert(grip and grip.dragButton=="LeftButton")
grip.scripts.OnDragStart();assert(p.root.moving and p.dragging)
p.close.scripts.OnClick();assert(not p.root.shown and not p.root.moving and not p.dragging)
p:StepZoom(1);assert(p.zoom==0)
assert(p:Toggle());assert(#frames==before and p.root.shown)
assert(p:Toggle());assert(not p.root.shown and touched==0)
local lines={}
local function emit(line) lines[#lines+1]=line end
p:Probe(emit)
local text=table.concat(lines,"\n")
for _,value in ipairs({"build=71139","mapID=1436","radiusYards=50","zoom=2","zoomLevels=6","effectiveScale=0.8","rotateMinimap=false","trackingTypes=8","range=consistent","NOT PROVEN"}) do
    assert(text:find(value,1,true),value)
end
assert(touched==8 and not p.root.shown and #frames==before)
-- A deliberately nonprintable secret: must never be formatted or inspected.
setmetatable(secret,{__tostring=function() error("secret formatted") end})
C_Minimap.GetViewRadius=function() return secret end
C_Map.GetBestMapForUnit=function() error("bad api") end
C_CVar.GetCVarBool=function() return nil end
Minimap={GetZoom=function() return 0/0 end,GetZoomLevels=function() return "six" end}
lines={};p:Probe(emit);text=table.concat(lines,"\n")
for _,value in ipairs({"radiusYards=restricted-or-unverified","mapID=unavailable","rotateMinimap=missing","zoom=out-of-range","zoomLevels=unexpected-type","effectiveScale=unavailable","range=unverified"}) do
    assert(text:find(value,1,true),value)
end
issecretvalue=nil;lines={};p:Probe(emit);assert(table.concat(lines,"\n"):find("build=restricted-or-unverified",1,true))
print("P0524 actual-source shell, fixture zoom, drag/close and guarded read-only API probe PASS")
