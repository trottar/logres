local root = arg[1] or "."
local L = {TraceEvent=function() end}
local env = { LogresDB = {schema=3, settings={immersionEnabled=false,
    activeQuestEnabled=false, screenSpaceEnemyFrameEnabled=true, ambientNPC_vendor=false,
    ambientNPCRadius=73}}, GetBuildInfo=function() return 'Forever','71139',nil,16001 end }
setmetatable(env,{__index=_G}); env._G=env
local W = {}
function W:SetSize(w,h) self.width,self.height=w,h end
function W:SetWidth(w) self.width=w end
function W:SetHeight(h) self.height=h end
function W:SetPoint(...) self.point={...} end
function W:SetAllPoints(...) end
function W:SetFrameStrata(...) end
function W:SetClampedToScreen(...) end
function W:EnableMouse(...) end
function W:SetColorTexture(...) end
function W:SetJustifyH(...) end
function W:SetText(t) self.text=t end
function W:SetOrientation(o) self.orientation=o end
function W:SetMinMaxValues(lo,hi) self.lo,self.hi=lo,hi end
function W:SetValueStep(step) self.step=step end
function W:SetObeyStepOnDrag(v) self.obey=v end
function W:SetThumbTexture(texture) self.thumb=texture end
function W:Show() self.shown=true end
function W:Hide() self.shown=false end
function W:IsShown() return self.shown end
function W:Enable() self.enabled=true end
function W:Disable() self.enabled=false end
function W:SetScript(name,callback) self.scripts[name]=callback end
function W:SetValue(value)
    assert(self.lo and self.hi and value>=self.lo and value<=self.hi)
    self.value=value
    self.valueCalls=(self.valueCalls or 0)+1
    -- Deliberately deliver callback even on identical programmatic value.
    if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self,value) end
end
function W:Click() assert(self.enabled); self.scripts.OnClick(self) end
local function widget(parent)
    return setmetatable({parent=parent, shown=true, enabled=true, scripts={}}, {__index=W})
end
function W:CreateTexture(...) return widget(self) end
function W:CreateFontString(...) return widget(self) end
env.UIParent=widget()
env.CreateFrame=function(_, _, parent) return widget(parent) end
local function loadSource(path)
    local f=assert(io.open(root..'/'..path,'rb')); local text=f:read('*a'); f:close()
    assert(load(text,path,'t',env))(nil,L)
end
for _,path in ipairs({'Logres/Core/Database.lua','Logres/Core/Preferences.lua',
    'Logres/Core/Modules.lua','Logres/Settings/Panel.lua'}) do loadSource(path) end
L:InitializeDatabase()
local ambient,general,lastChanges=0,0,nil
local stopGeneral=L:SubscribePreferences(function() general=general+1 end)
local stopAmbient=L:SubscribeAmbientNPCPreferences(function(current,previous,changes)
    ambient=ambient+1; lastChanges=changes
    assert(current.revision==previous.revision+1)
    assert(current.immersionEnabled==previous.immersionEnabled)
    assert(current.activeQuestEnabled==previous.activeQuestEnabled)
end)
L:InitializeModule('SettingsPanel'); L:EnableModule('SettingsPanel')
local P=L:GetModule('SettingsPanel')
assert(P.selectedPage=='general' and P.generalPage:IsShown() and not P.navigationPage:IsShown())
assert(not P.frame:IsShown() and P.frame.width==430 and P.frame.height==338)
assert(P.immersionButton.text=='OFF' and P.activeButton.text=='OFF' and P.enemyButton.text=='ON')
assert(P.radiusSlider.value==73 and P.categoryButtons.vendor.text=='OFF')
assert(ambient==0 and general==0)
assert(L:ToggleSettingsPanel() and P.frame:IsShown())
P.navigationTab:Click(); assert(P.navigationPage:IsShown() and not P.generalPage:IsShown())
assert(P.frame.width==510 and P.frame.height>=500 and not P.navigationTab.enabled)
local count=0
for _,kind in ipairs(L:GetAmbientNPCCategories()) do assert(P.categoryButtons[kind]); count=count+1 end
assert(count==17 and P.navigationFooter.text:find('16 / 17',1,true))
P.categoryButtons.vendor:Click(); assert(L:GetPreference('ambientNPC_vendor') and ambient==1 and general==0)
assert(P.categoryButtons.vendor.text=='ON')
P.radiusSlider:SetValue(100.6); assert(L:GetPreference('ambientNPCRadius')==101 and P.radiusSlider.value==101 and ambient==2)
P.radiusSlider:SetValue(10); P.radiusSlider:SetValue(200); assert(ambient==4 and L:GetAmbientNPCPolicy().radius==200)
P.disableAllButton:Click(); assert(ambient==5 and general==0 and L:GetAmbientNPCPolicy().radius==200)
local changes=0; for _ in pairs(lastChanges) do changes=changes+1 end; assert(changes==17)
for kind,button in pairs(P.categoryButtons) do assert(button.text=='OFF' and not L:GetPreference('ambientNPC_'..kind)) end
P.disableAllButton:Click(); assert(ambient==5)
P.enableAllButton:Click(); assert(ambient==6 and L:GetAmbientNPCPolicy().radius==200)
P.disableAllButton:Click(); assert(ambient==7)
P.defaultsButton:Click(); assert(ambient==8 and general==0 and L:GetAmbientNPCPolicy().radius==50)
changes=0;for _ in pairs(lastChanges) do changes=changes+1 end; assert(changes==18)
assert(P.radiusLabel.text=='Discovery distance: 50 yd')
P.defaultsButton:Click(); assert(ambient==8)
assert(not pcall(L.SetAmbientNPCAll,L,'bad',false)); assert(ambient==8)
-- Slash/external change refreshes visible settings without slider feedback.
L:SetPreference('ambientNPCRadius',74); L:SetPreference('ambientNPC_repair',false)
assert(ambient==10 and P.radiusSlider.value==74 and P.categoryButtons.repair.text=='OFF')
P.generalTab:Click(); assert(P.generalPage:IsShown() and not P.navigationPage:IsShown() and P.frame.height==338)
P.immersionButton:Click(); P.activeButton:Click(); P.enemyButton:Click()
assert(general==3 and ambient==10 and L:GetPreference('immersionEnabled') and L:GetPreference('activeQuestEnabled'))
assert(not L:GetPreference('screenSpaceEnemyFrameEnabled'))
P.navigationTab:Click(); L:ToggleSettingsPanel(); assert(not P.frame:IsShown())
L:ToggleSettingsPanel(); assert(P.navigationPage:IsShown() and P.radiusSlider.value==74)
L:DisableModule('SettingsPanel'); assert(not P.frame:IsShown())
local calls=P.radiusSlider.valueCalls
L:SetPreference('ambientNPCRadius',90); assert(ambient==11 and P.radiusSlider.valueCalls==calls)
L:EnableModule('SettingsPanel'); assert(P.radiusSlider.value==90)
L:SetPreference('ambientNPCRadius',91); assert(ambient==12 and P.radiusSlider.valueCalls==calls+2)
L:InitializeDatabase(); assert(L:GetAmbientNPCPolicy().radius==91 and not L:GetAmbientNPCPolicy().enabled.repair)
stopAmbient();stopGeneral()
print('P0523 actual-source settings fixture PASS: category actions, slider, bulk atomicity, defaults, isolation, refresh guard, lifecycle, persistence')
