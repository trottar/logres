#!/usr/bin/env python3
"""Chart-only visual selector and fixed-target recovery contract."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
c=(R/'Logres/Actions/Context.lua').read_text()
p=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
f=c.split('-- Begin P0628 shared panel focus owner.',1)[1].split('-- End P0628 shared panel focus owner.',1)[0]
a=c.split('-- Begin P0630 chart focus adapter.',1)[1].split('-- End P0630 chart focus adapter.',1)[0]
for token in ('if chart then','visual.mark:SetSize(16,26)','visual.mark:SetSize(11,11)','visual.selectionEdges','SetIgnoreParentAlpha(true)','v.selectionEdges or {}','edge:Show()','not node.transient','stale-selection-refused'):
    assert token in f,token
assert f.count('visual.selectionEdges or {}')==2
assert a.index('button("tracking",shell.chartTrackingButton)')<a.index('add("location",shell.locationHeader')<a.index('local fixedCount=#nodes')<a.index('hover("player",')
assert 'nodes[i].transient=true' in a
assert 't.invalidated=true;t.selected=nil;self:ClearTip()' in a and 'focus:Refresh(t)' in a and 'chart-selection-recovered' in a
assert 'v.mark:Hide()' not in a
assert p.count('Logres.ControllerChartFocus:ValidateSelection()')==5
for token in ('OnUpdate','NewTicker','C_Timer','SetOverrideBinding','ClearOverrideBindings'):
    assert token not in a,token
assert 'P0631' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0631_CHART_SELECTOR.md').is_file()
print('P0631 chart selector contract PASS; modeled input fixture is run by P0630 checker; WoW visual UNVERIFIED')
