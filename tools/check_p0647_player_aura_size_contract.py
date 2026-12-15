#!/usr/bin/env python3
"""Player aura parity derives from the existing controller plan; stock stays fail-open."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
L=(R/'Logres/Integration/Layout.lua').read_text(); N=(R/'Logres/HUD/NativeDebuffs.lua').read_text(); P=(R/'Logres/Dev/Panel.lua').read_text()
for t in ('local function controllerAuraSize','scaleRead(visual.Plan)','size and size/25 or 1','helpful.nativeHelpfulFrame','native.frames.player','CONTROLLER_HELPFUL_RULE = { id = "player-buff", x = 83.6, y = 65.0 }','aura-row-no-space','aura-clearance-unavailable','ReconcileControllerStockScale,native,size'):
    assert t in L,t
body=N.split('-- P0647:',1)[1].split('-- P0463:',1)[0]
for t in ('stockScaleRead(InCombatLockdown)~=false','state.stockPlacement.root==root','styleSafe(root)','styleSafe(button)','stockScaleRead(button.GetParent,button)~=root','stock-slot-size-nonuniform','stockScaleWrite(token.root,token.base)','stockScaleWrite(root,base)','controllerStockExternal'):
    assert t in body,t
for t in ('GetAuraData','GetText(','GetAlpha(','IsShown(','IsVisible(','GetChildren(','SetEnabled(','SetShown(','SetUnit(','UpdateAllAuras(','hooksecurefunc','C_Timer','OnUpdate','SetScript('):
    assert t not in body,t
assert 'unit ~= "player" or Native.StockPlayerHarmful() == nil' in N
assert '"auraTileSize","auraScaleReason"' in P and '"controllerStockScaleReason"' in P
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0647_player_aura_size.lua'),str(R)],cwd=R,check=True)
print('P0647 controller player aura sizing STATIC PASS; client UNVERIFIED')
