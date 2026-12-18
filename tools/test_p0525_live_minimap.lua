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
function methods:Show() self.shown=true; if self.scripts.OnShow then self.scripts.OnShow(self) end end
function methods:IsShown() return self.shown end
function methods:SetSize(w,h) self.width,self.height=w,h end
function methods:SetPoint(...) self.point={...} end
function methods:SetAllPoints(...) self.allPoints={...} end
function methods:SetFrameStrata(s) self.strata=s end
function methods:SetAlpha(v) self.alpha=v end
function methods:SetMovable(v) self.movable=v end
function methods:SetClampedToScreen(v) self.clamped=v end
function methods:SetTexture(t) self.texture=t;return true end
function methods:SetColorTexture(...) self.textureColor={...} end
function methods:SetRotation(v) self.rotation=v end
function methods:SetVertexColor(...) self.vertex={...} end
function methods:GetVertexColor() return table.unpack(self.vertex or {1,1,1,1}) end
function methods:SetTexCoord(...) self.coords={...} end
function methods:SetText(t) self.text=t end
function methods:SetJustifyH(v) self.justify=v end
function methods:SetFixedFrameStrata(v) self.fixedStrata=v end
function methods:SetMouseClickEnabled(v) self.clickEnabled=v end
function methods:IsMouseClickEnabled() return self.clickEnabled==true end
function methods:SetMouseMotionEnabled(v) self.motionEnabled=v end
function methods:IsMouseMotionEnabled() return self.motionEnabled==true end
function methods:SetPropagateMouseClicks(v) self.propagateClicks=v end
function methods:SetPropagateMouseMotion(v) self.propagateMotion=v end
function methods:SetParent(parent) self.parent=parent;self.strata=parent:GetFrameStrata();self.level=parent:GetFrameLevel()+1 end
function methods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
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
function methods:GetFont() return table.unpack(self.font or {"logres.ttf",16,""}) end
function methods:SetFont(path,size,flags) self.font={path,size,flags} end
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
local refusedEvent
function methods:RegisterEvent(e)
    if e==refusedEvent then return false end
    self.events=self.events or {};self.events[e]=true
end
function methods:RegisterUnitEvent(e) end
function methods:UnregisterAllEvents() self.events={} end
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
local native,xpModule
Logres.db={meta={}}
Logres.Layout={Bind=function() end}
local chartPrefs={}
function Logres:GetPreference(k) if k=="immersionEnabled" then return immersion end;return chartPrefs[k]~=false end
function Logres:GetChartTrackingPolicy() return {} end
function Logres:SetPreference(k,v) chartPrefs[k]=v end
function Logres:UncheckChartTracking() for _,k in ipairs({"ambientNPC_auction","ambientNPC_banker","ambientNPC_battle","ambientNPC_inn","chartMailbox","chartClassTrainer","chartProfessionTrainer","ambientNPC_repair","ambientNPC_stable","ambientNPC_flight","chartLowLevelQuests","chartOtherServices"}) do chartPrefs[k]=false end end
function Logres:RegisterModule(name,def)
    if name=="QuestXP" then xpModule=def;return def end
    assert(name=="NativeAccess"); native=def
    function def:IsEnabled() return true end
    function def:SubscribePreferences() end
    function def:OwnCleanup() end
    return def
end
function Logres:GetModule(name) if name=="QuestXP" then return xpModule end;assert(name=="NativeAccess");return native end
function Logres:RegisterEvent() end
assert(loadfile(root.."/Logres/Media/Theme.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/UI/PanelSurface.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/Quest/XP.lua"))("Logres",Logres)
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
assert(s.root.width==460 and s.root.height==405 and s.viewport.width==328 and s.viewport.height==328)
assert(cluster.scale==328/256 and cluster.scale>221/256)
assert(cluster.scale*cluster.width<=s.viewport.width and cluster.scale*cluster.height<=s.viewport.height)
assert(s.root.point[4]==290 and s.root.point[5]==460)
local debug=native:GetDebugStatus()
assert(debug.liveMinimapFitScale==328/256 and debug.liveMinimapViewWidth==328 and debug.liveMinimapViewHeight==328)
assert(debug.liveMinimapClusterWidth==256 and debug.liveMinimapClusterHeight==256)
assert(cluster.shown and cluster.point[2]==s.viewport and cluster.alpha==1)
assert(cluster.parent==UIParent and s.root.alpha==0.75)
assert(debug.liveMinimapRequestedAlpha==1 and debug.liveMinimapCapturedAlpha==0.92)
assert(not s.terrain.shown and not s.viewport.mouse and not s.viewport.wheel and s.title.text=="Local map")
assert(s.zoomLabel.text=="1/6" and not s.minus.enabled and s.plus.enabled)
assert(not preview:Toggle())
for i=1,10 do s.plus.scripts.OnClick() end
assert(Minimap.z==5 and s.zoomLabel.text=="6/6" and not s.plus.enabled)
Minimap.z=2;native:OnNativeEvent("MINIMAP_UPDATE_ZOOM");assert(s.zoomLabel.text=="3/6")
local grip=s.grip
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
local alphaStatus=native:GetDebugStatus()
assert(alphaStatus.liveMinimapRequestedAlpha==nil and alphaStatus.liveMinimapCapturedAlpha==nil)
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

-- P0620: proportional chart lease with matching owned marker coordinates.
;(function()
immersion=true;native:Reconcile("preference")
UIParent:SetSize(1600,1200)
local factor=1.25
Logres.Layout.GetControllerScaleFactor=function() return factor end
local overlay=Logres.LiveMinimapQuests
assert(overlay and overlay.SetControllerPresentationScale)
assert(native:ToggleLiveMinimap("binding"))
assert(s.root:GetScale()==1.25 and cluster:GetScale()==328/256*1.25)
assert(native.liveMapLease.fitScale==328/256 and native.liveMapLease.presentationScale==1.25)
assert(overlay.presentationScale==1.25)
assert(native:GetDebugStatus().controllerChartScale==1.25)
assert(s.root.point[5]*1.25>=405*1.25/2+360*1.25)
s.root.cx,s.root.cy=800/1.25,900/1.25
assert(native:SaveLiveMinimapPosition())
assert(Logres.db.meta.minimapPosition.x==.5 and Logres.db.meta.minimapPosition.y==.75)
factor=1;assert(s.root:GetScale()==1.25) -- no mid-lease resize
assert(native:ToggleLiveMinimap("binding"));stockLayout()
assert(s.root:GetScale()==1 and overlay.presentationScale==1)
assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapLease.presentationScale==1)
assert(native:ToggleLiveMinimap("binding"));stockLayout()
-- Setter changes the owned overlay then errors: rollback must clear pending.
local oldRoot=overlay.root;local fake=widget(UIParent);overlay.root=fake
local setter=fake.SetScale;local reject=true
fake.SetScale=function(self,v) setter(self,v);if reject then reject=false;error("scale refused after write") end end
assert(not overlay:SetControllerPresentationScale(1.25));assert(fake:GetScale()==1.25)
assert(overlay:SetControllerPresentationScale(1));assert(fake:GetScale()==1 and not overlay.presentationScalePending)
overlay.root=oldRoot
Logres.Layout.GetControllerScaleFactor=nil
UIParent:SetSize(1000,800);Logres.db.meta.minimapPosition={x=.65,y=.6};s.root.cx,s.root.cy=650,480
immersion=false;native:Reconcile("preference")
print("P0620 actual-source chart proportional scale, saved position, release and overlay partial write recovery PASS")
end)()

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
assert(s.root.point[4]==770 and s.root.point[5]==800-405/2)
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

-- P0528: real source, no guessed mask restore token, narrowly observed
-- native setter, optional exact getter, ordinary launchers and zone font.
local function named(parent,name,kind)
    local f=widget(parent);f.name=name;f.kind=kind
    function f:GetName() return self.name end
    function f:GetObjectType() return self.kind end
    return f
end
local addonA=named(Minimap,"LibDBIcon10_A","Button")
local addonHidden=named(Minimap,"LibDBIcon10_Hidden","Button");addonHidden:Hide()
local addonProtected=named(Minimap,"LibDBIcon10_Protected","Button");addonProtected.protected=true
local wrongParent=named(UIParent,"LibDBIcon10_Wrong","Button")
local unknown=named(Minimap,"UnknownButton","Button")
AddonCompartmentFrame=named(cluster,"AddonCompartmentFrame","DropdownButton")
local icons={A=addonA,Hidden=addonHidden,Protected=addonProtected,Wrong=wrongParent}
local names={"A","Hidden","Protected","Wrong",secret,"A"}
local lib={GetButtonList=function() return names end,GetMinimapButton=function(_,name) return icons[name] end}
LibStub={GetLibrary=function(_,name,silent) assert(name=="LibDBIcon-1.0" and silent);return lib end}
local zoneButton=named(cluster,"ZoneTextButton","Button");cluster.ZoneTextButton=zoneButton
MinimapZoneText=named(zoneButton,"MinimapZoneText","FontString")
local zone=MinimapZoneText;zone:SetSize(110,12);zone.font={"stock.ttf",10,"OUTLINE"}
function zone:GetFont() return table.unpack(self.font,1,3) end
function zone:SetFont(path,size,flags) self.font={path,size,flags} end
zone:SetText("Stormwind");zone:SetTextColor(0.1,1,0.1,1)
GameFontNormalLarge={GetFont=function() return "logres.ttf",16,"" end}
Minimap:SetSize(200,180)
function Minimap:GetEffectiveScale() return 0.6 end
function cluster:GetEffectiveScale() return 0.8 end
local square="Interface\\Buttons\\WHITE8X8"
local original="custom/stock-mask"
Minimap.mask=original
local callbacks, installs, writes={},0,0
local setupFail,restoreFail=false,false
function Minimap:SetMaskTexture(asset)
    assert(not locked)
    writes=writes+1;self.mask=asset
    if (setupFail and asset==square) or (restoreFail and asset==original) then error("injected mask setter failure") end
    for _,cb in ipairs(callbacks) do cb(self,asset) end
end
function hooksecurefunc(frame,key,cb)
    assert(frame==Minimap and key=="SetMaskTexture")
    installs=installs+1;callbacks[#callbacks+1]=cb
end
local function p528open()
    assert(native:ToggleLiveMinimap("binding"));assert(s.root.shown and not ring.shown)
    assert(zone.font[1]=="logres.ttf" and zone.font[2]==12 and zone.font[3]=="")
    assert(zone.text=="Stormwind" and zone.color[2]==1 and zoneButton.shown)
    assert(not addonA.shown and not AddonCompartmentFrame.shown and not addonHidden.shown)
    assert(addonProtected.shown and wrongParent.shown and unknown.shown and control.shown)
    local status=native:GetDebugStatus()
    assert(status.liveMinimapLauncherCount==2 and status.liveMinimapLauncherReason=="registry-partial")
    assert(status.liveMinimapTerrainWidth==200*(0.6/0.8)*(328/256))
    assert(status.liveMinimapZoneFontReason=="zone-font-requested")
end
local function p528restored()
    assert(not native.liveMapLease and not s.root.shown and ring.shown)
    assert(addonA.shown and AddonCompartmentFrame.shown and not addonHidden.shown)
    assert(addonProtected.shown and wrongParent.shown and unknown.shown and control.shown)
    assert(zone.font[1]=="stock.ttf" and zone.font[2]==10 and zone.font[3]=="OUTLINE")
    assert(zone.color[2]==1 and zone.text=="Stormwind" and zoneButton.shown)
    stockLayout()
end
-- Initial mask unobserved: never guess or invoke setter, other independent styling works.
p528open();assert(installs==1 and writes==0 and Minimap.mask==original)
assert(native.liveMapMaskReason=="mask-restore-token-unobserved")
assert(native:ToggleLiveMinimap("binding"));p528restored()
-- An ordinary source setter observed after hook installation supplies the actual token.
Minimap:SetMaskTexture(original);p528open()
assert(Minimap.mask==square and native.liveMapMaskReason=="square-mask-requested")
assert(native:GetDebugStatus().liveMinimapMaskObserved and native:GetDebugStatus().liveMinimapMaskLease)
locked=true;assert(not native:ToggleLiveMinimap("binding"));assert(Minimap.mask==square and s.root.shown)
locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");p528restored();assert(Minimap.mask==original)
-- A newer foreign configuration wins, no periodic reassertion or stale restore.
p528open();Minimap:SetMaskTexture("foreign-new-mask")
assert(native.liveMapMaskReason=="external-mask-change" and Minimap.mask=="foreign-new-mask")
local beforeWrites=writes;assert(native:ToggleLiveMinimap("binding"));p528restored()
assert(writes==beforeWrites and Minimap.mask=="foreign-new-mask")
p528open();assert(Minimap.mask==square);assert(native:ToggleLiveMinimap("binding"));p528restored()
assert(Minimap.mask=="foreign-new-mask")
-- Unknown/restricted getter and observed secret token fail open without inspecting them.
Minimap:SetMaskTexture(secret);p528open();assert(native.liveMapMaskReason=="mask-restore-token-unobserved")
assert(Minimap.mask==secret);assert(native:ToggleLiveMinimap("binding"));p528restored()
Minimap:SetMaskTexture(original)
function Minimap:GetMaskTexture() return secret end
p528open();assert(native.liveMapMaskReason=="mask-getter-restricted-or-invalid" and Minimap.mask==original)
assert(native:ToggleLiveMinimap("binding"));p528restored()
function Minimap:GetMaskTexture() return self.mask end
p528open();assert(Minimap.mask==square);assert(native:ToggleLiveMinimap("binding"));p528restored()
assert(Minimap.mask==original);Minimap.GetMaskTexture=nil
-- Setup setter throws after write: exact prior restoration and visible stock fallback.
setupFail=true;assert(not native:ToggleLiveMinimap("binding"));setupFail=false
p528restored();assert(cluster.shown and Minimap.mask==original);assert(native:ToggleLiveMinimap("binding"))
-- Restore setter throws; retain lease, retry on regen, then restore all state.
p528open();restoreFail=true;assert(not native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and s.root.shown)
restoreFail=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");p528restored();assert(Minimap.mask==original)
-- Native config changes during rotation; observer sees the foreign mask before withdrawal.
p528open();Minimap:SetMaskTexture("rotation-mask");ring.atlas="UI-HUD-Minimap-Frame-Pointer"
native:OnNativeEvent("CVAR_UPDATE","rotateMinimap");p528restored();assert(Minimap.mask=="rotation-mask")
ring.atlas="ui-hud-minimap-frame"
-- An optional launcher or label can fail during setup without losing stock access.
local origHide=addonA.Hide;addonA.Hide=function(self) origHide(self);error("launcher failure") end
assert(not native:ToggleLiveMinimap("binding"));addonA.Hide=origHide;p528restored();assert(cluster.shown)
assert(native:ToggleLiveMinimap("binding"))
local origFont=zone.GetFont;zone.GetFont=function() return secret,10,"" end
assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapZoneFontReason=="zone-font-unavailable")
assert(zone.font[1]=="stock.ttf");assert(native:ToggleLiveMinimap("binding"));zone.GetFont=origFont;p528restored()
-- Immersion OFF restores native control visibility, original font and exact mask.
p528open();immersion=false;native:Reconcile("preference");p528restored();assert(cluster.shown and Minimap.mask=="rotation-mask")
assert(installs==1)
print("P0528 actual-source observed/getter mask token, external supersession, launcher identity, zone font, geometry, combat, rollback and OFF PASS")


-- P0529: exact source-identified centered container and widened native header.
immersion=true;native:Reconcile("preference")
if native.manualOpen.navigation then native:Toggle("navigation") end
cluster:SetSize(273,283)
local container=named(cluster,"MinimapContainer","Frame")
cluster.MinimapContainer=container;container.Minimap=Minimap;Minimap.parent=container
container:SetSize(215,226);container:SetScale(1)
container:SetPoint("TOP",cluster,"TOP",10,-30)
Minimap:SetSize(198,198);Minimap:SetPoint("CENTER",container,"CENTER",0,0)
function Minimap:GetEffectiveScale() return 0.8*container.scale end
function zoneButton:GetEffectiveScale() return 0.8 end
function zone:GetEffectiveScale() return 0.8 end
zoneButton:SetSize(152,23);zoneButton:SetPoint("TOP",cluster,"TOP",10,0)
zone:SetPoint("LEFT",zoneButton,"LEFT",8,-1);zone:SetText("Thunderbrew Distillery")
local baseTexture=named(zoneButton,"HeaderState","Texture")
local hoverTexture=named(zoneButton,"HeaderHover","Texture")
for _,texture in ipairs({baseTexture,hoverTexture}) do
    function texture:GetAtlas() return "ui-hud-minimap-header-button" end
    texture:SetVertexColor(0.9,0.8,0.7,0.6)
