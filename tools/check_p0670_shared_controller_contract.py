#!/usr/bin/env python3
"""P0670: same modular action lifecycle, qualified panel visual owner."""
from pathlib import Path
import os,shutil,subprocess
r=Path(__file__).resolve().parents[1]
c=(r/'Logres/Actions/Context.lua').read_text();d=(r/'Logres/Quest/Dialogue.lua').read_text()
p=(r/'Logres/Dev/Panel.lua').read_text()
for part in ('function Focus:TargetCenter(button)','return x*scale,-y*scale','function Focus:SelectFor(root,id)',
    'self:Trace("advanced-to-next-action")','return Logres.ControllerPanelFocus:TargetCenter(f)',
    'function Focus:PresentationOwned()','eligible(t) and bindingsOwned(self)','self:NotifyHUD()',
    'function Focus:ConcealNativeCursor(token)','field(icon,"Cursor")','call(texture,"GetObjectType")~="Texture"',
    'self:RestoreNativeCursor()','source.ownedPanel and "logres-owned-panel"'):
    assert part in c,part
a=c.split('function Focus:ConcealNativeCursor(token)',1)[1].split('function Focus:GetAudit()',1)[0]
for forbidden in ('SuspendCursor(','HideCursor(','ShowCursor(','SetPoint(','SetAttribute(','OnUpdate','hooksecurefunc'):
    assert forbidden not in a,forbidden
assert 'focus:SelectFor(self.root,"complete")' in d
assert 'return self:Goodbye() -- same action as visible Goodbye' in d
assert 'if canClose and closeReady() then' in d and 'if not self:HidePresentation("goodbye") then' in d
assert 'function Dialogue:Goodbye()' in d and 'local centers={}' in d and 'if measured then for i,node' in d
for t in ('"lastCommand","lastTarget","advances","cursorReason","cursorLeased"','"choiceCount", "selectedChoiceIndex"'):
    assert t in p,t
assert 'P0670' in (r/'docs/memory/CURRENT.md').read_text()
lua=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
# Existing P0628/P0668/P0513 checkers execute these actual-source fixtures,
# including the new combined staged controller confirmation test.
for test in ('test_p0628_panel_focus.lua','test_p0513_incomplete_progress.lua','test_p0640_controller_live_hud.lua'):
    subprocess.run([lua,str(r/'tools'/test),str(r)],cwd=r,check=True)
print('P0670 shared focus/action/modal/cursor contract PASS; actual client UNVERIFIED')
