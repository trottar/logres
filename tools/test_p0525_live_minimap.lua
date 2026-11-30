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

function methods:GetPoint(i) assert(i==1);return table.unpack(self.point,1,5) end
function methods:GetNumPoints() return self.point and 1 or 0 end
function methods:ClearAllPoints() self.point=nil end
function methods:GetParent() return self.parent end
function methods:GetAlpha() return self.alpha or 1 end
function methods:SetScale(v) self.scale=v end
function methods:GetScale() return self.scale or 1 end
function methods:GetFrameStrata() return self.strata or "LOW" end
function methods:SetFrameLevel(v) self.level=v end
function methods:GetFrameLevel() return self.level or 1 end
function methods:GetWidth() return self.width end
function methods:GetHeight() return self.height end
function methods:GetCenter() return self.cx or 500,self.cy or 400 end
function methods:IsProtected() return self.protected or false end
function methods:IsForbidden() return false end
function methods:RegisterEvent(e) end
function methods:RegisterUnitEvent(e) end
function methods:UnregisterAllEvents() end
local locked,immersion=false,true
function InCombatLockdown() return locked end
local secret=setmetatable({}, {__tostring=function() error("secret formatted") end})
function issecretvalue(v) return rawequal(v,secret) end
UIParent:SetSize(1000,800)
MinimapCluster=widget(UIParent)
MinimapCluster:SetSize(256,256)
MinimapCluster:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-12,-30)
MinimapCluster:SetAlpha(0.92)
MinimapCluster:SetScale(0.8)
MinimapCluster:SetFrameStrata("LOW")
MinimapCluster:SetFrameLevel(7)
Minimap=widget(MinimapCluster)
Minimap.z=0
function Minimap:GetZoom() return self.z end
function Minimap:GetZoomLevels() return 6 end
function Minimap:SetZoom(z) assert(not locked and z>=0 and z<=5);self.z=z end
local native
Logres.db={meta={}}
Logres.Layout={Bind=function() end}
function Logres:GetPreference(k) assert(k=="immersionEnabled");return immersion end
function Logres:RegisterModule(name,def)
    assert(name=="NativeAccess"); native=def
    function def:IsEnabled() return true end
    function def:SubscribePreferences() end
    function def:OwnCleanup() end
    return def
end
function Logres:GetModule(name) assert(name=="NativeAccess");return native end
function Logres:RegisterEvent() end
assert(loadfile(root.."/Logres/Media/Theme.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/UI/PanelSurface.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/Navigation/MinimapPreview.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/Immersion/NativeAccess.lua"))("Logres",Logres)
native:OnInitialize();native:OnEnable()
local cluster=MinimapCluster
local function stockLayout()
    assert(cluster.point[1]=="TOPRIGHT" and cluster.point[2]==UIParent and cluster.point[3]=="TOPRIGHT")
    assert(cluster.point[4]==-12 and cluster.point[5]==-30)
    assert(cluster.alpha==0.92 and cluster.scale==0.8 and cluster.strata=="LOW" and cluster.level==7)
