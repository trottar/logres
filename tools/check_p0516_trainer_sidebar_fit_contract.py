#!/usr/bin/env python3
"""P0516: bound the complete trainer profession list above its reserved status region."""
from pathlib import Path
import re
import shutil
import subprocess
r=Path(__file__).resolve().parents[1]
read=lambda p:(r/p).read_text(encoding='utf-8')
s=read('Logres/Quest/TrainerLandscape.lua')
c=read('Logres/Quest/TrainerPanelConfig.lua')
assert '#context.lines > 6' in s
for fragment in ('local statusY = g.status.y', '#view.professionContext.lines > 4',
                 'statusY = g.left.y + g.left.h - g.status.h',
                 '(statusY - 17 - 2 - rowStart) / #context.lines',
                 'local rowHeight = math.min(17, rowPitch)',
                 'rowStart + (i - 1) * rowPitch',
                 'g.left.x + 11, statusY - 17,',
                 'local status = frame(owner, g.status.x, statusY, g.status.w, g.status.h)',
                 'controls.statusText:SetText(view.profession)'):
    assert fragment in s,fragment
for forbidden in ('C_Timer.', 'hooksecurefunc(', 'SetScript("OnUpdate"', 'BuyTrainerService(', 'GetProfessionInfo('):
    assert forbidden not in s,forbidden
assert 'left = {x=32, y=102, w=222, h=352}' in c
assert 'status = {x=40, y=422, w=205, h=19}' in c
# Mirror the bounds in environments without Lua; execute actual renderer if available.
for count in range(1,7):
    status_y=435 if count>4 else 422
    pitch=min(19,(status_y-17-2-326)//count)
    height=min(17,pitch)
    assert 326+(count-1)*pitch+height<=status_y-19
    assert height>=15 and status_y+19<=454
assert '| L-062 |' in read('docs/memory/investigations/ISSUE_LEDGER.md')
assert 'P0516' in read('docs/memory/CURRENT.md')
assert 'P0516' in read('docs/memory/PRE_HANDOFF_AUDIT.md')
assert re.search(r'(?m)^## Version: (\S+)$',read('Logres/Logres.toc'))[1]==re.search(r'(?m)^Logres\.VERSION = "([^"]+)"$',read('Logres/Core/Bootstrap.lua'))[1]
lua=shutil.which('lua5.4') or shutil.which('lua')
if lua:
    subprocess.run([lua,'tools/test_p0516_trainer_sidebar_fit.lua'],cwd=r,check=True)
else:
    print('P0516 Lua renderer fixture deferred: Lua executable unavailable')
print('P0516 trainer sidebar fit contract PASS (STATIC; in-client UNVERIFIED)')