end
zoneButton.StateTexture=baseTexture;zoneButton.AddTexture=hoverTexture
local extraCluster=named(cluster,"LibDBIcon10_Cluster","Button")
local extraContainer=named(container,"LibDBIcon10_Container","Button")
local extraBackdrop=named(MinimapBackdrop,"LibDBIcon10_Backdrop","Button")
icons.Cluster=extraCluster;icons.Container=extraContainer;icons.Backdrop=extraBackdrop
names={"A","Hidden","Protected","Wrong","Cluster","Container","Backdrop"}
-- GetChildren and GetNumChildren model ordinary API results; no protected read.
function methods:GetChildren()
    assert(not self.protected)
    local children={}
    for _,f in ipairs(frames) do if f.parent==self then children[#children+1]=f end end
    return table.unpack(children)
end
function methods:GetNumChildren() local children={self:GetChildren()};return #children end
local function near(a,b) return math.abs(a-b)<0.00001 end
local function restored529()
    assert(not native.liveMapLease and not s.root.shown and ring.shown)
    assert(container.scale==1 and container.point[1]=="TOP" and container.point[2]==cluster
        and container.point[3]=="TOP" and container.point[4]==10 and container.point[5]==-30)
    assert(zoneButton.width==152 and zoneButton.height==23 and zoneButton.point[1]=="TOP"
        and zoneButton.point[2]==cluster and zoneButton.point[4]==10 and zoneButton.point[5]==0)
    assert(zone.width==110 and zone.height==12 and zone.point[1]=="LEFT" and zone.point[2]==zoneButton
        and zone.point[4]==8 and zone.point[5]==-1)
    assert(baseTexture.vertex[4]==0.6 and hoverTexture.vertex[4]==0.6)
    assert(zone.font[1]=="stock.ttf" and zone.font[2]==10 and zone.text=="Thunderbrew Distillery" and zone.color[2]==1)
    assert(extraCluster.shown and extraContainer.shown and extraBackdrop.shown and unknown.shown and addonProtected.shown)
    stockLayout()
end
local function open529()
    assert(native:ToggleLiveMinimap("binding"));local lease=native.liveMapLease;assert(lease.independentLayout,native.liveMapIndependentReason)
    assert(near(lease.fitScale,328/283) and near(lease.terrainWidth,328) and near(lease.terrainHeight,328))
    assert(near(container.scale,283/198) and container.point[1]=="CENTER" and container.point[2]==s.viewport)
    assert(near(zoneButton.width,280/lease.fitScale) and near(zone.width,230/lease.fitScale)
        and zoneButton.point[2]==s.root and zone.point[2]==zoneButton)
    assert(baseTexture.vertex[4]==0 and hoverTexture.vertex[4]==0 and zoneButton.shown and zone.shown)
    assert(zone.font[1]=="logres.ttf" and zone.text=="Thunderbrew Distillery" and zone.color[2]==1)
    assert(not extraCluster.shown and not extraContainer.shown and not extraBackdrop.shown and unknown.shown and addonProtected.shown)
    assert(not ring.shown and control.shown and Minimap.shown and MinimapBackdrop.shown and container.shown)
    assert(Minimap.point[2]==container and Minimap.width==198 and Minimap.height==198)
    assert(s.title.text=="" and s.grip.width==24 and s.dragMarks==nil)
    assert(native:GetDebugStatus().liveMinimapIndependentLease)
end
-- Independent geometry works on first open even when no mask token exists;
-- preserve the original circular/foreign mask until actually observed.
native.liveMapMaskObserved=nil;local prev=Minimap.mask;local writesBefore=writes
open529();assert(Minimap.mask==prev and writes==writesBefore and not native.liveMapLease.mask)
assert(native:ToggleLiveMinimap("binding"));restored529()
Minimap:SetMaskTexture(original);open529();assert(Minimap.mask==square)
local reason,count,unnamed,auditNames=native:CaptureLiveMapButtonAudit()
assert(reason=="partial" and count>=1 and table.concat(auditNames,";"):find("UnknownButton",1,true))
assert(not table.concat(auditNames,";"):find("LibDBIcon10_Cluster",1,true))
-- No audit mutations, including unknown button and protected registration.
assert(unknown.shown and addonProtected.shown)
s.plus.scripts.OnClick();assert(s.title.text=="" and s.dragMarks==nil)
locked=true;local ar=native:CaptureLiveMapButtonAudit();assert(ar=="unavailable")
assert(not native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and s.root.shown)
locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored529();assert(Minimap.mask==original)
-- Unknown container anchor/secret header geometry: previous whole-cluster fallback retained.
local oldpoint=Minimap.point;Minimap:SetPoint("LEFT",container,"LEFT",0,0)
assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapLease.independentLayout and native.liveMapIndependentReason=="terrain-not-centered")
assert(s.title.text=="Local map" and s.dragMarks==nil);assert(native:ToggleLiveMinimap("binding"));Minimap.point=oldpoint;restored529()
local oldW=zone.GetWidth;zone.GetWidth=function() return secret end
assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapLease.independentLayout)
assert(native:ToggleLiveMinimap("binding"));zone.GetWidth=oldW;restored529()
-- Failure after native container and header writes rolls back each property.
local oldVertex=hoverTexture.SetVertexColor
hoverTexture.SetVertexColor=function(self,r,g,b,a) oldVertex(self,r,g,b,a);if a==0 then error("header apply") end end
assert(not native:ToggleLiveMinimap("binding"));hoverTexture.SetVertexColor=oldVertex;restored529()
assert(cluster.shown and native:ToggleLiveMinimap("binding"))
open529();local oldSetPoint=container.SetPoint
container.SetPoint=function(self,p,rel,...) if rel==cluster then error("anchor restore") end;oldSetPoint(self,p,rel,...) end
assert(not native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and s.root.shown and container.point[2]==s.viewport)
container.SetPoint=oldSetPoint;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored529()
open529();immersion=false;native:Reconcile("preference");restored529();assert(cluster.shown and Minimap.mask==original)
print("P0529 actual-source terrain/header layout, known registry parents, read-only audit, independent mask fallback, combat and rollback PASS")


-- P0530: first-open canonical stock policy only for exact source layout and
-- client; not an exact unobserved third-party mask. The observed token wins.
immersion=true;native:Reconcile("preference")
if native.manualOpen.navigation then native:Toggle("navigation") end
local stockMask="ui-hud-minimap-frame-generic-mask"
local build,version,interface,rotated="71139","1.60.1",16001,false
function GetBuildInfo() return version,build,"Nov 30 2026",interface end
C_CVar={GetCVarBool=function(key) assert(key=="rotateMinimap");return rotated end}
MinimapClusterMixin={UpdateMinimapConfig=function() error("P0530 must not call native reset") end}
cluster.UpdateMinimapConfig=MinimapClusterMixin.UpdateMinimapConfig
local diel=named(container,"DielFrame","Frame")
cluster.DielFrame=diel;diel:SetSize(40,40);diel:SetScale(1)
diel:SetPoint("CENTER",container,"CENTER",55,86)
diel.Background=named(diel,"DielBackground","Texture")
local dielAtlas="UI-HUD-Minimap-DayCycle"
function diel.Background:GetAtlas() return dielAtlas end
local coords=named(container,"PlayerCoords","Frame")
container.PlayerCoords=coords;coords:SetSize(90,10);coords:SetScale(1)
coords:SetPoint("BOTTOM",Minimap,"BOTTOM",0,-18)
coords.CoordText=named(coords,"CoordText","FontString")
coords.CoordText:SetText("47.0, 52.2")
function diel:GetEffectiveScale() return 0.8*container.scale*diel.scale end
function coords:GetEffectiveScale() return 0.8*container.scale*coords.scale end
local function resetUnseen(asset)
    native.liveMapMaskObserved=nil;native.liveMapMaskExternalSeen=false
    Minimap.mask=asset or stockMask -- simulate reload before the observer existed
end
local function footerRestored()
    restored529()
    assert(diel.scale==1 and diel.point[1]=="CENTER" and diel.point[2]==container and diel.point[4]==55 and diel.point[5]==86)
    assert(coords.scale==1 and coords.point[1]=="BOTTOM" and coords.point[2]==Minimap and coords.point[5]==-18)
    assert(diel.shown and coords.shown and coords.CoordText.text=="47.0, 52.2")
end
resetUnseen();open529()
assert(Minimap.mask==square and native.liveMapMaskReason=="square-stock-policy-requested")
assert(native.liveMapLease.mask.stockPolicy and native:GetDebugStatus().liveMinimapStockMaskPolicy and native:GetDebugStatus().liveMinimapStockPolicyReason=="stock-policy-eligible")
assert(not native:GetDebugStatus().liveMinimapMaskObserved and native:GetDebugStatus().liveMinimapFooterCount==2)
assert(diel.point[2]==s.root and coords.point[2]==s.root and diel.scale<1 and coords.scale<1)
assert(s.zoomSlider.shown and s.minus.point[1]=="BOTTOM" and s.plus.point[4]==4)
s.plus.scripts.OnClick();assert(s.zoomSlider.shown and coords.point[2]==s.root)
assert(native:ToggleLiveMinimap("binding"));footerRestored();assert(Minimap.mask==stockMask and native.liveMapMaskReason=="stock-mask-restored")
-- P0588: both audited builds accept the same first-open stock policy.
for _,admittedBuild in ipairs({"71309","71346","71427","71542"}) do
build=admittedBuild;resetUnseen();open529()
assert(Minimap.mask==square and native.liveMapLease.mask.stockPolicy)
assert(native:IsChartBuildSupported("71309") and native:IsChartBuildSupported("71139") and native:IsChartBuildSupported("71346") and native:IsChartBuildSupported("71427") and native:IsChartBuildSupported("71542"))
assert(not native:IsChartBuildSupported("71310") and not native:IsChartBuildSupported(secret)
    and not native:IsChartBuildSupported(nil) and not native:IsChartBuildSupported(71309)
    and not native:IsChartBuildSupported("71347") and not native:IsChartBuildSupported(71346) and not native:IsChartBuildSupported(71427) and not native:IsChartBuildSupported("71428"))
assert(native:ToggleLiveMinimap("binding"));footerRestored();assert(Minimap.mask==stockMask)
end
build="71139";resetUnseen()
-- Automatic reopen requires no new observation; foreign writes remain stronger.
open529();assert(Minimap.mask==square);Minimap:SetMaskTexture("foreign-mask-530")
assert(native:ToggleLiveMinimap("binding"));footerRestored();assert(Minimap.mask=="foreign-mask-530")
open529();assert(Minimap.mask==square and not native.liveMapLease.mask.stockPolicy)
assert(native:ToggleLiveMinimap("binding"));footerRestored();assert(Minimap.mask=="foreign-mask-530")
-- Restricted external setter/getter must not be treated as pristine startup.
resetUnseen();Minimap:SetMaskTexture(secret);open529();assert(not native.liveMapLease.mask and Minimap.mask==secret)
assert(native:ToggleLiveMinimap("binding"));footerRestored()
resetUnseen();Minimap.GetMaskTexture=function() return secret end
open529();assert(not native.liveMapLease.mask and Minimap.mask==stockMask)
assert(native:ToggleLiveMinimap("binding"));Minimap.GetMaskTexture=nil;footerRestored()
open529();assert(not native.liveMapLease.mask and native:GetDebugStatus().liveMinimapStockPolicyReason=="external-token-unavailable")
assert(native:ToggleLiveMinimap("binding"));footerRestored()
-- A genuinely observed getter remains exact even with stock policy available.
resetUnseen("custom-getter-530");Minimap.GetMaskTexture=function(self) return self.mask end
open529();assert(Minimap.mask==square and not native.liveMapLease.mask.stockPolicy)
assert(native:ToggleLiveMinimap("binding"));footerRestored();assert(Minimap.mask=="custom-getter-530");Minimap.GetMaskTexture=nil
for _,case in ipairs({"different-build","secret-build","rotated","secret-rotation","foreign-method"}) do
    resetUnseen();build="71139";rotated=false;cluster.UpdateMinimapConfig=MinimapClusterMixin.UpdateMinimapConfig
    if case=="different-build" then build="71140" elseif case=="secret-build" then build=secret
    elseif case=="rotated" then rotated=true elseif case=="secret-rotation" then rotated=secret
    else cluster.UpdateMinimapConfig=function() end end
    open529();assert(not native.liveMapLease.mask and Minimap.mask==stockMask,case)
    assert(native:ToggleLiveMinimap("binding"));footerRestored()
end
build="71139";rotated=false;cluster.UpdateMinimapConfig=MinimapClusterMixin.UpdateMinimapConfig
-- New build is not a substitute for exact version/interface and fixed-layout proof.
for _,case in ipairs({"version","interface","rotation"}) do
    resetUnseen();build="71309";version="1.60.1";interface=16001;rotated=false
    if case=="version" then version="1.60.2" elseif case=="interface" then interface=16002 else rotated=true end
    open529();assert(not native.liveMapLease.mask and Minimap.mask==stockMask,case)
    assert(native:ToggleLiveMinimap("binding"));footerRestored()
end
build="71139";version="1.60.1";interface=16001;rotated=false
-- Diel unknown atlas and protected coords fall back individually, without loss.
resetUnseen();dielAtlas="unknown";coords.protected=true
open529();assert(not native.liveMapLease.footer and not s.zoomSlider.shown and diel.point[2]==container and coords.point[2]==Minimap)
assert(native:ToggleLiveMinimap("binding"));coords.protected=false;footerRestored()
dielAtlas="UI-HUD-Minimap-NightCycle";open529();assert(native.liveMapLease.footer and diel.point[2]==s.root)
-- Exact anchor/scale restoration on combat deferral and OFF.
locked=true;assert(not native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and diel.point[2]==s.root)
locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");footerRestored();assert(Minimap.mask==stockMask)
-- Inject failure after writing a footer anchor; transactional cleanup.
local oldCoordsPoint=coords.SetPoint
coords.SetPoint=function(self,a,b,...) oldCoordsPoint(self,a,b,...);if b==s.root then error("footer apply") end end
assert(not native:ToggleLiveMinimap("binding"));coords.SetPoint=oldCoordsPoint;footerRestored();assert(Minimap.mask==stockMask)
assert(cluster.shown and native:ToggleLiveMinimap("binding"))
open529();immersion=false;native:Reconcile("preference");footerRestored();assert(cluster.shown and Minimap.mask==stockMask)
print("P0530 first-open stock policy, exact/foreign precedence, restricted/build/rotation fallback, Diel/coords footer and restoration PASS")

-- P0531: explicit visible modifier mode; native viewport stays mouse-free.
immersion=true;native:Reconcile("preference")
if native.manualOpen.navigation then native:Toggle("navigation") end
local alt=false
function IsAltKeyDown() return alt end
resetUnseen();open529()
assert(s.root.mouse and s.root.dragButton=="LeftButton" and not s.viewport.mouse and not s.viewport.wheel)
assert(s.terrainInset.shown and not s.terrainInset.mouse and not s.terrainInset.wheel and s.paperWash==nil and not s.moveOverlay.shown)
assert(s.zoomSlider.shown and not s.closeLabel.shown)
s.zoomStops[6].scripts.OnClick();assert(Minimap.z==5 and s.zoomDiamond.point[2]==s.zoomStops[6] and s.zoomLabel.text=="6/6")
s.zoomStops[1].scripts.OnClick();assert(Minimap.z==0 and s.zoomDiamond.point[2]==s.zoomStops[1])
native:SetLiveMinimapZoom(6);native:SetLiveMinimapZoom(secret);assert(Minimap.z==0)
s.root.scripts.OnDragStart();assert(s.dragging and s.root.moving)
native:OnNativeEvent("MODIFIER_STATE_CHANGED");assert(s.dragging) -- unrelated modifier must not stop ordinary drag
s.root.scripts.OnDragStop();assert(not s.dragging)
alt=true;native:OnNativeEvent("MODIFIER_STATE_CHANGED");assert(s.moveOverlay.shown)
s.moveOverlay.scripts.OnDragStart();assert(s.dragging)
s.root.cx,s.root.cy=600,450;alt=false;native:OnNativeEvent("MODIFIER_STATE_CHANGED")
assert(not s.moveOverlay.shown and not s.dragging and Logres.db.meta.minimapPosition.x==0.6)
alt=true;native:OnNativeEvent("MODIFIER_STATE_CHANGED");s.moveOverlay.scripts.OnDragStart()
locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");assert(not s.moveOverlay.shown and not s.dragging)
s.zoomStops[6].scripts.OnClick();assert(Minimap.z==0)
native:OnNativeEvent("MODIFIER_STATE_CHANGED");assert(not s.moveOverlay.shown)
assert(not native:ToggleLiveMinimap("binding"));locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");footerRestored()
assert(not s.root.shown and not s.moveOverlay.shown)
alt=true;open529();assert(s.moveOverlay.shown)
alt=secret;native:OnNativeEvent("MODIFIER_STATE_CHANGED");assert(not s.moveOverlay.shown)
alt=true;native:OnNativeEvent("MODIFIER_STATE_CHANGED");s.moveOverlay.scripts.OnDragStart()
immersion=false;native:Reconcile("preference");footerRestored();assert(not s.moveOverlay.shown and not s.dragging)
print("P0531 exposed shell drag, visible modifier mode, absolute zoom, edge-only inset and close/combat/OFF PASS")

