#!/usr/bin/env python3
"""One tested-build clean-chart lease with deliberate stock fallback; never reassert."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text();v=(R/'Logres/Navigation/MinimapPreview.lua').read_text();d=(R/'Logres/Dev/Panel.lua').read_text()
trial=n.split('-- P0569: explicit, session-only developer trial.',1)[1].split('-- Only a deferred close',1)[0]
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v
for t in ('self.cleanBlipPrepared','step=clean and 3 or 0','not self:IsChartBuildSupported(o.view.build)','o.view.combat~=false','not o.fieldReady or not o.markerReady or not o.territoryReady','o.cache.result.densityMapStatus~="ordinary-list"','s.chartTrackingButton.IsVisible','self.cleanBlipsWanted==false','self.cleanBlipsWanted=false','self.cleanBlipPrepared=nil','o.cleanBlipOwner=self','if not t.pending then self:RestoreBlipTrial("clean-context-lost") end'):
    assert t in trial,t
attempt=trial.split('function NativeAccess:TryCleanBlips()',1)[1].split('function NativeAccess:ToggleCleanBlips()',1)[0]
assert attempt.index('s.chartTrackingButton.IsVisible')<attempt.index('s.RenderCleanBlipCue')<attempt.index('s.RenderCleanBlipState')<attempt.index('self.StepBlipTrial,self,true')
assert n.count('self:TryCleanBlips()')==3 # P0580 one consumed indoor recovery edge
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
assert opening.index('Logres.LiveMinimapQuests.Start')<opening.index('self:TryCleanBlips()')
assert 'SetTracking' not in trial and 'ClearAllTracking' not in trial and 'OnUpdate' not in n
cue=v.split('function Preview:BuildCleanBlipControls(owner)',1)[1].split('-- P0535: isolated',1)[0]
for t in ('host:Hide()','cue:EnableMouse(false);cue:EnableMouseWheel(false)','button:SetFrameStrata("HIGH")','PrepareChartTracking(stockButton)','self.chartTrackingHost:Hide()','chart_tracking.tga','cue:SetPoint("CENTER",map,"CENTER",0,0)','-math.sin(angle)*10,math.cos(angle)*10','ordinary(view.facing)','heading:Hide()'):
    assert t in cue,t
assert 'self.cleanBlipOwner:UpdateCleanBlipView(view)' in v and 'self.cleanBlipOwner:UpdateCleanBlipView(nil)' in v
assert 'TryCleanBlips' not in v and '"clean","cleanWanted","cleanReason","cleanRecoveryPending"' in d
assert 'P0572' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0572_CLEAN_CHART_BLIPS.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for f in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/f),str(R)],cwd=R,check=True)
print('P0572 one-write clean chart and stock fallback STATIC PASS; Forever UNVERIFIED')
