-- Actual source, synthetic ordinary/restricted provider inputs and chart menu.
local root=assert(arg[1]);local modules={};local L={Theme={mediaRoot="Media/",minimapQuestField={texture="field"}},db={settings={ambientNPC_trainer=true}}}
function L:RegisterModule(name,opts) modules[name]=opts;return opts end
function L:GetModule(name) return modules[name] end
local secret=setmetatable({},{__index=function()error("restricted read")end,__tostring=function()error("restricted text")end})
local widgets={}
local function widget(parent)
 local o={parent=parent,children={},scripts={},shown=true}
 if parent then parent.children[#parent.children+1]=o end
 function o:CreateTexture()return widget(self)end
 function o:CreateFontString()return widget(self)end
 function o:SetText(t)self.text=t end
 function o:SetScript(k,v)self.scripts[k]=v end
 function o:Hide()self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self)end end
 function o:Show()self.shown=true end
 function o:IsShown()return self.shown end
 function o:Click()self.scripts.OnClick(self)end
 setmetatable(o,{__index=function()return function()end end});widgets[#widgets+1]=o;return o
end
local map=1436;local locale="enUS"
local env={issecretvalue=function(v)return rawequal(v,secret)end,GetLocale=function()return locale end,
 C_Map={GetBestMapForUnit=function()return map end},CreateFrame=function(_,_,parent)return widget(parent)end,
 C_QuestLog={IsQuestTrivial=function(id) if id==1 then return true elseif id==2 then return false else return secret end end}}
env._G=env;setmetatable(env,{__index=_G})
local function load(path)assert(loadfile(root..'/'..path,'t',env))(nil,L)end
load('Logres/Core/Preferences.lua');load('Logres/Navigation/QuestieDBNearby.lua');load('Logres/Navigation/NavigationSourceProbe.lua');load('Logres/Navigation/MinimapPreview.lua')
local N,P=modules.QuestieDBNearby,modules.NavigationSourceProbe
assert(#L:GetAmbientNPCCategories()==17)
assert(L:GetChartTrackingPolicy().enabled.classTrainer and L:GetChartTrackingPolicy().enabled.professionTrainer and not L:GetChartTrackingPolicy().includeTrivial)
local ambient,general=0,0
L:SubscribeAmbientNPCPreferences(function()ambient=ambient+1 end);L:SubscribePreferences(function()general=general+1 end)
L:SetPreference('chartClassTrainer',false);assert(not L:GetChartTrackingPolicy().enabled.classTrainer and L:GetChartTrackingPolicy().enabled.professionTrainer and L:GetAmbientNPCPolicy().enabled.trainer and ambient==0 and general==0)
L:SetPreference('chartClassTrainer',true)
-- Build and exercise actual menu widgets; fixture click targets by caption.
local shell=L.MinimapPreview:NewLiveShell();shell.root=widget();shell.viewport=widget(shell.root);shell.liveGeometry=true
local owner={ToggleCleanBlips=function()end}
assert(shell:BuildCleanBlipControls(owner))
local function button(text)
 for _,w in ipairs(widgets)do if w.text==text and w.parent and w.parent.scripts.OnClick then return w.parent end end
 error('missing menu caption '..text)
end
assert(shell:PrepareChartTracking(widget(shell.root)));shell.chartTrackingButton:Click();assert(shell.chartTrackingMenu:IsShown());button('[x] Class Trainer'):Click();assert(not L:GetPreference('chartClassTrainer'))
button('[x] Profession Trainers'):Click();assert(not L:GetPreference('chartProfessionTrainer'))
button('[ ] Low-Level Quests'):Click();assert(L:GetChartTrackingPolicy().includeTrivial)
button('Uncheck All'):Click();assert(ambient==1 and general==0)
local policy=L:GetChartTrackingPolicy();for _,on in pairs(policy.enabled)do assert(on==false)end;assert(not policy.includeTrivial)
assert(L:GetAmbientNPCPolicy().enabled.trainer and L:GetAmbientNPCPolicy().enabled.vendor)
assert(not L:UncheckChartTracking() and ambient==1)
button('[ ] Mailbox'):Click();assert(L:GetPreference('chartMailbox'))
-- Values are ordinary persistent settings; snapshot mutations do not alter policy.
local snapshot=L:GetPreferences();snapshot.chartMailbox=false;assert(L:GetPreference('chartMailbox'))
local saved=L.db.settings;L.db={settings=saved};assert(L:GetPreference('chartMailbox') and not L:GetPreference('chartClassTrainer'))
-- Source scan for trainer flags + titles, not NPC names. Generic unknown retained.
N.moduleEnabled=true;N.scanning=true;N.ids={1,2,3,4,5};N.scanIndex=1;N.idCount=5;N.scanned=0;N.zoneNPCs=0;N.questNPCs=0;N.mapID=map;N.areaID=40;N.areaMapping={[map]=40};N.rows={};N.serviceRows={};N.serviceCategoryCached={};N.serviceEnabled=true;N.serviceRoleMasks={trainer=16,vendor=4,repair=16384};N.frame=widget()
local titles={"Warrior Trainer","Journeyman Alchemist","Unclassified Trainer","Warrior Trainer","Herbalism Trainer"}
N.npc={zoneID=function()return 40 end,questStarts=function()return {} end,npcFlags=function(id)return id==4 and 16384 or id==2 and 20 or id==5 and 4 or 16 end,
 name=function()return 'historical NPC' end,subName=function(id)return titles[id]end,spawns=function(id)return {[40]={{50+id,50}}}end}
N:ResetObjectIndex('indexing');N:ScanChunk();assert(N.complete and #N.serviceRows==5)
assert(N.serviceRows[1].chartTrainerKind=='classTrainer' and N.serviceRows[2].chartTrainerKind=='professionTrainer' and N.serviceRows[3].chartTrainerKind=='trainer' and N.serviceRows[4].chartTrainerKind==nil and N.serviceRows[5].chartTrainerKind==nil)
local object={name=function(id) if id==6 then return 'Not a Mailbox' elseif id==7 then return secret else return 'Mailbox' end end,
 spawns=function(id)if id==8 then return {[41]={{51,51}}} end;return {[40]={{51,51},{52,51},{51,51},{53,51,4},{54,51,secret}}}end,
 factionID=function(id)return id==9 and secret or 12 end,waypoints=function(id)return id==10 and {{}} or nil end,questStarts=function()return nil end}
N.objectReader=object;N.objectIDs={1,6,7,8,9,10};N.objectIDCount=6;N.objectScanned=0;N:ScanObjectChunk();assert(N.objectIndexStatus=='ready' and #N.mailboxRows==3 and #N.objectRows==0)
local function query(enabled)return N:QueryChartServices(map,500,500,1000,1000,100,enabled)end
local rows=query({classTrainer=true,professionTrainer=true,trainer=true,vendor=true,repair=true,mailbox=true}).rows
local count={};for _,r in ipairs(rows)do count[r.kind]=(count[r.kind] or 0)+1 end
assert(count.classTrainer==1 and count.professionTrainer==1 and count.trainer==1 and count.repair==1 and count.vendor==1 and count.mailbox==2)
assert(#query({classTrainer=false,professionTrainer=false,trainer=false,vendor=false,repair=false,mailbox=false}).rows==0)
local oldMap=map;map=1437;assert(#N:QueryChartServices(oldMap,500,500,1000,1000,100,{mailbox=true}).rows==0);map=oldMap
N.serviceEnabled=false;assert(#query({mailbox=true}).rows==2);N.serviceEnabled=true
N.objectIndexStatus='indexing';assert(#query({mailbox=true}).rows==0);N.objectIndexStatus='ready'
locale='frFR';object.name=function()return 'localized' end;object.GetRaw=function(_,field)assert(field=='name');return 'Mailbox' end
N.mailboxRows={};N:IndexChartMailbox(object,1);assert(#N.mailboxRows==3)
-- Only already eligible rows filtered; don't mutate source or treat secret as true.
local provider={{mapID=map,npcID=1,x=.5,y=.5,questIDs={1,2,3}}};local native={{questID=1},{questID=2},{questID=3}}
local filtered,natives=P:FilterChartTrivial(provider,native)
assert(#filtered==1 and #filtered[1].questIDs==2 and filtered[1].questIDs[1]==2 and #natives==2 and #provider[1].questIDs==3 and #native==3)
env.C_QuestLog.IsQuestTrivial=nil;filtered,natives=P:FilterChartTrivial(provider,native);assert(#filtered[1].questIDs==3 and #natives==3)
print('P0575 actual menu, atomic uncheck, preference isolation, historical mailboxes, typed trainers, map/capability gates and low-level filter PASS')
