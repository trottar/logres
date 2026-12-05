#!/usr/bin/env python3
"""Confirmed indoor loss only; same-lease consumed recovery, no repeated writes."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text();v=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
a=n.split('function NativeAccess:UpdateCleanBlipView(',1)[1].split('function NativeAccess:GetBlipTrialStatus()',1)[0]
for t in ('ordinaryIndoor==true and t and t.clean','self.cleanBlipRecoveryLease=self.liveMapLease','self.cleanBlipRecoveryLease~=self.liveMapLease','not t and view and view.combat==false and blipUnlocked()','o.cache.result.densityMapStatus=="ordinary-list"','self:CancelCleanBlipRecovery("attempted")','self:TryCleanBlips()'):
    assert t in a,t
assert a.index('self:CancelCleanBlipRecovery("attempted")')<a.index('self:TryCleanBlips()')
assert n.count('"SetIconScale"')==2 and 'SetIconScale' not in v and 'OnUpdate' not in n
assert 'outdoors==false and instanced==false' in v and 'UpdateCleanBlipView(nil,why,ordinaryIndoor)' in v
assert 'self.cleanBlipsWanted=false' in n and 'self:RestoreBlipTrial("manual")' in n and 'P0580' in (R/'docs/memory/CURRENT.md').read_text()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0580 indoor recovery STATIC PASS; Forever UNVERIFIED')
