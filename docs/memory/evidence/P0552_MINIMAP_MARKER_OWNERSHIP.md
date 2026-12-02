# P0552 — Minimap marker ownership isolation

Baseline P0551 `aaa95f0c55b356aeb0c3b244ce02f477d35108be`, runtime 0.0.411-dev, Forever 71139 source baseline. GitHub main verified; exported baseline tree `8e75833a263ae5bfb04d294a3dee92ab7897e4ed` reconstructed. New runtime statements are user reports in the December 2 continuation, not fresh captured incident files or independently verified client build.

## Evidence and negative results

- P0551 incident #35060 remains a visual coexistence FAIL and quest102 turn-in PASS scoped. The screenshot alone does not establish engine ownership. #35291 dense-city query budget is separate and remains PARTIAL.
- User ran the stock MinimapUtil filter-ID helper outside-combat guarded command, reported no visible change, then `IsFilteredOut(QuestPOIs)` returned false. Helper lookup returned index22. User reported active true and persistent marker after direct SetTracking(22,false); the post-set active value and original-setting restoration were not explicitly confirmed. Do not infer successful mutation or independent marker category. The earlier assistant interpretation that a valid index establishes mutability was insufficient.
- Both Questie and QuestieDB initially returned true/true for IsAddOnLoaded. After disabling standalone Questie, duplicate remained; user explicitly reported false/false for Questie and true/true for QuestieDB. Standalone Questie is not necessary for the persistent duplicate. Keep provider-only P0519 configuration. This does not prove the identity of the remaining foreign marker.

## Source and decision

Exact Forever 71139 UI mirror `Gethe/wow-ui-source@d9c22e32cb240afb82bb2ecefbb78ef935333f59`, `Blizzard_Minimap/Camelot/MinimapConstants.lua`: QuestPOIs is ALWAYS_ON_FILTERS. `Blizzard_APIDocumentationGenerated/MinimapFrameAPIDocumentation.lua`: quest blob textures/alpha, SetIconScale, UpdateBlips and UpdateMouseoverAtPoint; no documented individual turn-in blip visibility or texture setter. Do not infer engine implementation details or try global scale/blob opacity to remove an individual mark. No further native mutation without new source evidence.

Current `Logres/Navigation/MinimapPreview.lua:1275-1322` groups accepted rows by proximity and quest ID, Clear hides the owned root, field textures and buttons, disables button mouse input, clears choices; Stop also clears cache/view, detaches OnUpdate and unregisters the owned driver. Build at 1394ff allocates one compass_quest_destination.tga texture per pooled owned button. Draw at 1609ff shows one button per group, hides unused buttons; its marker count is group count, not a foreign blip count. #35060 marker1 and overlapGroups0 do not by themselves prove which other sprite was visible. NativeAccess.lua:1818,1828-1837 starts/stops the overlay on explicit chart requests; ordinary close/reopen restores the owned overlay. Stop makes no native minimap mutation. Existing E Minimap Capability is read-only and does not expose a Stop action; Report Bug records owned liveMinimapQuests debug status. No new panel action or code is needed for a one-time explicitly user-driven test.

## Pending natural A/B/A

Outside combat with standalone Questie disabled, QuestieDB loaded and naturally visible duplicate, keep chart open and do not turn in quest. If prior filter restoration is uncertain, verify IsFilteredOut(QuestPOIs) is false; if not, restore original setting through stock controls outside combat and defer if restoration fails. Do not toggle it for this comparison. Capture Report Bug A. Then run one explicit owned-only Stop:

`/run local o=Logres.LiveMinimapQuests;if not InCombatLockdown() and o and o.running then o:Stop("manual-owner-test");print("overlay stopped") end`

B: gold/bronze field and owned gold destination should temporarily disappear; native terrain remains. Observe whether yellow question mark remains. Capture Report Bug B, check running false, markers0, overlayShown false (or absent if not built). Do not continue gameplay with overlay stopped. Immediately close and reopen chart using existing Toggle Logres Minimap binding, or twice `/run Logres_ToggleMinimap()` outside combat. Capture A2 if original presentation returns. If not restored, close chart and reload outside combat; verify provider and normal chart. Focus and quest interactions should remain functional after restoration; do not force a turn-in merely to test. Export diagnostics with ordinary `python3 tools/export_panel_diagnostics.py`.

If yellow mark persists B while owned gold destination/field disappear, it is outside this overlay (Blizzard leading, other provider not excluded). If both disappear, investigate owned art and grouping/other Logres path before any native suppression. If Stop or restore fails, preserve fail-open and evidence, do not promote a fix. The temporary withdrawal of density is a diagnostic only, not a production policy. L-074 PARTIAL, L-030 unchanged; no runtime change, no WoW redeploy. No suppression, no polling, no foreign frame reads or writes. Accepted gold/bronze palette, objective areas, focus, quest interactions and #35291 limitation preserved.

## Superseding runtime results

P0552 owned-only slash command was invalid as a global access assumption; #35845/#35847/#35855 all remained active. The existing `/logres nativeui navigation` fallback succeeded at #35933 and the native question mark persisted. Do not repeat the private namespace command. See `docs/memory/evidence/P0553_MINIMAP_DENSITY_BATCHES.md` for captured evidence and next action.
