local root=assert(arg[1])
local secret=setmetatable({},{__tostring=function() error('secret formatted') end,__len=function()error('secret length')end,__pairs=function()error('secret iterated')end})
local events, modules, preference, locked, calls, registered, unsubscribed={}, {}, true, false, 0,0,0
local L={DEVELOPMENT=true,VERSION='fixture'}
function L:RegisterEvent(e,f)events[e]=f end
function L:RegisterModule(n,m)modules[n]=m;return m end
function L:GetModule(n)if n=='PrimaryActions' then return {currentPage=3,bindingsApplied=true,pendingBindingRefresh=false}end;return modules[n] end
function L:GetPreference(n)assert(n=='immersionEnabled');return preference end
local subscriber
local subscriptions={}
function L:SubscribePreferences(f)subscriber=f;subscriptions[f]=true;return function()subscriptions[f]=nil;if subscriber==f then subscriber=nil end;unsubscribed=unsubscribed+1 end end
local method={}
function method:Hide()local was=self.shown;self.shown=false;if was and self.scripts.OnHide then self.scripts.OnHide(self)end end
function method:Show()self.shown=true end
function method:IsShown()return self.shown end
function method:GetFrameLevel()return 1 end
function method:SetText(text)self.text=text end
function method:SetScript(event,f)self.scripts[event]=f end
function method:HookScript(event,f)local old=self.scripts[event];self.scripts[event]=function(...)if old then old(...)end;f(...)end end
function method:RegisterEvent(event)self.events[event]=true;registered=registered+1 end
function method:UnregisterAllEvents()for _ in pairs(self.events)do registered=registered-1 end;self.events={} end
local function frame(parent)
 local f=setmetatable({parent=parent,shown=true,scripts={},events={},children={}}, {__index=function(_,k)if k=="run" or k=="ticket" then return nil end;return method[k] or function()end end})
 if parent then parent.children[#parent.children+1]=f end
 return f
end
function method:CreateTexture()return frame(self)end
function method:CreateFontString()return frame(self)end
local active,devices,pad,addon,failBind=true,{10,20},true,true,false
local timers={}
local function flushTimer() local fn=table.remove(timers,1);assert(fn);fn() end
local env=setmetatable({
 issecretvalue=function(v)return rawequal(v,secret)end,
 InCombatLockdown=function()return locked end,
 C_GamePad={IsEnabled=function()return true end,GetAllDeviceIDs=function()return devices end,
   ButtonBindingToIndex=function(k)assert(k=='PAD1' or k=='PAD2');return 0 end,GetDeviceMappedState=function()error('mapped state must not be inspected')end},
 IsUsingGamepad=function()return pad end,
 InputUtil={IsGamepadUIEnabled=function()return active end},
 C_AddOns={IsAddOnLoaded=function(n)return true,n=='Blizzard_Gamepad' and addon or false end},
 GamepadMode={FrameControlsManager={FocusFrame=function()error('native focus mutated')end}},
 Enum={BindingContext={GamepadModeInGameCore=9},InputDeviceInterfaceType={Gamepad=2,Mkb=1}},
 C_KeyBindings={IsBindingContextActive=function(n)assert(n==9);return active end,GetBindingContextForAction=function()return 9 end},
 C_ActionBar={IsPossessBarVisible=function()return false end,HasVehicleActionBar=function()return false end,HasOverrideActionBar=function()return false end,HasTempShapeshiftActionBar=function()return false end,HasExtraActionBar=function()return false end},
 IsShiftKeyDown=function()return true end,IsControlKeyDown=function()return false end,IsAltKeyDown=function()return false end,
 GetBindingKey=function(cmd)calls=calls+1;if failBind then return secret end;if cmd=='ACTIONBUTTON1' then return '1','SHIFT-PAD1' elseif cmd=='LOGRES_TOGGLE_MINIMAP' then return 'PAD2' elseif cmd=='ACTIONBUTTON2' then return 'Q','E','R','T','Y' elseif cmd=='GAMEPADACTIONBUTTON1' then return 'PAD1' elseif cmd=='GAMEPADLEFTMOD' then return 'PAD2' end end,
 IsBindingForGamePad=function(k)return k:find('PAD',1,true)~=nil end,
 GetBindingText=function(k,abbrev)assert(abbrev==1);return '|A:test:16:16|a' end,
 CreateFrame=function(_,_,parent)return frame(parent)end,
 C_Timer={After=function(delay,fn)assert(delay==0);timers[#timers+1]=fn end},
 SetOverrideBindingClick=function()error('binding mutation')end,
 SetCVar=function()error('CVar mutation')end,
},{__index=_G})
assert(loadfile(root..'/Logres/Dev/Panel.lua','t',env))(nil,L)
local C=assert(L.ControllerFoundation)
local s=C:Sample();assert(s.connectedCount==2 and s.nativeMode and s.coreContext and s.nativeAddon and s.consolePort==false)
assert(s.usingPad and s.shift and s.normalPage==3 and s.primaryRouted and s.specialMode=='ordinary-flags-clear')
assert(calls==87 and #s.families==7 and #s.rows==2)
assert(#s.nativeFamilies==2 and #s.nativeRows==2)
assert(s.nativeFamilies[1].total==8 and s.nativeFamilies[1].known==8 and s.nativeFamilies[1].padSlots==1 and s.nativeFamilies[1].mappedKeys==1 and s.nativeFamilies[1].textKeys==1)
assert(s.nativeFamilies[2].total==7 and s.nativeFamilies[2].known==7 and s.nativeFamilies[2].padSlots==1)
assert(s.nativeRows[1].command=='GAMEPADACTIONBUTTON1' and s.nativeRows[2].command=='GAMEPADLEFTMOD')
assert(s.families[1].known==11 and s.families[1].padSlots==1 and s.families[1].mappedKeys==1 and s.families[1].textKeys==1)
assert(s.families[1].contextKnown==12 and s.families[1].contextActive==12)
assert(s.rows[1].keys=='SHIFT-PAD1' and s.rows[2].command=='LOGRES_TOGGLE_MINIMAP')
-- P0618: absent module is unknown; ordinary unset owned state is initial,
-- while restricted values never become false/zero or formatted text.
assert(s.keyboardYielded==nil and s.paletteReason==nil)
modules.ActionContext={};local initial=C:Sample()
assert(initial.keyboardYielded==false and initial.actionHandoff=='not-attempted' and initial.paletteReason=='not-attempted' and initial.paletteCaptured==0 and initial.paletteLeased==0)
modules.ActionContext.controllerPaletteCaptured=secret;modules.ActionContext.controllerPaletteReason=secret
L.controllerKeyboardYielded=secret;local unavailable=C:Sample()
assert(unavailable.keyboardYielded==nil and unavailable.paletteCaptured==nil and unavailable.paletteReason==nil and unavailable.paletteLeased==0)
L.controllerKeyboardYielded=true;modules.ActionContext={controllerActionReason='native-controller-owned',controllerPaletteReason='build-unverified',controllerPaletteCaptured=0,controllerPaletteLeased=0}
local observed=C:Sample();assert(observed.keyboardYielded and observed.paletteReason=='build-unverified' and observed.paletteCaptured==0 and observed.paletteLeased==0)
L.controllerKeyboardYielded=nil;modules.ActionContext=nil
active=false;pad=false;devices=secret;failBind=true;addon=false
s=C:Sample();assert(s.connectedCount==nil and s.nativeMode==false and s.coreContext==false and s.usingPad==false and s.nativeAddon==false)
assert(s.families[1].known==0 and #s.rows==0 and s.nativeFamilies==nil)
local originalBinding=env.GetBindingKey
rawset(env,'GetBindingKey',function()error('binding refused')end)
s=C:Sample();assert(s.families[1].known==0 and #s.rows==0)
rawset(env,'GetBindingKey',originalBinding)
assert(C:TransitionLabel(2,1)=='mouse-keyboard -> gamepad' and C:TransitionLabel(secret,1)=='mouse-keyboard -> unknown')
locked=true;local before=calls;s=C:Sample();assert(s.reason=='combat-or-unverified' and calls==before)
locked=secret;s=C:Sample();assert(s.lockdown==nil and calls==before);locked=false
local nodes={{id='a',x=0,y=0,enabled=true},{id='b',x=1,y=0,enabled=true},{id='disabled',x=0,y=1,enabled=false},{id='c',x=0,y=2,enabled=true}}
local f=C.NewFocus();assert(f:Replace(nodes) and f.selected=='a');local gen=f.generation
assert(f:Move('down')=='c');assert(f:Confirm(gen,'a')==nil and f:Confirm(gen,'c')=='c')
assert(f:Replace(nodes) and f.selected=='c' and f:Confirm(gen,'c')==nil)
assert(f:Move('up')=='a' and f:Move('right')=='b' and f:Move('right')=='b')
assert(not f:Replace({nodes[1],nodes[1]}) and not f.open and f:Confirm(f.generation,'a')==nil)
assert(not f:Replace({[1]=nodes[1],[3]=nodes[2]}) and not f:Replace(secret))
assert(f:Replace(nodes) and not f:Confirm(secret,'a') and not f:Move(secret));f:Cancel();assert(not f.open and f.selected==nil)
local p=modules.DevPanel;p.frame=frame();p.activePhase='H'
local function open()assert(p:OpenControllerPreview());assert(C.previewOpen and registered==5 and subscriber)end
local function closed()assert(not C.previewOpen and registered==0 and subscriber==nil and not C.previewFocus.open and not p.controllerPreview:IsShown())end
open();local preview=p.controllerPreview;local controls={}
for _,b in ipairs(preview.children)do if b.scripts.OnClick then controls[b.text]=b end end
controls.Down.scripts.OnClick();assert(C.previewFocus.selected=='map');controls.Confirm.scripts.OnClick();assert(p.controllerPreviewMessage.text=='Mock confirmed: map')
controls.Back.scripts.OnClick();closed();assert(C.previewReason=='cancelled')
for _,event in ipairs({'INPUT_DEVICE_INTERFACE_TRANSITION','GAME_PAD_DISCONNECTED','PLAYER_REGEN_DISABLED','PLAYER_ENTERING_WORLD','PLAYER_LOGOUT'})do open();preview.scripts.OnEvent(preview,event);closed();assert(C.previewReason==event)end
open();subscriber({immersionEnabled=false});closed();assert(C.previewReason=='immersion-off')
open();preview:Hide();closed();assert(C.previewReason=='panel-hidden')
open();locked=true;controls.Right.scripts.OnClick();closed();assert(C.previewReason=='context-lost');assert(not p:OpenControllerPreview());locked=false
preference=false;assert(not p:OpenControllerPreview());preference=true
assert(unsubscribed==9)
local originalRegister=method.RegisterEvent
function method:RegisterEvent(event)if event=='PLAYER_REGEN_DISABLED' then error('event unavailable')end;originalRegister(self,event)end
assert(not p:OpenControllerPreview() and C.previewReason=='setup-failed' and registered==0 and not C.previewOpen)
method.RegisterEvent=originalRegister
open();p:CloseControllerPreview('fixture');closed()
local lines,runs={},{}
function p:BeginDiagnosticRun(command)local run={command=command,lines={}};runs[#runs+1]=run;return run end
function p:AddResult(line,run)if run then local dest=run.lines or run;dest[#dest+1]=line end end
local function arm()active=false;pad=false;C:Sample();assert(p:ArmControllerObservation(lines) and registered==5 and C.observationArmed)end
arm();local watch=p.controllerObservation
p.frame:Hide();assert(registered==5 and C.observationArmed)
watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',2,1)
assert(C.observationArmed and registered==5 and C.sample.nativeMode==false and #timers==1)
assert(runs[1].lines[1]:find('same%-event sample'))
active=true;pad=true;failBind=false;devices={10};flushTimer()
assert(C.sample.nativeMode==true and runs[2].lines[#runs[2].lines]:find('agree%-with%-edge'))
watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',2,1);assert(#timers==0)
watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',1,2)
watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',1,2);assert(#timers==1)
active=false;pad=false;flushTimer();assert(not C.observationArmed and registered==0 and C.observationReason=='roundtrip-observed' and subscriber==nil)
assert(#runs==4 and runs[4].lines[#runs[4].lines]:find('agree%-with%-edge'))
local old=#runs;watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',2,1);assert(#runs==old)
p.frame:Show()
for _,event in ipairs({'PLAYER_REGEN_DISABLED','PLAYER_LOGOUT','GAME_PAD_DISCONNECTED','PLAYER_ENTERING_WORLD'}) do
 arm();watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',2,1);watch.scripts.OnEvent(watch,event);old=#runs;flushTimer();assert(#runs==old and registered==0 and not C.observationArmed and C.observationReason==event)
end
arm();subscriber({immersionEnabled=false});assert(registered==0 and not C.observationArmed and C.observationReason=='immersion-off')
arm();watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',2,1);watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',1,2);old=#runs;flushTimer();assert(#runs==old);flushTimer();assert(not C.observationArmed and #runs==old+1)
arm();watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',2,1);old=#runs;flushTimer();assert(#runs==old+1 and runs[#runs].lines[#runs[#runs].lines]:find('unverified%-or%-mismatch'));p:StopControllerObservation('fixture')
active=true;pad=true;C:Sample();assert(p:ArmControllerObservation(lines));watch.scripts.OnEvent(watch,'INPUT_DEVICE_INTERFACE_TRANSITION',1,2);active=false;pad=false;flushTimer();assert(C.observationReason=='return-observed')
local previewRun={lines={}};assert(p:OpenControllerPreview(previewRun));controls.Down.scripts.OnClick();controls.Confirm.scripts.OnClick();controls.Back.scripts.OnClick();closed()
assert(previewRun.lines[1]:find('moves=1; changed=1; confirms=1; last=map',1,true) and previewRun.lines[2]:find('down:map, confirm:map',1,true))
print('P0615 roundtrip/deferred, cancellation, stale callback, mismatch and saved preview evidence PASS')
print('P0614 actual-source capability, secret/overflow/lockdown refusal, focus generation and preview lifecycle PASS')
