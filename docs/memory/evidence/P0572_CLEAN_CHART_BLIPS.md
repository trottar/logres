# P0572 — Clean chart native blips

P0571 `a51f9bc` verified, Forever 71139 session335 #40269–40284: X-hatch visual PASS per user, 52–324 lines when visible, two territories, two offscreen withdrawals; prior diamonds retained. User requests native quest-marker removal now, defers other work. P0572 tested-build chart-scoped global scale 0 via P0569/70 lease; minimal owned player cue and visible stock toggle, default eligible open, stock choice session-only; no tracking writes/reassertion, wheel unchanged, restore on loss/close/OFF, combat defers. All native blips affected, not selective; incomplete coverage and combat/taint OPEN, L-074 PARTIAL, L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0572_CLEAN_CHART_BLIPS.md.

## P0571 runtime intake

P0571 main `a51f9bcd310f4c2edfee2dd0c00e2d4fae3dd7bd`, exact tree `b3a78e6ccf125b4d7f2a0db6fa3dc2acde22d693`. Forever 1.60.1 build71139, interface16001, runtime 0.0.428-dev, session335; source/deployed/capture match. Diagnostics SHA-256 `0cf58d3a64d9128412ec53c55e7485d5cc80561e7075a5e1bb4d8a0e1221f4e9`; ZIP SHA-256 `7d48b6cba92d03dea9134868b748ca19af5606a9c2ad6c620843b830566de587`. User says Xs clearer, approves reusable modular design. Eight Westfall map1436 incidents (screenshot association inferred by mtime delta 0–1s, not exact filename proof):

| Incident | Zoom | Objective lines | Objective regions | Territory status | Diamond tiles |
| --- | --- | --- | --- | --- | --- |
|40269|0|112|2|historical-hatch|30|
|40271|0|124|2|historical-hatch|24|
|40273|4|324|2|historical-hatch|0|
|40275|5|254|2|historical-hatch|0|
|40277|0|124|2|historical-hatch|30|
|40279|5|0|2|offscreen-territory|269|
|40281|5|0|2|offscreen-territory|360|
|40284|0|52|2|historical-hatch|30|

No sampled field/perimeter/query failure. User visual PASS scoped; no proof of all movement, combat, focus, taint or objective coverage variants. Retain P0571 R0 withdrawal and earlier failures. User now prioritizes removing Blizzard quest icons and defers other changes. Prior explicit authorization covers broad native blip suppression if necessary; P0551–58 selective tracking experiments negative, P0569/70 global scale/zoom/restoration positive scoped. P0562 blob CVar unavailable, do not claim all native objective blobs or foreign addon pins are hidden. No claim of complete stock information replacement.

## Scope and release policy

Default eligible Forever 71139 chart open attempts exactly one scale-zero write via existing P0569 capture/input/restore lease, not four trial steps. Gate on ordinary out-of-combat live lease, valid outdoor square overlay/presented ordinary accepted-map source, all owned renderer capabilities, tested build, visible stock control, and visible ordinary-heading cue. Pending density continuation is not proof of full coverage; user has explicit stock fallback and uncovered quest/resource/party/other native blips remain available in stock view. Other builds, unavailable projection or heading, missing cue/control/capture capabilities retain stock; no repeated acquisition from driver or native events. If initial context unavailable, user can explicitly click Clean map after it becomes valid. No saved preference or CVar: explicit Stock blips choice persists only through this session and prevents auto entry on later opens until Clean map is clicked. Clean map hides all native blips affected by the setter, not only quest icons. The visible margin button switches Stock blips / Clean map; hover explains global effect and normal-1 reset if getter absent. Minimal ivory player center diamond with direction stroke, anchored to native terrain, owned/noninteractive, north-up facing or rotating-map up. Uses the existing ordinary view read/driver only; no added polling, no native pin reads, no separate provider or atlas. Existing diamonds, Xs, pennons, focus/source model and renderer budgets unchanged. Wheel channel and footer zoom untouched; native click/motion disabled while suppressed, including ping/terrain drag; header/other exposed parchment drag remains. No additional marker art or data-provider expansion.

Restore original readable scale or explicit normal-1 reset before releasing native input or removing cue on close/OFF/native access/invalid context. Cue loses direction if heading unavailable. Missing stock control/source/render readiness or real context loss requests restoration once; transient zoom/source refresh alone does not. Failed restore retains tokens, input gate and cue, reports pending; existing regen/manual restore is the retry. Combat may defer stock restoration until regen; no unsafe write or automatic reacquisition in same open lease. Developer trial remains available; first trial-next releases active clean mode, subsequent manual steps retain previous semantics. Existing diagnostics extended with owned clean/cleanWanted/cleanReason; no native presentation readback claim.

## Validation

Runtime 0.0.429-dev, client UNVERIFIED. Actual-source mock native lease/control/cue tests assert one zero write, orientation, normal/exact restoration, source/context/button loss, failure retry, OOC/combat/OFF, session stock choice/reopen, unsupported build, missing/secret heading/scale, wheel unchanged; renderer fixture tests existing driver callbacks and preserves accepted historical geometry. Client: naturally open outdoor chart with visible native quest markers; expected clean automatically, ivory center cue and heading, unchanged diamonds/Xs, Stock blips button. Move/turn/zoom, click Stock blips then Clean map; close/reopen, check stock selection persists and default clean returns once selected. Right-click Report Bug > H, Restore Blips if needed; ordinary capture only. If initial chart gate refuses, click Clean map once ordinary chart is ready; retain stock on unsupported maps. Avoid combat for first test; if naturally enters, record deferred restoration/regen only, not PASS if untested. Export diagnostic bundle. L-074 PARTIAL; other stock replacement, incomplete data, combat/taint and L-075/076 remain OPEN/deferred.

## P0580 narrow policy amendment

The earlier no-reacquisition rule remains for manual stock selection, general capability loss, combat-only restoration and failed acquisition. Confirmed ordinary indoor non-instanced loss of an active clean lease permits one consumed recovery after a ready OOC outdoor return in the same live lease; see `docs/memory/evidence/P0580_CLEAN_MAP_RECOVERY.md`. No periodic native reassertion or new driver.

## P0582 superseding control presentation

User requests stock blips in debug and consolidated tracking magnifier. Replace the visible stock toggle with always-available `/logres bliptrial toggle` and developer panel Clean / Stock Blips. Only acquire clean when a known ordinary stock Tracking owner is captured and owned header menu is visible; restore native tracking before withdrawing the owned control. Stock context retains original tracking and unsupported native categories; no filter writes. Prior scale/input lease, recovery, fallback and negative evidence remain. See `docs/memory/evidence/P0582_TRACKING_CONSOLIDATION.md`.
