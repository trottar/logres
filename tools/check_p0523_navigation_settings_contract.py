#!/usr/bin/env python3
"""P0523: settings UI is a consumer of existing ambient policy, not a new owner."""
from pathlib import Path
import shutil, subprocess
R=Path(__file__).resolve().parents[1]
panel=(R/'Logres/Settings/Panel.lua').read_text()
pref=(R/'Logres/Core/Preferences.lua').read_text()
for fragment in ('Logres:GetAmbientNPCCategories()', 'Logres:GetAmbientNPCRadiusBounds()',
                 'Logres:GetAmbientNPCPolicy()', 'Logres:SetAmbientNPCAll(enabled, resetRadius',
                 'self:OwnCleanup(Logres:SubscribeAmbientNPCPreferences(',
                 'if self.refreshingNavigation then return end', 'slider:SetValueStep(1)',
                 'self.generalPage:Hide()', 'self.navigationPage:Hide()',
                 'Logres:SetPreference("ambientNPCRadius", yards',
                 'Logres:SetPreference(key, not Logres:GetPreference(key)'):
    assert fragment in panel,fragment
for forbidden in ('Logres.db','C_Timer','SetCVar','RegisterStateDriver','SetAttribute(', 'OnUpdate', 'MinimapCluster'):
    assert forbidden not in panel,forbidden
bulk=pref.split('function Logres:SetAmbientNPCAll(',1)[1].split('function Logres:RunDevPreferenceCheck',1)[0]
assert bulk.count('publishPreferenceChange(')==1 and '"ambient")' in bulk
assert 'if next(changes) == nil then return false end' in bulk
assert 'preferenceRevision = preferenceRevision + 1' in bulk
assert 'self:SetPreference' not in bulk
assert 'P0523_NAVIGATION_SETTINGS.md' in (R/'docs/memory/patches/PATCH_INDEX.md').read_text()
engine=shutil.which('lua5.4') or shutil.which('texlua') or shutil.which('lua')
assert engine,'P0523 requires actual-source Lua fixture'
subprocess.run([engine,str(R/'tools/test_p0523_navigation_settings.lua'),str(R)],cwd=R,check=True)
print('P0523 navigation settings contract STATIC PASS; client UNVERIFIED')