end
assert(not cluster.shown and native.snapshots.navigation)
-- Fixture and live must be distinct even if fixture has already rendered.
local preview=Logres.MinimapPreview
assert(preview:Toggle());local fixtureRoot=preview.root
assert(native:ToggleLiveMinimap("fixture"))
local s=native.liveMapShell
assert(s.root~=fixtureRoot and not fixtureRoot.shown and s.root.shown and s.root.alpha==0.75)
assert(fixtureRoot.width==360 and fixtureRoot.height==310)
assert(preview.viewport.width==328 and preview.viewport.height==221)
assert(s.root.width==360 and s.root.height==417 and s.viewport.width==328 and s.viewport.height==328)
assert(cluster.scale==328/256 and cluster.scale>221/256)
assert(cluster.scale*cluster.width<=s.viewport.width and cluster.scale*cluster.height<=s.viewport.height)
assert(s.root.point[4]==290 and s.root.point[5]==460)
local debug=native:GetDebugStatus()
assert(debug.liveMinimapFitScale==328/256 and debug.liveMinimapViewWidth==328 and debug.liveMinimapViewHeight==328)
assert(debug.liveMinimapClusterWidth==256 and debug.liveMinimapClusterHeight==256)
assert(cluster.shown and cluster.point[2]==s.viewport and cluster.alpha==0.75)
assert(not s.terrain.shown and not s.viewport.mouse and not s.viewport.wheel and s.title.text=="Local map")
assert(s.zoomLabel.text=="1/6" and not s.minus.enabled and s.plus.enabled)
assert(not preview:Toggle())
for i=1,10 do s.plus.scripts.OnClick() end
assert(Minimap.z==5 and s.zoomLabel.text=="6/6" and not s.plus.enabled)
Minimap.z=2;native:OnNativeEvent("MINIMAP_UPDATE_ZOOM");assert(s.zoomLabel.text=="3/6")
local grip
for _,f in ipairs(frames) do if f.parent==s.root and f.dragButton then grip=f end end
assert(grip);grip.scripts.OnDragStart();assert(s.dragging and s.root.moving)
s.root.cx,s.root.cy=650,480;grip.scripts.OnDragStop()
assert(Logres.db.meta.minimapPosition.x==0.65 and Logres.db.meta.minimapPosition.y==0.6)
assert(not s.dragging and not s.root.moving)
locked=true; s.plus.scripts.OnClick();assert(Minimap.z==2)
s.close.scripts.OnClick();assert(s.root.shown and cluster.shown and native.liveMapLease)
locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");assert(not s.root.shown and not cluster.shown and not native.liveMapLease);stockLayout()
-- Combat opening is an intent only, and cancellation doesn't write layout.
locked=true;assert(not native:ToggleLiveMinimap("binding"));assert(not s.root.shown and native.liveMapRequested)
assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapRequested)
locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");assert(not s.root.shown);stockLayout()
assert(native:ToggleLiveMinimap("binding"));assert(s.root.point[4]==650 and s.root.point[5]==480)
-- Native stock access supersedes the live lease and restores exact layout.
assert(native:Toggle("navigation"));assert(cluster.shown and not s.root.shown);stockLayout()
assert(native:Toggle("navigation"));assert(not cluster.shown)
-- Protected and secret snapshot cases: visible stock fallback, no shell.
cluster.protected=true;assert(not native:ToggleLiveMinimap("binding"));assert(cluster.shown and not s.root.shown);stockLayout()
cluster.protected=false;assert(native:ToggleLiveMinimap("binding"));assert(not cluster.shown)
local getAlpha=cluster.GetAlpha;cluster.GetAlpha=function() return secret end
assert(not native:ToggleLiveMinimap("binding"));assert(cluster.shown and not s.root.shown)
cluster.GetAlpha=getAlpha;stockLayout();assert(native:ToggleLiveMinimap("binding"))
-- Setup failure after scale/alpha mutation restores every captured field.
local point=cluster.SetPoint
cluster.SetPoint=function(self,p,rel,...) if rel==s.viewport then error("setup fail") end;point(self,p,rel,...) end
assert(not native:ToggleLiveMinimap("binding"));assert(cluster.shown and not s.root.shown);stockLayout()
cluster.SetPoint=point;assert(native:ToggleLiveMinimap("binding"));assert(not cluster.shown)
-- Restore failure must not hide/strand the active native map or discard lease.
assert(native:ToggleLiveMinimap("binding"))
local scale=cluster.SetScale;cluster.SetScale=function() error("restore fail") end
assert(not native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and cluster.shown and s.root.shown)
cluster.SetScale=scale;native:OnNativeEvent("PLAYER_REGEN_ENABLED");assert(not native.liveMapLease and not cluster.shown and not s.root.shown);stockLayout()
-- Immersion OFF restores stock and closes the Logres shell.
assert(native:ToggleLiveMinimap("binding"));immersion=false;native:Reconcile("preference")
assert(cluster.shown and not s.root.shown and not native.liveMapLease);stockLayout()
assert(not native:ToggleLiveMinimap("binding"))
print("P0525 actual-source native cluster lease, distinct shell, zoom, saved drag, combat, fallback, rollback and OFF PASS")

-- P0526: fixed ring is an independent noninteractive texture lease.
immersion=true;native:Reconcile("preference")
MinimapBackdrop=widget(Minimap)
MinimapCompassTexture=widget(MinimapBackdrop)
local ring=MinimapCompassTexture
ring.atlas="UI-HUD-Minimap-Frame"
function ring:GetAtlas() return self.atlas end
function ring:GetObjectType() return "Texture" end
local control=widget(MinimapBackdrop);local underlay=widget(MinimapBackdrop)
underlay:Hide()
local function ringOpen()
    assert(native:ToggleLiveMinimap("binding"))
    assert(native.liveMapLease.trim and not ring.shown)
    assert(control.shown and not underlay.shown and MinimapBackdrop.shown and Minimap.shown)