-- P0532: independently authored header, exact native control parking,
-- explicit strata and modifier mouse event reception, square provider lease.
immersion=true;native:Reconcile("preference")
if native.manualOpen.navigation then native:Toggle("navigation") end
alt=false;resetUnseen()
local location,pvp,faction="Thunderbrew Distillery","contested","Alliance"
function GetMinimapZoneText() return location end
C_PvP={GetZonePVPInfo=function() return pvp,false,faction end}
local worldOpens=0
function ToggleWorldMap() worldOpens=worldOpens+1 end
local zin=named(Minimap,"ZoomIn","Button")
local zout=named(Minimap,"ZoomOut","Button")
Minimap.ZoomIn,Minimap.ZoomOut=zin,zout
zin:SetFrameStrata("LOW");zin:SetFrameLevel(13);zout:SetFrameStrata("LOW");zout:SetFrameLevel(14)
zin:SetPoint("CENTER",Minimap,"CENTER",88,-68);zout:SetPoint("CENTER",Minimap,"CENTER",72,-84)
zin:Hide();zout:Hide()
function zin:Click() Minimap:SetZoom(math.min(Minimap.z+1,5)) end
function zout:Click() Minimap:SetZoom(math.max(Minimap.z-1,0)) end
local priorShape=function() return "ROUND" end
GetMinimapShape=priorShape
local function open532()
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and s.root.shown)
end
local function restored532()
    footerRestored()
    assert(zin.parent==Minimap and zout.parent==Minimap and zoneButton.parent==cluster)
    assert(zin.level==13 and zout.level==14 and zin.strata=="LOW" and zout.strata=="LOW")
    assert(zin.point[4]==88 and zout.point[4]==72 and not zin.shown and not zout.shown)
    assert(not s.locationHeader.shown and not s.moveOverlay.shown)
end
open532();assert(GetMinimapShape() == "SQUARE" and GetMinimapShape~=priorShape)
assert(s.locationHeader.shown and s.locationName.text==location and s.locationName.color[1]==0.94)
assert(zoneButton.parent==s.nativeParking and not zoneButton:IsVisible())
assert(zin.parent==s.nativeParking and zout.parent==s.nativeParking and not zin:IsVisible())
zin:Show();zout:Show();assert(not zin:IsVisible() and not zout:IsVisible())
-- Mock the native wheel route using its unchanged programmatic button click.
Minimap.z=0;zin:Click();assert(Minimap.z==1);zout:Click();assert(Minimap.z==0)
location="Dun Morogh";pvp="hostile";native:OnNativeEvent("ZONE_CHANGED")
assert(s.locationName.text==location and s.locationName.color[1]==0.94)
s.locationHeader.scripts.OnMouseDown();s.locationHeader.scripts.OnClick();assert(worldOpens==1)
s.locationHeader.scripts.OnMouseDown();s.locationHeader.scripts.OnDragStart();assert(s.dragging)
s.locationHeader.scripts.OnDragStop();s.locationHeader.scripts.OnClick();assert(worldOpens==1)
assert(s.locationHeader.strata=="HIGH" and s.moveOverlay.strata=="DIALOG" and s.moveOverlay.fixedStrata)
alt=true;native:OnNativeEvent("MODIFIER_STATE_CHANGED");assert(s.moveOverlay.shown and s.moveOverlay.clickEnabled and s.moveOverlay.propagateClicks==false)
local before=native:GetDebugStatus()
s.moveOverlay.scripts.OnMouseDown(s.moveOverlay,"RightButton");assert(not s.dragging)
s.moveOverlay.scripts.OnMouseDown(s.moveOverlay,"LeftButton");assert(s.dragging)
s.root.cx,s.root.cy=610,455;s.moveOverlay.scripts.OnMouseUp(s.moveOverlay,"LeftButton");assert(not s.dragging and Logres.db.meta.minimapPosition.x==0.61)
local after=native:GetDebugStatus();assert(after.liveMinimapMoveDown==before.liveMinimapMoveDown+1 and after.liveMinimapMoveUp==before.liveMinimapMoveUp+1 and after.liveMinimapMoveSaves==before.liveMinimapMoveSaves+1)
assert(after.liveMinimapZoomParkCount==2 and after.liveMinimapLocationOwned and after.liveMinimapShapePublished)
local intent=native:GetLiveProjectionIntent()
assert(intent and intent.shape=="SQUARE" and math.abs(intent.width-328)<0.01 and math.abs(intent.height-328)<0.01)
alt=false;native:OnNativeEvent("MODIFIER_STATE_CHANGED");assert(not s.moveOverlay.shown)
assert(native:ToggleLiveMinimap("binding"));restored532();assert(GetMinimapShape==priorShape)
-- Preserve foreign providers, external masks, restricted location/zoom and rollback.
open532();local foreign=function() return "CORNER-TOPLEFT" end;GetMinimapShape=foreign
assert(not native:GetDebugStatus().liveMinimapShapePublished)
local foreignIntent=native:GetLiveProjectionIntent()
assert(not foreignIntent or foreignIntent.shape=="UNKNOWN")
assert(native:ToggleLiveMinimap("binding"));restored532();assert(GetMinimapShape==foreign)
open532();Minimap:SetMaskTexture("external-532");assert(GetMinimapShape()=="CORNER-TOPLEFT")
assert(native:ToggleLiveMinimap("binding"));restored532();assert(GetMinimapShape==foreign and Minimap.mask=="external-532")
GetMinimapShape=nil;location=secret;zin.protected=true;open532()
assert(not native.liveMapLease.zoomPark and not native.liveMapLease.locationPark and zoneButton.parent==cluster and zin.parent==Minimap and zout.parent==Minimap)
assert(GetMinimapShape()=="SQUARE");assert(native:ToggleLiveMinimap("binding"));restored532();assert(GetMinimapShape==nil)
location="Dun Morogh";zin.protected=false
open532();location=secret;native:OnNativeEvent("ZONE_CHANGED_INDOORS");restored532();assert(GetMinimapShape==nil)
location="Dun Morogh";local parentSetter=zout.SetParent
zout.SetParent=function(self,parent) parentSetter(self,parent);if parent==s.nativeParking then error("park setup") end end
assert(not native:ToggleLiveMinimap("binding"));zout.SetParent=parentSetter;restored532();assert(GetMinimapShape==nil)
assert(cluster.shown and native:ToggleLiveMinimap("binding"))
open532();parentSetter=zin.SetParent;zin.SetParent=function(self,parent) if parent==Minimap then error("park restore") end;parentSetter(self,parent) end
assert(not native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and s.root.shown and zin.parent==s.nativeParking)
zin.SetParent=parentSetter;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532();assert(GetMinimapShape==nil)
open532();alt=true;native:OnNativeEvent("MODIFIER_STATE_CHANGED");s.moveOverlay.scripts.OnMouseDown(s.moveOverlay,"LeftButton")
locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");assert(not s.moveOverlay.shown and not s.dragging)
assert(not native:ToggleLiveMinimap("binding"));locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532();assert(GetMinimapShape==nil)
print("P0532 captured native parking/restore, owned location, explicit input strata/events, shape provider and rollback PASS")

-- P0533: direct terrain gesture, without mutation of drag registrations or
-- Questie marker scripts. A click of the native map may precede or follow up.
alt=false;locked=false;immersion=true;native:Reconcile("preference")
if native.manualOpen.navigation then native:Toggle("navigation") end
local cursorX,cursorY=200,300
function GetCursorPosition() return cursorX,cursorY end
local pings=0
local function nativeClick() pings=pings+1 end
MinimapMixin={OnClick=nativeClick}
Minimap.OnClick=nativeClick
function Minimap:HasScript(event) return event=="OnMouseDown" or event=="OnMouseUp" or event=="OnClick" end
function Minimap:GetScript(event) return self.scripts[event] end
Minimap:SetScript("OnClick",nativeClick)
local dragRegistration=Minimap.dragButton
local function mouse(event,button,...) return Minimap.scripts[event](Minimap,button,...) end
local function stockScripts()
    assert(Minimap.scripts.OnMouseDown==nil and Minimap.scripts.OnMouseUp==nil and Minimap.scripts.OnClick==nativeClick)
    assert(Minimap.dragButton==dragRegistration)
end
open532();assert(native:GetDebugStatus().liveMinimapDirectActive and native.liveMapDirectReason=="direct-requested")
assert(not s.moveOverlay.shown and s.footerAccents==nil and s.locationName.font[2]==15 and s.locationName.justify=="CENTER")
local b=native:GetDebugStatus()
mouse("OnMouseDown","LeftButton");assert(s.dragging and not s.moveOverlay.shown)
cursorX,cursorY=240,330;s.root.cx,s.root.cy=620,460
mouse("OnClick","LeftButton");assert(pings==0)
mouse("OnMouseUp","LeftButton");assert(not s.dragging and pings==0 and Logres.db.meta.minimapPosition.x==0.62)
mouse("OnClick","LeftButton");assert(pings==0)
local a=native:GetDebugStatus();assert(a.liveMinimapDirectDown==b.liveMinimapDirectDown+1 and a.liveMinimapDirectUp==b.liveMinimapDirectUp+1 and a.liveMinimapDirectDrags==b.liveMinimapDirectDrags+1)
-- Stationary click once even if engine Click arrives early, late, or is suppressed.
mouse("OnMouseDown","LeftButton");mouse("OnClick","LeftButton");assert(pings==0)
mouse("OnMouseUp","LeftButton");assert(pings==1);mouse("OnClick","LeftButton");assert(pings==1)
mouse("OnMouseDown","LeftButton");mouse("OnMouseUp","LeftButton");assert(pings==2);mouse("OnClick","LeftButton");assert(pings==2)
mouse("OnMouseDown","LeftButton");mouse("OnMouseUp","LeftButton");assert(pings==3)
mouse("OnMouseDown","RightButton");assert(not s.dragging);mouse("OnClick","RightButton");assert(pings==4)
-- A restricted cursor fails open to ordinary click (no motion). A lost
-- cursor at release stops without pinging. Alt cannot steal an active drag.
cursorX=secret;mouse("OnMouseDown","LeftButton");assert(not s.dragging);mouse("OnClick","LeftButton");assert(pings==5)
cursorX=200;mouse("OnMouseDown","LeftButton");alt=true;native:OnNativeEvent("MODIFIER_STATE_CHANGED");assert(s.dragging and not s.moveOverlay.shown)
cursorX=secret;mouse("OnMouseUp","LeftButton");mouse("OnClick","LeftButton");assert(not s.dragging and pings==5)
alt=false;cursorX=200;mouse("OnMouseDown","LeftButton");locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");assert(not s.dragging)
mouse("OnClick","LeftButton");assert(pings==5)
mouse("OnMouseDown","LeftButton");mouse("OnClick","LeftButton");assert(pings==6) -- new combat click remains native
assert(not native:ToggleLiveMinimap("binding"));locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532();stockScripts()
-- Foreign binding / unsupported slot / restricted script fail open.
local foreignDown=function() end
Minimap:SetScript("OnMouseDown",foreignDown);open532();assert(not native.liveMapLease.directDrag and Minimap.scripts.OnMouseDown==foreignDown)
alt=true;native:OnNativeEvent("MODIFIER_STATE_CHANGED");assert(s.moveOverlay.shown);alt=false
assert(native:ToggleLiveMinimap("binding"));restored532();assert(Minimap.scripts.OnMouseDown==foreignDown)
Minimap:SetScript("OnMouseDown",nil)
local getter=Minimap.GetScript;Minimap.GetScript=function(self,event) if event=="OnClick" then return secret end;return getter(self,event) end
open532();assert(not native.liveMapLease.directDrag);assert(native:ToggleLiveMinimap("binding"));restored532();Minimap.GetScript=getter;stockScripts()
-- Foreign click wrapper delegates exact arguments, never synthesizes click.
local seenArg,seenDown
local function wrapper(_,button,down) seenArg,seenDown=button,down;pings=pings+1 end
Minimap:SetScript("OnClick",wrapper);open532();assert(native.liveMapLease.directDrag and not native.liveMapLease.directDrag.stockClick)
local priorPings=pings
mouse("OnMouseDown","LeftButton");mouse("OnMouseUp","LeftButton");assert(pings==priorPings)
mouse("OnClick","LeftButton",false);assert(pings==priorPings+1 and seenArg=="LeftButton" and seenDown==false)
mouse("OnMouseDown","LeftButton");mouse("OnClick","LeftButton",false);mouse("OnMouseUp","LeftButton");assert(pings==priorPings+2 and seenDown==false)
local newer=function() end;Minimap:SetScript("OnClick",newer)
assert(native:ToggleLiveMinimap("binding"));restored532();assert(Minimap.scripts.OnClick==newer and Minimap.scripts.OnMouseDown==nil and Minimap.scripts.OnMouseUp==nil)
Minimap:SetScript("OnClick",nativeClick)
-- Inject partial setup and restore failures. Keep existing P0532 stock fallback.
local scriptSetter=Minimap.SetScript
Minimap.SetScript=function(self,event,fn) scriptSetter(self,event,fn);if event=="OnMouseUp" and fn then error("direct setup") end end
assert(not native:ToggleLiveMinimap("binding"));Minimap.SetScript=scriptSetter;restored532();stockScripts()
assert(cluster.shown and native:ToggleLiveMinimap("binding"))
open532();Minimap.SetScript=function(self,event,fn) if event=="OnMouseUp" and fn==nil then error("direct restore") end;scriptSetter(self,event,fn) end
assert(not native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and s.root.shown and not native.liveMapLease.directDrag.active)
Minimap.SetScript=scriptSetter;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532();stockScripts()
open532();mouse("OnMouseDown","LeftButton");immersion=false;native:Reconcile("preference");restored532();stockScripts();assert(not s.dragging)
print("P0533 direct left drag, click order, stationary native click, combat, foreign/secret fallback, exact script restoration and rollback PASS")

-- Exact known native decorative palette; no visibility, atlas, click or event mutation.
immersion=true;native:Reconcile("preference");if native.manualOpen.navigation then native:Toggle("navigation") end
local tracking=named(cluster,"Tracking","Frame");cluster.Tracking=tracking
tracking.Button=named(tracking,"TrackingButton","DropdownButton")
tracking.Button.StateTexture=named(tracking.Button,"StateTexture","Texture")
tracking.Button.AddTexture=named(tracking.Button,"AddTexture","Texture")
local state,add=tracking.Button.StateTexture,tracking.Button.AddTexture
local trackingAtlas="ui-hud-minimap-tracking-button"
function state:GetAtlas() return trackingAtlas end
function add:GetAtlas() return trackingAtlas end
state:SetVertexColor(0.7,0.8,0.9,0.95);add:SetVertexColor(0.9,0.8,0.7,0.65)
diel.Background:SetVertexColor(0.75,0.85,0.95,0.85)
function coords.CoordText:GetTextColor() return table.unpack(self.color or {1,1,1,1}) end
coords.CoordText:SetTextColor(0.91,0.92,0.93,0.94)
open532();assert(native:GetDebugStatus().liveMinimapPaletteCount==4)
assert(state.vertex[2]==0.8 and state.vertex[4]==0 and add.vertex[4]==0)
assert(native:GetDebugStatus().liveMinimapUtilityTracking and native.liveMapUtilityArt.tracking.art.shown)
assert(diel.Background.vertex[2]==0.89 and diel.shown and coords.CoordText.color[2]==0.84 and coords.CoordText.text=="47.0, 52.2")
assert(native:ToggleLiveMinimap("binding"));restored532();stockScripts()
assert(state.vertex[1]==0.7 and state.vertex[2]==0.8 and add.vertex[1]==0.9 and diel.Background.vertex[2]==0.85 and coords.CoordText.color[2]==0.92)
trackingAtlas="foreign";open532();assert(native:GetDebugStatus().liveMinimapPaletteCount==2 and state.vertex[1]==0.7)
assert(native:ToggleLiveMinimap("binding"));restored532();stockScripts()
trackingAtlas="ui-hud-minimap-tracking-button";local textureSetter=state.SetVertexColor
state.SetVertexColor=function(self,...) textureSetter(self,...);if self.vertex[2]==0.85 then error("palette apply") end end
assert(not native:ToggleLiveMinimap("binding"));state.SetVertexColor=textureSetter;restored532();stockScripts();assert(state.vertex[2]==0.8)
assert(cluster.shown and native:ToggleLiveMinimap("binding"))
-- A delegated native callback error disables our gesture and restores exact binding.
local errorClick=function() error("click failure") end
MinimapMixin.OnClick=errorClick;Minimap.OnClick=errorClick;Minimap:SetScript("OnClick",errorClick)
open532();mouse("OnMouseDown","LeftButton");mouse("OnMouseUp","LeftButton")
assert(native.liveMapDirectReason=="direct-click-dispatch-failed" and not native.liveMapLease.directDrag.active and Minimap.scripts.OnClick==errorClick)
assert(native:GetDebugStatus().liveMinimapDirectFailures>=1 and not s.dragging)
assert(native:ToggleLiveMinimap("binding"));restored532()
MinimapMixin.OnClick=nativeClick;Minimap.OnClick=nativeClick;Minimap:SetScript("OnClick",nativeClick);stockScripts()
print("P0533 native palette, unknown atlas fallback, rollback and native dispatch error fail-open PASS")
-- Click can finish a released direct gesture if frame mouse-up is missing.
local held=true
function IsMouseButtonDown(button) assert(button=="LeftButton");return held end
open532();local prior=pings
mouse("OnMouseDown","LeftButton");held=secret;mouse("OnClick","LeftButton");assert(s.dragging and pings==prior)
held=false;mouse("OnClick","LeftButton");assert(not s.dragging and pings==prior+1)
mouse("OnMouseUp","LeftButton");assert(pings==prior+1)
held=true;mouse("OnMouseDown","LeftButton");cursorX=cursorX+20;held=false;mouse("OnClick","LeftButton");assert(not s.dragging and pings==prior+1)
assert(native:ToggleLiveMinimap("binding"));restored532();stockScripts()
print("P0533 released-button click fallback PASS")

