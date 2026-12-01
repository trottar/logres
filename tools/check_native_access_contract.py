#!/usr/bin/env python3
"""P0172 native access fallback/ownership static contract."""
from pathlib import Path
import sys
root=Path(__file__).resolve().parents[1]
addon=root/'Logres'
module=addon/'Immersion'/'NativeAccess.lua'
commands=addon/'Core'/'Commands.lua'
layout=addon/'Integration'/'Layout.lua'
toc=addon/'Logres.toc'
errors=[]
for path in (module, commands, layout, toc):
    if not path.is_file(): errors.append('missing '+str(path.relative_to(root)))
if module.is_file():
    code=module.read_text(encoding='utf-8')
    for token in ('"MinimapCluster"','"ObjectiveTrackerFrame"',
                  '"StatusTrackingBarManager"','"MicroMenuContainer"',
                  '"BagsBar"','function NativeAccess:Capture(key)',
                  'function NativeAccess:Restore(key, reason)',
                  'function NativeAccess:Fold(key)',
                  'function NativeAccess:Toggle(key)',
                  'function NativeAccess:GetDebugStatus()',
                  'Logres:RegisterEvent("PLAYER_REGEN_ENABLED"',
                  'if InCombatLockdown() then',
                  'snapshot[index].frame:Hide()',
                  'self:RestoreAll("immersion-off")',
                  'self:SubscribePreferences(function()',
                  'Logres.Layout.Bind(dock, "nativeAccess", "TOPRIGHT", "TOPRIGHT")',
                  'mainAndPetStockRetained = true'):
        if token not in code: errors.append('missing module token: '+token)
    # P0528 permits exactly one read-only posthook on the native mask setter.
    # Preserve P0172's prohibition on any other hooks in NativeAccess.
    begin = 'function NativeAccess:InstallLiveMapMaskObserver()'
    end = 'function NativeAccess:CaptureLiveMapMask(lease)'
    if code.count(begin) != 1 or code.count(end) != 1 or code.index(begin) >= code.index(end):
        errors.append('missing bounded minimap mask observer')
        observer = ''
    else:
        observer = code.split(begin, 1)[1].split(end, 1)[0]
    if (code.count('hooksecurefunc') != 2 or observer.count('hooksecurefunc') != 2
            or observer.count('type(hooksecurefunc)') != 1
            or observer.count('pcall(hooksecurefunc, map, "SetMaskTexture", function(frame, asset)') != 1):
        errors.append('forbidden hook outside exact P0528 mask observer')
    for token in ('WriteLiveMapMask', 'SetAlpha(', ':Hide()', ':Show()', ':SetPoint(', 'RequestLiveMinimap'):
        if token in observer: errors.append('mask observer must not mutate presentation: ' + token)
    # P0532 exact captured-button parking exception; no other parent mutation.
    if code.count('SetParent(')!=1 or 'token.button:SetParent(to)' not in code.split('local function writeMapParkParent(',1)[1].split('local function captureMapZoomParking(',1)[0]:
        errors.append('forbidden parent mutation outside captured-button parking')
    for bad in ('OnUpdate', 'C_Timer.',
                'SetAlpha(0)', 'SetCVar(', 'RegisterStateDriver(',
                'SetOverrideBinding', 'SetBinding('):
        if bad in code: errors.append('forbidden module token: '+bad)
if layout.is_file() and 'nativeAccess = {' not in layout.read_text(encoding='utf-8'):
    errors.append('nativeAccess integration anchor absent')
if layout.is_file() and '{ "LogresNativeAccessDock", "nativeAccess" },' not in layout.read_text(encoding='utf-8'):
    errors.append('native dock H.2 layout role absent')
if commands.is_file():
    code=commands.read_text(encoding='utf-8')
    for token in ('local function runNativeAccessCheck()',
                  'Logres:GetModule("NativeAccess")',
                  'runNativeAccessCheck()',
                  'if command == "nativeuicheck" then',
                  'if command == "nativeui" then',
                  '"nativeAccessCheck",'):
        if token not in code: errors.append('missing command token: '+token)
if toc.is_file():
    code=toc.read_text(encoding='utf-8')
    if 'Immersion\\NativeAccess.lua' not in code:
        errors.append('NativeAccess not loaded in TOC')
print('Logres P0172 native-access contract')
print('===================================')
for err in errors: print('ERROR:',err)
print('PASS: 0 errors' if not errors else 'FAIL: '+str(len(errors))+' errors')
sys.exit(bool(errors))
