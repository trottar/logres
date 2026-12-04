#!/usr/bin/env python3
"""One blip lease, explicit trial and P0572 clean chart entry."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text()
n=read('Logres/Immersion/NativeAccess.lua');d=read('Logres/Dev/Panel.lua');c=read('Logres/Core/Commands.lua')
a=n.split('-- P0569: explicit, session-only developer trial.',1);trial,after=a[1].split('-- Only a deferred close',1)
assert 'SetIconScale' not in a[0]+after and 'ClearAllTracking' not in n and 'C_Minimap.SetTracking' not in n
assert 'local BLIP_TRIAL_SCALES={1,0.1,0.01,0}' in trial
assert 'locked==false' in trial and 'mapLeaseParentSafe(t.map,t.parent)' in trial
assert 'restoreScale=1,restorePolicy="normal-1-reset"' in trial and 'map.GetIconScale' in trial
assert 'not read or not mapOrdinary(value) or type(value)~="boolean"' in trial
restore=trial.split('function NativeAccess:RestoreBlipTrial(reason)',1)[1].split('function NativeAccess:StepBlipTrial(clean)',1)[0]
assert restore.index('"SetIconScale",t.restoreScale')<restore.index('BLIP_INPUT[i][2],token.value')<restore.index('self.blipTrial=nil')
step=trial.split('function NativeAccess:StepBlipTrial(clean)',1)[1].split('function NativeAccess:RefreshBlipTrial()',1)[0]
assert step.index('BLIP_INPUT[i][2],false')<step.index('"SetIconScale",scale')
assert 'self:RestoreBlipTrial("setter-failed")' in step and 'self:RestoreBlipTrial("setup-failed")' in step
release=n.split('function NativeAccess:ReleaseLiveMinimap(reason)',1)[1].split('function NativeAccess:OpenLiveMinimap()',1)[0]
assert release.index('self:RestoreBlipTrial("lease-release")')<release.index('Logres.LiveMinimapQuests.Stop')
assert 'self.blipTrial.pending=true;self.blipTrialReason="combat-restore-deferred"' in n
assert 'event=="PLAYER_REGEN_ENABLED" and self.blipTrial then self:RestoreBlipTrial' in n
assert 'incident.snapshot.nativeBlipTrial=pickTraceStatus' in d
for label,cmd in [('Blip Trial (reset 1)','next'),('Refresh Native Blips','refresh'),('Restore Blips','restore')]:
 assert f'label = "{label}", command = "bliptrial {cmd}"' in d
assert 'if command == "bliptrial" then' in c
assert 'P0569' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0569_NATIVE_BLIP_TRIAL.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0569 explicit scale trial with restore and input guard STATIC PASS; client UNVERIFIED')
