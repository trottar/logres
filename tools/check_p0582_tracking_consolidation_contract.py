#!/usr/bin/env python3
"""One reversible chart tracking control, concise hover, always-available developer fallback."""
from pathlib import Path
from hashlib import sha256
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
n=read('Logres/Immersion/NativeAccess.lua');v=read('Logres/Navigation/MinimapPreview.lua');c=read('Logres/Core/Commands.lua');d=read('Logres/Dev/Panel.lua')
cap=n.split('local function captureCleanTracking(lease)',1)[1].split('local function restoreCleanTracking(token)',1)[0]
for t in ('blipUnlocked()','lease.independentLayout','lease.frame.Tracking','mapLeaseParentSafe(frame,lease.frame)','mapLeaseParentSafe(button,frame)','frame:GetObjectType()','button:GetObjectType()','frame:IsShown(),button:IsVisible()','mapOrdinary(shown)','mapOrdinary(visible)'):
    assert t in cap,t
for t in ('Hide,','Show,','SetScript','SetParent','SetTracking','SetIconScale','GetChildren','OnUpdate'):assert t not in cap,t
entry=n.split('function NativeAccess:TryCleanBlips()',1)[1].split('function NativeAccess:ToggleCleanBlips()',1)[0]
assert entry.index('captureCleanTracking(l)')<entry.index('s.PrepareChartTracking')<entry.index('s.chartTrackingButton.IsVisible')<entry.index('self.cleanBlipTrackingPrepared=tracking')<entry.index('self.StepBlipTrial,self,true')
step=n.split('function NativeAccess:StepBlipTrial(clean)',1)[1].split('function NativeAccess:RefreshBlipTrial()',1)[0]
assert step.index('self.blipTrial=t')<step.index('t.tracking.touched=true')<step.index('pcall(t.tracking.frame.Hide,t.tracking.frame)')<step.index('BLIP_INPUT[i][2],false')<step.index('"SetIconScale",scale')
assert 'self:RestoreBlipTrial("tracking-setup-failed")' in step
restore=n.split('function NativeAccess:RestoreBlipTrial(reason)',1)[1].split('function NativeAccess:StepBlipTrial(clean)',1)[0]
assert restore.index('"SetIconScale",t.restoreScale')<restore.index('BLIP_INPUT[i][2],token.value')<restore.index('restoreCleanTracking(t.tracking)')<restore.index('self.blipTrial=nil')
assert 'tracking-restore-failed' in restore
assert 'pcall(token.frame.Show,token.frame)' in n and 'token.touched=false' in n
cue=v.split('function Preview:BuildCleanBlipControls(owner)',1)[1].split('-- P0535: isolated',1)[0]
for t in ('chart_tracking.tga','host:SetSize(23,23)','self.chartTrackingHost:SetPoint("CENTER",stockButton,"CENTER",0,0)','menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, -3)','Logres:UncheckChartTracking','Logres:SetPreference','self.chartTrackingMenu:Hide()','self.chartTrackingHost:Hide()','button:EnableMouse(true);button:EnableMouseWheel(false)'):
    assert t in cue,t
for t in ('"Stock blips"','"Clean map"','"Keep stock"','"Restore blips"','addControl(host, "Tracking"','ToggleCleanBlips()','Historical service location'):
    assert t not in cue,t
assert 'Historical service location' not in v
assert 'return row.name,{title}' in v and 'return title,{}' in v
assert 'label = "Clean / Stock Blips", command = "bliptrial toggle"' in d and 'elseif argument=="toggle" then ok,reason=native:ToggleCleanBlips()' in c
assert '"trackingReplacement"' in d and 'trackingReplacement=t and t.tracking and t.tracking.touched==true or false' in n
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v and 'OnUpdate' not in n and 'C_Minimap.SetTracking' not in n
assert sha256((R/'Logres/Media/Compass/chart_service_markers.tga').read_bytes()).hexdigest()=='4c53b8e03d5e366f61708e56e65e0d852b2d6b8819599953d6eea23ae0a4af39'
assert sha256((R/'Logres/Media/Compass/chart_player_arrow.tga').read_bytes()).hexdigest()=='aae65a0dd56dbd1135a7102776eeeddf15c407b03a64ea998f38519712e2032a'
assert 'P0582' in read('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0582_TRACKING_CONSOLIDATION.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua','test_p0575_chart_tracking.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0582 consolidated tracking, debug stock fallback and concise hover STATIC PASS; Forever UNVERIFIED')
