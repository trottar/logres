#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1];t=(R/'Logres/Immersion/PetBarVisibilityTrial.lua').read_text();c=(R/'Logres/Actions/Context.lua').read_text()
assert 'bar.OnEvent' not in t and 'nativePetStockMode()' in t
assert 'if not self.barDriver and not nativePetStockMode()' in t
assert 'RegisterStateDriver(bar, "visibility", NATIVE_SHOW)' in t and 'UnregisterStateDriver(bar, "visibility")' in t
assert 'friendly and active==friendly' in c and 'hostile and active==hostile' in c
assert 'native-targeting-or-override-layer' in c and 'self.compare or combat or targeting' in c
assert 'P0659' in (R/'docs/memory/CURRENT.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for f in ('test_p0641_controller_pet_yield.lua','test_p0640_controller_live_hud.lua'):
    subprocess.run([lua,str(R/'tools'/f),str(R)],cwd=R,check=True)
print('P0659 native pet event authority and exact targeting continuity PASS; client UNVERIFIED')