-- P0538: real passive XP module and positive-only Camp Benefits on live shell.
local xpNow,xpMax,reserve,level,cap=40,100,80,18,false
local aura={spellId=1229741,duration=3600,expirationTime=4000}
local queries,xpReads=0,0
UnitXP=function(unit) assert(unit=="player");xpReads=xpReads+1;return xpNow end
UnitXPMax=function() return xpMax end
UnitLevel=function() return level end
GetXPExhaustion=function() return reserve end
IsPlayerAtEffectiveMaxLevel=function() return cap end
GetTime=function() return 500 end
C_UnitAuras={GetPlayerAuraBySpellID=function(id) assert(id==1229741);queries=queries+1;return aura end}
xpModule.baselineXP=17;xpModule.baselineMaxXP=100;xpModule.pulseGeneration=42;xpModule.pulseShown=true
open532()
local panel=s.progression
local function info() return s:GetLiveProgressionStatus() end
local function fire(event,unit) panel.scripts.OnEvent(panel,event,unit) end
local function ringCounts()
    local gold,blue=0,0
    for _,tick in ipairs(s.progressionTicks) do
        if tick.shown then if tick.vertex[1]==0.94 then gold=gold+1 elseif tick.vertex[1]==0.32 then blue=blue+1 else error("unexpected tick") end end
    end
    return gold,blue
end
assert(s.root.height==405 and s.viewport.width==328 and s.viewport.height==328 and panel.point[2]==s.viewport and panel.width==96 and panel.height==232 and panel.point[4]==8 and panel.point[5]==-48)
assert(not panel.mouse and not panel.wheel and s.progressionXPPlate.parent==panel and s.progressionHearthPlate.parent==panel)
assert(s.progressionXPPlate.width==48 and s.progressionHearthPlate.width==48)
assert(s.root.height-43-s.viewport.height==34 and s.viewport.point[1]=="TOPLEFT" and s.viewport.point[4]==16)
assert(near(diel.point[5]*native.liveMapLease.footer.tokens[1].targetEffective,14))
assert(near(coords.point[5]*native.liveMapLease.footer.tokens[2].targetEffective,14))
assert(s.minus.point[5]==4 and s.plus.point[5]==4 and s.zoomSlider.point[5]==4)
assert(s.locationHeader.width==230 and s.locationHeader.point[4]==52 and s.locationName.justify=="CENTER")
assert(not s.zoomOrnament.shown and s.footerArt==nil and s.paperWash==nil and s.terrainInset.shown)
local edgeCount=0
for _,w in ipairs(frames) do
    if w.parent==s.terrainInset then
        assert((w.width==328 and w.height==1) or (w.width==1 and w.height==328))
        assert(w.allPoints==nil)
        edgeCount=edgeCount+1
    end
