#!/usr/bin/env python3
"""Indoor-first callback registration uses only confirmed initial context."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text();v=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
opening=n.split('function NativeAccess:OpenLiveMinimap()',1)[1].split('function NativeAccess:RequestLiveMinimap',1)[0]
a=opening.split('local acquired,reason=self:TryCleanBlips()',1)[1]
for t in ('reason=="chart-replacement-unavailable"','not self.blipTrial and not self.cleanBlipRecoveryLease','self.cleanBlipsWanted~=false','o.ordinaryIndoor==true','o.nativeMap==self.liveMapLease.map','o.shellRoot==shell.root','self.cleanBlipRecoveryLease=self.liveMapLease','o.cleanBlipOwner=self'):
    assert t in a,t
assert 'self.ordinaryIndoor=ordinaryIndoor==true' in v and 'outdoors==false and instanced==false' in v
assert n.count('self:TryCleanBlips()')==3 and n.count('"SetIconScale"')==2 and 'OnUpdate' not in n
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
for p in ('test_p0525_live_minimap.lua','test_p0544_live_minimap_quests.lua'):
    subprocess.run([engine,str(R/'tools'/p),str(R)],cwd=R,check=True)
print('P0583 indoor-first clean recovery STATIC PASS; Forever UNVERIFIED')
