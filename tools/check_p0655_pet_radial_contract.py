#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/HUD/PetActionExecutionProbe.lua').read_text();c=(R/'Logres/Actions/Context.lua').read_text()
b=p.split('-- Begin P0655 secure pet radial layout.',1)[1].split('-- End P0655 secure pet radial layout.',1)[0]
for token in ('petRadialUnlocked','local PET_RADIAL_CELLS','for slot=1,MAX_PET_SLOTS do','writePetRadial(self,nil)','controllerRadialRestorePending','controllerPetRadialActive'):
    assert token in b,token
for token in ('SetAttribute(','SetBinding(','RegisterStateDriver(','SetParent(','Hide()','Show()','C_Timer','hooksecurefunc'):
    assert token not in b,token
assert 'if self.petRadialActive then model.pet=nil end' in c
assert 'self:ReconcilePetRadial(model,petCovered,locked,petReflow)' in c and 'self:ReleasePetRadial()' in c
assert 'P0655' in (R/'docs/memory/CURRENT.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0655_pet_radial.lua'),str(R)],cwd=R,check=True)
print('P0655 secure pet radial layout and fallback PASS; client UNVERIFIED')
