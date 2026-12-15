#!/usr/bin/env python3
"""P0650 explicit live comparison may continue through ordinary combat."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
c=(R/'Logres/Actions/Context.lua').read_text()
s=c.split('-- Begin P0640 live controller HUD adapter.',1)[1].split('-- End P0640 live controller HUD adapter.',1)[0]
r=s.split('function HUD:Refresh(reason)',1)[1].split('function HUD:Modal(event)',1)[0]
assert 'combat-comparison-withdrawn' not in s
for fragment in ('local locked=read(InCombatLockdown)','locked~=true and locked~=false','self:Hide("combat-state-unverified")','if locked and self.geometryDirty then self:PetYield(false);self:Hide("layout-combat-deferred")','self:Hide(why)','self:PetYield(false)','self:Stop("live-render-refused")'):
    assert fragment in r,fragment
assert r.index('self:Hide("combat-state-unverified")') < r.index('self:Source()')
assert r.index('self:Hide("layout-combat-deferred")') < r.index('self:Source()')
assert 'if self.blocked or self.refreshing or read(InCombatLockdown)~=false' in s
assert 'if read(InCombatLockdown)~=false then return nil end' in s
assert 'self:Stop(event)' in s and 'hooksecurefunc' not in s
assert 'if read(InCombatLockdown)==false then\n        local duration=api(C_ActionBar,"GetActionCooldownDuration",id)' in s
assert 'P0650' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0650_CONTROLLER_COMBAT_CONTINUITY.md').is_file()
# Actual adapter exercised by the historical P0640/41/42/43/44 checkers.
print('P0650 explicit combat comparison continuity and fallback contract PASS; client UNVERIFIED')
