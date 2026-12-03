#!/usr/bin/env python3
"""Finite live-only eligibility continuation; preserve native and accepted focus."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding='utf-8')
q=read('Logres/Navigation/QuestieDBNearby.lua')
s=read('Logres/Navigation/NavigationSourceProbe.lua')
v=read('Logres/Navigation/MinimapPreview.lua')
p=read('Logres/Dev/Panel.lua')
a=q.split('local MAX_GEOGRAPHY_PASSES = 4',1)[1].split('function Nearby:GetDebugStatus()',1)[0]
for token in ('batch.day==day','batch.revision==(self.questGeographyRevision or 0)','batch.rows==self.rows',
              'batch.objectRows==self.objectRows','batch.state==self.state','batch.px==px','batch.reach==reach',
              'snapshot.status=="home-zone-index"','batch.passes<MAX_GEOGRAPHY_PASSES',
              'for id in pairs(batch.nativeIDs)','for id in pairs(nativeIDs)','"generation-invalidated"',
              'memo,reasons=batch.memo,batch.reasons','out.checked>=64','out.objectChecked>=MAX_OBJECT_ELIGIBILITY_CHECKS',
              'if batch and out.limited then','out.pending=out.limited and out.failures==0 and batch.passes<MAX_GEOGRAPHY_PASSES'):
    assert token in a,token
for token in ('if reusable and not cache.pending then return cache end','batch,px,py,radius,x,y=cache.batch',
              'self:Clear("source-refresh")','densityBatch=batch','pending=result.densityPending==true',
              'batch=result.densityPending==true and batch or nil','model=(qualified or budgetSubset) and model or nil',
              'accepted=accepted or {}','result.densityLimited==false','self.cache=nil','self.driver:SetScript("OnUpdate",nil)'):
    assert token in v,token
assert 'if result.densityPending then model={status="pending",cells={}}' in s
assert 'reach,nativeIDs,scratch.densityBatch' in s
assert 'result.densityPending=query.pending==true and result.densityMapStatus=="ordinary-list" and result.densityLineStatus=="ordinary-list"' in s
for token in ('densityTotalChecks','densityPasses','densityPending','densityBatchReason'):
    assert token in s and token in v and '"'+token+'"' in p,token
assert 'P0553' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0553_MINIMAP_DENSITY_BATCHES.md').is_file()
for path in ('tools/test_p0542_minimap_projection.lua','tools/test_p0544_live_minimap_quests.lua','tools/test_p0550_quest_start_objects.lua'):
    assert 'P0553' in read(path)
print('P0553 bounded continuation, generation guard, pending-withheld/terminal qualified-subset field and unchanged owned-marker/fallback contract STATIC PASS; client UNVERIFIED')
