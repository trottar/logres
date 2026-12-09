from pathlib import Path
import os, shutil, subprocess
root=Path(__file__).resolve().parents[1]
panel=(root/'Logres/Dev/Panel.lua').read_text()
hud=(root/'Logres/HUD/HUD.lua').read_text()
controller=(root/'Logres/Immersion/Controller.lua').read_text()
assert 'partyFrameSuppressionDesired = false' in controller
assert panel.index('"capture-enter"') < panel.index('local snapshotOK = pcall') < panel.index('journal.incidents[#journal.incidents + 1] = incident')
assert '"input-down"' in panel and '"leave-presentation"' in hud and '"leave-request"' in hud and '"leave-result"' in hud
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
subprocess.run([engine,str(root/'tools/test_p0611_incident_group_trace.lua'),str(root)],cwd=root,check=True)
