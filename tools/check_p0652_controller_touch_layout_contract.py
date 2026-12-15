#!/usr/bin/env python3
"""Exact controller corner contacts with historical size and action identity retained."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text();s=p.split('-- P0652: the sketch supersedes',1)[1].split('local CONTROLLER_SAMPLE_ICONS=',1)[0]
for t in ('controllerLayoutRefinedPlan(width,height,style,positions)','secondary={{0,0},{0,3}}','bar4={{3,1},{5,3}}','primary={{1,6},{4,6}}','utility={{0,0},{3,0}}','g.gap,g.art=0,0','index=(side-1)*4+i','width*.48','touch-layout-pet-no-space'):
    assert t in s,t
for t in ('SetPoint(', 'SetAttribute(', 'hooksecurefunc', 'C_Timer', 'OnUpdate', 'SetScale('):assert t not in s,t
assert 'if item.centres[i] and not item.touchLayout then' in p
assert 'return controllerLayoutPlan(w,h,Logres.Theme.action,positions)' in p
assert 'P0652' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0652_CONTROLLER_TOUCH_LAYOUT.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0634_controller_hud_preview.lua'),str(R)],cwd=R,check=True)
print('P0652 exact lattice, corner contacts, shared renderer and unchanged size PASS; client UNVERIFIED')
