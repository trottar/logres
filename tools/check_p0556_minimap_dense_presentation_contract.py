#!/usr/bin/env python3
"""Explicit terminal budget subset, fixed local display transfer, and native isolation."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding="utf-8")
q=read("Logres/Navigation/QuestieDBNearby.lua")
s=read("Logres/Navigation/NavigationSourceProbe.lua")
v=read("Logres/Navigation/MinimapPreview.lua")
p=read("Logres/Dev/Panel.lua")
for token in ('out.budgetSubset=out.limited and not out.pending and out.failures==0',
              'snapshot.status=="home-zone-index" and batch.passes==MAX_GEOGRAPHY_PASSES',
              'batch.totalChecked==64*MAX_GEOGRAPHY_PASSES','local MAX_GEOGRAPHY_PASSES = 4',
              'out.checked>=64','"generation-invalidated"'):
    assert token in q,token
for token in ('result.densityBudgetSubset=query.budgetSubset==true and scratch.densityBatch~=nil',
              'result.densityStatus=="query-partial" and result.densityBatchReason=="bounded-limit"',
              'result.densityMapStatus=="ordinary-list" and result.densityLineStatus=="ordinary-list"',
              'result.densityLimited==true and query.failures==0 and not result.densityPending',
              'if model.status~="chart-candidate" then result.densityBudgetSubset=false end',
              'if row.npcID then rows[#rows+1]=row end'):
    assert token in s,token
for token in ('local REGION_SIGMA = 28','local FIELD_OPACITY = 0.65','pin:SetAlpha(FIELD_OPACITY)',
              'math.floor(15*(1-math.exp(-math.max(0,value-.10)))+0.5)',
              'result.densityBudgetSubset==true and result.densityStatus=="query-partial"',
              'result.densityBatchReason=="bounded-limit" and result.densityPending==false',
              'result.densityLimited==true and result.densityFailures==0',
              'and model and model.status=="chart-candidate"',
              'model=(qualified or budgetSubset) and model or nil','"qualified-budget-subset"'):
    assert token in v,token
assert '"densityBudgetSubset"' in p
assert 'P0556 actual provider/capture terminal subset' in read('tools/test_p0542_minimap_projection.lua')
assert 'P0556 terminal subset, refusal variants' in read('tools/test_p0544_live_minimap_quests.lua')
assert 'P0556' in read('docs/memory/CURRENT.md')
assert (R/'docs/memory/evidence/P0556_MINIMAP_DENSE_PRESENTATION.md').is_file()
assert 'P0556' in read('docs/memory/PRE_HANDOFF_AUDIT.md')
print('P0556 terminal budget subset only, narrower display kernel, fixed translucent transfer STATIC PASS; client UNVERIFIED')
