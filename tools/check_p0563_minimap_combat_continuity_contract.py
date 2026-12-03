#!/usr/bin/env python3
"""Ordinary projection continuity, no combat interaction or native takeover."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
v=read('Logres/Navigation/MinimapPreview.lua');s=read('Logres/Navigation/NavigationSourceProbe.lua');d=read('Logres/Dev/Panel.lua')
ctx=v.split('function Overlay:Context()',1)[1].split('function Overlay:FocusedID()',1)[0]
for t in ('pcall(InCombatLockdown)','not ordinary(combat)','combat-state-unverified','ordinary-world-basis-candidate','view.combat=self.combatMode','view.mapType~=3','view.shape~="SQUARE"'):
    assert t in ctx,t
assert 'not unlocked()' not in ctx
for name,nextname in [('CanClick','Click'),('Start','GetDebugStatus')]:
    block=v.split('function Overlay:'+name+'(',1)[1].split('function Overlay:'+nextname+'(',1)[0]
    assert 'not unlocked()' in block,name
for t in ('elseif event=="PLAYER_REGEN_DISABLED" then','b:EnableMouse(false);hideTooltip(b)','cache.pending=false;cache.batch=nil','if view.combat then batch=nil end','if self.view and self.view.combat and not view.combat then self.dirty=true end','combat-continuation-deferred','combatPresentation','markerInputEnabled','ADDON_RESTRICTION_STATE_CHANGED'):
    assert t in v,t
for t in ('row.text:match("^%s*(%d+)%s*/%s*(%d+)%s+(.+)$")','name:match("^%s*(.-)%s*$")','tonumber(fulfilled)==row.numFulfilled','tonumber(required)==row.numRequired','projectionOrdinary(row.text)'):
    assert t in s,t
assert '"combatPresentation","markerInputEnabled"' in d
assert 'P0563' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0563_MINIMAP_COMBAT_CONTINUITY.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua')
assert engine
for name in ('test_p0544_live_minimap_quests.lua','test_p0559_objective_territory.lua'):
    subprocess.run([engine,str(R/'tools'/name),str(R)],cwd=R,check=True)
print('P0563 combat continuity and Forever leading counter contract PASS; client UNVERIFIED')