end
assert(edgeCount==4)
-- Territory remains available in the exact owned-header tooltip, not title color.
local tooltipLines={}
GameTooltip={SetOwner=function() end,SetText=function(_,t) tooltipLines[#tooltipLines+1]={t} end,
    AddLine=function(_,...) tooltipLines[#tooltipLines+1]={...} end,Show=function() end,Hide=function() end}
local alphaWrites=0;local alphaSetter=cluster.SetAlpha
cluster.SetAlpha=function(self,v) alphaWrites=alphaWrites+1;alphaSetter(self,v) end
location="Mage Quarter";pvp="friendly";native:OnNativeEvent("ZONE_CHANGED")
native:OnNativeEvent("ZONE_CHANGED_INDOORS")
assert(alphaWrites==0 and cluster.alpha==1)
cluster.SetAlpha=alphaSetter
assert(s.locationName.text==location and s.locationName.color[1]==0.94 and s.locationName.color[2]==0.84)
s.locationHeader.scripts.OnEnter()
local foundTerritory=false
for _,line in ipairs(tooltipLines) do if line[1]=="friendly" then assert(line[2]==0.55 and line[3]==0.88);foundTerritory=true end end
assert(foundTerritory)
s.locationHeader.scripts.OnLeave();GameTooltip=nil

local intent=native:GetDebugStatus()
assert(intent.liveMinimapRenderedFit and intent.liveMinimapRenderedSquare and intent.liveMinimapTerrainOverlay=="edge-only" and intent.liveMinimapRenderedZoom==Minimap.z)
-- Exact native access remains the deliberate same-location comparison/fallback.
-- Existing native writers and stock access are exercised elsewhere in this fixture.

assert(s.progressionXPPlate.dragButton=="LeftButton" and s.progressionHearthPlate.dragButton=="LeftButton")
assert(panel.shown and info().shown and info().eventCount==7 and info().earned==0.4 and info().reserve==0.8 and info().level==18 and not preview.progression)
assert(info().hearthState=="active" and info().hearthSpellID==1229741 and info().hearthDuration==3600 and info().hearthExpiration==4000)
assert(s.progressionFire.shown and not s.progressionUnknown.shown and s.progressionLevel.text=="18")
local gold,blue=ringCounts();assert(gold==29 and blue==43)
local q,reads=queries,xpReads;fire("UNIT_AURA","target");assert(queries==q and xpReads==reads)
xpNow=90;reserve=5;fire("PLAYER_XP_UPDATE","player");assert(queries==q and xpReads==reads+1)
gold,blue=ringCounts();assert(gold==65 and blue==3)
reserve=secret;fire("UPDATE_EXHAUSTION");assert(info().reserve==nil and info().restReason=="restricted")
gold,blue=ringCounts();assert(gold==65 and blue==0)
xpNow=secret;fire("ADDON_RESTRICTION_STATE_CHANGED");assert(info().earned==nil and info().xpReason=="xp-restricted")
gold,blue=ringCounts();assert(gold==0 and blue==0)
xpNow=0;reserve=0;level=19;fire("PLAYER_LEVEL_UP");assert(info().earned==0 and info().reserve==0 and s.progressionLevel.text=="19")
cap=true;fire("PLAYER_LEVEL_UP");assert(info().xpReason=="level-cap" and info().earned==nil)
cap=false;xpNow=40;reserve=50;fire("PLAYER_XP_UPDATE");assert(info().earned==.4)
for _,v in ipairs({secret,{spellId=secret},{spellId=42},{spellId=1229741,expirationTime=499}}) do
    aura=v;fire("UNIT_AURA","player");assert(info().hearthState=="unknown" and not s.progressionFire.shown and s.progressionUnknown.shown)
end
aura=nil;fire("UNIT_AURA","player");assert(info().hearthState=="unknown" and info().hearthReason=="absence-source-unavailable")
local savedSecrets=C_Secrets
local predicate,spellPredicate,indexPredicate=false,false,false
local list={{spellId=42},{spellId=314}}
C_Secrets={ShouldAurasBeSecret=function() return predicate end,
    ShouldSpellAuraBeSecret=function(id) assert(id==1229741);return spellPredicate end,
    ShouldUnitAuraIndexBeSecret=function(unit,i,filter) assert(unit=="player" and filter=="HELPFUL");return indexPredicate end}
C_UnitAuras.GetAuraDataByIndex=function(unit,i,filter) assert(unit=="player" and filter=="HELPFUL");return list[i] end
fire("UNIT_AURA","player");assert(info().hearthState=="absent" and info().hearthReason=="complete-helpful-list" and s.progressionEmbers.shown and not s.progressionFire.shown and not s.progressionUnknown.shown)
predicate=true;fire("UNIT_AURA","player");assert(info().hearthState=="unknown" and not s.progressionEmbers.shown);predicate=false
spellPredicate=secret;fire("UNIT_AURA","player");assert(info().hearthState=="unknown");spellPredicate=false
indexPredicate=true;fire("UNIT_AURA","player");assert(info().hearthState=="unknown");indexPredicate=false
list={{spellId=secret}};fire("UNIT_AURA","player");assert(info().hearthReason=="absence-identity-unverified")
list={{spellId=1229741}};fire("UNIT_AURA","player");assert(info().hearthReason=="absence-source-conflict")
list={secret};fire("UNIT_AURA","player");assert(info().hearthReason=="absence-query-unverified")
list={};for i=1,40 do list[i]={spellId=42} end
fire("UNIT_AURA","player");assert(info().hearthReason=="absence-scan-bounded")
list={};fire("UNIT_AURA","player");assert(info().hearthState=="absent")
local priorIndex=C_UnitAuras.GetAuraDataByIndex
C_UnitAuras.GetAuraDataByIndex=function() error("query") end;fire("UNIT_AURA","player");assert(info().hearthReason=="absence-query-unverified")
C_UnitAuras.GetAuraDataByIndex=priorIndex
C_Secrets=savedSecrets
aura={spellId=1229741,duration=secret,expirationTime=secret};fire("UNIT_AURA","player");assert(info().hearthState=="active" and info().hearthDuration==nil and info().hearthExpiration==nil)
local originalLookup=C_UnitAuras.GetPlayerAuraBySpellID
C_UnitAuras.GetPlayerAuraBySpellID=function() error("query unavailable") end;fire("UNIT_AURA","player");assert(info().hearthState=="unknown" and info().hearthReason=="aura-query-failed")
C_UnitAuras.GetPlayerAuraBySpellID=nil;fire("UNIT_AURA","player");assert(info().hearthState=="unknown" and info().hearthReason=="aura-api-unavailable")
C_UnitAuras.GetPlayerAuraBySpellID=originalLookup
fire("PLAYER_REGEN_ENABLED");assert(info().hearthState=="active")
-- The progression plates drag only their owned shell, not native terrain.
s.progressionXPPlate.scripts.OnDragStart();assert(s.dragging);s.progressionXPPlate.scripts.OnDragStop();assert(not s.dragging)
assert(xpModule.baselineXP==17 and xpModule.baselineMaxXP==100 and xpModule.pulseGeneration==42 and xpModule.pulseShown)
assert(native:ToggleLiveMinimap("binding"));restored532();stockScripts()
assert(not panel.shown and not info().shown and info().eventCount==0 and info().earned==nil and info().hearthState=="unknown" and next(panel.events)==nil)
q=queries;fire("UNIT_AURA","player");assert(q==queries)
-- Temporary owned-root visibility changes clear subscriptions and restart only while wanted.
open532();s.root:Hide();assert(native.liveMapLease and s.progressionWanted and not info().shown and next(panel.events)==nil)
s.root:Show();assert(info().shown and info().hearthState=="active" and info().eventCount==7)
assert(native:ToggleLiveMinimap("binding"));restored532();stockScripts()
assert(not s.progressionWanted and not info().shown)
-- Failed registration must withhold the affected state, not disable native map.
refusedEvent="UNIT_AURA";open532();assert(info().shown and info().earned==.4 and info().hearthState=="unknown" and info().hearthReason=="aura-events-unavailable")
assert(native:ToggleLiveMinimap("binding"));restored532();stockScripts()
refusedEvent="UPDATE_EXHAUSTION";open532();assert(info().earned==nil and info().xpReason=="xp-events-unavailable" and info().hearthState=="active")
assert(native:ToggleLiveMinimap("binding"));restored532();stockScripts();refusedEvent=nil
-- A presentation failure withdraws only this owned row, never the native lease.
open532();local setText=s.progressionLevel.SetText;s.progressionLevel.SetText=function() error("owned level render failed") end
fire("PLAYER_XP_UPDATE");assert(not info().shown and not panel.shown and native.liveMapLease and s.root.shown and cluster.shown)
s.progressionLevel.SetText=setText;assert(native:ToggleLiveMinimap("binding"));restored532();stockScripts()
open532();assert(info().shown);immersion=false;native:Reconcile("preference");restored532();stockScripts();assert(not info().shown and next(panel.events)==nil)
print("P0538 live progression: actual XP sample, cap/zero/unknown, reserve overflow, event isolation, positive aura, missing/restricted/error unknown, plate drag, cleanup, registration and render fail-open PASS")

-- P0540 exact source-matched utility decorations; native visibility and scripts stay owned.
immersion=true;native:Reconcile("preference");if native.manualOpen.navigation then native:Toggle("navigation") end
local function utilityTexture(parent,name,atlas)
    local region=named(parent,name,"Texture")
    function region:GetAtlas() return atlas end
    region:SetVertexColor(0.6,0.7,0.8,0.9)
    return region
end
GameTimeFrame=named(cluster,"GameTimeFrame","Button")
GameTimeFrame.StateTexture=utilityTexture(GameTimeFrame,"StateTexture","ui-hud-minimap-calendar-button")
GameTimeFrame.AddTexture=utilityTexture(GameTimeFrame,"AddTexture","ui-hud-minimap-calendar-button")
local nativeCalendar=function() end
GameTimeFrame:SetScript("OnClick",nativeCalendar)
TimeManagerClockButton=named(cluster,"TimeManagerClockButton","Button")
TimeManagerClockTicker=named(TimeManagerClockButton,"TimeManagerClockTicker","FontString")
function TimeManagerClockTicker:GetTextColor() return table.unpack(self.color) end
TimeManagerClockTicker:SetTextColor(1,1,1,0.8)
cluster.IndicatorFrame=named(cluster,"IndicatorFrame","Frame")
local mail=named(cluster.IndicatorFrame,"MailFrame","Frame");cluster.IndicatorFrame.MailFrame=mail
mail.MailIcon=utilityTexture(mail,"MailIcon","ui-hud-minimap-mail-icon");mail:Hide()
-- Fixture may end in a closed stock state, normal open uses existing path.
open532()
local status=native:GetDebugStatus()
assert(status.liveMinimapUtilityCalendar and status.liveMinimapUtilityMail and status.liveMinimapUtilityTracking)
assert(GameTimeFrame.StateTexture.vertex[4]==0 and GameTimeFrame.AddTexture.vertex[4]==0)
assert(GameTimeFrame.scripts.OnClick==nativeCalendar and TimeManagerClockTicker.color[2]==0.84)
assert(mail.MailIcon.vertex[4]==0 and not mail.shown and not native.liveMapUtilityArt.mail.art:IsVisible())
mail:Show();assert(native.liveMapUtilityArt.mail.art:IsVisible());mail:Hide()
local calendarArt=native.liveMapUtilityArt.calendar.art
assert(native:ToggleLiveMinimap("binding"));restored532()
assert(GameTimeFrame.StateTexture.vertex[4]==0.9 and GameTimeFrame.AddTexture.vertex[4]==0.9)
assert(TimeManagerClockTicker.color[2]==1 and mail.MailIcon.vertex[4]==0.9 and not calendarArt.shown)
-- Failed texture load, unknown art and animated mail retain native presentation.
local load=calendarArt.SetTexture;calendarArt.SetTexture=function() return false end
mail.NewMailAnim={};trackingAtlas="foreign";open532()
status=native:GetDebugStatus();assert(not status.liveMinimapUtilityCalendar and not status.liveMinimapUtilityMail and not status.liveMinimapUtilityTracking)
assert(GameTimeFrame.StateTexture.vertex[4]==0.9 and mail.MailIcon.vertex[4]==0.9 and state.vertex[4]==0.95)
assert(native:ToggleLiveMinimap("binding"));restored532();calendarArt.SetTexture=load;mail.NewMailAnim=nil;trackingAtlas="ui-hud-minimap-tracking-button"
-- Same owner reuses the bounded texture; restore failure keeps lease and visible replacement.
open532();assert(native.liveMapUtilityArt.calendar.art==calendarArt)
local setter=GameTimeFrame.StateTexture.SetVertexColor
GameTimeFrame.StateTexture.SetVertexColor=function(self,r,g,b,a) if a~=0 then error("utility restore") end;setter(self,r,g,b,a) end
assert(not native:ToggleLiveMinimap("binding"));assert(native.liveMapLease and calendarArt.shown)
GameTimeFrame.StateTexture.SetVertexColor=setter;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532()
assert(not calendarArt.shown and GameTimeFrame.StateTexture.vertex[4]==0.9)
-- Failed/secret captures never suppress the original native texture.
local colour=GameTimeFrame.StateTexture.GetVertexColor
GameTimeFrame.StateTexture.GetVertexColor=function() return secret,0.7,0.8,0.9 end
open532();assert(not native:GetDebugStatus().liveMinimapUtilityCalendar and GameTimeFrame.StateTexture.vertex[4]==0.9)
assert(native:ToggleLiveMinimap("binding"));restored532();GameTimeFrame.StateTexture.GetVertexColor=colour
-- Throw after writing one native region: the outer setup rollback restores
-- all captured regions before hiding the new decorative texture.
local addSetter=GameTimeFrame.AddTexture.SetVertexColor
GameTimeFrame.AddTexture.SetVertexColor=function(self,r,g,b,a) addSetter(self,r,g,b,a);if a==0 then error("utility setup") end end
assert(not native:ToggleLiveMinimap("binding"));GameTimeFrame.AddTexture.SetVertexColor=addSetter;restored532()
assert(cluster.shown and not calendarArt.shown and GameTimeFrame.StateTexture.vertex[4]==0.9 and GameTimeFrame.AddTexture.vertex[4]==0.9)
assert(native:ToggleLiveMinimap("binding"))
print("P0540 landscape shell, utility art identity, load fallback, mail visibility, native handler, exact restoration and retry PASS")
-- P0544 overlay notifications are additive, never a prerequisite to native lease.
local starts,stops=0,0
Logres.LiveMinimapQuests={Start=function()starts=starts+1 end,Stop=function()stops=stops+1 end}
open532();assert(starts==1)
locked=true;assert(not native:ToggleLiveMinimap("binding"));assert(stops==0 and native.liveMapLease and native.liveMapClosePending)
assert(native:GetLiveProjectionIntent() and native:CanRetainDeferredMinimap())
native:Reconcile("combat-event");assert(stops==0 and native.liveMapLease)
locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532();assert(stops==1)
open532();assert(starts==2);immersion=false;native:Reconcile("preference");restored532();assert(stops==2)
immersion=true;native:Reconcile("preference")
Logres.LiveMinimapQuests.Start=function()error("overlay unavailable")end
open532();assert(native.liveMapLease and cluster.shown);assert(native:ToggleLiveMinimap("binding"));restored532()
print("P0544 native lease overlay notifications, deferred close, OFF and failed overlay preserve stock PASS")

-- P0564: automatic location closure retains only valid independent projection intent,
-- not the old header or a native mutation. Hard rotation invalidation still withdraws.
Logres.LiveMinimapQuests.Start=function()starts=starts+1 end
open532();local before=stops;locked=true;location=secret
native:OnNativeEvent("ZONE_CHANGED_INDOORS")
assert(native.liveMapCloseSource=="location-data-unavailable" and native:CanRetainDeferredMinimap())
assert(native:GetLiveProjectionIntent() and not s.locationHeader.shown and stops==before)
native:OnNativeEvent("CVAR_UPDATE","rotateMinimap")
assert(not native:GetLiveProjectionIntent() and not native:CanRetainDeferredMinimap() and stops==before+1)
locked=false;location="Dun Morogh";native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532()
print("P0564 deferred close, independent intent, invalidation and exact restore PASS")

-- P0569 exact live-lease trial: explicit steps, native click/motion off before scale
-- writes, no setter on routine map use, exact captured restoration or normal reset.
local click,motion,wheel=true,false,true
local scale,scaleWrites,refreshes=1.25,0,0
local wheelWrites,wheelReads=0,0
local initialWheel=true
local failScale,failReset,failInput=false,false,false
function Minimap:IsMouseClickEnabled() return click end
function Minimap:IsMouseMotionEnabled() return motion end
function Minimap:IsMouseWheelEnabled() wheelReads=wheelReads+1;return wheel end
function Minimap:SetMouseClickEnabled(v) assert(not locked);click=v end
function Minimap:SetMouseMotionEnabled(v) assert(not locked);motion=v;if failInput then failInput=false;error("partial input failure") end end
function Minimap:EnableMouseWheel(v) assert(not locked);wheelWrites=wheelWrites+1;wheel=v end
function Minimap:GetIconScale() return scale end
function Minimap:SetIconScale(v)
    assert(not locked and not click and not motion and wheel==initialWheel)
    scaleWrites=scaleWrites+1;scale=v
    if failScale and v<1 then error("partial scale failure") end
    if failReset and v>=1 then error("restore failure") end
end
function Minimap:UpdateBlips() assert(not locked);refreshes=refreshes+1 end
assert(not native:StepBlipTrial());assert(scaleWrites==0)
open532();assert(scaleWrites==0)
for i,v in ipairs({1,0.1,0.01,0}) do
    assert(native:StepBlipTrial());assert(scale==v and not click and not motion and wheel==initialWheel)
    -- Model the stock OnMouseWheel -> zoom button route from P0532;
    -- not a claim about client mouse hit testing. Zoom both directions.
    Minimap.z=2
    if wheel then zin:Click() end;assert(Minimap.z==3)
    if wheel then zout:Click() end;assert(Minimap.z==2)
    native:RefreshLiveMinimapZoom()
    assert(s.zoomLabel.text=="3/6")
    assert(wheelWrites==0 and wheelReads==0)
    local status=native:GetBlipTrialStatus()
    assert(status.wheelPolicy=="native-unchanged")
    assert(status.active and status.step==i and status.requestedScale==v and status.restorePolicy=="captured")
end
assert(native:RefreshBlipTrial() and refreshes==1)
assert(native:StepBlipTrial() and scale==1.25 and click and not motion and wheel)
assert(not native:GetBlipTrialStatus().active)
assert(native:StepBlipTrial());assert(native:StepBlipTrial());assert(native:ToggleLiveMinimap("binding"));restored532()
assert(scale==1.25 and click and not motion and wheel)
-- Combat defers the restore and never performs a setter. Regen restores before close.
open532();assert(native:StepBlipTrial());assert(native:StepBlipTrial());locked=true
local before=scaleWrites;native:OnNativeEvent("PLAYER_REGEN_DISABLED")
assert(not native:StepBlipTrial() and not native:RestoreBlipTrial("manual") and scaleWrites==before)
assert(native:GetBlipTrialStatus().pending and not click)
assert(not native:ToggleLiveMinimap("binding"));locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532()
assert(scale==1.25 and click and wheel and not native:GetBlipTrialStatus().active)
-- Setter failure after a mutation rolls back; failed reset retains the input gate and lease.
open532();assert(native:StepBlipTrial());failScale=true;assert(not native:StepBlipTrial());failScale=false
assert(scale==1.25 and click and wheel and not native:GetBlipTrialStatus().active)
assert(native:StepBlipTrial());assert(native:StepBlipTrial());failReset=true
assert(not native:ToggleLiveMinimap("binding") and native.liveMapLease and not click and native:GetBlipTrialStatus().pending)
failReset=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532();assert(click and wheel and scale==1.25)
-- Missing/secret captures refuse before writes; no getter explicitly resets normal scale 1.
open532();local getter=Minimap.GetIconScale;Minimap.GetIconScale=function()return secret end
before=scaleWrites;assert(not native:StepBlipTrial() and scaleWrites==before and click and wheel)
Minimap.GetIconScale=getter;failInput=true;assert(not native:StepBlipTrial() and scaleWrites==before and click and wheel and not motion)
Minimap.GetIconScale=nil;assert(native:StepBlipTrial());assert(native:GetBlipTrialStatus().restorePolicy=="normal-1-reset")
assert(native:StepBlipTrial());assert(native:RestoreBlipTrial("manual") and scale==1 and click and wheel)
Minimap.GetIconScale=getter
-- Preserve even an originally disabled wheel. A missing wheel API is not
-- a reason to refuse the trial: wheel is outside the mutation lease.
initialWheel=false;wheel=false
local wheelGetter,wheelSetter=Minimap.IsMouseWheelEnabled,Minimap.EnableMouseWheel
Minimap.IsMouseWheelEnabled=nil;Minimap.EnableMouseWheel=nil
for _,v in ipairs({1,0.1,0.01,0}) do
    assert(native:StepBlipTrial() and scale==v and not click and not motion and not wheel)
end
assert(native:RestoreBlipTrial("manual") and not wheel and click and not motion)
Minimap.IsMouseWheelEnabled=wheelGetter;Minimap.EnableMouseWheel=wheelSetter
assert(wheelWrites==0 and wheelReads==0)
initialWheel=true;wheel=true
assert(native:ToggleLiveMinimap("binding"));restored532()
print("P0569 explicit scale trial, input guard, exact or explicit normal restoration, failure, combat, lease release PASS")
print("P0570 native wheel unchanged, modeled bidirectional zoom, disabled/missing wheel API, restoration PASS")

-- P0572: the live chart defaults to clean only with the tested-build
-- replacement and visible stock fallback. Use the actual shell/lease, mock
-- ordinary overlay readiness (the renderer has separate actual-source tests).
local o={}
local ready=true;local facing=0;local build="71139"
local detailReady=true;local detailUpdates,detailClears=0,0
function o:UpdateDetails(view,force) assert(view==self.view);detailUpdates=detailUpdates+1;return detailReady,"detail-party-position-unreadable" end
function o:ClearDetails() detailClears=detailClears+1 end
local initialContext="outdoor"
function o:Start(root)
    self.shellRoot=root;self.ordinaryIndoor=initialContext=="indoor" or initialContext=="indoor-ready"
    self.nativeMap=Minimap;self.running=true
    self.presented=ready and (initialContext=="outdoor" or (initialContext=="indoor-ready" and self.indoorTrialWanted==true))
    self.fieldReady=true;self.markerReady=true;self.territoryReady=true
    self.view={combat=false,build=build,rotating=false,facing=facing}
    if initialContext=="indoor-ready" and self.indoorTrialWanted==true then self.view.surfaceScope="indoor-zone-comparison" end
    self.cache={result={densityMapStatus="ordinary-list"}}
end
function o:Stop() self.running=false;self.presented=false;assert(not self.cleanBlipOwner) end
Logres.LiveMinimapQuests=o
local button,cue,heading=s.chartTrackingButton,s.cleanBlipCue,s.cleanBlipHeading
assert(s.cleanBlipReady and button and cue and heading and not cue.mouse and not cue.wheel)
scale=1.25;local writes=scaleWrites
open532();assert(native:GetBlipTrialStatus().clean and scale==0 and scaleWrites==writes+1)
assert(button:IsVisible() and not tracking:IsShown() and not tracking.Button:IsVisible() and cue:IsVisible() and native:GetBlipTrialStatus().trackingReplacement)
;(function()
    assert(s.chartTrackingHost.point[2]==tracking.Button and s.chartTrackingHost.width==23)
    assert(s.chartTrackingMenu.point[2]==button and not s.chartTrackingMenu:IsShown())
    local originalScript=tracking.Button.scripts.OnClick
    local savedWrites=scaleWrites
    button.scripts.OnClick();assert(s.chartTrackingMenu:IsVisible() and scaleWrites==savedWrites)
    local function controlAt(y)
        for _,f in ipairs(frames) do
            if f.parent==s.chartTrackingMenu and f.point and f.point[5]==y and f.scripts.OnClick then return f end
        end
    end
    local auction=assert(controlAt(-28));assert(Logres:GetPreference("ambientNPC_auction"))
    auction.scripts.OnClick();assert(not Logres:GetPreference("ambientNPC_auction") and scaleWrites==savedWrites)
    auction.scripts.OnClick();assert(Logres:GetPreference("ambientNPC_auction"))
    assert(controlAt(-4)).scripts.OnClick();assert(not Logres:GetPreference("chartMailbox") and not Logres:GetPreference("ambientNPC_auction"))
    button.scripts.OnClick();assert(not s.chartTrackingMenu:IsShown() and tracking.Button.scripts.OnClick==originalScript)
    assert(scaleWrites==savedWrites and not button.wheel)
    chartPrefs={}
    print("P0582 header tracking menu, shared prefs, no native scale write and exclusive ownership PASS")
end)()
;(function()
    local art=s.cleanBlipArt
    assert(s.cleanBlipArtAvailable and art and art:IsVisible() and not heading:IsVisible())
    assert(cue.point[2]==Minimap and cue.width==24 and cue.height==24 and art.rotation==0)
    assert(cue.chartHoverReady and cue.motionEnabled and not cue.clickEnabled and cue.propagateMotion and not cue.wheel)
    assert(not cue.scripts.OnClick and not cue.scripts.OnMouseDown)
    assert(native:GetBlipTrialStatus().playerCueArt and native:GetBlipTrialStatus().playerCueHoverReady)
    local shown,owner,title,lines=false,nil,nil,{}
    GameTooltip={SetOwner=function(_,f)owner=f end,IsOwned=function(_,f)return f==owner end,
        SetText=function(_,t)title=t;lines={} end,AddLine=function(_,t)lines[#lines+1]=t end,
        Show=function()shown=true end,Hide=function()shown=false end}
    cue.scripts.OnEnter(cue);assert(shown and title=="You" and lines[1]=="Player position and facing")
    assert(native:GetBlipTrialStatus().playerCueHoverShows==1)
    owner=button;cue.scripts.OnLeave(cue);assert(shown) -- don't hide another owner's tooltip
    owner=cue;cue.scripts.OnLeave(cue);assert(not shown)
    GameTooltip=nil
    o.view.facing=math.pi/2;native:UpdateCleanBlipView(o.view);assert(art.rotation==math.pi/2 and art:IsVisible())
    o.view.rotating=true;native:UpdateCleanBlipView(o.view);assert(art.rotation==0)
    -- Force an optional artwork failure and retain the proven fallback.
    local rotate=art.SetRotation;art.SetRotation=function()error("rotation refused")end
    o.view.rotating=false;o.view.facing=math.pi;native:UpdateCleanBlipView(o.view)
    assert(not art.shown and not s.cleanBlipArtAvailable and heading:IsVisible() and s.cleanBlipDot.shown and s.cleanBlipRim.shown)
    assert(native:GetBlipTrialStatus().clean and scale==0 and scaleWrites==writes+1)
    art.SetRotation=rotate
    o.view.facing=0;native:UpdateCleanBlipView(o.view)
    print("P0581 player arrow north-up, rotating, passive hover, optional rotation fallback PASS")
end)()
assert(cue.point[2]==Minimap and heading.point[4]==0 and heading.point[5]==10)
assert(not click and not motion and wheel and wheelReads==0 and wheelWrites==0)
assert(o.cleanBlipOwner==native and detailUpdates>0)
o.view.facing=math.pi/2;native:UpdateCleanBlipView(o.view)
assert(math.abs(heading.point[4]+10)<1e-9 and math.abs(heading.point[5])<1e-9)
o.view.rotating=true;native:UpdateCleanBlipView(o.view);assert(heading.point[4]==0 and heading.point[5]==10)
Minimap.z=2;zin:Click();native:RefreshLiveMinimapZoom();zout:Click();native:Reconcile("routine")
assert(scale==0 and scaleWrites==writes+1 and Minimap.z==2)
native:ToggleCleanBlips();assert(scale==1.25 and click and not motion and wheel and not cue.shown and not o.cleanBlipOwner)
assert(not button:IsVisible() and tracking:IsVisible() and not native:GetBlipTrialStatus().cleanWanted)
assert(native:ToggleLiveMinimap("binding"));restored532();writes=scaleWrites
open532();assert(scaleWrites==writes and scale==1.25 and not native:GetBlipTrialStatus().active)
native:ToggleCleanBlips();assert(scale==0 and scaleWrites==writes+1)
assert(native:ToggleLiveMinimap("binding"));restored532();assert(scale==1.25 and not cue.shown)
open532();assert(scale==0 and native:GetBlipTrialStatus().clean)
-- Explicit developer trial starts by releasing a clean lease; no double owner.
assert(native:StepBlipTrial() and not native:GetBlipTrialStatus().active and scale==1.25)
assert(native:StepBlipTrial() and scale==1 and not native:GetBlipTrialStatus().clean)
assert(native:RestoreBlipTrial("manual") and scale==1.25)
native:ToggleCleanBlips();assert(scale==0)
-- Missing ordinary heading restores once, without a stale directional cue.
o.view.facing=secret;native:UpdateCleanBlipView(o.view)
assert(scale==1.25 and not cue.shown and not o.cleanBlipOwner and not native:GetBlipTrialStatus().active)
writes=scaleWrites;native:UpdateCleanBlipView(nil);assert(scaleWrites==writes)
o.view.facing=0;native:ToggleCleanBlips();assert(scale==0)
button:Hide();native:UpdateCleanBlipView(o.view);assert(scale==1.25 and not cue.shown)
native:ToggleCleanBlips();assert(scale==0)
o.cache.result.densityMapStatus="unknown";native:UpdateCleanBlipView(o.view);assert(scale==1.25 and not cue.shown)
o.cache.result.densityMapStatus="ordinary-list";native:ToggleCleanBlips();assert(scale==0)
-- Failed restore preserves the lease/input/cue; repeated draw notifications
-- must not reassert either direction. Explicit restoration can retry.
failReset=true;native:UpdateCleanBlipView(nil);writes=scaleWrites
assert(native:GetBlipTrialStatus().pending and cue.shown and not heading.shown and not click)
native:UpdateCleanBlipView(nil);assert(scaleWrites==writes)
failReset=false;native:ToggleCleanBlips();assert(scale==1.25 and click and not cue.shown)
assert(native:ToggleLiveMinimap("binding"));restored532()
-- Refuse on unavailable renderer, unsupported build, hidden stock fallback,
-- or restricted heading. No native mutation before readiness is established.
native.cleanBlipsWanted=true;ready=false;writes=scaleWrites;open532();assert(scaleWrites==writes)
native:ToggleCleanBlips();assert(scaleWrites==writes);assert(native:ToggleLiveMinimap("binding"));restored532()
ready=true;build="99999";open532();assert(scaleWrites==writes);assert(native:ToggleLiveMinimap("binding"));restored532()
build="71139";facing=secret;open532();assert(scaleWrites==writes and not cue.shown)
facing=0;o.view.facing=0
local prepare=s.PrepareChartTracking
s.PrepareChartTracking=function(self,stock) prepare(self,stock);button:Hide();return true end
native:ToggleCleanBlips();assert(scaleWrites==writes and tracking:IsVisible() and not button:IsVisible())
s.PrepareChartTracking=prepare;native:ToggleCleanBlips();assert(scale==0)
-- Combat uses the historical deferred restoration; no automatic reacquire
-- on regen in the same lease, even while the chart stays open.
locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");writes=scaleWrites
assert(native:GetBlipTrialStatus().pending and button:IsVisible() and not tracking:IsVisible())
native:ToggleCleanBlips();assert(scaleWrites==writes and cue.shown and not click)
locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED")
assert(scale==1.25 and click and not cue.shown and not native:GetBlipTrialStatus().active)
writes=scaleWrites;native:Reconcile("ordinary");assert(scaleWrites==writes)
-- Known-build normal-1 reset with no getter, exact getter refusal, OFF.
Minimap.GetIconScale=nil;native:ToggleCleanBlips();assert(scale==0 and native:GetBlipTrialStatus().restorePolicy=="normal-1-reset")
immersion=false;native:Reconcile("preference");restored532();assert(scale==1 and click and not cue.shown)
immersion=true;native:Reconcile("preference");Minimap.GetIconScale=function()return secret end;writes=scaleWrites
open532();assert(scaleWrites==writes and not cue.shown);assert(native:ToggleLiveMinimap("binding"));restored532()
Minimap.GetIconScale=getter
assert(wheelReads==0 and wheelWrites==0)
-- A known required live source refuses acquisition, or restores once when lost.
native.cleanBlipsWanted=true;detailReady=false;scale=1.25;writes=scaleWrites
open532();assert(scaleWrites==writes and not native:GetBlipTrialStatus().active)
assert(native:GetBlipTrialStatus().cleanReason=="detail-party-position-unreadable")
detailReady=true;native:ToggleCleanBlips();assert(scale==0 and native:GetBlipTrialStatus().clean)
local cleared=detailClears;detailReady=false;native:UpdateCleanBlipView(o.view)
assert(scale==1.25 and not native:GetBlipTrialStatus().active and detailClears>cleared)
writes=scaleWrites;native:UpdateCleanBlipView(o.view);assert(scaleWrites==writes)
assert(native:ToggleLiveMinimap("binding"));restored532();detailReady=true
print("P0573 detail preflight, lost source stock restoration and no reassert PASS")
print("P0572 clean chart one-write entry, heading, stock fallback, reopen, capability refusal, failed restore, combat/OFF and wheel preservation PASS")

-- P0580: ordinary indoor suspension restores native scale exactly once,
-- then consumes a one-shot recovery only once an ordinary outdoor view is ready.
;(function()
local function indoor()
    o.presented=false;o.view=nil;o.cache=nil
    native:UpdateCleanBlipView(nil,"surface-context-unavailable",true)
end
local function outdoor(combat,source)
    o.presented=true;o.view={combat=combat,build="71139",rotating=false,facing=0}
    o.cache={result={densityMapStatus=source or "ordinary-list"}}
    native:UpdateCleanBlipView(o.view)
end
local function status()return native:GetBlipTrialStatus()end
native.cleanBlipsWanted=true;scale=1.25;open532();assert(status().clean)
writes=scaleWrites;indoor()
assert(scale==1.25 and scaleWrites==writes+1 and click and not cue.shown and not status().active)
assert(status().cleanRecoveryPending and o.cleanBlipOwner==native and tracking:IsVisible() and not button:IsVisible())
for i=1,5 do indoor() end;assert(scaleWrites==writes+1)
-- Returning basis/source may briefly be unavailable; no write until ready.
native:UpdateCleanBlipView(nil,"player-world-unavailable",false)
outdoor(false,"unknown");assert(scaleWrites==writes+1 and status().cleanRecoveryPending)
local attempts=status().cleanRecoveryAttempts
outdoor(false);assert(scale==0 and scaleWrites==writes+2 and status().clean and not status().cleanRecoveryPending)
assert(status().cleanRecoveryAttempts==attempts+1 and status().cleanRecoveryResult=="outdoor-reacquired")
for i=1,5 do outdoor(false) end;assert(scaleWrites==writes+2)
-- Repeated natural cycles, not a lifetime single-use flag.
indoor();outdoor(false);assert(scale==0 and scaleWrites==writes+4)
-- Keep stock cancels automatic recovery without any new native write.
indoor();writes=scaleWrites;native:ToggleCleanBlips()
assert(not status().cleanRecoveryPending and not status().cleanWanted and not o.cleanBlipOwner)
outdoor(false);assert(scaleWrites==writes and scale==1.25)
native:ToggleCleanBlips();assert(scale==0)
-- Ordinary loss other than indoors never auto-recovers.
native:UpdateCleanBlipView(nil,"player-world-unavailable",false);writes=scaleWrites
outdoor(false);assert(scaleWrites==writes and not status().cleanRecoveryPending and scale==1.25)
native:ToggleCleanBlips();assert(scale==0)
-- Refusal on a recovered context is consumed even if the capability later returns.
indoor();detailReady=false;writes=scaleWrites;attempts=status().cleanRecoveryAttempts
outdoor(false);assert(scaleWrites==writes and not status().cleanRecoveryPending and status().cleanRecoveryAttempts==attempts+1)
detailReady=true;outdoor(false);assert(scaleWrites==writes);native:ToggleCleanBlips();assert(scale==0)
-- Suspend while locked; existing regen restore, then reacquire only OOC.
locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");writes=scaleWrites;indoor()
assert(status().pending and status().cleanRecoveryPending and scaleWrites==writes)
outdoor(true);assert(scaleWrites==writes)
locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED")
assert(scale==1.25 and scaleWrites==writes+1 and status().cleanRecoveryPending)
outdoor(false);assert(scale==0 and scaleWrites==writes+2 and status().clean)
-- Close and developer trial cannot leave a stale recovery callback.
indoor();assert(native:ToggleLiveMinimap("binding"));restored532();assert(not o.cleanBlipOwner and not status().cleanRecoveryPending)
open532();assert(status().clean);indoor();assert(native:StepBlipTrial());assert(not status().cleanRecoveryPending and not o.cleanBlipOwner)
assert(native:RestoreBlipTrial("manual"));assert(native:ToggleLiveMinimap("binding"));restored532()
assert(wheelReads==0 and wheelWrites==0)
print("P0580 indoor restore, readiness wait, one-shot recovery, repeated cycles, Keep stock, refusal, combat and close PASS")
end)()
-- P0582: exact stock tracking owner gates acquisition; on partial failure restore stock.
;(function()
    native.cleanBlipsWanted=true
    tracking.protected=true;local before=scaleWrites;open532()
    assert(not native:GetBlipTrialStatus().clean and tracking:IsVisible() and not button:IsVisible() and scaleWrites==before)
    assert(native:ToggleLiveMinimap("binding"));restored532();tracking.protected=false
    local hide,show=tracking.Hide,tracking.Show
    tracking.Hide=function(self) hide(self);error("hide partially failed") end
    open532();assert(not native:GetBlipTrialStatus().active and tracking:IsVisible() and not button:IsVisible() and scaleWrites==before)
    tracking.Hide=hide;assert(native:ToggleLiveMinimap("binding"));restored532()
    open532();assert(native:GetBlipTrialStatus().clean and not tracking:IsVisible())
    button.scripts.OnClick();assert(s.chartTrackingMenu:IsVisible())
    tracking.Show=function() error("show refused") end
    assert(not native:ToggleCleanBlips());assert(native:GetBlipTrialStatus().pending and native:GetBlipTrialStatus().reason=="tracking-restore-failed")
    assert(button:IsVisible() and not s.chartTrackingMenu:IsShown() and not tracking:IsVisible())
    tracking.Show=show;assert(native:ToggleCleanBlips());assert(tracking:IsVisible() and not button:IsVisible() and not native:GetBlipTrialStatus().active)
    assert(native:ToggleLiveMinimap("binding"));restored532()
    print("P0582 protected owner refusal, partial hide rollback, deferred stock restoration and recovery PASS")
end)()
;(function()
    local shell=Logres.MinimapPreview:NewLiveShell();assert(shell:Build())
    local set=methods.SetTexture;methods.SetTexture=function(self,t)
        if t:find("chart_player_arrow.tga",1,true) then return false end
        return set(self,t)
    end
    local motion=methods.SetMouseMotionEnabled
    methods.SetMouseMotionEnabled=nil
    assert(shell:BuildCleanBlipControls(native))
    methods.SetTexture=set;methods.SetMouseMotionEnabled=motion
    shell.root:Show()
    assert(not shell.cleanBlipArtAvailable and not shell.cleanBlipCue.chartHoverReady)
    assert(not shell.cleanBlipCue.mouse and not shell.cleanBlipCue.wheel and not shell.cleanBlipCue.clickEnabled)
    assert(shell:RenderCleanBlipCue({rotating=false,facing=0},Minimap))
    assert(shell.cleanBlipHeading:IsVisible() and not shell.cleanBlipArt.shown)
    shell:RenderCleanBlipState(false,false,false);assert(not shell.cleanBlipCue.shown)
    print("P0581 player asset and hover capability refusal retain passive fallback PASS")
end)()

-- P0583: open indoors before a clean lease exists, then recover once.
;(function()
    local function status() return native:GetBlipTrialStatus() end
    local function outdoor(combat,source)
        o.presented=true;o.ordinaryIndoor=false
        o.view={combat=combat,build="71139",rotating=false,facing=0}
        o.cache={result={densityMapStatus=source or "ordinary-list"}}
        if o.cleanBlipOwner then o.cleanBlipOwner:UpdateCleanBlipView(o.view) end
    end
    local function close() assert(native:ToggleLiveMinimap("binding"));restored532() end
    native.cleanBlipsWanted=true;initialContext="indoor";scale=1.25
    local before=scaleWrites;local attempts=status().cleanRecoveryAttempts
    open532();assert(status().cleanRecoveryPending and status().cleanRecoveryResult=="indoor-open-pending")
    assert(not status().active and o.cleanBlipOwner==native and tracking:IsVisible() and not button:IsVisible() and scaleWrites==before)
    for i=1,4 do o.cleanBlipOwner:UpdateCleanBlipView(nil,"surface-context-unavailable",true) end
    -- P0586: even a fully drawn indoor comparison cannot acquire or consume without opt-in.
    o.presented=true;o.view.surfaceScope="indoor-zone-comparison"
    local acquired,reason=native:TryCleanBlips();assert(not acquired and reason=="chart-replacement-unavailable")
    o.cleanBlipOwner:UpdateCleanBlipView(o.view)
    assert(status().cleanRecoveryPending and status().cleanRecoveryAttempts==attempts and scaleWrites==before)
    outdoor(true);outdoor(false,"unknown");assert(scaleWrites==before and status().cleanRecoveryPending)
    locked=true;outdoor(false);assert(scaleWrites==before and status().cleanRecoveryPending);locked=false
    outdoor(false);assert(status().clean and status().trackingReplacement and scale==0 and scaleWrites==before+1)
    assert(status().cleanRecoveryAttempts==attempts+1 and not status().cleanRecoveryPending)
    outdoor(false);assert(scaleWrites==before+1);close()
    -- Explicit Keep stock cancels an indoor-first pending token and survives reopen.
    open532();assert(status().cleanRecoveryPending);before=scaleWrites
    assert(native:ToggleCleanBlips());assert(not status().cleanWanted and not status().cleanRecoveryPending and not o.cleanBlipOwner)
    outdoor(false);assert(scaleWrites==before);close();open532();assert(not status().cleanRecoveryPending);close()
    native.cleanBlipsWanted=true;initialContext="unknown";open532();assert(not status().cleanRecoveryPending and not o.cleanBlipOwner);close()
    initialContext="indoor";open532();assert(status().cleanRecoveryPending);close();assert(not status().cleanRecoveryPending and not o.cleanBlipOwner)
    open532();detailReady=false;before=scaleWrites;attempts=status().cleanRecoveryAttempts;outdoor(false)
    assert(not status().cleanRecoveryPending and not status().active and status().cleanRecoveryAttempts==attempts+1)
    detailReady=true;outdoor(false);assert(scaleWrites==before);close();initialContext="outdoor"
    assert(wheelReads==0 and wheelWrites==0)
    print("P0583 indoor-first token, readiness/combat wait, one-shot refusal, Keep stock, unknown and close PASS")
end)()

-- P0586: explicit indoor trial owns one shared lease and cue. No second write
-- on an eligible transition, scope mismatch restores, Keep stock restores first.
;(function()
    local function status() return native:GetBlipTrialStatus() end
    local function view(indoor)
        o.ordinaryIndoor=indoor;o.presented=true;o.view={combat=false,build="71139",rotating=false,facing=0,
            surfaceScope=indoor and "indoor-zone-comparison" or "outdoor-zone-trial"}
        if o.cleanBlipOwner then o.cleanBlipOwner:UpdateCleanBlipView(o.view) end
    end
    native.cleanBlipsWanted=true;initialContext="indoor";o.indoorTrialWanted=true;scale=1.25
    local before=scaleWrites
    open532();assert(status().cleanRecoveryPending and not status().clean)
    view(true);assert(status().clean and status().cleanRecoveryResult=="indoor-reacquired" and not status().cleanRecoveryPending)
    assert(scaleWrites==before+1 and scale==0 and cue:IsVisible() and not tracking:IsShown())
    view(true);view(false);view(true);assert(scaleWrites==before+1 and status().clean)
    o.indoorTrialWanted=false;o.cleanBlipOwner:UpdateCleanBlipView(nil,"surface-context-unavailable",true)
    assert(scale==1.25 and scaleWrites==before+2 and tracking:IsShown() and not cue:IsVisible() and status().cleanRecoveryPending)
    view(false);assert(status().clean and scaleWrites==before+3)
    o.indoorTrialWanted=true;view(true);assert(status().clean and scaleWrites==before+3)
    assert(native:ToggleCleanBlips());assert(not status().cleanWanted and scale==1.25 and tracking:IsShown() and not cue:IsVisible())
    assert(native:ToggleLiveMinimap("binding"));restored532()
    native.cleanBlipsWanted=true;initialContext="outdoor";o.indoorTrialWanted=true
    open532();before=scaleWrites;view(true);assert(status().clean and scaleWrites==before)
    detailReady=false;view(true);assert(not status().clean and scaleWrites==before+1 and tracking:IsShown())
    detailReady=true;view(true);assert(not status().clean and scaleWrites==before+1)
    assert(native:ToggleLiveMinimap("binding"));restored532()
    o.indoorTrialWanted=false;initialContext="outdoor"
    assert(wheelReads==0 and wheelWrites==0)
    print("P0586 indoor opt-in, same-lease transition, single cue, stock restore, refusal/no retry PASS")
end)()

-- P0587: model the default-on ordinary indoor view already presented by Start.
;(function()
    local function status() return native:GetBlipTrialStatus() end
    native.cleanBlipsWanted=true;o.indoorTrialWanted=true;initialContext="indoor-ready";scale=1.25
    local before=scaleWrites;local attempts=status().cleanRecoveryAttempts
    open532();assert(status().clean and status().trackingReplacement and cue:IsVisible() and not tracking:IsShown())
    assert(scale==0 and scaleWrites==before+1 and not status().cleanRecoveryPending and status().cleanRecoveryAttempts==attempts)
    for i=1,5 do o.cleanBlipOwner:UpdateCleanBlipView(o.view) end;assert(scaleWrites==before+1)
    assert(native:ToggleCleanBlips());assert(not status().cleanWanted and not status().active and scale==1.25 and tracking:IsShown() and not cue:IsVisible())
    assert(native:ToggleLiveMinimap("binding"));restored532();before=scaleWrites
    open532();assert(not status().active and not status().cleanRecoveryPending and scaleWrites==before and tracking:IsShown())
    assert(native:ToggleLiveMinimap("binding"));restored532()
    native.cleanBlipsWanted=true;o.indoorTrialWanted=false;open532();assert(not status().active and status().cleanRecoveryPending and scaleWrites==before)
    assert(native:ToggleLiveMinimap("binding"));restored532();assert(not status().cleanRecoveryPending)
    o.indoorTrialWanted=true;initialContext="outdoor";open532();assert(status().clean);assert(native:ToggleLiveMinimap("binding"));restored532()
    assert(wheelReads==0 and wheelWrites==0)
    print("P0587 indoor-first default acquire, no repeat, Keep stock across reopen, explicit OFF and outdoor regression PASS")
end)()

-- P0588: actual clean owner accepts new build indoors/outdoors, restores and
-- refuses unknown/restricted view builds before any blip mutation.
;(function()
    local function status() return native:GetBlipTrialStatus() end
    for _,admittedBuild in ipairs({"71309","71346","71427","71542"}) do
    for _,scope in ipairs({"outdoor","indoor-ready"}) do
        build=admittedBuild;initialContext=scope;o.indoorTrialWanted=true;native.cleanBlipsWanted=true;scale=1.25
        local before=scaleWrites
        open532();assert(status().clean and status().trackingReplacement and scale==0 and scaleWrites==before+1)
        assert(cue:IsVisible() and not tracking:IsShown())
        o.cleanBlipOwner:UpdateCleanBlipView(o.view);assert(scaleWrites==before+1)
        assert(native:ToggleCleanBlips());assert(scale==1.25 and tracking:IsShown() and not cue:IsVisible())
        assert(native:ToggleLiveMinimap("binding"));restored532()
        for _,unsupported in ipairs({"71310","71347","71428",secret,71309,71346,71427}) do
            build=unsupported;native.cleanBlipsWanted=true;before=scaleWrites
            open532();assert(not status().clean and scaleWrites==before and tracking:IsShown())
            assert(native:ToggleLiveMinimap("binding"));restored532()
        end
    end
    end
    build="71139";initialContext="outdoor"
    print("P0588 audited new build native clean acquisition, restore, unknown/restricted build refusal PASS")
end)()

-- P0589: actual prepared native lease, no combat layout writes. The
-- earlier fixtures deliberately exercise the historical unprepared path.
;(function()
    local originalBuildInfo=GetBuildInfo
    GetBuildInfo=function() return "1.60.1",(arg[2] or "71309"),"Dec 5 2026",16001 end
    build=arg[2] or "71309";initialContext="outdoor";native.cleanBlipsWanted=true
    local origStart,origStop=o.Start,o.Stop
    local builds=0
    function o:Build() assert(not locked);self.built=true;builds=builds+1 end
    function o:Start(root) origStart(self,root);self.view.combat=locked==true end
    function o:Stop()
        if self.cleanBlipOwner then self.cleanBlipOwner:UpdateCleanBlipView(nil) end
        self.running=false;self.presented=false
    end
    function o:Tick() self.view.combat=locked==true end
    local layoutWrites=0
    local owners={cluster,Minimap,Minimap.parent,zoneButton,zin,zout,tracking,tracking.Button}
    local restore={}
    for _,f in ipairs(owners) do
        for _,key in ipairs({"SetPoint","ClearAllPoints","SetParent","SetScale","SetAlpha","SetFrameStrata","SetFrameLevel","SetSize","SetScript","SetVertexColor"}) do
            local fn=f[key]
            if type(fn)=="function" then
                restore[#restore+1]={f,key,rawget(f,key)}
                f[key]=function(self,...)
                    assert(not locked,"combat native layout write: "..key)
                    layoutWrites=layoutWrites+1;return fn(self,...)
                end
            end
        end
    end
    local function hidden()
        assert(native.liveMapPrepared and not native.liveMapVisible and not native.liveMapRequested and not native.liveMapClosePending)
        assert(not cluster:IsVisible() and not s.root:IsVisible() and not o.running)
        assert(not tracking:IsVisible() and not button:IsVisible() and not cue:IsVisible() and not zin:IsVisible() and not zout:IsVisible())
        assert(not native:GetLiveProjectionIntent() and not Logres.MinimapLiveActive)
    end
    local function shown()
        assert(native.liveMapPrepared and native.liveMapVisible and native.liveMapRequested and not native.liveMapClosePending)
        assert(cluster:IsVisible() and s.root:IsVisible() and o.running and Logres.MinimapLiveActive)
        assert(native:GetLiveProjectionIntent())
    end
    -- P0619: explicit publication edges, after successful visibility writes.
    local chartEdges={}
    function Logres:RefreshControllerChartPlayerMenu()
        assert(self.MinimapLiveActive==s.root:IsVisible(),"chart notification precedes visible state")
        chartEdges[#chartEdges+1]=self.MinimapLiveActive and "open" or "close"
    end
    native:OnNativeEvent("PLAYER_ENTERING_WORLD")
    hidden();assert(builds==1 and not native.blipTrial and scale==1.25)
    assert(table.concat(chartEdges,",")=="close")
    local lease=native.liveMapLease
    local beforeLayout,beforeScale=layoutWrites,scaleWrites
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED")
    assert(native:ToggleLiveMinimap("binding"));shown();assert(not native.blipTrial and tracking:IsVisible())
    s:Hide();hidden()
    assert(native:ToggleLiveMinimap("command"));shown()
    assert(native:ToggleLiveMinimap("binding"));hidden()
    native:Reconcile("combat-event");hidden()
    assert(table.concat(chartEdges,",")=="close,open,close,open,close")
    assert(layoutWrites==beforeLayout and scaleWrites==beforeScale and native.liveMapLease==lease)
    -- Refused protection, unknown lock and native setter rollback leave closed pair.
    cluster.protected=true;assert(not native:ToggleLiveMinimap("binding"));cluster.protected=false;hidden()
    locked=secret;assert(not native:ToggleLiveMinimap("binding"));locked=true;hidden()
    local show=cluster.Show;cluster.Show=function(self) show(self);error("partial show refusal") end
    assert(not native:ToggleLiveMinimap("binding"));cluster.Show=show;hidden()
    assert(native:ToggleLiveMinimap("binding"));shown()
    local hide=cluster.Hide;cluster.Hide=function(self) hide(self);error("partial hide refusal") end
    assert(not native:ToggleLiveMinimap("binding"));cluster.Hide=hide;shown()
    -- Location source restriction must not close the visible chart.
    local oldLocation=location;location=secret;native:OnNativeEvent("ZONE_CHANGED_INDOORS");shown()
    assert(native.liveMapLocationDeferred and not s.locationHeader.shown)
    location=oldLocation
    assert(native:ToggleLiveMinimap("binding"));hidden()
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");hidden()
    assert(not native.liveMapLocationDeferred and native.liveMapLease==lease)
    assert(layoutWrites==beforeLayout and scaleWrites==beforeScale)
    -- Enter combat closed; leave visible -> one clean acquire after regen.
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED")
    assert(native:ToggleLiveMinimap("binding"));shown();assert(not native.blipTrial)
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");shown()
    assert(native.blipTrial and native.blipTrial.clean and scaleWrites==beforeScale+1 and scale==0)
    -- Combat close/reopen while scale restore is pending: no native mutation.
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");local writes=scaleWrites
    assert(native:ToggleLiveMinimap("binding"));hidden();assert(native.blipTrial and native.blipTrial.pending)
    assert(native:ToggleLiveMinimap("binding"));shown();assert(scaleWrites==writes)
    assert(native:ToggleLiveMinimap("binding"));hidden();assert(scaleWrites==writes)
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");hidden()
    assert(not native.blipTrial and scale==1.25 and native.liveMapLease==lease)
    -- Actual release must restore layout and original native shown snapshot.
    assert(native:Toggle("navigation"));restored532();assert(cluster.shown and not native.liveMapPrepared)
    assert(native:Toggle("navigation"));assert(not cluster.shown)
    native:OnNativeEvent("PLAYER_ENTERING_WORLD");hidden()
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED")
    immersion=false;native:Reconcile("preference");assert(native.liveMapPreparedInvalid and not cluster.shown)
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");restored532();assert(cluster.shown and not native.liveMapPrepared)
    -- Unsupported preparation: guarded originally-shown stock visibility only.
    GetBuildInfo=function() return "1.60.1","99999","Dec 5 2026",16001 end
    immersion=true;native:Reconcile("preference");assert(not native.liveMapLease and not cluster.shown)
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");beforeLayout=layoutWrites;beforeScale=scaleWrites
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapCombatStock and cluster.shown and not s.root.shown)
    native:Reconcile("combat-event");assert(cluster.shown)
    assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapCombatStock and not cluster.shown)
    assert(layoutWrites==beforeLayout and scaleWrites==beforeScale)
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");assert(not cluster.shown and not native.liveMapLease)
    Logres.RefreshControllerChartPlayerMenu=nil
    for _,v in ipairs(restore) do v[1][v[2]]=v[3] end
    o.Start,o.Stop=origStart,origStop;GetBuildInfo=originalBuildInfo
    print("P0589 prepared first combat open/close/reopen, no locked layout/scale writes, rollback, protected refusal, location continuity, regen intent, stock and OFF PASS")
end)()

-- P0591: exact Combined Backpack foreground owner, independent chart layers,
-- two restoration tokens (including a parent setter that cascades to count).
;(function()
    local originalBuildInfo=GetBuildInfo
    GetBuildInfo=function() return "1.60.1",(arg[2] or "71309"),"Dec 5 2026",16001 end
    build=arg[2] or "71309";initialContext="outdoor";native.cleanBlipsWanted=true
    local origStart,origStop=o.Start,o.Stop
    function o:Start(root) origStart(self,root);self.view.combat=locked==true end
    function o:Stop()
        if self.cleanBlipOwner then self.cleanBlipOwner:UpdateCleanBlipView(nil) end
        self.running=false;self.presented=false
    end
    local bag=widget(UIParent);bag.strata="MEDIUM"
    local count=widget(bag);count.strata="HIGH";bag.CountContainer=count
    ContainerFrameCombinedBags=bag
    local writes=0;local getReads=0;local rejectCount=false
    function bag:SetFrameStrata(v)
        assert(not locked,"locked bag root write");writes=writes+1;self.strata=v
        -- Model native parent propagation; CountContainer still has its own
        -- source-defined HIGH token that must be restored after root.
        count.strata=v
    end
    function count:SetFrameStrata(v)
        assert(not locked,"locked bag count write");writes=writes+1;self.strata=v
        if rejectCount then error("partial count refusal") end
    end
    function bag:GetFrameStrata() assert(not self.protected,"protected bag getter");getReads=getReads+1;return self.strata end
    local function original() assert(bag.strata=="MEDIUM" and count.strata=="HIGH" and not native.chartBagLayer) end
    local function raised() assert(bag.strata=="DIALOG" and count.strata=="DIALOG" and native.chartBagLayer.applied and not native.chartBagPending) end
    native:OnNativeEvent("PLAYER_ENTERING_WORLD")
    assert(native.liveMapPrepared and not native.liveMapVisible);original();assert(writes==0)
    assert(native:ToggleLiveMinimap("binding"));raised();assert(native.liveMapVisible and cluster.strata=="MEDIUM" and s.locationHeader.strata=="HIGH")
    local before=writes
    assert(native:SyncChartBagForeground(true));assert(writes==before)
    assert(native:ToggleLiveMinimap("binding"));original();assert(not native.liveMapVisible)
    -- First open in combat retains immediate chart visibility, not a new bag setter.
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");before=writes
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapVisible and native.chartBagPending);original()
    assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapVisible and not native.chartBagPending);original();assert(writes==before)
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapVisible and native.chartBagPending);original()
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");raised();assert(native.liveMapVisible)
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");before=writes
    assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapVisible and native.chartBagPending and bag.strata=="DIALOG")
    assert(native:ToggleLiveMinimap("binding"));raised();assert(native.liveMapVisible and writes==before)
    assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapVisible and native.chartBagPending and writes==before)
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");original();assert(not native.liveMapVisible)
    -- Protection/secret/foreign source failure cannot block or hide the chart.
    bag.protected=true;before=writes;local reads=getReads
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapVisible and writes==before and getReads==reads and not native.chartBagLayer)
    bag.protected=false;assert(native:ToggleLiveMinimap("binding"));original()
    count.strata=secret;before=writes
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapVisible and writes==before and not native.chartBagLayer)
    count.strata="HIGH";assert(native:ToggleLiveMinimap("binding"));original()
    count.parent=UIParent;before=writes
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapVisible and writes==before and not native.chartBagLayer)
    count.parent=bag;assert(native:ToggleLiveMinimap("binding"));original()
    count.protected=true;reads=getReads
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapVisible and writes==before and getReads==reads and not native.chartBagLayer)
    count.protected=false;assert(native:ToggleLiveMinimap("binding"));original()
    bag.strata="DIALOG";before=writes
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapVisible and writes==before and not native.chartBagLayer)
    assert(native:ToggleLiveMinimap("binding"));assert(bag.strata=="DIALOG" and count.strata=="HIGH" and writes==before)
    bag.strata="MEDIUM";original()
    -- A bag loaded after chart open receives one bounded existing addon event.
    ContainerFrameCombinedBags=nil
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapVisible and not native.chartBagLayer)
    ContainerFrameCombinedBags=bag;native:OnNativeEvent("ADDON_LOADED","Blizzard_UIPanels_Game");raised()
    assert(native:ToggleLiveMinimap("binding"));original()
    -- Explicit count layer not inherited: setter partial error then exact rollback.
    local inherited=bag.SetFrameStrata
    function bag:SetFrameStrata(v) assert(not locked);writes=writes+1;self.strata=v end
    local oldSet=count.SetFrameStrata
    function count:SetFrameStrata(v) oldSet(self,v);if v=="DIALOG" then error("partial count refusal") end end
    assert(native:ToggleLiveMinimap("binding"));original();assert(native.liveMapVisible and native.chartBagReason=="bag-acquire-rolled-back")
    assert(native:ToggleLiveMinimap("binding"));original();bag.SetFrameStrata=inherited;count.SetFrameStrata=oldSet
    -- External layer supersession is not overwritten, and no arbitrary owner is touched.
    assert(native:ToggleLiveMinimap("binding"));raised();bag.strata="HIGH";count.strata="HIGH";before=writes
    assert(native:ToggleLiveMinimap("binding"));assert(not native.chartBagLayer and writes==before and bag.strata=="HIGH")
    bag.strata="MEDIUM";original()
    -- Count restore failure holds token for an explicit regen edge (no polling).
    assert(native:ToggleLiveMinimap("binding"));raised();rejectCount=true
    assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapVisible and native.chartBagLayer and native.chartBagPending)
    rejectCount=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");original()
    assert(native:ToggleLiveMinimap("binding"));raised()
    immersion=false;native:Reconcile("preference");original();assert(not native.liveMapLease)
    ContainerFrameCombinedBags=nil;immersion=true;GetBuildInfo=originalBuildInfo;o.Start,o.Stop=origStart,origStop
    print("P0591 Combined Backpack exact foreground token, count cascade, rollback, combat deferral, foreign/protected/secret refusal, close/OFF and unchanged chart strata PASS")
