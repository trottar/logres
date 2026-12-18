#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
r=Path(__file__).resolve().parents[1]
for p in ('Logres/Actions/Context.lua','Logres/Dev/Panel.lua','Logres/Immersion/NativeAccess.lua','Logres/Quest/Dialogue.lua','Logres/Quest/NPCGossipPresentation.lua'):
 s=(r/p).read_text();assert '71542' in s and '71427' in s,p
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for f in ('test_p0617_controller_palette.lua','test_p0525_live_minimap.lua','test_p0621_radial_dispatch.lua','test_p0622_radial_direct.lua','test_p0627_bag_back.lua','test_p0628_panel_focus.lua','test_p0513_incomplete_progress.lua','test_p0640_controller_live_hud.lua','test_p0657_crossbar.lua'):
 subprocess.run([lua,str(r/'tools'/f),str(r),'71542'],cwd=r,check=True)
print('P0673 exact 71542 compatibility fixtures PASS; client UNVERIFIED')