end
ringOpen()
assert(native.liveMapTrimReason=="fixed-ring-hide-requested")
native:OnNativeEvent("CVAR_UPDATE", "unrelated")
assert(not ring.shown and native.liveMapLease)
native:OnNativeEvent("CVAR_UPDATE", secret)
assert(not ring.shown and native.liveMapLease)
locked=true;assert(not native:ToggleLiveMinimap("binding"));assert(not ring.shown and s.root.shown)
locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");assert(ring.shown and not s.root.shown);stockLayout()
ringOpen();ring.atlas="UI-HUD-Minimap-Frame-Pointer"
native:OnNativeEvent("CVAR_UPDATE", "rotateMinimap");assert(ring.shown and not native.liveMapLease);stockLayout()
-- Rotated pointer, unavailable or secret data must keep the working P0525 layout.
local function unchangedOpen(reason)
    assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapLease.trim and ring.shown)
    assert(native.liveMapTrimReason==reason);assert(native:ToggleLiveMinimap("binding"));assert(ring.shown);stockLayout()
end
unchangedOpen("not-fixed-ring")
ring.atlas=secret;unchangedOpen("ring-identity-unavailable")
ring.atlas="ui-hud-minimap-frame";ring.protected=true;unchangedOpen("ring-unavailable-or-restricted");ring.protected=false
ring.parent=cluster;unchangedOpen("ring-identity-unavailable");ring.parent=MinimapBackdrop
native.liveMapTrimEvent=false;unchangedOpen("rotation-event-unavailable");native.liveMapTrimEvent=true
ring:Hide();assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapLease.trim and not ring.shown)
assert(native:ToggleLiveMinimap("binding"));assert(not ring.shown);ring:Show()
-- Hide can fail after a partial write; restoration and fallback must survive.
local hide=ring.Hide;ring.Hide=function(self) hide(self);error("ring setup fail") end
assert(not native:ToggleLiveMinimap("binding"));assert(ring.shown and cluster.shown and not s.root.shown);stockLayout()
ring.Hide=hide;assert(native:ToggleLiveMinimap("binding"))
ringOpen();local show=ring.Show;ring.Show=function() error("ring restore fail") end
assert(not native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and s.root.shown and cluster.shown)
ring.Show=show;native:OnNativeEvent("PLAYER_REGEN_ENABLED");assert(ring.shown and not native.liveMapLease);stockLayout()
ringOpen();assert(native:Toggle("navigation"));assert(ring.shown and cluster.shown and not s.root.shown);stockLayout()
assert(native:Toggle("navigation"));ringOpen();immersion=false;native:Reconcile("preference")
assert(ring.shown and cluster.shown and not s.root.shown);stockLayout()
print("P0526 fixed-ring-only lease, preserved controls, rotation withdrawal, secret and unknown fallback, rollback and OFF PASS")

-- P0527: use only whole-cluster scaling with larger addon-owned live geometry.
immersion=true;native:Reconcile("preference")
-- Original P0526 fixture ended with stock visible; fold before trials.
if native.manualOpen.navigation then native:Toggle("navigation") end
Logres.db.meta.minimapPosition={x=0.99,y=0.99}
cluster:SetSize(300,240)
ringOpen()
assert(cluster.scale==328/300 and cluster.scale*cluster.height<=328)
assert(s.root.point[4]==820 and s.root.point[5]==800-417/2)
assert(native:ToggleLiveMinimap("binding"));stockLayout();assert(ring.shown)
cluster:SetSize(256,256)
local function rejectedSize()
    assert(not native:ToggleLiveMinimap("binding"))
    assert(native.liveMapReason=="stock-fallback-size" and not native.liveMapLease)
    assert(cluster.shown and not s.root.shown and ring.shown);stockLayout()
    assert(native:ToggleLiveMinimap("binding"))
end
UIParent:SetSize(1000,400);rejectedSize();UIParent:SetSize(1000,800)
local getWidth=s.viewport.GetWidth;s.viewport.GetWidth=function() return secret end
rejectedSize();s.viewport.GetWidth=getWidth
local getHeight=UIParent.GetHeight;UIParent.GetHeight=function() return secret end
rejectedSize();UIParent.GetHeight=getHeight
cluster:SetSize(100,100);rejectedSize();cluster:SetSize(256,256)
ringOpen();assert(cluster.scale==328/256);assert(native:ToggleLiveMinimap("binding"));stockLayout()
assert(ring.shown and not native.liveMapLease and not s.root.shown)
print("P0527 larger live-only viewport, guarded uniform fit, saved clamp, small/secret screen and scale fallback PASS")