end)()

-- P0593: actual shared foreground lease, exact roots and native child strata.
-- Separate function keeps this growing fixture below Lua 5.4's local limit.
;(function()
    local originalBuildInfo=GetBuildInfo
    GetBuildInfo=function() return "1.60.1",(arg[2] or "71309"),"Dec 6 2026",16001 end
    build=arg[2] or "71309";initialContext="outdoor";native.cleanBlipsWanted=true
    local origStart,origStop=o.Start,o.Stop
    function o:Start(root) origStart(self,root);self.view.combat=locked==true end
    function o:Stop()
        if self.cleanBlipOwner then self.cleanBlipOwner:UpdateCleanBlipView(nil) end
        self.running=false;self.presented=false
    end
    local writes,reads=0,0
    local function panel(parent,strata,visible,cascade)
        local f=widget(parent);f.strata=strata;f.shown=visible~=false
        function f:GetFrameStrata() assert(not locked and not self.protected);reads=reads+1;return self.strata end
        function f:SetFrameStrata(value)
            assert(not locked and not self.protected);writes=writes+1;self.strata=value
            if cascade then
                local function propagate(node)
                    for _,child in ipairs(frames) do
                        if child.parent==node then child.strata=value;propagate(child) end
                    end
                end
                propagate(self)
            end
            if self.reject==value then error("partial foreground setter refusal") end
        end
        function f:HookScript(event,callback)
            assert(not locked and not self.protected)
            local old=self.scripts[event]
            self.scripts[event]=function(...) if old then old(...) end;callback(...) end
        end
        return f
    end
    local merchant=panel(UIParent,"MEDIUM",true,true)
    local merchantArt=panel(merchant,"MEDIUM")
    local merchantButton=panel(merchant,"HIGH")
    local merchantModal=panel(merchant,"TOOLTIP")
    local merchantBack=panel(merchant,"LOW")
    MerchantFrame=merchant
    local character=panel(UIParent,"MEDIUM",false,true);CharacterFrame=character
    local info=panel(character,"HIGH")
    local spell=panel(UIParent,"MEDIUM",false);PlayerSpellsFrame=spell
    local spellChild=panel(spell,"HIGH");spellChild.protected=true
    -- P0594: actual regression is the non-fullscreen world map, not the
    -- already-foreground fullscreen mock used for P0593. Native root,
    -- blackout, border, quest list, and popup must never be sampled or lifted.
    local world=panel(UIParent,"MEDIUM",true,true);WorldMapFrame=world
    local mapBlackout=panel(world,"LOW")
    local mapBorder=panel(world,"HIGH")
    local questLog=panel(world,"HIGH");QuestMapFrame=questLog
    local popup=panel(UIParent,"MEDIUM",true,true);QuestLogPopupDetailFrame=popup
    local popupDetails=panel(popup,"HIGH")
    local mapTouches=0
    for _,frame in ipairs({world,mapBlackout,mapBorder,questLog,popup,popupDetails}) do
        for _,method in ipairs({"GetParent","GetFrameStrata","SetFrameStrata","GetNumChildren","GetChildren","HookScript","IsShown"}) do
            local original=frame[method]
            frame[method]=function(...) mapTouches=mapTouches+1;return original(...) end
        end
    end
    local taxi=panel(UIParent,"MEDIUM",true,true);TaxiFrame=taxi
    local route=panel(taxi,"HIGH")
    local unrelated=panel(UIParent,"MEDIUM",true)
    local function lease(name) return native.chartForegroundLeases and native.chartForegroundLeases[name] end
    local function merchantOriginal()
        assert(merchant.strata=="MEDIUM" and merchantArt.strata=="MEDIUM" and merchantButton.strata=="HIGH")
        assert(merchantModal.strata=="TOOLTIP" and merchantBack.strata=="LOW" and not lease("MerchantFrame"))
    end
    local function merchantRaised()
        assert(merchant.strata=="DIALOG" and merchantArt.strata=="DIALOG" and merchantButton.strata=="DIALOG")
        assert(merchantModal.strata=="TOOLTIP" and merchantBack.strata=="LOW" and lease("MerchantFrame").applied)
    end
    native:OnNativeEvent("PLAYER_ENTERING_WORLD");merchantOriginal();assert(native.liveMapPrepared and not native.liveMapVisible)
    local before=writes
    assert(native:ToggleLiveMinimap("binding"));merchantRaised()
    assert(native.liveMapVisible and cluster.strata=="MEDIUM" and s.locationHeader.strata=="HIGH")
    assert(character.strata=="MEDIUM" and unrelated.strata=="MEDIUM")
    local function mapOriginal(expected)
        assert(world.strata==expected and mapBlackout.strata=="LOW" and mapBorder.strata=="HIGH")
        assert(questLog.strata=="HIGH" and popup.strata=="MEDIUM" and popupDetails.strata=="HIGH")
        assert(not lease("WorldMapFrame") and not lease("QuestMapFrame") and not lease("QuestLogPopupDetailFrame"))
        assert(not native.chartForegroundHooks[world] and not native.chartForegroundHooks[popup] and mapTouches==0)
    end
    mapOriginal("MEDIUM")
    assert(not native:AcquireChartForeground("WorldMapFrame",world))
    assert(not native:AcquireChartForeground("QuestMapFrame",questLog))
    assert(not native:AcquireChartForeground("QuestLogPopupDetailFrame",popup))
    -- World map opened after chart and native display mode transition;
    -- these visibility and strata assignments model Blizzard's ownership.
    world:Hide();world:Show();popup:Hide();popup:Show()
    native:OnNativeEvent("ADDON_LOADED","Blizzard_WorldMap");mapOriginal("MEDIUM")
    world.strata="FULLSCREEN";native:SyncChartForeground(true);mapOriginal("FULLSCREEN")
    world.strata="MEDIUM";mapOriginal("MEDIUM");merchantRaised()
    -- Do not touch TaxiFrame before the flight host chooses its recovery path.
    assert(taxi.strata=="MEDIUM" and route.strata=="HIGH" and not lease("TaxiFrame") and not taxi.scripts.OnShow)
    assert(native:SetChartFlightRecovery(taxi,true));assert(taxi.strata=="DIALOG" and route.strata=="DIALOG" and lease("TaxiFrame").applied)
    assert(native:SetChartFlightRecovery(taxi,false));assert(taxi.strata=="MEDIUM" and route.strata=="HIGH" and not lease("TaxiFrame"))
    assert(writes>before);before=writes;native:SyncChartForeground(true);assert(writes==before)
    character:Show();assert(character.strata=="DIALOG" and info.strata=="DIALOG" and lease("CharacterFrame").applied)
    character:Hide();assert(character.strata=="MEDIUM" and info.strata=="HIGH" and not lease("CharacterFrame"))
    -- Protected child is classified before reading its presentation state;
    -- no write on any part of a refused owner, other panels stay active.
    before=writes;spell:Show();assert(writes==before and spell.strata=="MEDIUM" and not lease("PlayerSpellsFrame"));merchantRaised()
    spell:Hide();spellChild.protected=false;spell:Show();assert(spell.strata=="DIALOG" and spellChild.strata=="DIALOG")
    spell:Hide();assert(spell.strata=="MEDIUM" and spellChild.strata=="HIGH")
    spellChild.strata=secret;before=writes;spell:Show();assert(writes==before and not lease("PlayerSpellsFrame"));spell:Hide();spellChild.strata="HIGH"
    -- Load-on-demand roots and independent owner identities, not frame scans.
    local professions=panel(UIParent,"MEDIUM",true);ProfessionsFrame=professions
    native:OnNativeEvent("ADDON_LOADED","Blizzard_Professions")
    assert(professions.strata=="DIALOG" and lease("ProfessionsFrame").applied)
    local others={"QuestFrame","GossipFrame","ClassTrainerFrame","BankFrame","TradeFrame","GuildRegistrarFrame","PetitionFrame","TabardFrame","MailFrame","AuctionHouseFrame"}
    for _,name in ipairs(others) do _G[name]=panel(UIParent,"MEDIUM",false) end
    native:OnNativeEvent("ADDON_LOADED","Blizzard_UIPanels_Game")
    for _,name in ipairs(others) do
        local f=_G[name];f:Show();assert(f.strata=="DIALOG" and lease(name).applied,name)
        f:Hide();assert(f.strata=="MEDIUM" and not lease(name),name)
    end
    assert(not native:AcquireChartForeground("UnrelatedFrame",unrelated) and unrelated.strata=="MEDIUM")
    assert(native:ToggleLiveMinimap("binding"));merchantOriginal();assert(professions.strata=="MEDIUM");mapOriginal("MEDIUM")
    -- Exact restoration after a parent propagation and partial child setter.
    spellChild.reject="DIALOG";spell:Show();before=writes
    assert(native:ToggleLiveMinimap("binding"));merchantRaised()
    assert(spell.strata=="MEDIUM" and spellChild.strata=="HIGH" and not lease("PlayerSpellsFrame"))
    assert(native.chartForegroundFailures>0 and writes>before)
    spellChild.reject=nil;spell:Hide()
    -- Foreign explicit child layer must survive the root's restore cascade.
    merchantModal.strata="FULLSCREEN_DIALOG";assert(native:ToggleLiveMinimap("binding"))
    assert(merchant.strata=="MEDIUM" and merchantModal.strata=="FULLSCREEN_DIALOG" and not lease("MerchantFrame"));merchantModal.strata="TOOLTIP"
    -- Locked first open/close/reopen: never read or write native layer state.
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");before=writes;local readBefore=reads
    assert(native:ToggleLiveMinimap("binding"));assert(native.liveMapVisible and native.chartForegroundPending);merchantOriginal();mapOriginal("MEDIUM")
    assert(not native:AcquireChartForeground("WorldMapFrame",world));mapOriginal("MEDIUM")
    assert(native:ToggleLiveMinimap("binding"));merchantOriginal()
    assert(native:ToggleLiveMinimap("binding"));assert(writes==before and reads==readBefore)
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");merchantRaised()
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");before=writes;readBefore=reads
    merchant:Hide();merchant:Show();assert(writes==before and reads==readBefore and lease("MerchantFrame").pending)
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");merchantRaised()
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");before=writes;readBefore=reads
    assert(native:ToggleLiveMinimap("binding"));assert(not native.liveMapVisible and lease("MerchantFrame").pending==nil and native.chartForegroundPending)
    assert(writes==before and reads==readBefore)
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");merchantOriginal()
    -- Root external supersession wins; never repeat native setters.
    assert(native:ToggleLiveMinimap("binding"));merchantRaised();merchant.strata="FULLSCREEN";before=writes
    assert(native:ToggleLiveMinimap("binding"));assert(merchant.strata=="FULLSCREEN" and not lease("MerchantFrame"))
    merchant.strata="MEDIUM";merchantArt.strata="MEDIUM";merchantButton.strata="HIGH"
    -- Restore error retains a token for existing regen edge.
    assert(native:ToggleLiveMinimap("binding"));merchantRaised();merchant.reject="MEDIUM"
    assert(native:ToggleLiveMinimap("binding"));assert(native.chartForegroundPending and lease("MerchantFrame"))
    merchant.reject=nil;native:OnNativeEvent("PLAYER_REGEN_ENABLED");merchantOriginal()
    assert(native:ToggleLiveMinimap("binding"));merchantRaised();immersion=false;native:Reconcile("preference");merchantOriginal();assert(not native.liveMapLease)
    for _,name in ipairs(others) do _G[name]=nil end
    mapOriginal("MEDIUM")
    QuestMapFrame=nil;QuestLogPopupDetailFrame=nil
    MerchantFrame=nil;CharacterFrame=nil;PlayerSpellsFrame=nil;WorldMapFrame=nil;ProfessionsFrame=nil;TaxiFrame=nil
    immersion=true;GetBuildInfo=originalBuildInfo;o.Start,o.Stop=origStart,origStop
    print("P0593 exact foreground family, native merchant children, late load/show/hide, independent restoration, combat, protected/secret refusal, rollback and OFF PASS")
    print("P0594 native world map/quest log/popup exclusion: zero reads/writes/hooks, both opening orders, mode change, addon load, combat, close/OFF PASS")
end)()

