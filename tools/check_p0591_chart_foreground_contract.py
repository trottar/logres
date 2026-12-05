#!/usr/bin/env python3
"""P0591: preserve accepted chart renderer; lease only the observed foreground bag."""
from pathlib import Path
import hashlib, os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
n=read('Logres/Immersion/NativeAccess.lua');v=read('Logres/Navigation/MinimapPreview.lua');panel=read('Logres/Dev/Panel.lua')
# P0590 runtime FAIL: enforce the actual accepted layering, not a second LOW trial.
assert 'shell.root:SetFrameStrata("MEDIUM")' in n and 'frame:SetFrameStrata("MEDIUM")' in n
assert 'local OVERLAY_STRATA, FIELD_LEVEL, REGION_LEVEL, MARKER_LEVEL = "HIGH",20,21,22' in v
assert 'cue:SetFrameStrata("HIGH");cue:SetFrameLevel(25)' in v and 'button:SetFrameStrata("HIGH");button:SetFrameLevel(25)' in v
lease=n.split('local function chartBagStrata(bag, count)',1)[1].split('-- P0589: preparation is OOC;',1)[0]
for token in ('bag ~= ContainerFrameCombinedBags','mapFrameSafe(bag)','mapFrameSafe(count)','parent ~= UIParent','child ~= count','countParent ~= bag','mapOrdinary(x)','mapOrdinary(y)','not mapUnlocked()','self:IsChartBuildSupported(b)','a~="MEDIUM" or b~="HIGH"','rootStrata=a,countStrata=b','self.chartBagLayer=t','chartBagWrite(bag,"DIALOG")','chartBagWrite(count,"DIALOG")','t.restoreCount','bag-external-layer-preserved','bag-restore-refused','bag-acquire-rolled-back'):
    assert token in lease,token
for forbidden in ('SetFrameLevel','SetPoint','SetParent','SetAlpha','EnableMouse','HookScript','OnUpdate','C_Timer',':Hide()',':Show()'):
    assert forbidden not in lease,forbidden
assert lease.index('self.chartBagLayer=t')<lease.index('chartBagWrite(bag,"DIALOG")')
assert lease.index('local rootOK = a==t.rootStrata')<lease.index('chartBagWrite(t.count,t.restoreCount)')
assert 'self:SyncChartBagForeground(false)' in n.split('function NativeAccess:RequestPreparedMap',1)[1].split('function NativeAccess:PrepareLiveMinimap',1)[0]
assert 'self:SyncChartBagForeground(false)' in n.split('function NativeAccess:ReleaseLiveMinimap',1)[1].split('function NativeAccess:OpenLiveMinimap',1)[0]
assert 'self:SyncChartBagForeground(true)' in n.split('function NativeAccess:StartLiveMapPresentation',1)[1].split('function NativeAccess:RequestCombatStockMap',1)[0]
assert 'if self.chartBagLayer then result=false end' in n
assert 'bagSerial==(self.chartBagSyncSerial or 0)' in n
for key in ('liveMinimapBagLayerLease','liveMinimapBagLayerPending','liveMinimapBagLayerReason','liveMinimapBagLayerFailures'):
    assert key in n and '"'+key+'"' in panel,key
assert 'P0590 FAIL' in read('docs/memory/CURRENT.md')
assert 'P0591' in read('docs/memory/investigations/ISSUE_LEDGER.md')
assert (R/'docs/memory/evidence/P0590_CHART_STACKING.md').is_file()
assert (R/'docs/memory/evidence/P0591_CHART_FOREGROUND.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0591 guarded exact foreground bag lease STATIC PASS; actual pixels, count and click priority UNVERIFIED')
