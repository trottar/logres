#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1];c=(R/'Logres/Actions/Context.lua').read_text()
b=c.split('-- Begin P0657 normal crossbar presentation owner.',1)[1].split('-- End P0657 normal crossbar presentation owner.',1)[0]
capture=b.split('local function capture(unit,stance)',1)[1].split('local function restoreVisual',1)[0]
assert 'call(bar,"GetAlpha")' not in capture and 'bars[#bars+1]={frame=container,alpha=alpha}' in capture
assert 'roots[#roots+1]=bar' in capture and 'for _,bar in ipairs(roots) do if not walk(bar,0)' in capture
assert 'BAR_ART' in b and 'barArtWrite(row,0)' in b and 'barArtWrite(row,row.alpha)' in b
for t in ('UIFrameFadeRemoveFrame(', 'hooksecurefunc', 'C_Timer', 'SetBinding(', 'SetParent('):assert t not in b,t
assert 'P0660' in (R/'docs/memory/CURRENT.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0657_crossbar.lua'),str(R)],cwd=R,check=True)
print('P0660 stable child concealment independent of native targeting fade PASS; client UNVERIFIED')