-- P0595: source-backed WorldMapOnShow/OnHide event priority. No native
-- world-map layer writer or hook; keep one prepared chart lease and queue
-- the user selection independently from the actual visible pair.
;(function()
    local originalBuildInfo=GetBuildInfo
    GetBuildInfo=function() return "1.60.1",(arg[2] or "71309"),"Dec 6 2026",16001 end
    build=arg[2] or "71309";initialContext="outdoor";native.cleanBlipsWanted=true
    local origStart,origStop=o.Start,o.Stop
    function o:Start(root) origStart(self,root);self.view.combat=locked==true end
    function o:Stop()
        if self.cleanBlipOwner then self.cleanBlipOwner:UpdateCleanBlipView(nil) end
        self.running=false;self.presented=false
    end
    local callbacks,cleanup,regFail={},nil,nil
    local oldCleanup=native.OwnCleanup
    native.OwnCleanup=function(_,fn) cleanup=fn end
    EventRegistry={}
    function EventRegistry:RegisterCallback(event,fn,owner)
        assert(owner==native and not callbacks[event]);if event==regFail then return false end
        callbacks[event]=fn
    end
    function EventRegistry:UnregisterCallback(event,owner) assert(owner==native);callbacks[event]=nil end
    local world=widget(UIParent);WorldMapFrame=world;world.shown=false;world.strata="MEDIUM"
    local questLog=widget(world);QuestMapFrame=questLog;questLog.strata="HIGH"
    local popup=widget(UIParent);QuestLogPopupDetailFrame=popup;popup.strata="HIGH"
    local worldReads=0
    local function forbid() error("P0595 native world map hierarchy accessed") end
    for _,frame in ipairs({world,questLog,popup}) do
        for _,key in ipairs({"GetParent","GetFrameStrata","SetFrameStrata","SetFrameLevel","SetPoint","SetAlpha","SetParent","GetChildren","GetNumChildren","HookScript"}) do frame[key]=forbid end
    end
    world.IsShown=function(self) assert(not locked and not self.protected);worldReads=worldReads+1;return self.shown end
    questLog.IsShown=forbid;popup.IsShown=forbid
    local function showWorld() world.shown=true;callbacks.WorldMapOnShow() end
    local function hideWorld() world.shown=false;callbacks.WorldMapOnHide() end
    local function hidden()
        assert(native.liveMapPrepared and not native.liveMapVisible and not native.liveMapRequested)
        assert(not cluster.shown and not s.root.shown and not o.running and not Logres.MinimapLiveActive)
        assert(not tracking:IsVisible() and not cue:IsVisible() and not native:GetLiveProjectionIntent())
    end
    local function shown()
        assert(native.liveMapPrepared and native.liveMapVisible and native.liveMapRequested)
        assert(cluster.shown and s.root.shown and o.running and Logres.MinimapLiveActive)
        assert(native:GetLiveProjectionIntent())
    end
    native:OnNativeEvent("PLAYER_ENTERING_WORLD");hidden()
    local lease=native.liveMapLease
    -- Partial event registration refuses and removes the first callback.
    regFail="WorldMapOnHide";assert(not native:InstallWorldMapPriority() and not next(callbacks))
    regFail=nil;assert(native:InstallWorldMapPriority() and worldReads==1)
    assert(native:ToggleLiveMinimap("binding"));shown();assert(native.blipTrial and native.blipTrial.clean)
    showWorld();hidden();assert(native.worldMapResume and native.worldMapPriorityOpen and not native.blipTrial)
    assert(native.liveMapLease==lease and native.worldMapPriorityReason=="chart-suspended")
    showWorld();hidden();assert(native.worldMapResume) -- duplicate native edge
    hideWorld();shown();assert(native.liveMapLease==lease and native.worldMapPriorityReason=="chart-resumed")
    hideWorld();shown() -- duplicate close edge is inert
    showWorld();hidden();assert(native:ToggleLiveMinimap("binding"));hidden();assert(not native.worldMapResume)
    hideWorld();hidden();assert(native.worldMapPriorityReason=="chart-selection-closed")
    -- Opposite opening order: queue and cancel, queue and resume.
    showWorld();hidden();assert(not native.worldMapResume)
    assert(native:ToggleLiveMinimap("command"));hidden();assert(native.worldMapResume)
    assert(native:ToggleLiveMinimap("binding"));hidden();assert(not native.worldMapResume)
    assert(native:ToggleLiveMinimap("command"));hidden();assert(native.worldMapResume)
    hideWorld();shown();assert(native.liveMapLease==lease)
    -- Combat: no native layer/layout mutation and no clean icon-scale writes
    -- while suspended/resumed. Existing pending scale restore runs on regen.
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");local writes=scaleWrites
    showWorld();hidden();assert(native.worldMapResume and native.blipTrial and native.blipTrial.pending)
    hideWorld();shown();assert(native.liveMapLease==lease and scaleWrites==writes)
    showWorld();hidden();assert(native:ToggleLiveMinimap("binding"));hideWorld();hidden();assert(scaleWrites==writes)
    locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");hidden();assert(not native.blipTrial)
    -- Protected native chart root refuses; retain the chart and queue one
    -- retry on existing regen (never force protected visibility).
    assert(native:ToggleLiveMinimap("binding"));shown()
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");cluster.protected=true
    local fails=native.worldMapPriorityFailures or 0
    showWorld();assert(native.liveMapVisible and native.worldMapPriorityPending and native.worldMapPriorityFailures==fails+1)
    cluster.protected=false;locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");hidden()
    assert(native.worldMapResume and not native.worldMapPriorityPending);hideWorld();shown()
    -- User cancels the suspended selection during a refused locked hide.
    -- Close of world map must not lose that request before regen.
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED");cluster.protected=true
    showWorld();assert(native.worldMapPriorityPending)
    assert(not native:ToggleLiveMinimap("command") and not native.worldMapResume)
    hideWorld();assert(native.liveMapVisible and native.worldMapPriorityPending)
    locked=false;cluster.protected=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED");hidden()
    assert(not native.worldMapPriorityPending)
    assert(native:ToggleLiveMinimap("binding"));shown()
    -- Rotation/native access/OFF invalidate the queued selection, never
    -- resurrect an obsolete chart after leaving the world map.
    showWorld();hidden();immersion=false;native:Reconcile("preference")
    assert(not native.worldMapResume and not native.liveMapLease);hideWorld();assert(not native.liveMapLease)
    immersion=true;native:Reconcile("preference");hidden();showWorld();assert(native:ToggleLiveMinimap("command"));hidden()
    assert(native:Toggle("navigation"));assert(not native.worldMapResume);hideWorld();assert(not native.liveMapLease)
    assert(native:Toggle("navigation"));native:OnNativeEvent("PLAYER_ENTERING_WORLD");hidden()
    -- Re-enable while world map is already open: guarded one-shot visibility
    -- sample only, no native map hooks or reads during subsequent callbacks.
    cleanup();assert(not next(callbacks) and not native.worldMapPriorityRegistered)
    world.shown=true;local oldEnabled=native.IsEnabled;native.IsEnabled=function() return false end
    assert(native:InstallWorldMapPriority());assert(worldReads==2 and native.worldMapPriorityOpen)
    native.IsEnabled=oldEnabled
    assert(native:ToggleLiveMinimap("binding"));hidden();hideWorld();shown()
    showWorld();hidden();native:OnNativeEvent("CVAR_UPDATE","rotateMinimap");assert(not native.worldMapResume)
    hideWorld();assert(not native.liveMapLease and not native.liveMapRequested)
    -- Unsupported prepared build retains the existing combat stock fallback;
    -- only that addon-requested stock map yields, not manual native access.
    GetBuildInfo=function() return "1.60.1","99999","Dec 6 2026",16001 end
    native:OnNativeEvent("PLAYER_ENTERING_WORLD");assert(not native.liveMapLease and not cluster.shown)
    locked=true;native:OnNativeEvent("PLAYER_REGEN_DISABLED")
    assert(native:ToggleLiveMinimap("binding") and native.liveMapCombatStock and cluster.shown)
    showWorld();assert(native.worldMapResume and not native.liveMapCombatStock and not cluster.shown)
    hideWorld();assert(native.liveMapCombatStock and cluster.shown)
    assert(native:ToggleLiveMinimap("binding"));locked=false;native:OnNativeEvent("PLAYER_REGEN_ENABLED")
    assert(not cluster.shown and not native.liveMapLease)
    assert(native:Toggle("navigation") and cluster.shown);showWorld();hideWorld();assert(cluster.shown and not native.worldMapResume)
    assert(native:Toggle("navigation"));assert(not cluster.shown)
    assert(worldReads==2 and world.strata=="MEDIUM" and questLog.strata=="HIGH" and popup.strata=="HIGH")
    cleanup();assert(not next(callbacks));native.OwnCleanup=oldCleanup
    EventRegistry=nil;WorldMapFrame=nil;QuestMapFrame=nil;QuestLogPopupDetailFrame=nil
    immersion=false;native:Reconcile("preference");immersion=true
    o.Start,o.Stop=origStart,origStop;GetBuildInfo=originalBuildInfo
    print("P0595 world map event priority, exact lease, queued selection, combat, protection, re-enable and OFF PASS")
end)()
