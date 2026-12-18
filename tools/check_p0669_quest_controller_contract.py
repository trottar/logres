#!/usr/bin/env python3
"""P0669 exact source-qualified quest mode and independent direct chart binding."""
from pathlib import Path
import os,shutil,subprocess,tempfile
r=Path(__file__).resolve().parents[1]
d=(r/'Logres/Quest/Dialogue.lua').read_text()
c=(r/'Logres/Quest/CompletionControl.lua').read_text()
n=(r/'Logres/Immersion/NativeAccess.lua').read_text()
p=(r/'Logres/Dev/Panel.lua').read_text()
for t in ('shown==false and self:QuestControllerMode()','(b=="71427" or b=="71542")','kind=kind,root=self.root,nativeRoot=nativeRoot',
          'self:IncompleteProgressGate()','self:ProgressGate()','self:HandleLiveRewardChoice(index)',
          'self:EndQuestControllerFocus("quest-continue-dispatch")','self:EndQuestControllerFocus("quest-claim-dispatch")',
          'return self:Goodbye() -- same action as visible Goodbye','quest-controller-focus-fallback'):
    assert t in d,t
assert d.count('not self:QuestControllerButtonAvailable(nativeProgressFrame("QuestFrameCompleteButton"))')==2
assert 'dialogue:QuestControllerButtonAvailable(_G.QuestFrameCompleteQuestButton)' in c
assert 'native-button-disabled' in c and 'cost-or-unknown' in c
assert 'radialRead(InCombatLockdown)~=false' in p and '"PLAYER_REGEN_DISABLED"' in p
assert 'LOGRES_TOGGLE_MINIMAP' in (r/'Logres/Bindings.xml').read_text()
assert 'self:MaybeBeginOfferControllerFocus()' in d and 'kind=="quest-greeting"' in d
offer=(r/'Logres/Quest/OfferStockSuppression.lua').read_text();greet=(r/'Logres/Quest/NPCGossipQuestChoice.lua').read_text()
assert 'acceptShown~=false or declineShown~=false' in offer
# P0671: native controller hides both mouse buttons; presentation fade
# does not determine ordinary quest readiness. Keep auto/PvP and same gate.
assert 'controller-offer-disabled-or-unknown' not in offer and 'stock:CheckSupportedOffer()==true' in d
assert 'QuestGetAutoAccept' in offer and 'QuestFlagsPVP' in offer
assert 'BeginQuestControllerFocus("quest-greeting")' in greet
parity=(r/'docs/memory/investigations/CONTROLLER_PARITY.md').read_text()
assert 'Mandatory keyboard/controller parity gate' in (r/'docs/memory/AGENTS.md').read_text()
for row in ('Primary/secondary/Bar4/utility','Quest-only greeting','Quest offer Accept/Decline','Quest progress and rewards','Class/profession trainer','Flight destinations sidebar','Merchant/repair/buyback/quantity','Settings/control panel','Required future patch gate','L-099'):
    assert row in parity,row
# Exercise the actual new binding handler, not a reimplemented algorithm.
fn=n.split('function Logres_ToggleMinimap()',1)[1].split('\nfunction NativeAccess:RestoreAll',1)[0]
assert 'HideUIPanel' not in fn and 'SetOverrideBinding' not in fn
lua=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
fixture=r"""
local combat,mode=true,true
local focusCalls=0
local function mapUnlocked()return not combat end
local function mapOrdinary(v)return true end
function InCombatLockdown()return combat end
local owner={liveMapVisible=false,liveMapPrepared=true}
function owner:IsEnabled()return true end
function owner:ToggleLiveMinimap(source)
    assert(source=='binding')
    self.liveMapVisible=not self.liveMapVisible
    return true,'prepared-visibility'
end
local Logres={ControllerPanelFocus={Mode=function()return mode end},
    ControllerChartFocus={Begin=function(_,native,trial)
        assert(not combat and native==owner and trial==nil);focusCalls=focusCalls+1;return true end}}
function Logres:GetModule(name)assert(name=='NativeAccess');return owner end
function Logres:TraceEvent(domain,action,data)assert(action=='direct-binding' and type(data.reason)=='string') end
"""
fixture+='function Logres_ToggleMinimap()'+fn+r"""
Logres_ToggleMinimap()
assert(owner.liveMapVisible and owner.controllerDirectChartReason=='direct-combat-view-only' and focusCalls==0 and Logres.ControllerDirectCombatChartView)
Logres_ToggleMinimap()
assert(not owner.liveMapVisible and owner.controllerDirectChartReason=='direct-closed' and focusCalls==0 and not Logres.ControllerDirectCombatChartView)
combat=false;Logres_ToggleMinimap()
assert(owner.liveMapVisible and owner.controllerDirectChartReason=='direct-focus-requested' and focusCalls==1)
Logres_ToggleMinimap()
mode=false;Logres_ToggleMinimap()
assert(owner.liveMapVisible and focusCalls==1)
owner.worldMapPriorityOpen=true;mode=true;Logres_ToggleMinimap()
assert(owner.controllerDirectChartReason=='direct-world-map-priority' and focusCalls==1)
print('P0669 real binding handler modeled combat visibility, OOC focus and keyboard/priority preservation PASS')
"""
with tempfile.NamedTemporaryFile(mode='w',suffix='.lua') as f:
    f.write(fixture);f.flush();subprocess.run([lua,f.name],cwd=r,check=True)
print("P0669 contract PASS (hardware/client UNVERIFIED)")
