#!/usr/bin/env python3
"""P0515 exact-owner native player-debuff anchor recovery contract."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
N=(R/'Logres/HUD/NativeDebuffs.lua').read_text()
S=(R/'Logres/HUD/StatusAuras.lua').read_text()
P=(R/'Logres/Dev/Panel.lua').read_text()
rec=N.split('function Native.ReconcileStockPlayerHarmful(state, reason)',1)[1].split('local function placeStockPlayerHarmful',1)[0]
for text in ('reason ~= "PLAYER_ENTERING_WORLD"','reason ~= "PLAYER_REGEN_ENABLED"','reason ~= "ADDON_RESTRICTION_STATE_CHANGED"','root ~= saved.root','currentStockPoints(root)','sameStockPoints(current, saved.points)','stock-placement-external-anchor','stock-player-lane-recovery-requested','stock-recovery-restore-refused'):
    assert text in rec, text
assert rec.index('sameStockPoints(current, saved.points)') < rec.index('root:ClearAllPoints()')
assert 'if not stockPlacementSafe(root) then return nil end' in N
assert 'ordinary(protected) and protected == false' in N and 'ordinary(forbidden) and forbidden == false' in N
assert 'if not ordinary(point[i]) then return false end' in N
assert 'unit ~= "player" or Native.StockPlayerHarmful() == nil' in N
for prohibited in ('C_Timer.', 'hooksecurefunc(', 'SetScript("OnUpdate"', 'DebuffFrame:Hide(', 'GetAuraDataByIndex'):
    assert prohibited not in N
assert 'eventFrame.RegisterEvent, eventFrame, "ADDON_RESTRICTION_STATE_CHANGED"' in S
assert 'Logres.NativeDebuffs.ReconcileStockPlayerHarmful(self.nativeDebuffs, event)' in S
for field in ('stockPlacementRecoveries','stockPlacementLastEvent','stockRestrictionRegistered'):
    assert field in S and ('"'+field+'"') in P
assert 'P0515' in (R/'docs/memory/CURRENT.md').read_text()
assert 'P0515' in (R/'docs/memory/investigations/ISSUE_LEDGER.md').read_text()
lua=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
if lua: subprocess.run([lua,str(R/'tools/test_p0515_stock_debuff_recovery.lua')],cwd=R,check=True)
else: print('P0515 fixture deferred: Lua executable unavailable')
print('P0515 guarded player debuff placement contract PASS (STATIC)')
