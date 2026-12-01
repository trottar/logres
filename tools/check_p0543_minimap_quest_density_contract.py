#!/usr/bin/env python3
"""P0543 optional map identity and isolated diagnostic Gaussian model."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
read=lambda p:(R/p).read_text(encoding="utf-8")
s=read("Logres/Navigation/NavigationSourceProbe.lua")
q=read("Logres/Navigation/QuestieDBNearby.lua")
p=read("Logres/Dev/Panel.lua")
a=s.split("function Probe:CaptureMinimapProjection(emit)",1)[1].split("function Probe:DistanceYards",1)[0]
g=q.split("function Nearby:QueryQuestGeography(",1)[1].split("function Nearby:GetDebugStatus()",1)[0]
for token in ('result.minimapMapStatus == "ordinary"','result.mapID ~= result.minimapMapID',
              '"minimap-map-invalid"','"minimap-map-mismatch"','"minimap-map-unverified"',
              'result.minimapMapStatus ~= "api-unavailable" and result.minimapMapStatus ~= "absent"',
              'instance ~= token or result.playerResidual > 5','"world-corroborated-without-minimap-id"',
              'scratch.questLineRequestMapID=scratch.currentMapID','pcall(Probe.ReadQuestMapPOIs,scratch)',
              'pcall(Probe.ReadAvailableQuestLines,scratch)','DENSITY_CELL, DENSITY_SIGMA, DENSITY_CAP = 32, 45, 128',
              '0.28*(1-math.exp(-0.8*total))','not nativeIDs[id]'):
    assert token in a,token
assert a.index('instance ~= token or result.playerResidual > 5')<a.index('"world-corroborated-without-minimap-id"')
for token in ('self:GetQuestGeographySnapshot(map)','self.observedNoOfferNPCIDs','out.checked>=64',
              'pcall(independentlyEligible,id)','ordinary(nativeIDs[id],"boolean")~=true','pairsByNPC'):
    assert token in g,token
for block in (a,g):
    for forbidden in ('CreateFrame(',':SetPoint(',':SetAlpha(',':SetScript(',':SetParent(',':Hide(',':Show(',
                      'SetSuperTrackedQuestID','SetMinimapObject','C_Timer','hooksecurefunc','EnumeratePins',
                      'self:EligibilityForQuest(', 'self:StartIndex(', 'self:InvalidateEligibility('):
        assert forbidden not in block,forbidden
assert 'if okOn then onQuest = ordinaryField' in s and 'if okDone then completed = ordinaryField' in s
assert 'onQuest = okOn and ordinaryField' not in s
for field in ('minimapMapStatus','mapIdentityEvidence','densityProviderRows','densityCells','densityCenterAlpha',
              'densityAcceptedRows','densityLimited','densityWithheld','densityFailures'):
    assert '"'+field+'"' in p,field
assert s.count('Probe.CaptureQuestDensityEvidence,self,scratch,result')==1
assert '| L-074 |' in read('docs/memory/investigations/ISSUE_LEDGER.md')
assert 'P0543' in read('docs/memory/CURRENT.md')
print('P0543 optional map identity and isolated Gaussian data model STATIC PASS; actual-source tests in P0542 fixture; isolated model remains read-only')
