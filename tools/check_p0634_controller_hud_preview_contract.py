#!/usr/bin/env python3
"""P0634: an inert, on-demand controller HUD preview at keyboard anchors."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text()
b=p.split('-- P0634: inert controller action layout preview.',1)[1].split('-- End P0634 controller action layout preview.',1)[0]
for token in ('GetActionBarSpec(recipe.key)','controllerLayoutPositions()','local x,y=position.x,position.y','group:SetPoint("CENTER",item.anchor,"CENTER",item.dx,-item.dy)' ,'shape="stack"','shape="pair"','style.assets.frame','CONTROLLER_CORE_LABELS','CONTROLLER_OTHER_LABELS','preview-overlap:','CanPreview()','view:UnregisterAllEvents()','PLAYER_REGEN_DISABLED','SubscribePreferences','preview-setup-refused-until-reload'):
    assert token in b,token
for token in ('SecureActionButton','CheckButton','SetAttribute(','GetAttribute(','SetOverrideBinding','ClearOverrideBindings','SetBinding(','SaveBindings','C_Timer','OnUpdate','SetParent(','GamepadMainActionBarFrame','GamepadMode:','HideUIPanel','GetActionInfo(','EnableGamePad'):
    assert token not in b,token
assert 'label="Controller HUD Preview",command="controllerlayoutpreview"' in p
assert 'function Panel:RefreshActionButtons()\n    self:CloseControllerLayoutPreview()' in p
assert 'if visible then self:CloseControllerLayoutPreview() end' in p
assert (R/'docs/memory/evidence/P0634_HUD.md').is_file()
assert 'P0634' in (R/'docs/memory/CURRENT.md').read_text()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
subprocess.run([engine,str(R/'tools/test_p0634_controller_hud_preview.lua'),str(R)],cwd=R,check=True)
print('P0634 controller HUD preview PASS; no live controller action claim')
