#!/usr/bin/env python3
"""Preserve native wheel input independently from the P0569 click/motion gate."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
d=(R/'Logres/Dev/Panel.lua').read_text()
trial=n.split('-- P0569: explicit, session-only developer trial.',1)[1].split('-- Only a deferred close',1)[0]
assert 'local BLIP_INPUT={{"IsMouseClickEnabled","SetMouseClickEnabled"},\n    {"IsMouseMotionEnabled","SetMouseMotionEnabled"}}' in trial
assert all(k not in trial for k in ('IsMouseWheelEnabled','EnableMouseWheel','OnMouseWheel','SetScript','HookScript','ClearAllTracking','C_Minimap.SetTracking'))
assert 'wheelPolicy="native-unchanged"' in trial and '"restorePolicy","wheelPolicy","reason"' in d
assert 'if self.blipTrial then active=false end' in n
assert 'P0570' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0570_NATIVE_BLIP_ZOOM.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0525_live_minimap.lua'),str(R)],cwd=R,check=True)
print('P0570 wheel-independent trial STATIC PASS; client input UNVERIFIED')
