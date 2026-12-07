#!/usr/bin/env python3
"""P0579 service-only deferred placement and unchanged art/fallback."""
from pathlib import Path
import os, shutil, subprocess, hashlib
R=Path(__file__).resolve().parents[1]
a=(R/'Logres/Navigation/MinimapPreview.lua').read_text().split('function Overlay:PlanDetails(',1)[1].split('function Overlay:UpdateDetails(',1)[0]
for token in ('deferred[#deferred+1]={row=row,label=label}', 'reservation.kind~="service" and overlaps(reservation,ax,ay)', 'not overlaps(used[1],ax,ay)', 'if free(dx,dy,w,h)', 'serviceCount<SERVICE_CAP', 'collisionOmitted=collisionOmitted+1', 'kind=kind', 'return result,liveCount,serviceCount,edges,missing,collisionOffsets,collisionOmitted'):
    assert token in a,token
assert a.index('for _,row in ipairs(live)') < a.index('for _,row in ipairs(services)') < a.index('for _,candidate in ipairs(deferred)')
assert hashlib.sha256((R/'Logres/Media/Compass/chart_service_markers.tga').read_bytes()).hexdigest()=='4c53b8e03d5e366f61708e56e65e0d852b2d6b8819599953d6eea23ae0a4af39'
for p in ('Logres/Navigation/MinimapPreview.lua','Logres/Dev/Panel.lua'):
    assert all(t in (R/p).read_text() for t in ('detailServiceCollisionOffsetCount','detailServiceCollisionOmittedCount'))
assert 'P0579' in (R/'docs/memory/CURRENT.md').read_text()
assert 'P0579_SERVICE_COLLISIONS.md' in (R/'docs/memory/evidence/P0578_SERVICE_MARKER_EXPANSION.md').read_text()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua');assert engine
subprocess.run([engine,str(R/'tools/test_p0544_live_minimap_quests.lua'),str(R)],cwd=R,check=True)
print('P0579 bounded service collision STATIC PASS; Forever UNVERIFIED')
