#!/usr/bin/env python3
"""P0522: ambient-only preferences, bounded provider indexing and query policy."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
P=read('Logres/Core/Preferences.lua');D=read('Logres/Core/Database.lua')
N=read('Logres/Navigation/QuestieDBNearby.lua');C=read('Logres/Navigation/Compass.lua')
for frag in ('AMBIENT_RADIUS_DEFAULT, AMBIENT_RADIUS_MIN, AMBIENT_RADIUS_MAX = 50, 10, 200',
             'validAmbientRadius(value)', 'function Logres:GetAmbientNPCPolicy()',
             'function Logres:SubscribeAmbientNPCPreferences(handler)',
             'if subscription.domain == domain then'):
    assert frag in P,frag
assert 'ambientNPCRadius = 50' in D
assert 'local CURRENT_SCHEMA = 3' in D
for frag in ('local MAX_SERVICE_CACHED_SPAWNS = 8192','local IDS_PER_FRAME = 96',
             'local quests = homeZone and ordinary(read(npc.questStarts, id), "table") or nil',
             'serviceKinds[#serviceKinds + 1] = role.kind',
             'if #self.serviceRows < MAX_SERVICE_CACHED_SPAWNS then',
             'if enabled.quest == false then','elseif dist > radius then',
             'if enabled[kind] ~= false then',
             'if not qualified[row.npcID] and not seenService[row.npcID] and nearest(row, best) then',
             'self.serviceQuotaExcluded','self.serviceCrossZoneSpawns'):
    assert frag in N,frag
assert N.count('read(npc.GetAllIds)')==1
assert 'MAX_SERVICE_SPAWNS_PER_CATEGORY' not in N
for frag in ('local cap=ambientNPC and ambient.radius',
             'local cap = candidate.ambientNPC and ambient.radius or radius',
             'Logres:SubscribeAmbientNPCPreferences(function()',
             'self:RefreshAvailableQuestPOIs("ambient-preference")',
             'row.role=="quest" and row.questID==focusedQuestID',
             'nativeCurrentQuestOffers[row.questID] == true',
             'reserveMarkerBearing(candidate.x, markerWidth, occupied)'):
    assert frag in C,frag
for p in (N,C):
    for forbidden in ('C_Timer','SetCVar','EnumeratePins','GetChildren','loadstring'):
        assert forbidden not in p,forbidden
assert 'P0522_AMBIENT_NPC_POLICY.md' in read('docs/memory/patches/PATCH_INDEX.md')
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine, 'P0522 requires actual-source Lua fixture'
subprocess.run([engine,str(R/'tools/test_p0522_ambient_npc.lua'),str(R)],cwd=R,check=True)
print('P0522 ambient NPC preference and provider contract STATIC PASS; client UNVERIFIED')
