#!/usr/bin/env python3
"""Exact objective aliases and read-only native quest-blob capability."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding="utf-8")
p=read("Logres/Navigation/QuestieDBNearby.lua");s=read("Logres/Navigation/NavigationSourceProbe.lua")
n=read("Logres/Immersion/NativeAccess.lua");d=read("Logres/Dev/Panel.lua")
for t in ('pcall(issecretvalue,tuple[2])','if english and alias and #alias>0','row.label==aliases[i]','return nil,"ambiguous"','return nil,"duplicate"','identityDetail=identityDetail or'):
    assert t in p,t
for t in ('labelReason="text-secret"','labelReason="text-format"','#decision+#identityDetail+1<=72'):
    assert t in s,t
body=n.split('function NativeAccess:ProbeQuestBlobCapability()',1)[1].split('function NativeAccess:GetDebugStatus()',1)[0]
for t in ('pcall(cvar.GetCVarInfo,"minimapShowQuestBlobs")','mapOrdinary(value)','mapOrdinary(locked)','mapOrdinary(secure)','mapOrdinary(readOnly)','type(cvar.SetCVar)=="function"'):
    assert t in body,t
assert 'SetCVar(' not in body and 'SetQuestBlob' not in body
assert 'incident.snapshot.nativeQuestBlobCapability=pickTraceStatus' in d
assert ':ProbeQuestBlobCapability()' in d
assert 'P0562' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0562_OBJECTIVE_ALIAS_AND_BLOB_CAPABILITY.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua')
assert engine
for name in ('test_p0559_objective_territory.lua','test_p0562_native_blob_capability.lua'):
    subprocess.run([engine,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0562 objective alias and native blob capability contract PASS; client UNVERIFIED')
