#!/usr/bin/env python3
"""P0519 ordinary stock player style only; never duplicate native aura data."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
N=(R/'Logres/HUD/NativeDebuffs.lua').read_text(); S=(R/'Logres/HUD/StatusAuras.lua').read_text(); P=(R/'Logres/Dev/Panel.lua').read_text()
style=N.split('-- P0519:',1)[1].split('-- P0515:',1)[0]
for token in ('styleSafe(button)','styleRegionSafe','parent ~= button','ordinary(private)','button.DebuffBorder','button.Duration','button.Count','root.auraFrames','for i = 1, 64','Logres.Theme.statusAura','SetFont(file, size, flags)','restoreStockStyle(entry)','stock-style-restore-deferred','PLAYER_REGEN_ENABLED','ADDON_RESTRICTION_STATE_CHANGED','entry.border.Hide','entry.border.Show'):
    assert token in style, token
for forbidden in ('GetText(', 'SetText(', 'GetAuraData', 'GetChildren(', 'GetRegions(', 'GetAlpha(', 'IsShown(', 'IsVisible(', 'C_Timer.', 'hooksecurefunc(', 'SetScript(', 'button:Hide(', 'button:Show(', 'nativeBorder:Hide(', 'nativeBorder:Set', 'SetVertexColor(', 'SetUnit(', 'auraInfo', 'buttonInfo'):
    assert forbidden not in style, forbidden
assert 'unit ~= "player" or Native.StockPlayerHarmful() == nil' in N
assert 'Native.ReconcileStockPlayerStyle(state, active and ok, placementEvent)' in N
assert 'Logres.NativeDebuffs.ReconcileStockPlayerStyle(self.nativeDebuffs, true, event)' in S
for field in ('stockStyleReason','stockStyleCount','stockStylePending'):
    assert field in S and f'"{field}"' in P
assert 'P0519' in (R/'docs/memory/CURRENT.md').read_text()
assert 'P0519' in (R/'docs/memory/investigations/ISSUE_LEDGER.md').read_text()
lua=shutil.which('lua5.4') or shutil.which('lua')
if lua: subprocess.run([lua,str(R/'tools/test_p0519_stock_debuff_style.lua')],cwd=R,check=True)
else: print('P0519 Lua fixture deferred: Lua executable unavailable')
print('P0519 stock player debuff style STATIC PASS; client UNVERIFIED')
