## P0486 — Preserve ordinary Classic quest flags (2026-11-18)

P0485 main `4de7567`/tree `a7ce0a0` verified. Forever session169
0.0.352-dev #17365–#17371 FAIL: Dughan NPC240 quest35
`conditional-quest-flags`, native0, model0, rendered0. The old model
vetoed all nonzero questFlags including Classic SHARABLE 8; no
independent client read of exact numeric field. P0486 allows only
known informational flags (1/2/4/8/32/64/256/512); repeatable,
unavailable, unknown, malformed and `specialFlags` still veto. Keep
completion/active/prereq/chain/current-player checks and stock fallback,
all compass 2/3- and 3/4yd behavior unchanged. P0485 gameplay FAIL,
L-030 OPEN/PARTIAL, P0486 client UNVERIFIED. Evidence:
`docs/memory/evidence/P0486_INFORMATIONAL_QUEST_FLAGS.md`.


## P0604 — Native waypoint readback correction (2026-12-07)

P0603 `3aecfd2a` verified, Forever71309 session396 #48300/02/04: relocation FAIL, 12/13/14 attempts, input ready/active, `waypoint-source-unverified`; existing waypoint visible. L-088 OPEN. Separate constructed-point check from native map-coordinate accessor; preserve prior waypoint on prewrite refusal, one setter, no clear-before-set/retry, unchanged projection/input/art. Client UNVERIFIED. Next P0605 proximity focus/Quest medallion (P0604 design in P0603 evidence renumbered; feature not implemented). L-025 deferred; L-086 visual scoped PASS/motion OPEN. Evidence: docs/memory/evidence/P0604_WAYPOINT_READBACK.md.

## P0603 — Explicit chart waypoint placement (2026-12-07)

P0602 `2141e9a7` verified; user reports artwork looks great, scoped visual PASS, movement retest not separately reported (L-086 remains OPEN/PARTIAL). Ctrl-held visible owned terrain plane with left place/replace and right clear; no native script change, guarded inverse projection, fresh same-context click, native capability/rule, OOC and readback. No independent waypoint or quest-focus mutation. Existing direct native click lease unavailable in earlier capture; modifier plane independent of that lease. Client UNVERIFIED. Next P0604 proximity focus/Quest medallion design approved in chat; see P0603 evidence. L-025 DEFERRED. Evidence: docs/memory/evidence/P0603_CHART_WAYPOINT_INPUT.md.

## P0602 — Shared engraved waypoint and stable edge cue (2026-12-07)

P0601 `3de7062` verified; Forever71309 session393 #48047/48049: waypoint art/edge true, 15 X hover shows, user reports X hover works scoped, waypoint too small/low contrast and glitches on move. L-086 OPEN, L-087 RESOLVED-SCOPE. Shared gold/dark engraved diamond-and-stem texture for chart and compass, 18x28 chart glyph with 20x28 reservation, 14x22 compass base and retained depth/edge scaling. Off-chart cue follows true clamped bearing without discrete offsets; quest/corpse pins remain above it, later details reserve it. Diagnostic edge conflict; actual jitter cause/client result UNVERIFIED. L-025 DEFERRED. Evidence: docs/memory/evidence/P0602_SHARED_WAYPOINT.md.

## P0601 — Chart waypoint art and objective X hover (2026-12-07)

P0600 `606856e1` verified, user reports chart looks great (scoped approval; screenshot journal folded, no new diagnostic export). P0601 reuses compass manual waypoint texture on existing guarded chart detail rows, W fallback, same projection/edge placement. Carry all admitted quest IDs through X overlap, ordinary title/open-objective text, bounded owned motion-only glyph hover; original pins, source admission, density and native input ownership preserved. L-086/087 OPEN, client UNVERIFIED; L-025 DEFERRED. Evidence: docs/memory/evidence/P0601_CHART_WAYPOINT_HOVER.md.

## P0600 — Craft Journal locality and zone (2026-12-06)

P0599 `8859a107` verified; user reports artwork looks really good (scoped visual PASS, no new export). P0600 retains the existing verified QuestieDB area-to-client-map name and appends it to distinct enUS locality hints for trainer/book/quest routes. No duplicates, stale moved-vendor locality, invented zone, or instance policy change. No geometry, artwork, progression or lifecycle change. Client UNVERIFIED; L-025 DEFERRED. Evidence: docs/memory/evidence/P0600_CRAFT_JOURNAL_ZONE.md.

## P0599 — Shared profession medallion art (2026-12-06)

P0598 `a3a142e` verified; user approves Cooking correction, L-085 RESOLVED-SCOPE (reported, no new export). User requests same glyph as minimap profession marker. P0599 reuses Theme.minimapServiceArt.coords.Pt in existing ring, 30x24 native atlas aspect, Pt fallback. No route/geometry/lifecycle change; artwork client UNVERIFIED. L-025 DEFERRED. Evidence: docs/memory/evidence/P0599_PROFESSION_MEDALLION_ART.md.

## P0598 — Craft Journal book guidance (2026-12-06)

P0597 `2e018272` verified; Sentinel Hill screenshot user visual PASS scoped, Cooking 146/150 book-ownership fallback FAIL (L-085 OPEN). P0598 known positive Study, known zero Purchase, unknown Obtain from independently verified vendor; retain route uncertainty for missing/mismatched provider/item/vendor. No chart, catalog, reader or lifecycle change. Client UNVERIFIED; L-025 DEFERRED. Evidence: docs/memory/evidence/P0598_CRAFT_BOOK_GUIDANCE.md.

## P0597 — Craft Journal implementation (2026-12-06)

P0596 `2111758` verified, exact exported tree `048153514ed010acaa812a991e02db4bffbb556e`. Forever session385 #46408 0.0.452-dev is pre-implementation evidence only. P0597 implements catalog-backed 12-profession journal, shared guarded native identity/rank/cap/modifier, composed Forever trainer/book/quest relationships, three evenly spaced medallions, hover and attached next-action sheet, event-only refresh/close. Unknown/restricted/mismatched sources stay uncertain. No native map/stock/transaction changes; L-025 remains OPEN/PARTIAL DEFERRED. Client UNVERIFIED. Evidence: docs/memory/evidence/P0597_CRAFT_JOURNAL.md.

## P0596 — Deterministic Craft Journal catalog (2026-12-06)

P0595 `8180fb7` session385 #46406/08 residual overlap user-reported, L-025 OPEN/PARTIAL DEFERRED; no layering edits. User approves minimap Profession medallion, hover all learned levels/caps, click attached immersive next-rank journal. QuestieDB 1.1.11 Forever contract5 provides world entities and quest prerequisites, not complete curriculum. Source-corroborated 12×4 rank catalog (36 learned transitions), trainer/book/quest IDs, both factions, exact minimum skill vs cap, no gathering level gate, native five-slot source, composed DB resolver with unknown/faction/instance safeguards. Client curriculum UNVERIFIED; docs only. Next implement full journal. Evidence: docs/memory/evidence/P0596_CRAFT_JOURNAL_CATALOG.md; catalog: docs/design/navigation/P0596_CRAFT_JOURNAL_CATALOG.json.

## P0595 — World-map presentation priority (2026-12-06)

P0594 `3307c36` session383 #46215/18/21/23: native quest-list restored scoped PASS, chart covers pane or independent markers escape above native map; L-025 PARTIAL/FAIL. Foreground count 0, no lease mutation failure. User approves temporary chart priority behind UI, action bars untouched. P0595 exact WorldMapOnShow/Hide callbacks suspend/resume the existing chart pair/overlay, keep prepared lease, separate queued user selection, OFF/native access/rotation invalidate, combat-safe/refuse and one regen edge only. P0594 native hierarchy exclusion and P0591/P0593 successful foreground remain; no renderer or strata change. Client UNVERIFIED; docs/memory/evidence/P0595_WORLD_MAP_PRIORITY.md.

## P0594 — Native world map and quest-log ownership (2026-12-06)

P0593 `078ccf13` Forever71309 #45815/18/21/45958: world-map lease blanks quest list, close restores; merchant/trainer/flight visual PASS, user confirms foreground works. L-025 PARTIAL/FAIL. P0594 excludes WorldMapFrame/QuestLogPopupDetailFrame (QuestMapFrame native child), no chart/lifecycle/other panel changes; native ownership and zero map layer access; overlap variants/client UNVERIFIED. docs/memory/evidence/P0594_WORLD_MAP_NATIVE_OWNERSHIP.md.

## P0593 — Shared chart foreground (2026-12-06)

P0591 `7e1bf3d` backpack scoped PASS user 2026-12-06; Astranaar Maliyyn screenshot confirms Logres live merchant obstructed by complete chart, L-025 PARTIAL/FAIL. P0592 unpublished bag-only candidate rejected/discarded. P0593 common exact-root foreground leases (16 native panel families + explicit taxi recovery), bounded ordinary subtree strata tokens, OOC lift/restore; dialogue/action DIALOG; unchanged chart/combined bag, combat deferral, no polling. Trainer/host/settings already DIALOG; source-only other owners, client UNVERIFIED. docs/memory/evidence/P0593_SHARED_CHART_FOREGROUND.md.

## P0591 — Foreground bag layer (2026-12-05)

P0589 R1 `8aeec52` #44576–82 combat toggles PASS scoped L-083; L-084 corpse UNVERIFIED. P0590 `2b4add54` LOW chart runtime FAIL (all artwork gone per user), revert `3d702b9` exact P0589 tree/user restored. P0591 exact Combined Backpack MEDIUM/HIGH count -> DIALOG only while chart visible, OOC guarded tokens/restore, no map layer changes or combat setters; L-025 PARTIAL, client UNVERIFIED. docs/memory/evidence/P0591_CHART_FOREGROUND.md; retained P0590 evidence.

## P0589 — Prepared chart visibility and corpse art (2026-12-05)

R0 PREWRITE REFUSED (419/437, Lua 5.4 local limit in fixture); R1 scope-only fixture correction, runtime unchanged. See P0589 evidence.

P0588 `3bed7ec` Forever71309 session368 #43489 compatibility PASS scoped: square, clean, tracking and player art active, zero query/field failures; L-082 RESOLVED-SCOPE. Corpse API and compass marker present, distance70.86yd, one chart live detail rendered as C, L-084 visual FAIL. User reiterates immediate combat open/close (L-083, P0563/64 failures retained). P0589 OOC prepared ordinary native lease, explicit paired root visibility only, no combat layout/scale writes, stock-only fallback for original shown fold token, preserve intent at regen; tombstone atlas/distance/edge/fallback. Runtime UNVERIFIED; combat projection/taint/floor limitations remain. docs/memory/evidence/P0589_COMBAT_MAP_VISIBILITY_AND_CORPSE.md.


## P0588 — Minimap build compatibility (2026-12-05)

P0587 `4d6c273` accepted by user on 71139 (scoped). New 71309 session366 #43290/93/95: shape-unverified, stock-build-unverified, render0, clean inactive; startup build regression L-082 OPEN. P0588 shared exact-build admission 71139/71309 based on pinned upstream source diff; preserve version/interface, method/layout, OOC, ordinary and replacement readiness, restore and default indoor ON. 71309 runtime UNVERIFIED. docs/memory/evidence/P0588_MINIMAP_BUILD_COMPATIBILITY.md.

## P0587 — Default-on indoor clean chart (2026-12-04)

P0586 `35be3f4` Forever71139 session361 #42805/08/11/14/17/19/21/24 scoped PASS with indoor enabled: clean, shared player art and tracking active in all eight; indoor/outdoor transitions and zoom PASS, recovery attempts0. Initial session default OFF caused reported no change; user confirms works when ON. P0587 defaults indoor chart ON once per UI load, explicit OFF/Keep stock retained; all capability gates and rendering unchanged. L-081 PARTIAL; floor/live coverage, combat and manual fallback runtime unverified. docs/memory/evidence/P0587_INDOOR_DEFAULT_ON.md.

## P0586 — Opt-in indoor clean chart trial (2026-12-04)

P0585 `749c6dd` Forever71139 session358 #42557/62/65: indoor service0/18/0 (outdoor middle), indoor geometry withheld; overlapping player cues reported. P0585 indoor coverage FAIL; outdoor scoped PASS. User directs restore P0584 projection and test clean native lease indoors. P0586 opt-in ordinary indoor clean trial shares P0572/P0582 ownership, no extra player cue; floor/live coverage UNVERIFIED; stock fallback retained; L-081 OPEN. docs/memory/evidence/P0586_INDOOR_CLEAN_TRIAL.md.

## P0585 — Indoor marker eligibility (2026-12-04)

P0584 `2fb717e` Forever71139 session357 #42466/70/73/76: indoor projection/zoom/outdoor recovery scoped PASS; native retained indoors, historical services18/5/18/16; floor coverage unverified, trial OFF not sampled. P0585 withholds zone density/objectives/quest anchors and unqualified services indoors; only fresh native nearby NPC proof plus <=3yd historical X/Y admits passive candidate art. Stock retained; L-081 OPEN; client UNVERIFIED. docs/memory/evidence/P0585_INDOOR_MARKER_ELIGIBILITY.md.

## P0584 — Passive indoor chart comparison (2026-12-04)

P0583 `410db87` Forever71139 session353 #42103/06/09/14/17 clean 1/0/1/0/1, attempts 1/1/2/2/3; L-079 RESOLVED-SCOPE. Session354 #42197 indoor probe ordinary zone1433, radius150 zoom0, residual0.044yd, 11 accepted rows; alignment/floors UNVERIFIED. P0584 opt-in passive indoor comparison, stock retained, no native writes or indoor clean acquisition. L-081 OPEN; client UNVERIFIED. docs/memory/evidence/P0584_INDOOR_CHART_COMPARISON.md.

## P0583 — Indoor-first clean map recovery (2026-12-04)

P0582 `164e4ce` Forever71139 session352 #42005/08/11 active clean 1/0/1, pending 0/1/0; #42016/19 indoor-first stock remains after outdoor return, wanted true, pending false, attempts 2/2. #41995/97 manual stock/clean scoped PASS. P0583 arms same-lease token only on confirmed ordinary indoor initial open after existing readiness refusal; reuse P0580 consumption/cancellation/combat gates. L-079 OPEN; client UNVERIFIED. docs/memory/evidence/P0583_INDOOR_OPEN_RECOVERY.md.

## P0582 — Chart tracking consolidation (2026-12-04)

P0581 `f219880` user visual PASS scoped: Lakeshire screenshot arrow and Karen Taylor/Vendor tooltip; no new diagnostic export. P0582 removes service provenance line from visible tooltip, moves stock/clean and indoor cancellation to developer toggle, replaces native tracking magnifier with owned shared menu only during a guarded clean lease; restore stock before withdrawing replacement. No native filter writes or reassertion; refusal retains usable stock. L-025/072/074 PARTIAL, L-075/076/078 OPEN; client UNVERIFIED. docs/memory/evidence/P0582_TRACKING_CONSOLIDATION.md.

## P0581 — Engraved player marker and hover (2026-12-04)

P0580 `e6e52b7` Forever71139 session348 #41520/22/24/26 clean 1/1/0/1, services18/18/0/18; indoor suspended, one outdoor reacquire, zero sampled field/perimeter/query/art fallback; L-079 RESOLVED-SCOPE. P0581 original 24-unit engraved player arrow rotates with existing facing, fallback diamond; optional motion-only owned hover for player/services/live labels, historical names/roles, no native input or geometry change. L-025/072/074 PARTIAL, L-075/076/078 OPEN; client UNVERIFIED. docs/memory/evidence/P0581_PLAYER_MARKER_HOVER.md.

## P0580 — Clean map indoor recovery (2026-12-04)

P0579 `66e9f4f` Forever71139 session347 #41434–41442 FAIL: clean active/18 services outside; indoor restores stock; outside ordinary projection resumes but clean0/services0, wanted true. Both initial captures cap18/collision offsets0, omitted23/24; cluster runtime unverified. P0580 one-shot same-lease recovery only after confirmed indoor non-instanced loss and OOC ordinary ready return; Keep stock cancels, restoration unchanged, no new polling/native setters. Failed acquire consumes token; other loss remains manual. Terrain L-072 and layering L-025 separate; L-078 OPEN; L-079 OPEN, client UNVERIFIED. docs/memory/evidence/P0580_CLEAN_MAP_RECOVERY.md.

## P0579 — Bounded service collision placement (2026-12-04)

P0578 `01c9cb4` Forever71139 session346 #41326–41340 user visual PASS scoped; all rendered services art, 11/18 counts, zero art fallback/query/field/perimeter/density failures; cap reached seven of eight. P0579 extends existing bounded leader placement to service-only collisions, direct anchors before deferred hints; preserve player/quest/live priority, cap18/24, unchanged atlas/source/lease. Optional saturation omission is intentional. Client UNVERIFIED; L-025/072/074 PARTIAL, L-075/076 OPEN; see docs/memory/evidence/P0579_SERVICE_COLLISIONS.md.

## P0578 R1 — Expanded chart service marker family (2026-12-04)

P0577 `25dbc5a` Forever71139 session344 #41106–41128 sampled illustrated markers PASS; 11 incident snapshots, art 1–14, fallback/query/field/perimeter failures zero; V/T etc remain lettering by design, user requests full family. P0578 R0 PREWRITE REFUSED: handoff 8293 bytes, missing P0360/P0362 continuity; user confirms clean P0577 HEAD. R1 adds eight supplemental symbols, retains all eleven approved RGBA cells exactly, fixes invalid texture path escape, restores memory/guards and version. Art-only; geometry, data, quest art, live labels, native lease unchanged. New artwork client UNVERIFIED; L-025 overlap OPEN/PARTIAL; NPC clustering deferred, L-074 PARTIAL; L-075/076 OPEN. docs/memory/evidence/P0578_SERVICE_MARKER_EXPANSION.md.

## P0577 — Approved engraved ink chart service art (2026-12-04)

P0576 `46cb179` verified; Forever71139 session343 #41020/22/24/26 mailbox continuity scoped PASS (visible 4/4/3/3, displaced 0/1/1/1); L-077 PASS scoped. P0577 integrates approved eleven engraved-ink SVG derivatives with 20x16 transparent atlas art, original labels on texture failure; G signpost, unapproved supplementary categories retain distinct abbreviations. Placement, quest art, source, native lease and live labels unchanged. NPC-to-NPC offset design deferred. Client UNVERIFIED; L-074 PARTIAL; L-075/076 OPEN. docs/memory/evidence/P0577_SERVICE_MARKER_ART.md.

## P0576 — Near-player service marker continuity (2026-12-04)

P0575 `4f4098e` verified; Forever71139 session342 #40924–40942: stock/clean, mailbox and split trainer symbols/menu sampled PASS; user reports mailbox disappears on approach (visual FAIL), L-077 OPEN. P0576 reuses bounded leader placement for fixed service labels colliding with player cue only; other decluttering, live priorities, data, quest art and native lease unchanged. Exact in-client withdrawal reason inferred, not instrumented in P0575. Client UNVERIFIED; L-074 PARTIAL; L-075/076 OPEN. docs/memory/evidence/P0576_MAILBOX_APPROACH.md.

## P0575 — Chart tracking completion (2026-12-04)

P0574 `451a4e9` verified; Forever71139 session339 #40677/80/84 at 0.0.431-dev: trainer/stable toggle scoped PASS (7/3/6 service labels); repair events only. P0575 completes requested menu with bounded historical mailboxes, flag-gated exact-title class/profession trainers, chart-only subtype preferences, atomic Uncheck All and native trivial classification of already-qualified opportunities. Shared seven service controls and compass policy preserved; Other Services toggle retains supplementary/unknown trainers. Native suppression, art and stock fallback unchanged; unsupported live tracking, incomplete source coverage and combat/taint OPEN; L-074 PARTIAL, L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0575_CHART_TRACKING.md.

## P0573 — Clean chart functional detail layer (2026-12-04)

P0572 `6836475` verified; Forever 71139 session336 #40364/66/#40429/31: clean/stock visual alternation and owned player cue PASS scoped in Westfall/Stormwind, no pending restore in captures. User reverses deferral: finish chart. P0573 adds passive same-map waypoint/corpse/party and bounded historical service detail, safe live-source readiness and stock fallback; raid, resource/tracked units, incomplete quest data and combat/taint remain OPEN, L-074 PARTIAL, L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0573_CHART_DETAILS.md.

## P0572 — Clean chart native blips (2026-12-04)

P0571 `a51f9bc` verified, Forever 71139 session335 #40269–40284: X-hatch visual PASS per user, 52–324 lines when visible, two territories, two offscreen withdrawals; prior diamonds retained. User requests native quest-marker removal now, defers other work. P0572 tested-build chart-scoped global scale 0 via P0569/70 lease; minimal owned player cue and visible stock toggle, default eligible open, stock choice session-only; no tracking writes/reassertion, wheel unchanged, restore on loss/close/OFF, combat defers. All native blips affected, not selective; incomplete coverage and combat/taint OPEN, L-074 PARTIAL, L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0572_CLEAN_CHART_BLIPS.md.

## P0571 R1 — Objective X-hatching (2026-12-04)

P0570 `ffe105d` verified; Forever session334 user reports suppression/zoom and close/reopen restoration PASS scoped. Diamond field and connected border accepted as final design. P0571 R1 replaces objective slashes with independent graded X marks on a world-phased lattice, focused priority, coarsening within existing 384 physical-line cap. Historical source/coverage, diamond/perimeter, native trial and fallback unchanged. R0 handoff WITHDRAWN unaudited; no apply reported. L-074 PARTIAL; combat/taint, L-075/076 OPEN; client UNVERIFIED. docs/memory/evidence/P0571_OBJECTIVE_X_HATCH.md.

## P0570 — Restore trial zoom (2026-12-04)

P0569 `04b8b4a` verified, Forever 71139 session333 #39783–39797: scale suppression/terrain/overlay/normal-1 restoration scoped PASS; user reports wheel zoom FAIL during trial, PASS after restore. P0570 retains native click/motion gate and leaves original wheel state/handler untouched; explicit OOC trial only. L-074 PARTIAL, L-075/076 OPEN; client UNVERIFIED. docs/memory/evidence/P0570_NATIVE_BLIP_ZOOM.md.

## P0569 — Native blip-scale trial (2026-12-03)

P0568 `f3bd1eb` verified, Forever 71139 session331 #39601/03/05/07/09/11 visual PASS per user; native yellow icons remain. User permits broad blip suppression with stock fallback. P0569 explicit OOC icon-scale trial (1/.1/.01/0, manual refresh, restore), no automatic suppression. Native input gated during trial; exact readable scale or explicitly normal-1 reset, no tracking writes. Client UNVERIFIED; L-074 PARTIAL, L-075/076 and combat/taint OPEN. docs/memory/evidence/P0569_NATIVE_BLIP_TRIAL.md.

## P0568 — Fill graded diamond interiors (2026-12-03)

P0567 `950fdd2` verified; user reports improved design, requests filled interior and clearer size gradient (incident #39521 referenced, raw capture unavailable). P0568 removes density thinning, enlarges high-density diamonds within lattice gap, preserves contour/native behavior and interactions. L-074 PARTIAL; native duplication, combat/taint and L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0568_MINIMAP_DIAMOND_FILL.md.

## P0567 — Graded diamond opportunity perimeter (2026-12-03)

P0566 `dce5996` verified, Forever 71139 session329 #39425/27/29/31/33: user readability PASS, gradient FAIL, native duplication OPEN. P0567 user-approved independent diamonds, bronze-to-gold size/opacity gradient and connected perimeter only; bounded world lattice, no interior links or native mutations. L-074 PARTIAL, combat freeze/closure/taint and L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0567_MINIMAP_DIAMOND_PERIMETER.md.

## P0566 R1 — Minimap opportunity droplets (2026-12-03)

P0565 `3b511621` verified; #39337/39/41/43/45 field rendered but user reports no visible change: visual FAIL. P0566 R0 was delivered without required full audit; user PREWRITE rejected CURRENT >9800 and interrupted, clean HEAD/no manifest confirmed. R1 replaces wash with sparse gold seeds, derived from unchanged merged Gaussian mesh and absolute staggered lattice; same projection, clipping, pool, cadence, native fallback, hatches and pennons. Combat freeze/closure/taint and native duplication remain OPEN, L-074 PARTIAL. Client UNVERIFIED. docs/memory/evidence/P0566_MINIMAP_OPPORTUNITY_DROPLETS.md.

## P0565 — Translucent quest opportunity pigment (2026-12-03)

P0564 `7785476` verified, #39083–39099: aura contrast FAIL, combat retained but frozen/closed FAIL, protected-action warning owner unknown; native icons remain, P0554 displacement visible scoped. P0565 user-approved hatch-family gold/bronze pigment derivative, lower alpha; unchanged Gaussian, mesh, markers, native lease. Combat/suppression remain OPEN; client UNVERIFIED. docs/memory/evidence/P0565_MINIMAP_OPPORTUNITY_PIGMENT.md.

## P0564 — Deferred map closure, player-menu alignment and pet recovery (2026-12-03)

P0563 `31da0d5` verified, 0.0.420-dev #38221 combat overlay FAIL (`close-requested`, lease true, requested false, closePending true); request origin unknown. #38997 Auberdine density scoped PASS (10 regions/1336 tiles), 1 accepted marker, no objective territories; q116 advanced to item-indirect-source. P0564 retains read-only projection for valid combat-deferred closes, logs source, aligns secure SELF menu to resource footprint, adds native PET_UI_UPDATE event and owned pet diagnostics. L-074 PARTIAL, L-075/076 OPEN; no native suppression, client UNVERIFIED. docs/memory/evidence/P0564_MAP_MENU_PET_CONTINUITY.md.

## P0563 — Minimap combat continuity (2026-12-03)

P0562 `67026d79` verified; Forever session321 #37923 OOC 2 territories/128 strokes/4 markers PASS scoped; #37930 combat all withdrawn FAIL (`inactive-or-combat`); q92909/q116 g3-text-format; blob CVar unavailable. P0563 ordinary projection combat continuity, immediate marker input disable, cancel pending density and bounded non-batch refresh, leading-count parser. Native fallback/style unchanged; client UNVERIFIED. docs/memory/evidence/P0563_MINIMAP_COMBAT_CONTINUITY.md.

## P0562 — Objective aliases and blob capability (2026-12-03)

P0561 `b4101d3` verified, 0.0.418-dev session320 #37815/17/19/23/27/29/31: scoped hatch PASS (max 2 regions/30 supports/137 strokes, zero projection rejection), coverage PARTIAL; q92 source admission PASS but local spawns insufficient; q92909/q116 identity FAIL. P0562 exact English tuple-text alias, bounded identity refusal codes, incident-only read-only blob CVar capability. No native mutation or style change; 0.0.419-dev client UNVERIFIED. See docs/memory/evidence/P0562_OBJECTIVE_ALIAS_AND_BLOB_CAPABILITY.md.

## P0561 — Objective identity and item sources (2026-12-03)

P0560 `6a73ee61` verified, Forever 71139 session319 #37733/35/37: hatch scoped PASS (28 checked, 27 withheld, 1 region q9, 26 projected/0 rejected, 15 visible supports, 75 strokes); coverage PARTIAL. q92909/q116 mixed progress, q92 item-source-limit-or-shape; 19 off/local-insufficient, 3 turn-in, q8372 no direct sources, q97919 progress unverified. P0561 validates exact live labels against unique provider names, excludes completed identities, expands bounded direct-drop sources; no native suppression, density or style change. Client UNVERIFIED. See docs/memory/evidence/P0561_OBJECTIVE_IDENTITY_AND_ITEM_SOURCES.md.

## P0560 — Local objective coverage (2026-12-03)

P0559 `2b4a4e2f` verified, Forever 71139 session318 #37649/51/53/55: visual FAIL, 7 checked/6 withheld/1 region/20 supports/0 strokes, zoom0–3; native fallback remains. P0560 0.0.417-dev supplements accepted-map IDs from ordinary quest log, matches live/DB kinds and counts, admits unambiguous unfinished multi-objective kinds, selects bounded local historical supports instead of rejecting >32 spawn rows. No guessed identities, new native suppression, density or artwork changes. Per-quest decisions and projection counts exported; client UNVERIFIED. P0557/58 selective suppression BLOCKED, P0554 natural test pending, L-030/072/074 PARTIAL. See docs/memory/evidence/P0560_MINIMAP_OBJECTIVE_LOCAL_COVERAGE.md.

## P0559 — Owned objective territory (2026-12-03)

P0558 `a18e4e5e` verified. User approved density / hatch / pennon, focused states and bounded overlap; current chart art authoritative. 0.0.416-dev adds independent historical single-objective territory from live accepted state and optional Forever QuestieDB creature/object/direct item spawn sources, exact map and finite budgets. Noninteractive clipped hatch union, focus emphasis, existing glyph halo. Preserve native quest layer and controls, density and P0554 placement; unsupported/unknown source retains native fallback. No suppression or new driver. L-030/072/074 PARTIAL; client UNVERIFIED. See docs/memory/evidence/P0559_MINIMAP_OBJECTIVE_TERRITORY.md.

## P0557 — Native quest-giver suppression investigation (2026-12-02)

P0556 `4eaa5352` verified, Forever 71139 session307 #36776/78/80/82/84: all five density fields rendered, three terminal budget subsets; scoped PASS, contrast FAIL #36784 DEFERRED by user. Native terrain dropout recurs (L-072); no accepted markers, P0554 UNVERIFIED. P0557 read-only MiniQuestFilter v1.0.1 source audit negative: no verified selective available-giver control. #35933 stock isolation was turn-in question mark only. No import, broad mutation or retry; reopen only with exact-build dedicated API or confirmed available-only owner. Preserve native fallback, current density, all controls. L-030/072/074 PARTIAL. Docs-only; runtime 0.0.415-dev unchanged. See docs/memory/evidence/P0557_MINIQUESTFILTER_SOURCE_AUDIT.md.

## P0556 — Dense-city minimap presentation (2026-12-02)

P0555 `177f562f` verified; Forever session306 #36690/92/94/96/98. Local history completeness scoped PASS (2 expanded, 0 incomplete); dense-city presentation FAIL (first 3 at 256 checks/0 tiles, final 2 at 249 checks/5 regions/1281–1283 tiles, peak1.5383); L-072 terrain dropout before field. P0556 terminal budget-only qualified subset, pending/invalid/real incomplete withheld; fixed narrower 28yd display sigma and .65 owned field opacity, concave transfer. Existing 4x64 generation, native terrain, P0554, analytic model unchanged; client UNVERIFIED. L-030/072/074 PARTIAL. See docs/memory/evidence/P0556_MINIMAP_DENSE_PRESENTATION.md.

## P0555 — Local quest history completeness (2026-12-02)

P0554 main `a06aa77e` verified. Forever 71139 session305 #36612: Stormwind quest giver density FAIL, compass history truncated, 64 checks/1 pass/26 withheld/0 tiles, no query/render errors. P0555 separates 32-ID compass history from bounded 256-ID chart history, local completeness and original 4x64 continuation; global spawn/unlocated/local incomplete still withhold. P0554 placement/native unchanged. L-030/L-074 PARTIAL; client UNVERIFIED. See docs/memory/evidence/P0555_MINIMAP_LOCAL_HISTORY.md.

## P0554 — Owned turn-in marker placement (2026-12-02)

P0553 main `a4d45c56` verified. #35933 stock isolation PASS scoped; no further native filter tests. Approved offset: 24 local units, short mouse-transparent bronze connector, original 16-unit button and guarded focus. Ordinary/mixed groups unchanged; reserve anchors and use deterministic edge/collision alternatives, fail open to original button. Density/zoom/native unchanged. 0.0.413-dev client UNVERIFIED; P0553 density gate remains pending; L-074 PARTIAL. See docs/memory/evidence/P0554_MINIMAP_TURN_IN_PLACEMENT.md.

## P0553 — Bounded minimap density continuation (2026-12-02)

P0552 main `d492cedf` verified. Forever 71139 #35845/#35847/#35855 overlay never stopped; failed private-namespace diagnostic. #35933 stock-map (navigation), lease/mask off, overlay hidden, markers0, yellow question mark persists; ownership isolation PASS scoped, no per-quest native visibility capability, duplicate remains OPEN. Cathedral map1453 repeated density query-partial at 64 NPC checks, 63 withheld/1 qualified/0 tiles. P0553 bounded live-only continuation: max four passes of 64 NPC checks, independent 32 object cap on final pass, complete-only field, generation guard, no new driver; accepted glyphs/focus/atlas/native untouched. 0.0.412-dev client UNVERIFIED; L-074/L-030 PARTIAL. See docs/memory/evidence/P0553_MINIMAP_DENSITY_BATCHES.md.

## P0552 — Minimap marker ownership isolation (2026-12-02)

P0551 main `aaa95f0c` verified. User reports QuestPOIs helper no visible change; IsFilteredOut false afterward; index22 active true before direct setter, duplicate persists, post-set active/restoration unconfirmed. Questie and QuestieDB initially loaded; after disabling Questie duplicate persists, load results false/false and true/true. Standalone Questie not necessary. Native QuestPOIs always-on; no documented per-blip suppression. Next isolate only Logres overlay via existing Stop and restore by close/reopen; no native mutation. L-074 PARTIAL, L-030 unchanged. See docs/memory/evidence/P0552_MINIMAP_MARKER_OWNERSHIP.md.

## P0551 — Native minimap turn-in overlap intake (2026-12-02)

P0550 `bfe5f522` verified, Forever 71139 0.0.411-dev #34800/#35060/#35291. Alexston object-region visual scoped PASS and q79008 accepted. Sentinel Hill q102 native question mark overlaps owned turn-in marker (L-074 visual FAIL), actual turn-in PASS scoped. Exact 71139 API exposes QuestPOIs but no turn-in-only filter; no safe production suppression yet. Explicit temporary native filter test, restore original setting; preserve objective areas and fallback. Cathedral #35291 query-partial at 64 NPC checks: field withheld, accepted marker retained. L-074/L-030 PARTIAL. See docs/memory/evidence/P0551_MINIMAP_DUPLICATE.md.

## P0550 — Object-started quest opportunity coverage (2026-12-01)

P0548 runtime #34515, Forever session288, Westfall Alexston Farmstead: three cells, one clipped region, peak .004696, zero tiles and no field/query failures; five accepted markers, five focus attempts, latest cycle-confirmed. Screenshot native yellow offer near likely Burned-Out Remains object415107, quest79008; QuestieDB v1.1.8 Forever corrections corroborate Westfall 37.41,50.7 and object-start relation. Exact live quest identity/eligibility unverified. P0550 optional bounded typed object-starter index via existing driver, actual area spawns, shared quest eligibility and independent object budget, native priority and NPC fallback. No renderer/atlas or NPC compass changes. P0549 main verified; motion still runtime UNVERIFIED. L-074/L-030 PARTIAL. See docs/memory/evidence/P0550_MINIMAP_QUEST_START_OBJECTS.md.

## P0549 — Geographic minimap field motion (2026-12-01)

P0548 `03271612`, Forever session287 #34389–#34401, 0.0.409-dev: user accepts improved gold/bronze appearance, minor jitter while moving with map open. Seven captures, cells3, tiles768–1325, pool795–1356, render176–295, queries4–6, zero field/query failures, accepted markers0; scoped visual PASS, motion PARTIAL, focus/alignment unverified. P0549 preserves palette/model/eligibility and replaces moving screen lattice with cached 72x72 world-aligned padded mesh (64 visible cells per axis), exact parent translation, explicit clipped edge UVs; existing leased driver 30Hz, no added driver or extra source query triggers. Rebuild on coverage/heading/zoom/context changes. Client motion/performance UNVERIFIED; L-074 PARTIAL. Objective visuals subsequently accepted; missing giver aura OPEN, not yet matched to a capture. Cached admission diagnostics added. See docs/memory/evidence/P0549_MINIMAP_FIELD_MOTION.md.

## P0548 — Approved merged gold/bronze minimap field (2026-12-01)

P0547 `df8ea065`, Forever session286 #34307: gold improved but weak on yellow terrain, user PARTIAL. Three supports, two clipped, peak requested alpha .70527748, zero query failures, accepted7/markers0/focus0. User approved gold interior with soft bronze outer falloff and merged field, including pale-terrain concept. P0548 sums unchanged 32yd/45yd/135yd geographic kernels before one palette; 64x64 bounded interpolated atlas mesh with pooled noninteractive textures and uniform spans, no independent rims. Native terrain/lease, accepted focus, cache and outdoor square gate unchanged. Client UNVERIFIED; L-074 PARTIAL. See docs/memory/evidence/P0548_MINIMAP_MERGED_FIELD.md.

## P0547 — Gold minimap regions (2026-12-01)

P0546 `8059adee`, Forever session285 #34226: regions visible but too faint and red rejected; presentation FAIL, renderer visibility PARTIAL PASS. P0547 R0 refused stale P0545 baseline before writes. R1 changes only gold tint (1,.82,.12), composite cap .84 and gain ceiling 2; preserves P0546 geometry, texture, ownership, input, eligibility and analytic model. Client UNVERIFIED. L-074 PARTIAL; see docs/memory/evidence/P0547_MINIMAP_REGION_GOLD.md.

## P0546 — Questie-informed geographic Gaussian region pins (2026-12-01)

P0545 `524d9b9d`, Forever session284 #34144, 0.0.406-dev: second user visual FAIL. Outdoor Westfall1436, square zoom0/radius233.33, three cells/697 requested tiles/peak .1534536, owned HIGH level20 shown, one accepted marker (7 accepted rows), zero focus attempts and failures. P0544 FAIL retained. Questie source audit: eligible starter spawns -> owner-registered pooled native-relative frames -> explicit fixed levels and OVERLAY textures/glow. P0546 replaces grid with 128 pooled, original textured Gaussian geographic regions, 45yd sigma/135yd cutoff, clipped UVs, stable per-generation optical gain with .68 conservative composite bound; original P0543 analytic model unchanged. Accepted marker right-click passthrough required for input, visual fallback if unavailable. Same shared eligibility/focus, native lease and outdoor square gate. Client UNVERIFIED; no exact giver glyphs, no foreign pin writes. See docs/memory/evidence/P0546_MINIMAP_GEOGRAPHIC_REGIONS.md.

## P0545 — Explicit minimap overlay layers and coexistence (2026-12-01)

P0544 `9c3c35db`, Forever session282 #33985, 0.0.405-dev: user sees no Gaussian regions and no new markers. Running outdoor Westfall1436, zoom0/radius233.33, three cells/686 requested tiles/peak .1536868, accepted7/markers0, Questie state loaded-or-loading (not independently confirmed), four queries/25 draws/0 failures. L-074 visible FAIL; provider gate directly withholds markers. Missing explicit stacking is a source-supported hypothesis, not pixel proof. P0545 independent UIParent child anchored to native terrain, explicit HIGH strata/field20/marker21; remove foreign-load veto only for independently owned accepted markers, no foreign handlers or native mutations. Keep original Gaussian model/color/opacity, input, clipping and outdoor gate. Client UNVERIFIED; test visible field and owned focus, record duplicate/overlap if any.

## P0544 — Live minimap quest presentation trial (2026-12-01)

P0543 `3ee73d3f` Forever session281 #33893–33903: six zooms 0–5, ordinary absent minimap ID, independent world/instance0 agreement, residual .032715 yd, 52 indexed rows, 5 qualified provider rows, 3 Gaussian cells, 7 accepted rows, no budget/failure. Basis PASS scoped; visual alignment/floor still UNVERIFIED (L-074 PARTIAL). P0544 outdoor ordinary zone trial: independent clipped Gaussian field and accepted native location markers, shared eligibility/cache and supertracking, native fallback retained. Runtime UNVERIFIED. See `docs/memory/evidence/P0544_LIVE_MINIMAP_QUESTS.md`.

## P0543 — Optional minimap map ID and quest density model (2026-12-01)

P0542 `858a2047` Forever session279 #33704–#33719: map1436, square328, radius233.33/66.67 and 52 geographic rows PASS scoped; missing minimapMapID blocked world basis (L-074 PARTIAL). Last sample retained, not each screenshot zoom. P0543 distinguishes missing optional ID from mismatch/restriction; still requires world basis and UnitPosition corroboration. Manual fresh bounded shared eligibility, ordinary-false native offer fix, pure Gaussian cells/saturation; no renderer or focus action. L-072 Westfall terrain scoped PASS, original Trade District interior unverified. Client UNVERIFIED. See `docs/memory/evidence/P0543_MINIMAP_QUEST_DENSITY_MODEL.md`.

## P0542 — Native minimap geographic capability (2026-12-01)

P0541 `bcf150e6` verified; user accepts terrain fix, #33388 Forever 71139 session277 Elwynn Forest map1429 renders; original Trade District interior not independently retested, L-072 PARTIAL. P0542 adds explicit Minimap Capability projection basis and provider geographic snapshot, cache-only diagnostic, no render/click or native mutation. Alignment/floor UNVERIFIED. Next qualify separate density query, then accepted quest markers/focus. Approved audit docs/design/navigation/P0542_MINIMAP_INTEGRATION_AUDIT.md; evidence docs/memory/evidence/P0542_MINIMAP_PROJECTION.md.

## P0541 — Native minimap opacity isolation (2026-12-01)

P0540 `354e25df` Forever 71139 session275 #33175/#33177 Trade District indoor terrain brown, #33179 Canals terrain clear. Same map1453, zoom0, square/fit and edge-only intent. User accepts P0540 visual baseline; L-072 active, polish deferred. Prior released stock gap #33011 retained. Historical indoor opacity failure is a plausible mechanism: change only the leased native cluster from alpha0.75 to alpha1, retain parchment alpha0.75 and exact stock alpha restoration. Export owned requested/captured alpha. No polling or zoom/mask changes; client UNVERIFIED. See `docs/memory/evidence/P0541_NATIVE_MINIMAP_OPACITY.md`.

## P0540 — Landscape native chart and utility emblems (2026-12-01)

P0539 `e83a4e3` #32989/#33009/#33011 session273: compact header/interaction user PASS, XP/rest and ordinary camp absence PASS; terrain missing in live and released stock comparison, L-072 OPEN native/context cause unproven. User requests landscape, tracking/time/calendar/mail art. P0540 460x405 folio, unchanged 328 square native terrain, right progression margin, widened title, captured utility art leases. True rectangular terrain deferred; L-066/068/073 scoped progress; L-067 OPEN, L-071 REJECT. Client UNVERIFIED. See `docs/memory/evidence/P0540_LANDSCAPE_MINIMAP.md`.

## P0539 — Compact native minimap and brown-terrain isolation (2026-11-30)

P0538 `f414ad7` #32330/session271: XP/rest ordinary, Camp Benefits direct positive PASS scoped; user reports intermittent brown terrain and header/layout FAIL. L-072 OPEN. P0539 447-height compact footer, gold centered owned title, remove decorative dots and terrain wash; no renderer/drag change. Same-location stock comparison on recurrence. L-073 guarded complete-list hearth absence/cold art candidate. Client UNVERIFIED. See `docs/memory/evidence/P0539_MINIMAP_CLEANUP.md`.

## P0538 — Native minimap progression and positive Camp Benefits (2026-11-30)

P0537 `74fc681` verified; native live shell only: 68-unit progression row, passive XP/rested medallion and positive Camp Benefits 1229741; unknown never absence. Native local terrain, controls and drag fallback retained. L-067/068/069/071 OPEN; L-070 inactive prototype. Client UNVERIFIED. See `docs/memory/evidence/P0538_LIVE_PROGRESSION.md`.

## P0537 — Reject world-map quick-map renderer; return to native minimap (2026-11-30)

P0536 `80aa6e5` #32050/#32127/#32129: regional tiles render, XP/rest ordinary, Camp Benefits 1229741 observed; user rejects lack of local detail. P0535/36 renderer REJECTED (L-071); P0534 artwork retained, renderer plan superseded. Resume P0532/33 native-backed map; L-067/068 OPEN, L-070 unclosed/inactive prototype. See `docs/memory/evidence/P0537_NATIVE_MINIMAP_REBASE.md`.

## P0536 — Chart refresh and progression refinement (2026-11-30)

P0535 `4e46229` #31796/session266 0.0.397-dev: owned drag 3/3 PASS scoped; level15 XP/rest ordinary PASS; blank map `Map changed - refresh` FAIL, L-070 OPEN. P0536 event revalidation, identical sample reuse, failure/history diagnostics, 72-tick XP ring; native unchanged. Client UNVERIFIED. See `docs/memory/evidence/P0536_CHART_REFRESH.md`.

## P0535 — Independent chart prototype (2026-11-30)

P0534 `a3ab0c7` verified. P0535 isolated chart prototype: real zone-map tiles, north-up yard-scaled snapshot, owned left drag, six local zooms, passive XP/rested sample, explicit aura identity probe. Native minimap unchanged; no density or waypoint writes. Client UNVERIFIED; L-067/068 OPEN. See `docs/memory/evidence/P0535_CHART_PROTOTYPE.md`.

## P0534 — Adventurer's Chart design (2026-11-30)

P0533 `0986ccd` #31016 direct gate FAIL, 0 direct events; palette visual FAIL. P0534 chart design approved; real tiles/transform/XP/waypoint/density/campfire gates; P0535 owned prototype; no runtime change. See `docs/memory/evidence/P0534_ADVENTURERS_CHART.md`.

## P0533 — Direct terrain drag and restrained minimap palette (2026-11-30)

P0532 `8f5aa6f` verified. Forever #30420/session259 0.0.395-dev: user reports functionality good; 10 starts/stops/saves, 5 Alt down/up, 0 failures; square fit, no duplicate zoom visual PASS scoped, owned header/shape provider active. User prefers ordinary left-drag. P0533 exact three-slot native mouse binding lease (no drag registration writes), stationary native clicks, optional Alt over pins/fallback, known native artwork palette and compact title. L-066–069 OPEN; full renderer deferred. Client UNVERIFIED. Evidence `docs/memory/evidence/P0533_MINIMAP_DIRECT_DRAG.md`.

## P0532 — Minimap interaction and reversible control isolation (2026-11-30)

P0531 `15557db` verified. Forever #30338/session258 0.0.394-dev: square/fit/ring scoped visual PASS, user confirms footer zoom PASS; native +/- visible, native header style/drag FAIL, Alt-left FAIL despite prompt. P0532 adds explicit higher-strata mouse handling, owned header/territory tooltip, exact button parking and square shape provider. L-066–069 OPEN; full renderer deferred. Forever UNVERIFIED. Evidence `docs/memory/evidence/P0532_MINIMAP_INTERACTION.md`.

## P0527 — Larger live minimap viewport (2026-11-30)

P0526 `b14317be` ring absence scoped user PASS (#29670); L-063 restoration still OPEN. L-064 small terrain: P0527 live-only square 328x328 viewport, 360x417 shell; complete native cluster uniformly fitted with guarded screen bounds. Accepted fixture and art unchanged; preserve ring lease, native controls, mask, zoom, input and restoration. No native child edits. Client UNVERIFIED; evidence `docs/memory/evidence/P0527_LIVE_MINIMAP_FIT.md`.

## P0526 — Fixed native minimap ring removal (2026-11-30)

P0525 `fe03015c` scoped functional PASS / visual PARTIAL; Forever session249 #29591, user clarifies redundant Blizzard frame only. P0526 L-063 leases the named fixed-ring decorative texture and restores it with native layout; preserve live terrain, circular mask, stock controls, compass, zoom, saved position, binding, combat deferral. Unknown/rotating atlas remains native. Terrain recoloring and NPC overlay deferred. Client UNVERIFIED; P0520 pending. Evidence `docs/memory/evidence/P0526_MINIMAP_RING_REMOVAL.md`.

## P0525 — Live native-backed minimap trial (2026-11-30)

P0524 `2f7ff05b` preview visual/functional PASS scoped; session248 build71139 probe map1426 radius150 zoom0/6 scale0.8000000119 rotation=false tracking23. P0525 NativeAccess explicit whole-cluster trial: shared parchment shell, 75% root/cluster alpha, ordinary layout snapshot, saved position, native zoom and independent binding. No terrain shader, mask, child mutation or NPC overlays; unknown/protected fallback stock. Exact layout restoration, combat deferral. Forever UNVERIFIED; P0520 pending. Evidence `docs/memory/evidence/P0525_LIVE_MINIMAP.md`.

## P0524 — Parchment minimap preview and capability probe (2026-11-30)

P0523 `503fd207` verified; user reports “Works really nice” scoped settings PASS, individual variants not separately attested. P0524 adds an explicit P-gallery parchment fixture and E capability sample. Existing quest-focus frame art and approved concept crop; 75% opacity, session drag and five fixture zoom steps, close. No live terrain, native writes, binding or saved position change. Native probe only reports ordinary guarded scalar public API results. Visual acceptance and native capability still UNVERIFIED; P0525 gated. P0520 pending; see `docs/memory/evidence/P0524_MINIMAP_PREVIEW.md`.

## P0523 — Navigation settings (2026-11-30)

P0522 `33e6c897` exact tree verified; user reports “Works great!” scoped ambient discovery PASS. Individual category, radius, cross-zone, performance and reload persistence variants not independently attested. P0523 adds a Gameplay/Navigation page to the existing settings module, 17 policy-driven toggles, integer radius slider, atomic enable/disable/reset, isolated preference refresh with owned subscription cleanup. P0520 pending; minimap unchanged. Client UNVERIFIED. Evidence `docs/memory/evidence/P0523_NAVIGATION_SETTINGS.md`.

## P0522 — Configurable ambient NPC discovery (2026-11-30)

P0521 `30d90fc7` verified. Additive schema-3 categories/radius and isolated preference subscription; provider multi-role, current-area service spawns, distance-first role selection, bounded cache and diagnostics. Existing quest eligibility, focus, tracking, native sources, P0520 interaction pending preserved. Client UNVERIFIED. P0523 settings UI next. Evidence: `docs/memory/evidence/P0522_AMBIENT_NPC_POLICY.md`.

## P0520 — NPC stage and required-item readiness (2026-11-30)

P0519 main `27aff5b66439564a0c0aa1ea7d202f507beb2cce` verified, exact tree
`6735bd1336ce0a2340ca6d8b35495e13076bc7d4`, Forever 71139, runtime 0.0.383-dev.
P0519 native debuff styling user scoped PASS; placement recovery, combat and OFF not independently validated.

L-005 session238 incident #28443 quest7807, Bubulo Acerbus, A Donation of Wool:
#28438–28442 presented QUEST_PROGRESS then dismissed with incomplete-item-row-unavailable.
Screenshot native 60 Wool Cloth. Recurs after P0514 q579 incident; exact rejected field unknown.
Quest6661 #28385–28406 owned Continue/claim and QUEST_TURNED_IN scoped PASS.
L-001 session240 #28677 quest96392 accepted; #28667–28672 new mixed gossip shown/parked,
#28673–28675 restored and dismissed for QUEST_ACCEPTED; #28676 acceptance confirmed.
Snapshot: interacting true, type3, gossip active false, parking false, last reason QUEST_ACCEPTED.
Screenshot stock gossip. P0403 covered new quest stages, P0389 greeting, not ordinary gossip.
Both OPEN; neither is a provider failure. Preserve L-002 bridge/fallback policy unchanged.

Candidate 0.0.384-dev: matching ordinary pending acceptance preserves a newer active,
shown, parked, non-greeting gossip stage with no pending restoration. Existing offer,
greeting, progress/completion guards remain. Unknown identity/unowned stage fails open.
Classify missing ordinary item name/quantity separately from API failures, malformed or
restricted inputs. Only missing ordinary row can arm same-generation native-progress
retry after stock restoration; native frame and progress panel identity, title/body/questID,
readiness, combat, lifecycle cancellation and full existing ownership gate required.
QUEST_ITEM_UPDATE or matching successful item-data event only; at most three attempts;
request known item ID once through supported API. No polling or direct quest action.
Unrelated, restricted, ready, closed, moved or stale stages never claim stock. No fabricated
items, no active-state change until valid data. Native UI stays available while pending.
Exact Forever event timing and recovery remain UNVERIFIED; if no event arrives, stock stays usable.
New source fixture executes production item path and actual accepted event branch.
See release audit for exact checker/syntax/archive results; no historical checkers modified.


## P0519 — L-041 native player-debuff styling (2026-11-29)

P0518 main `2acc1cfc` verified. L-030 #27350 session231 Forever 71139
0.0.382-dev: QuestieDB v1.1.7 compatible, loaded, contract5 accepted;
map1433 zoneNPCs145 questNPCs23 qualified3 rendered3. User confirms markers
restored; separate Questie tracker disappeared after recommended configuration
change, user confirms PASS; exact frame owner not independently captured.
Keep QuestieDB alone, update via deployment. No claim of all-version update
or broad eligibility PASS. L-041 #26723 native styling observed; P0519
adds passive gold outer trim and ordinary native font configuration to safe
preallocated stock buttons only. Native coloured dispel border, symbols,
countdown, stack data, tooltips, private/critical auras and P0515 placement
remain. No duplicate renderer, polling or aura payload reads. Client UNVERIFIED.
Evidence: `docs/memory/evidence/P0519_STOCK_PLAYER_DEBUFF_STYLE.md`.

## P0518 — QuestieDB updates at Logres deployment (2026-11-29)

P0517 main `ff244966` verified. User reports QuestieDB unavailable through
CurseForge in their setup; supersedes P0517 ordinary-manager assumption.
Every `tools/deploy_logres.sh` invocation checks the official stable GitHub
Forever asset, validates checksum and flavor/version, stages outside AddOns,
backs up old installation and rolls back a failed swap. Current version skips
ZIP download; failed check stops deploy before Logres replacement. Close WoW
before deployment, restart and verify P0517 provider health. No bundled data,
Lua changes, automatic reload or login-time network. L-030 OPEN / MAJOR;
WSL live download and Forever validation UNVERIFIED. Evidence: `docs/memory/evidence/P0518_QUESTIEDB_DEPLOY_UPDATE.md`.

## P0517 — L-030 major QuestieDB provider failure (2026-11-29)

P0516 main `7c40b963` tree `ced6bc65` verified. Forever build 71139,
0.0.381-dev #26723/#26931/#27116 provider unavailable before map/NPC
indexing; Lakeshire quest givers absent. Latest manual probe remains
historical v1.0.6; actual installed/load failure unclassified. Upstream
v1.1.7 (Nov 28) supports contracts 1–5. P0517 captures provider health at
startup/zone transitions, makes at most one enabled/loadable OOC load
attempt, handles exact ADDON_LOADED, warns once per problem, and preserves
all eligibility and native fallback. Updates use ordinary addon manager,
not a custom launcher. L-030 OPEN / MAJOR; client UNVERIFIED.
Evidence: `docs/memory/evidence/P0517_QUESTIEDB_PROVIDER_HEALTH.md`.


## P0510 — L-030 generalized holiday eligibility (2026-11-22)

P0509 `b7552e8` verified. User rejected Lunar-only patch as insufficient.
P0510 checks ten independently classifiable holiday QuestSorts against
realm-current HOLIDAY names, not ambiguous event IDs or hardcoded dates.
Generic `-22` Seasonal lacks specific holiday identity; DB-only quest
markers withheld until native offer, not accepted on any random holiday.
Calendar/realm-day changes invalidate eligibility; ordinary quest35,
quest333, native current offers and stock fallback preserved. English
name matching and all generic-seasonal live availability remain limitations.
Full source fixtures/static suite required; client UNVERIFIED, L-030 PARTIAL.
Evidence: `docs/memory/evidence/P0510_HOLIDAY_QUEST_ELIGIBILITY.md`.

## P0509 — L-030 Lunar Festival event eligibility gate (2026-11-21)

Forever 0.0.373-dev incident #22357: Lunar Emissary NPC15892 quest8870
shown `[quest]` in November without a native offer; provider categorizes
quest as -366 (Lunar Festival). P0509 read-only same-day realm calendar
holiday check on DB-only lunar eligibility, native offer first; unknown
calendar excludes DB inference, and quest35 preserved. Static candidate,
Forever runtime UNVERIFIED; L-030 PARTIAL. Evidence:
`docs/memory/evidence/P0509_LUNAR_QUEST_EVENT_GATE.md`.

## P0508 — L-060 visibility fix after P0507 visual FAIL (2026-11-21)

Verified P0507 `aacf09d` on main. Forever 0.0.372-dev session199
#22267/#22269 screenshots show quest and service markers; user reports
no meaningful distinction after P0507 (visual FAIL). Original 36px POI
art is brown: P0507 multiplicative tints cannot make bright gold.
P0508 adds gold+muted RGB remasters with pixel-exact original alpha,
reuses existing 9px shape, role tint, uncertainty alpha, position,
source and quest filters; chooses texture afresh on pooled reuse.
No eligibility, native-frame or protected-state changes. In-client
contrast UNVERIFIED; L-060 OPEN. Evidence:
`docs/memory/evidence/P0508_COMPASS_PALETTE_CONTRAST.md`.

## P0507 — L-060 restrained compass marker color hierarchy (2026-11-21)

P0506 main `d726645` verified. The local 9x9 POI art serves quest
and service rows. Add gold only to quest-linked POIs; nonquest POIs
neutral; 16 service colors softened within their current hue family.
No size, shape, bearing, alpha, focus, source, eligibility, or
native UI changes. Scoped static palette/legacy checks required;
WoW contrast and distinction remain UNVERIFIED. Evidence:
`docs/memory/evidence/P0507_COMPASS_QUEST_SERVICE_PALETTE.md`.

## P0506 — L-030 item-gated quest boundary (2026-11-21)

Verified P0505 main `3bf5a2c`. Existing character eligibility
checks cover level/class/race/state/chain and known conditional
flags. QuestieDB has no universal authoritative offer-time
inventory/event/phase flag; q91738 NPC955 false-positive may remain
until P0504 observes native zero offers. User accepts rare such
exceptions. No generic inventory or calendar veto, no runtime
change; L-030 PARTIAL. See P0506 evidence.

## P0505 — Flight-map shell bounds (2026-11-21)

P0504 main `6e4ea974` verified. L-004 Forever screenshots show native taxi map
x279+580=859 and y100+580=680 exceeding 820x660 shell despite
`hostResult=centered`. P0505 flight-only 900x720 shell restores
40px map/sidebar footer and 41px right inset while preserving native
580-square map, 20-child pin/route ownership and normal stock fallback.
Viewport guard uses the new flight bounds. In-game layout and route
transactions UNVERIFIED. See P0505 flight evidence; L-004 PARTIAL.

## P0503 — Audit NPC handoff flash without broad native suppression (2026-11-21)

P0502 main `07f98c56` verified. User reports camera behavior good. Forever session189 #20395 `native-choice-handoff` restores GossipFrame before a service choice, then GOSSIP_CLOSED #20399 about 0.174s before/at interactionType7 #20400; screenshot20401 captures the correct Logres trainer after the reported fleeting popup, not its pixel identity. L-001 OPEN. P0503 candidate optionally holds only the already parked unprotected gossip root through one validated native option, with a bounded one-shot timeout, authoritative new-page/service events, and immediate fail-open recovery. Quest/Continue/claim, trainer/merchant/flight/registrar service transaction owners, camera, native stock and unsupported fallback remain unchanged. L-001 client UNVERIFIED. See P0503 evidence.

## P0501 — L-002 guarded dynamic Progress → Completion ownership (2026-11-20)

P0500 main `e3eb5a7` verified. Forever session186 Quest83 event #19422
`bridge-subtree-changed` and #19481 `bridge-child-changed` showed P0498
rejecting changed native descendants before a successfully owned completion.
P0501 keeps the original opaque root alpha and original child mouse tokens;
when the same-quest subtree changes, separately captures and protection-gates
all current children, merges identity-unique restoration tokens (max 512),
then suppresses the current child set before the Logres completion controller
adopts it. On any unsupported/changed/unsafe state it restores the union,
including newly created native click regions; reward claim still restores
stock before dispatch. No polling, protected or secret inspection, or
Blizzard root hiding. L-002 OPEN: client transition/claim flash unverified.
Corpse L-058, bags L-059 and action L-055 unchanged. See evidence P0501.

## P0500 — L-058 corpse compass and L-059 bag-slot access (2026-11-20)

P0499 main `c5f0aad` verified; user sees stable combat bars in current
play (L-055 scoped positive, still under observation). P0500 adds the
corpse as an ordinary native map-position source while dead/ghost,
with compass-priority tombstone and edge cue, no stock/map mutations;
L-058 live unverified. L-059 new bags require Immersion OFF to reach
native equipment slots: defer until safe native slot access investigated.
See `docs/memory/evidence/P0500_CORPSE_COMPASS_AND_BAG_BACKLOG.md`.

## P0499 — L-055 secure action-root combat isolation (2026-11-20)

Forever P0498 session184 #19127, #19139/#19143/#19149 again show
missing combat bars despite registered shared driver; shared world
state/policy may lag. P0499 candidate adds six per-cluster restricted
combat alpha owners and immediate addon policy on regen-disabled;
existing feedback driver, OOC0/hover, claim and keybinds unchanged.
Runtime client UNVERIFIED, L-055 OPEN. See P0499 evidence.

## P0487 — L-030 scoped Forever PASS (docs-only; 2026-11-18)

P0486 main `2c42525` verified. Source/deployed/captured `0.0.353-dev`,
Forever session170 #17450/#17457/#17470/#17475/#17478/#17480/#17482:
QuestieDB eligibility1 (NPC240 quest35), available marker1, historical
excluded7, native offers0. #17457 greeting available1; #17470 quest35
live offer captured. User reports "Worked nicely"; screenshot match to
incident is inferred by mtime. P0486 quest35 false-negative is a scoped
runtime PASS, not a general fix. L-030 PARTIAL: future/completed, other
quest-giver and conditional gating remain untested. L-035 user rotation
improvement PARTIAL and L-002 OPEN; P0483–P0485 negative history kept.
No runtime code/version change; no WoW redeploy required.
Evidence: `docs/memory/evidence/P0487_QUEST_MARKER_RUNTIME_PASS.md`.

## P0488 — L-054 restore Logres player buffs on restriction release (2026-11-18)

P0487 main `8d2c525` verified. Forever session172 0.0.353-dev
#17676 Logres player buffs root hidden/0 icons after 40 secret skips,
combat=false following ADDON_RESTRICTION_STATE_CHANGED; #17678
rebuff causes six Logres icons/zero secret skips. PlayerHelpfulAuras
previously listened only to UNIT_AURA/world-entry, so after a combat
restricted scan it could remain hidden until a later unrelated aura event.
P0488 triggers one out-of-combat refresh on the observed restriction
transition, then reconciles addon-owned coverage with the native BuffFrame
owner. Incomplete scans and explicit stock access remain fail-open; no
Blizzard presentation read, polling, timer or reassertion. Actual-source
fixture PASS is not client PASS; L-054 OPEN.
Same export shows NPC261 quest37 marker/eligibility #17718–#17727,
quest37 accepted #17747, quest52 accepted #17759, and one
already-active/complete candidate excluded #17760. L-030 PARTIAL;
second scoped positive, broader false-positive coverage unproven.
See `docs/memory/evidence/P0488_PLAYER_BUFF_RESTRICTION_RECOVERY.md`.


## P0489 — Contextual action/pet alpha0 and protected targeting boundary (2026-11-18)

P0488 main `56fd671` tree `81491bf` verified. User requests
secondary/utility/Bar4/Bar5/pet action opacity0 outside combat with
primary1, pet alpha equal to secondary in combat. P0489 changes only
Logres addon-owned alpha and 58 external feedback plates, keeps combat
role values, source bindings, stock/native pet controls and secure
execution. L-055 OPEN until live test. Automatic clear/death retarget
L-056 BLOCKED: protected APIs require a genuine player keypress and
cannot select only already-engaged enemies from an insecure event.
No target mutation implemented. P0488 L-054 remains OPEN, with the
user monitoring two intermittent prior occurrences. All visual and
runtime additions CLIENT UNVERIFIED until Forever test. See
`docs/memory/evidence/P0489_ACTION_BAR_ALPHA_POLICY.md`.

## P0490 — Resting primary half-opacity and per-cluster hover reveal (2026-11-18)

Verified P0489 main `fc821c3`/tree `face80a`; user reports existing
nonprimary OOC fade visually good (L-055 scoped PASS, combat/pet pending).
P0490 primary OOC0.5, combat1; existing addon-owned action/pet buttons
provide OnEnter/OnLeave hover, restoring each hovered cluster to combat
alpha (primary1, secondary/bar4/pet1, utility/bar5 0.75). Fades sibling
feedback, no invisible overlay, polling, protected targeting, native bar
or secure attribute changes. Historical role/paging contracts retained.
WoW hover hit testing, combat/click/stock fallback UNVERIFIED; L-055 OPEN.
L-054 buff intermittent OPEN and L-056 protected death-target BLOCKED.
Evidence: `docs/memory/evidence/P0490_ACTION_MOUSEOVER_OPACITY.md`.

## P0493 — L-055 combat key labels on feedback siblings (2026-11-19)

P0492 main `478cac8` verified. Session177 0.0.358-dev #18360 OOC
root alpha0 but buttons pictured without text; #18363/#18365 combat
keybind text present. User confirms P0492 fade improvement but intermittent
combat key-label absence; exact failing combat frame UNREPRODUCED.
Secure action-root alpha and UIParent sibling feedback alpha are separate
owners. P0493 pre-registers the 70 Logres feedback frames and mirrors their
alpha in existing secure combat state transition. A locked stale state
callback cannot re-dim keybind plates. No polling/native binding changes.
All OOC rest0, hover/combat alpha100/85/75, native fallback and
historical failures retained. Runtime acceptance UNVERIFIED, L-055 OPEN.
Evidence `docs/memory/evidence/P0493_SECURE_KEYBIND_ALPHA.md`.

## P0492 — L-055 post-combat fade reconciliation (2026-11-18)

P0491 main `3f57904` verified. Forever 0.0.357-dev session176
#18277 combat bars visible; #18280 faded OOC; #18282 visible again OOC
19s later. User reports consistent combat reveal but inconsistent fade.
P0491 overall FAIL retained, L-055 OPEN. P0492 adds explicit one-shot
PLAYER_REGEN_ENABLED rest alpha and safe addon-owned hover reconciliation;
Report Bug records requested/actual OOC alpha, hover and secure driver.
No timers, polling, new click surfaces, native presentation or binding edits.
P0489/P0490 positives and all six combat/hover percentages remain intact.
Static and in-client gates separate; P0492 WoW UNVERIFIED.
Evidence: `docs/memory/evidence/P0492_ACTION_FADE_POSTCOMBAT.md`.

## P0491 — L-055 secure combat alpha and all-zero rest (2026-11-18)

P0490 main `054056b`/tree `cdbe9bc` verified; user reports hover works
but combat restoration FAIL. Latest #17981 incident OOC (no direct
in-combat trace), generic protected-action warning not attributed.
P0491 keeps existing hover and secure click routing, makes all OOC
rest alpha0, uses preconfigured secure combat driver for six roots
and skips insecure root writes in lockdown; pet/primary/side feedback
kept in sync. User refinement: secondary/pet hover/combat 85%,
rest0; primary/Bar4 100%, utility/Bar5 75%. Fail-open on driver
absence/disable, with deferred
regen teardown. Actual-source simulated protected-root tests and all
historic contracts REQUIRED; live Forever UNVERIFIED, L-055 OPEN.
Interactive quest-item HUD request is future-only in
`POST_P0474_WORKSTREAMS.md`, not implemented here.
Evidence: `docs/memory/evidence/P0491_SECURE_ACTION_COMBAT_REVEAL.md`.

## P0498 — Quest stage handoff and action event evidence (2026-11-20)

Main P0497 `4a3437ce2716`. L-002: guarded ordinary same-quest
Progress→Completion native-restoration token transfer; native claim
restoration unchanged; unsupported/changed protected state fails open.
L-055: one-only combat-bar report; read-only combat transition counters,
no polling or visual mutation. See P0498 evidence. WoW UNVERIFIED.

## P0485 — Correct missing optional QuestieDB fields and Report Bug eligibility detail (2026-11-18)

P0484 main `3277132` verified/tree `8254cac`; Forever session168
0.0.351-dev #17282/#17284/#17286 FAIL: Dughan quest35 unmarked;
QuestieDB nearby9 (eight selected), native offers0, model-qualified0,
historical excluded8. P0484 wrongly treats sparse optional field nil
as missing required data; actual-source fixture filled missing optional
numeric fields with synthetic zero, hiding defect. P0485 allows only
successful ordinary nil as an absent restriction, still rejects failed,
secret or nonzero conditional fields; empty arrays mean no prerequisite.
Adds existing eligibility counters and first/nearest reason to actual
Report Bug incident snapshots. No change to compass rotation/2-3 or
native 3-4yd, service, quest rendering, interaction or native fallback.
P0484 FAIL retained; P0485 Forever UNVERIFIED, L-030 OPEN/PARTIAL.
See `docs/memory/evidence/P0485_SPARSE_QUEST_ELIGIBILITY.md`.


## P0484 — L-030 independent QuestieDB quest eligibility (2026-11-18)

Verified P0483 main `24245ce` / tree `1724dcb`; Forever 0.0.350-dev
session167 #17170–#17198: user reports rotation better (L-035 PARTIAL),
Marshal Dughan's **Further Concerns**, quest35, visibly available in
Logres greeting but absent from compass. Snapshot: native nearby offers0,
QuestieDB nearby6, historical exclusion6, provider quest eligible0. The
P0483 native-only gate therefore remains a confirmed false negative.
P0484 adds an independent, bounded QuestieDB/current-player requirement
path (not history-only): completion/active, level, race/class, prereq,
exclusive, chain and unsupported-conditional vetoes. Native current offers
retain priority and old source; service and stock fallback retained.
No added tickers, marker radius or distance/rotation changes; eligibility
cache invalidates on native quest/player events. Fail closed on unreadable
or secret-capable requirements; this is conservative approximation, not
server-authoritative quest availability. L-030 OPEN/PARTIAL until Forever
quest35 and false-positive regression PASS; L-035 remains OPEN/PARTIAL.
Evidence: `docs/memory/evidence/P0484_QUEST_ELIGIBILITY_FALLBACK.md`.

## P0483 — Native-backed quest giver source completeness / fast-turn recovery (2026-11-18)

P0482 main `3bc6d19` verified, Forever session165 0.0.349-dev: user
accepts 2/3yd NPC improvement PARTIAL, reports rapid-turn missed NPC and
live Marshal Dughan yellow ! without compass quest marker, L-035/L-030.
QuestieDB first-ID and dual-role omission repaired only under existing
native current-offer gate; historical-only false positives stay excluded.
Existing 0.05s heading samples cover bounded fast-turn cone crossing;
no new polling, 2/3yd estimated and 3/4yd native unchanged. Report Bug
exposes missing-source diagnostics; native-unreported offers remain OPEN.
Prior P0337 and P0476–P0482 failures retained. Client P0483 UNVERIFIED.
See `docs/memory/evidence/P0483_QUEST_GIVER_AND_ROTATION.md`.

## P0482 — Narrow estimated NPC arrival hysteresis (2026-11-18)

Verified P0481 main `51bf50d`; user reports estimated lock works nicely
but sticks near other NPCs. Session163 #16826 held NPC3935 at3.70yd,
native proof0. Estimate acquire<=2yd/hold<3yd; native retains3/4yd.
No live floor claim or changed visuals/interaction. L-035 OPEN;
P0476–P0480 failures and session162 evidence retained. Client UNVERIFIED.
See `docs/memory/evidence/P0482_ESTIMATED_NPC_ARRIVAL_HYSTERESIS.md`.

## P0481 — One probable NPC arrival lock and Chat rollover (2026-11-18)

P0480 `037de4b` verified, session162 #16721–#16743 partial/janky user result.
L-035 OPEN: all12 native snaps0. User permits probable3yd arrival: native
support or central compass alignment acquires one named source-spawn lock;
hold to4yd despite facing/token changes. Separate estimate/native telemetry,
no fake floor/close yards, no new polling/CVars. 0.0.348-dev UNVERIFIED.
See `docs/memory/evidence/P0481_NPC_ARRIVAL_LOCK.md`; fresh Chat kit after push.

## P0480 — Passive native NPC proof for requested 3/4yd snap (2026-11-18)

P0479 main `7f6f2a2` verified. User reports P0479 no untargeted
3yd NPC centering, L-035 remains OPEN. Source had only npc/target/mouseover
proof; include softinteract and event-observed nameplateN without targeting,
CVars or new timers. Preserve no-tilde/no-floor-text P0479 appearance,
P0476 false floor, P0477 hide, P0478 visual regressions. Native identity and
broad range check plus <=3yd map threshold; unknown still map-only.
No general 3D floor solver. P0480 WoW UNVERIFIED. L-002 independent.
See `docs/memory/evidence/P0480_PASSIVE_NPC_PROXIMITY.md`.

## P0479 — Restore compass visual contract after P0478 user FAIL (2026-11-17)

P0478 `71c12ad` verified, client 0.0.345-dev #16561–#16569 VISUAL FAIL:
unrequested tildes / floor-unknown captions, dimming, ineffective navigation.
Restore existing identity/role/yards style; never invent <4yd provider distance
without live proof. Keep ordinary service bearing (hold last direction inside
4yd, keyed/map-scoped) without false centering, generic label or floor claim.
L-031/L-035 OPEN; P0479 runtime UNVERIFIED. L-002 popup still OPEN.
See `docs/memory/evidence/P0479_COMPASS_VISUAL_RECOVERY.md`.

## P0478 — L-035 retain map-only NPC focus without false floor certainty (2026-11-17)

P0477 `2c5de81` verified; Forever session159 #16476–#16482 shows
unverified near NPC hide progression 0/0/1/3 and blank final focus.
P0477 visual FAIL; P0476 #16399 false 2yd floor FAIL retained.
Retain unverified 2D provider bearings as dim, qualified map-only;
never 3/4yd snap without live proximity. Near names say floor unknown;
when all projected bearings cannot focus, show generic non-directional
floor-unknown caption. No false 3D yards; native quests unchanged.
L-035 OPEN, client P0478 UNVERIFIED. L-002 popup still OPEN/unknown.
See `docs/memory/evidence/P0478_MAP_ONLY_COMPASS_FOCUS.md`.

## P0477 — L-035 projected NPC floor ambiguity (2026-11-17)

P0476 `033fffd` verified; Forever 0.0.343-dev session158 #16399 has
3 service centers, 2 service glyphs, and 2.23yd focused NPC on a
multi-floor location (user reports above/below false proximity).
QuestieDB has no verified Z. Gate provider NPC near<4yd on ordinary
live template ID and `CheckInteractDistance` proof; omit ambiguous
near-floor glyph and label. Preserve native quest map, manual waypoint,
Compass 3/4yd verified-only hysteresis and all stock NPC controls.
L-035 OPEN / P0476 visual FAIL; P0477 client UNVERIFIED. L-002 OPEN.
See `docs/memory/evidence/P0477_VERTICAL_NPC_GUARD.md`.

## P0476 — NPC compass 3/4-yard centering and native handoff evidence (2026-11-17)

P0475 main `6447b50` verified. User prioritizes only two active symptoms:
intermittent ~1s Blizzard window during NPC interactions (L-002; owner
UNKNOWN) and close NPC compass bearing flipping behind/offset (L-035).
Existing quest markers snap <=3yd, hold <4yd; service NPCs did not.
Extend only source-identified service NPCs with ordinary npcID; preserve
quest, POI, tracking, waypoint, source and native fallbacks. Record only
addon-owned handoff counters/reasons in Report Bug; NO native-frame probes,
no suppression/claim mutations. Client UNVERIFIED, no issue closed.
Prior issues remain in ledger, dormant unless they recur. Next D-048
AddOns options after scoped client test. See P0476 evidence.

## P0475 — Post-P0474 backlog sync (2026-11-17)

P0474 pushed `e476b90`; user says quest cycling "Works great" (scoped
positive; L-037 PARTIAL, P0473 FAIL retained). Docs-only intake: reconcile
existing issue ledger before fixes, then D-048 native AddOns options,
short-lived loot/profession notifications, and tooltips. Source/fallback
and client behavior unchanged; see `POST_P0474_WORKSTREAMS.md`.

## P0474 — L-037 Forever quest-cycle failure (2026-11-17)

P0473 main `0679b09` source/deploy/capture 0.0.341-dev, session155
incident16018: quest focus76 shown, Next absent; cycle candidate0, attempts16,
reason `cycle-quest-invalid`. Exact P0473 fixture wrongly converted header0
into nil, hiding real client mismatch. P0474 accepts nil/zero header sentinels,
retains invalid/secret fail-open and adds `ADDONS` keybinding category and
read-only list reason/zero count. User runtime PASS still REQUIRED; no changes
to quest watch/claim, compass source or existing UI ownership. See P0474 evidence.

## P0473 — Focused quest cycle (2026-11-17)

Verified P0472 main `79bfc5a`; user reports default Chat SHOW PASS scoped. Add native focus Next chevron and user-assignable keybinding, guarded log enumeration/secret rejection, native supertrack write only on explicit action; retains all other owners, no saved watch mutation. Runtime UNVERIFIED; see P0473 evidence.

## P0472 — Chat default SHOW (2026-11-17)

P0471 `d35bb85` verified; Quiet Mode session initializes manualOpen=true.
Phase N Chat AUTO/SHOW remains reversible; other owners unchanged.
User-reported aura appearance good; P0472 client UNVERIFIED.
See `docs/memory/evidence/P0472_CHAT_DEFAULT_SHOW.md`.

## P0471 — Identified native faction crest (2026-11-17)

P0470 `68a9ad3` verified. L-049 #15393 remaining Alliance crest; user
fstack identifies target contextual.PvpBackgroundIcon. Add exact tenth
decorative region to existing capture/suppress/restore, preserve four child
systems and all native interactions. 0.0.339-dev, client UNVERIFIED.
See `docs/memory/evidence/P0471_TARGET_FACTION_CREST.md`.

## P0470 — Screen-target decoration opt-out and neutral eligibility (2026-11-17)

P0469 main `11458a0` verified. L-049 reopened for screen PvP/auras;
L-011 selected yellow enemy refusal confirmed in #14907. Gate only owned
screen decorations; preserve stock Auras/cast/input and world art/50-50.
Known attackable/nonfriend selected neutrals no longer need combat proof.
0.0.338-dev candidate, WoW UNVERIFIED; see P0470 evidence.

## P0469 — Panel chat access (2026-11-16)

Verified P0468 main `24790ed`; add N-tab Chat SHOW/AUTO session override
through Quiet Mode/controller only. Default/context policy, outbound chat,
native saved configuration and all other owners preserved. Candidate
0.0.337-dev; static/source tests separate from WoW UNVERIFIED.
See `docs/memory/evidence/P0469_PANEL_CHAT_ACCESS.md`.

## P0468 — Four-column compatible aura coverage (2026-11-16)

P0467 main `d14a25a`, source0.0.335-dev. L-051 OPEN; user requests
all Logres-compatible helpful/harmful auras in four-column wrapped
rows. Candidate0.0.336-dev, bounded/secret-safe, native fail-open;
accepted world HP, aura art,50/50 and immersive names unchanged.
In-client behavior UNVERIFIED; see P0468 evidence.

## P0467 — Chat procedure audit and discussion handoff (2026-11-16)

Verified P0466 main `d1b1cdd`; source0.0.335-dev unchanged. User reports
"works just as I wanted": defaults/names PASS scoped, L-049/L-050
RESOLVED-SCOPE; full combat/restoration variants unverified. Tooling-only:
cheap memory/parity preflight, deterministic tracked-only Chat bundle and
discussion-first prompt. Real329-check JSON author/apply roundtrip PASS;
new330-check candidate/package audit required. No WoW redeploy.
Evidence: `docs/memory/evidence/P0467_CHAT_WORKFLOW_AUDIT.md`.

L-051 player buff cap4/scan6/filter confirmed; discussion next, no runtime fix.

## P0466 — Immersive names and saved world defaults (2026-11-16)

Verified P0465 main `c0ed39a`; user aura/HP appearance PASS scoped, keep it.
Session138 #14065 0.0.334-dev; new request: World Enemy ON by default,
screen enemy OFF, ambient names/titles hidden, selected names and current
combat Logres plates retained. Saved preference and reversible supported
client CVar policy; defaults honor explicit choices. No nameplate drawing,
aura or 50/50 changes. L-049/L-050 OPEN; P0466 client UNVERIFIED.
Evidence: `docs/memory/evidence/P0466_IMMERSIVE_NAME_DEFAULTS.md`.

## P0465 — Shared Logres world aura styling (2026-11-16)

Verified P0464 main `048eaed`, session137 #13986 0.0.333-dev.
User accepts positioning, rejects aura styling (L-028 OPEN). Latest image
is post-combat without active enemy; do not claim it proves the icon defect.
24 binds/releases,0 refusals; source used stock cooldown sweep and tinted
border, contrary to approved Sheet04. Share Logres passive frame/inset with
StatusAuras; native text duration/stacks replace cooldown widget. Accepted
HP,50/50,positions and ownership transaction unchanged. Client UNVERIFIED.
Evidence: `docs/memory/evidence/P0465_WORLD_AURA_STYLE.md`.

## P0464 — Per-unit native world aura renderer (2026-11-16)

Verified P0463 main `9ec4fd4`, runtime 0.0.332-dev session 135 #13829.
User confirms selected Logres HP and secondary 50% size/opacity PASS scoped.
Aura FAIL: 0 layout claims, 4 refusals, `native-aura-point-capture-refused`.
Replace live native-list positioning with OOC-prepared, per-owner styled
native AuraContainers bound to ordinary nameplate tokens after parent Show.
Native engine owns icons/duration/stacks; opaque local-shown handoff restores stock
before owner withdrawal/reuse. Refusal preserves HP and stock auras; pending
restore retains/quarantines replacement. HP/identity/activation/tracker policy
unchanged. L-028 OPEN; P0464 static/source checks required, client UNVERIFIED.
Evidence: `docs/memory/evidence/P0464_PER_UNIT_NATIVE_WORLD_AURAS.md`.

## P0463 — Aura layout and activation/tracker repair (2026-11-16)

Verified P0462 main `b849955`, source/deploy/capture 0.0.331-dev;
session 134 #13743/#13745/#13748. Native plates persist while ON pending;
selected returns later, secondary 0 attachments. #13745 shows the native
ObjectiveTracker, not an NPC QuestFrame. P0463 adds gated reversible native
aura-list +/-25 placement, observed-token replay/prebuilt combat resume,
pending OFF cancellation, OOC secure tracker gate and unprotected refold.
Unsafe/unavailable capabilities still fail open/defer. P0460 HP/identity retained;
L-011 PARTIAL, L-028/L-048 OPEN. Client visual acceptance UNVERIFIED.

## P0462 — Pending World Enemy activation and aura visual blocker (2026-11-16)

Main P0461 `56861f5`, Forever 0.0.330-dev session 133 #13659
**aura visual FAIL** (native buff/debuff icons overlap accepted P0460
name/HP), #13661 OFF native restored PASS scoped, #13663 ON in combat
`enable-requires-ooc` with no recovery. Source: native plate aura lists
retained, addon world aura lanes inactive; 40 index skips/0 ordinary
rows do not prove any addon icon. P0462 **draft** adds requested/
pending/active distinction, single event-driven out-of-combat retry,
OFF cancel and deferred safe native restoration; does not alter accepted
selected 100%, secondary 50% appearance/removal identity. No verified
replacement aura layout; leave stock aura information available,
L-028 OPEN. Full author suite/rollback and Forever tests UNVERIFIED.
See `docs/memory/evidence/P0462_WORLD_ENEMY_PENDING_AND_AURA_BLOCKER.md`.

## P0461 — Native nameplate aura ownership reconciliation (2026-11-16)

Verified P0460 main `edf37197`/tree `fe8063ed`. Forever session 132
#13580 0.0.329-dev user scoped visual PASS for selected/secondary HP:
3 selected attachments/restores, 4 secondary, 17 stable updates and
no native ownership/restore errors. Auras remain OPEN L-028: 40
restricted index reads, ordinary harmful/helpful 0/0. An initialized
addon AuraContainer is **not** proof of visible icons. P0450 hid
stock nameplate buff/debuff lists on initialization alone; P0449 world
native icons earlier PASS scoped, P0450 overlapping screen copy FAIL.
P0461 preserves Blizzard-owned nameplate aura lists for all safely
claimed enemies, disables competing world aura lanes, and only hides
an addon-owned screen target aura copy when the native nameplate list
references are ordinary and structurally present. Never touch secure
aura unit binding, protected list alpha, icon children or secret data.
Selected 100%/secondary 50% HP unchanged; native casts/click retained.
Visual/taint/OFF/duplication runtime acceptance **UNVERIFIED**.
P0454/P0455/P0458/P0459 failures retained; L-011 PARTIAL, L-028 OPEN.

## P0460 — Selected nameplate removal identity repair (2026-11-16)

GitHub P0459 `0cbc8cc`/tree `64af7ead`; Forever #13499 0.0.328-dev
VISUAL FAIL after brief success, selected 4/4 and secondary 3/3
native restores, no restore errors; selected removal attribution was
`unknown-attached-unit`. Source target-query owner had nil token so
unrelated nameplate REMOVE could hide selected. P0460 records bounded
ordinary ADD epochs in HUD, derives selected token only from fresh
ordinary role, ignores unrelated removals, restores on matching/unsafe/
unknown/reuse/OFF. P0459 50% secondary threat-independent skin and
selected 100% drawing retained. Actual-source mock, 323 static and
transactional release gates; **WoW UNVERIFIED**. L-011/L-028 OPEN.

## P0459 — Enemy plate styling independent of aggro (2026-11-16)

P0458 `6739cf2`/tree `fa02a20` verified. Forever session 128 #13250
0.0.327-dev VISUAL FAIL: selected Mangy Wolf Logres, Forest Spider
Blizzard. Secondary 1 attachment/1 native restore, 0 active;
basic threat nonprimary 6 vs eligible 1. P0458 ties *visual* owner
to threat 2/3, exposing stock art on 0/1. P0459 follows the
ElvUI-style separation: every safely observed attackable hostile/neutral
nonselected plate gets 50/50 Logres name/HP; threat remains read-only,
never a hide/restore command. Secondary skins survive combat end;
level decorations join safe native claim. Selected 100% untouched;
native cast/auras/click still own their controls. Off/removal/unsafe/
promotion restores; restricted anchor, refusal, 40-slot overflow remain
stock fallbacks, so absolute visual absence NOT proven or promised.
P0454/P0455 FAIL retained; L-011 still OPEN; P0459 WoW UNVERIFIED.

## P0458 — Multi-secondary aggro ownership, capability-gated (2026-11-15)

Verified P0457 main `ff860151`/tree `ddfca65` (0.0.326-dev).
Selected enemy 100% already visually accepted; P0454/P0455 failed
secondary flicker, P0456 suspended it, and P0457 did not repair it.
Source directly showed single-secondary refusal and eligible→missing→eligible
teardown. P0458 adds a 40-slot OOC-created 50%/50% secondary pool;
read-only ordinary basic threat status 2/3 with same-event role, hostile,
combat and player-targeting proof authorizes each owner. On steady owner
updates only name/HP changes; one missing/secret threat observation is
inconclusive and can be held for at most three safe same-identity events.
Ordinary 0/1, unsafe anchor/capability, removal, promotion, end combat,
OFF or unknown removal restores native. Ordinary GUID and ADD generation
mitigate token reuse; no-GUID/no-epoch cannot claim, pool overflow remains
native. Refused alpha restoration quarantines the slot for retry. Selected
path, auras/casts/click owners are unchanged. P0458 Forever UNVERIFIED;
L-011 PARTIAL / L-028 OPEN. See P0458 evidence and tests.

## P0457 — Preserve selected owner on non-transition refresh (2026-11-15)

P0456 main `267bb947` verified, 0.0.325-dev: Forever #12710/#12712/
#12792 report 0 secondary Logres attachments, selected world bar visible;
#12792 4 attachments/3 detaches, 7 target changes and 2 removals.
These are event counts, not proof of flicker. Source refresh reclaims
native name/HP and reapplies screen aura alpha on every successful
non-transition refresh; P0457 retains the current addon-owned claim
on ordinary revalidated updates. A distinct current-target plate addition
may reanchor only after native restore; explicit target switch/removal,
loss of eligibility, combat uncertainty and OFF still fail open. No native
frame identity/secret inspection, polling, or secondary 50% rearming.
L-011 PARTIAL, L-028 OPEN, P0457 Forever acceptance UNVERIFIED;
P0454/P0455 visual failures remain recorded. See P0457 evidence.

## P0456 — Suspend unaccepted secondary visual ownership (2026-11-12)

Verified P0455 main `9317229`/tree `364684e`; Forever `0.0.324-dev`
#12628/#12630 still visually janky. Secondary 1→2 attachments, 0→2
detaches, 6→22 unrelated updates ignored; selected 4→8 attaches,
3→8 detaches; 0 restore failures. Both P0454/P0455 VISUAL FAIL.
P0456 disables automatic secondary 50/50 takeover when World Enemy ON
without changing selected 100%, basic threat probe, native auras/casts/
clicks or restoration. Do not claim secondary PASS. Reinvestigate
same-unit continuity and repeated selected refresh ownership before
any new secondary alpha mutation. See P0456 evidence; L-011 PARTIAL.

## P0455 — Secondary nameplate unrelated-event flicker correction (2026-11-12)

Verified P0454 main `1424fd7`/tree `302f0a6`. Forever session 119,
0.0.323-dev, incidents #12547/#12549 show 5→9 secondary attachments,
4→9 detaches, 4→9 native restores, zero recorded restoration/failure
errors, with user-reported Blizzard↔Logres flicker. #12549 final reason
`secondary-event-token-unknown`. Source P0454 hid the owned secondary
for unrelated non-nameplate threat UPDATE tokens, despite no evidence
about the attached nameplate. P0455 ignores only these unrelated
updates and counts them; NAME_PLATE_UNIT_REMOVED stays conservative,
while same-unit status 0/1/missing/secret, target changes, combat exit,
OFF and immersion OFF still restore native name/health. Record last
actual detach reason for next capture. Preserve selected enemy at 100%,
secondary 50% scale/opacity, native aura/cast/click, transparent backing,
opaque alpha restore tokens. No polling or secret branching. **P0454
flicker is a runtime VISUAL FAIL**, not a PASS; P0455 Forever test
UNVERIFIED. L-011 PARTIAL, L-028 OPEN. See P0455 evidence.

## P0454 — Opt-in single secondary basic-aggro world trial (2026-11-11)

P0453 pushed `7050f9c`/tree `5fc10c8`. Forever #12307 (0.0.322-dev)
confirms 18 ordinary basic threat statuses (11 at 2/3, 7 at 0/1),
18 secret detailed outputs, 10 missing basic/detailed pairs, no query
failures, and 8 same-event basic-primary eligible observations.
Those are event samples, not eight individual enemies. The paired
P0451 qualified count remains zero because detailed is secret.
P0454 preserves historical paired counters, returns independent basic
eligible/nonprimary/unqualified/unknown decision, and implements one
explicit World Enemy ON developer-only OOC-precreated secondary at
50% scale and 50% opacity. Same-event hostile/attackable/in-combat/
targeting-player/safe-nameplate gates apply. Unknown/nonprimary/removal,
selection switch, combat exit, OFF and immersion OFF hide the owned
frame and restore captured ordinary unprotected native name/health
alphas; retry restoration after combat when refused. No polling,
nameplate enumeration, retained token in probe or secret comparisons.
Stock native auras/casts/clicks remain untouched. This is not
production multi-enemy replacement and not visual/runtime PASS.
Selected P0450 geometry, screen aura handoff and 100% HP untouched;
L-011 PARTIAL, L-028 OPEN. See P0454 evidence.

## P0453 — Basic/detailed secondary threat source isolation (2026-11-11)

P0452 `e96506e` source audit: P0451 #12124 (0.0.321-dev) 14 threat
samples, 12 secret, 2 missing and 0 qualified; combined deferral cannot
attribute secrecy to basic status versus detailed tanking. P0453 read-only
same-event source categories and an additional threat-situation event,
with Report Bug provenance. Selected health/native auras, 100% geometry,
transparent background, +/-25px aura lanes, native restoration, and
secondary 50% disabled unchanged. Client capability still UNVERIFIED;
L-011 PARTIAL/L-028 OPEN. See P0453 evidence.

## P0451 — Same-event secondary aggro qualification (2026-11-11)

P0450 selected aura ownership is visually PASS scoped (#12040/#12042/#12044);
its World Enemy OFF / combat-taint/cast/click acceptance is not complete.
Session 113 secondary anchor and targeting-player counters do not establish
aggro. P0451 adds an ordinary threat-state and independent detailed tanking
cross-check on the *same nameplate event*, without retaining unit tokens,
frames, GUIDs or restricted data. Positive event counts are not unique enemies.
No 50% secondary frame is activated. See P0451 evidence; Forever qualification
remains pending.

## P0450 — World/native/screen target aura ownership handoff (2026-11-11)

P0449 world aura icons visually PASS (Forever 0.0.319-dev #11961), but
native Blizzard overhead and addon-owned screen target auras duplicate.
P0450 tries reversible alpha transfer on ordinary unprotected native buff/
debuff list regions only when world native replacement is ready, plus
addon-owned screen native aura handoff after world Show. Stock fallback on
refusal, restore on OFF/target change. Preserve P0447 health/transparent
backing, +/-25px icons, click/cast/CC and secondary aggro gate. L-011
PARTIAL/L-028 OPEN; Forever test required. See P0450 evidence.

## P0449 — Restricted aura world-lane delegation (2026-11-11)

P0448 (`0.0.318-dev`) Forever session 111, Report Bug #11882: selected
world health/native decoration still functioning, but buffs and debuffs
remain absent. Source attach scan=1, secret-index skips=40, ordinary
harmful/helpful rows=0/0, owned renderer attempts=5, displayed=0/0;
world attachment failures=0. Forty skips are index probes, NOT a count
of actual auras. P0448 runtime aura FAIL; this is source restriction,
not proof of renderer geometry failure.

P0449 creates two addon-owned Blizzard AuraContainer children of the
precreated world enemy frame, using HARMFUL and HELPFUL groups anchored
-25px and +25px. Blizzard's native engine receives `target` and owns all
aura data/updates; Lua does not inspect restricted icon or aura values.
Construction and enablement require out-of-combat capability; refusal
retains ordinary Logres lanes and native target-aura fallback. World
health bar, 100% name/HP opacity, fully transparent backing, P0447
native decoration restoration, native clicks/casts, target changes and
secondary aggro gate remain untouched. Native engine READY is not
proof of icons visible. L-011 PARTIAL / L-028 OPEN pending Forever proof.
See `docs/memory/evidence/P0449_NATIVE_WORLD_AURA_CONTAINER.md`.

## P0448 — Event-time selected aura source and owned-lane proof (2026-11-11)

Ledger first: docs/memory/investigations/ISSUE_LEDGER.md.

Verified P0447 `dca2b0a`, user visually accepts target health and reports
missing world auras. L-011 PARTIAL and L-028 OPEN. Session 110 has 3 attaches,
2 restores, zero recorded owner failures; target live positive reads/events
absent in the captured report, which ended target-absent. P0448 refreshes
ordinary target auras on attachment and exposes source vs render counters;
protects native aura/cast/click, alpha restore, black-matte rejection and
+/-25px geometry. Runtime aura icon PASS remains UNVERIFIED. See
`docs/memory/evidence/P0448_WORLD_AURA_ATTACH_REFRESH.md`.

## P0447 — Combat-hostility and native decorative owner trial (2026-11-11)

Verified pushed P0446 `4ad16a6`, deployed version 0.0.316-dev.
User reports attackable-hostile test failed; observed status `not-hostile`,
no visual correction. P0447 distinguishes hostiles from engaged neutral
attackable nonfriends and tries isolated native name/health/level alpha
transfer only on unprotected ordinary regions. Exact original alpha tokens
are restored on removal/switch/OFF/failure. No parent, cast, aura, click,
CVar, polling, backing, secondary aggro change. If native ownership cannot
be proved, keep stock visuals/screen target and no overlapping world copy.
WoW taint, click safety, visual and restore still require Forever PASS.
L-011 PARTIAL / P0446 runtime FAIL; P0443 matte remains rejected.
See `docs/memory/evidence/P0447_HOSTILITY_AND_NATIVE_DECOR_TRIAL.md`.

## P0446 — World enemy screen fallback handoff (2026-11-11)

P0446 candidate (main P0445 `53d74f9`): P0444 Forever #11645
user confirms black backing removed; one world attach/zero failures, native
name/HP still duplicates. P0446 removes only the redundant simultaneous
Logres screen-space name/HP when live world attach succeeds, restoring it
on detach/failure. The draft was narrowed to preserve the child cast cue. No Blizzard mutation or native-click/cast suppression;
secondary aggro still gated. Report Bug adds handoff/refresh/visible state.
See `docs/memory/evidence/P0446_WORLD_SCREEN_FALLBACK_HANDOFF.md`.

## P0444 — Restore transparent world enemy display (2026-11-11)

Verified P0443 `main` `2bc9afc` (`0.0.314-dev`) introduced an opaque
208x44 backing; Forever user reports BLACK RECTANGLE while native plate
remains visible: L-011 VISUAL FAIL. P0444 removes the backing and its gate;
restores transparent 100% selected hostile health/name with existing
buff/debuff lanes. Native Blizzard visual duplication remains OPEN;
interaction, screen-space fallback, and 50% aggro gating remain unchanged.
See `docs/memory/evidence/P0444_TRANSPARENT_ENEMY_ROLLBACK.md`.

P0445 docs-only owner review on verified `2281af2`: current code attaches an
addon-owned mouse-disabled frame at the native plate CENTER, but does not
own Blizzard name/HP/level visuals. The black P0443 matte is rejected;
a native-alpha/child hide has no Forever click/taint/restore proof and
is not authorized by D-042. Preserve P0444 Forever transparency and
native interaction verification before any separately gated owner transfer.
See `docs/memory/evidence/P0445_NAMEPLATE_NATIVE_OWNER_INVESTIGATION.md`.

## P0443 — Owned name/health backing for live enemy overlap (2026-11-11)

Verified P0442 main `32da2ec` (`0.0.313-dev`). Forever session 106
incidents #11479/#11481/#11483/#11485 show two real combat attaches,
two detaches and zero recorded attachment failures. Visual FAIL: native
name/health/border/level remain overlaid by Logres in the same region;
unknown-attached-unit removal safely hides; normal fallback remains.
P0443 adds an opt-in, noninteractive opaque OWNED backing limited to the
name/health region of the existing combat frame, precreated OOC and hidden
with the owned frame. It neither mutates nor reads Blizzard children,
click surfaces, or CVars. Exact visual occlusion and native cast/interaction
preservation require Forever runtime proof; secondary 50% remains gated.
See `docs/memory/evidence/P0443_WORLD_ENEMY_OWNED_BACKING.md`.

## P0442 — Combat world enemy co-location and lifecycle cleanup (2026-11-11)

Verified P0441 main `a300d229` attached the addon-owned 100% hostile target
frame once during combat in Forever session 105 / #11396–11400, failures=0.
Screenshots expose separate Blizzard and Logres overhead bars. P0442 moves
only the owned frame into the native nameplate anchor region (no native child,
click-region or CVar mutation); centers may require client refinement.
It also hides the owned frame before target switches/removal and avoids stale
reacquisition on removed events; identity-unknown removal fails open. Report
Bug and H status retain owned detach/removal evidence. Native presentation
and screen-space fallback remain usable; production suppression and 50%
secondary aggro remain unproven. See
`docs/memory/evidence/P0442_WORLD_ENEMY_COMBAT_INTEGRATION.md`.

## P0441 — Opt-in event-driven world enemy target (2026-11-10)

P0440 main `bec4038` verified; Forever session 102 incident 11161 established
12 target, 17 secondary and 29 combat accessible-anchor observations,
4 hostile combat player-targeting events, zero secret/failures. These are
repeated observations, not unique-unit counts or attachment/aggro proof.
P0441 implements a separate opt-in World Enemy ON/OFF/Status trial under
Report Bug > H using the approved 100% target display and real cached aura
lanes (+/-25px). The owned unprotected, precreated UIParent frame tries a
protected-safe event-time relative anchor with pcall. It never changes a
Blizzard nameplate, click region, CVar, or native target; the regular Logres
screen-space and Blizzard fallback remain usable. Unavailable/refused combat
mutations are recorded and fail open. No secondary 50% production renderer:
confirmed per-unit threat/aggro still lacks a valid contract. Forever trial
and cleanup behavior UNVERIFIED. D-042/L-011 remain gated. See
`docs/memory/evidence/P0441_WORLD_ENEMY_LIVE_TRIAL.md`.

## P0441 — Opt-in event-driven world enemy target (2026-11-10)

P0440 main `bec4038` verified; Forever session 102 incident 11161 established
12 target, 17 secondary and 29 combat accessible-anchor observations,
4 hostile combat player-targeting events, zero secret/failures. These are
repeated observations, not unique-unit counts or attachment/aggro proof.
P0441 implements a separate opt-in World Enemy ON/OFF/Status trial under
Report Bug > H using the approved 100% target display and real cached aura
lanes (+/-25px). The owned unprotected, precreated UIParent frame tries a
protected-safe event-time relative anchor with pcall. It never changes a
Blizzard nameplate, click region, CVar, or native target; the regular Logres
screen-space and Blizzard fallback remain usable. Unavailable/refused combat
mutations are recorded and fail open. No secondary 50% production renderer:
confirmed per-unit threat/aggro still lacks a valid contract. Forever trial
and cleanup behavior UNVERIFIED. D-042/L-011 remain gated. See
`docs/memory/evidence/P0441_WORLD_ENEMY_LIVE_TRIAL.md`.

## P0441 — Opt-in event-driven world enemy target (2026-11-10)

P0440 main `bec4038` verified; Forever session 102 incident 11161 established
12 target, 17 secondary and 29 combat accessible-anchor observations,
4 hostile combat player-targeting events, zero secret/failures. These are
repeated observations, not unique-unit counts or attachment/aggro proof.
P0441 implements a separate opt-in World Enemy ON/OFF/Status trial under
Report Bug > H using the approved 100% target display and real cached aura
lanes (+/-25px). The owned unprotected, precreated UIParent frame tries a
protected-safe event-time relative anchor with pcall. It never changes a
Blizzard nameplate, click region, CVar, or native target; the regular Logres
screen-space and Blizzard fallback remain usable. Unavailable/refused combat
mutations are recorded and fail open. No secondary 50% production renderer:
confirmed per-unit threat/aggro still lacks a valid contract. Forever trial
and cleanup behavior UNVERIFIED. D-042/L-011 remain gated. See
`docs/memory/evidence/P0441_WORLD_ENEMY_LIVE_TRIAL.md`.

## P0440 — Event-time nameplate lifecycle and secondary targeting probe (2026-11-10)

Verified P0439 main `572c55826f86c2183b94497bb52cea5ee547474a`,
tree `9b8f13883aa33b7929a104f24175c44cac4e7718`.
P0439 Forever #11003/#11082 deferred with `no-accessible-nameplate`
outside combat; selected Young Wolf was neutral/attackable and no attach
occurred. P0432 independently observed an accessible combat target anchor.
P0440 adds read-only event-token nameplate lifecycle capture, separate target
and secondary anchor evidence, and strictly gated hostile in-combat
player-targeting evidence. Status is visible from Report Bug > H > Nameplate
Lifecycle and retained in Report Bug `snapshot.nameplateLifecycle`.
No Blizzard CVar, native frame/control mutation, polling, attachment in
combat, fallback suppression, or production 50% aggro rendering. A player-
targeting unit is NOT certified threat/aggro until Forever validates that
independent capability. L-011 remains DEFERRED; L-047 panel proof scoped.
See `docs/memory/evidence/P0440_NAMEPLATE_LIFECYCLE_PROBE.md`.

## P0439 — Developer-panel world trial controls (2026-11-10)

Verified P0438 main `4fc6e8257e5597f4a91dbf88a44415eb1edd916f`.
User could not operate the P0438 slash-only trial from gameplay chat.
Phase H now exposes World Trial ON/OFF/Status in its first paged view;
output is rendered/saved by the existing DevPanel, with Report Bug still
capturing the same scalar trial result. Existing 122 registered actions stay
untouched. Trial default OFF, proof gate, secure combat hide, target fallback,
100/50 preview and auras unchanged. Client behavior remains UNVERIFIED.
L-047 OPEN until panel input/output is confirmed in Forever; L-011 DEFERRED.
See `docs/memory/evidence/P0439_WORLD_TRIAL_PANEL.md`.

## P0438 — Guarded live world-target attachment trial (2026-11-10)

Verified P0437 main `5437e810869459a472c7576c064d511060412037`,
tree `aa418e69b55d8238b14702f8ed03930d2f3387c5`. P0437 screenshot
accepts the no-gold-underlines 100/50 visual preview and V8 aura lanes.
P0438 adds developer-only `/logres worldtrial on|off`: primary hostile selected
unit is displayed with real native-forwarded name/percent and ordinary safe
StatusAuras lanes only when an OOC hidden addon-owned anchor test passes and
nameplate forbidden state is ordinary false. Secure combat state driver hides
the owned trial during lockdown without in-combat SetPoint/Hide. No Blizzard
frame changes, no polling or CVar forcing, no native or Logres fallback
suppression, and NO production relocation. The saved screen-space preference
remains default OFF. Report Bug records scalar trial state. D-042/L-011 safe
runtime attachment still UNPROVEN until Forever; secondary anchors and
confirmed per-unit aggro remain separately DEFERRED. See
`docs/memory/evidence/P0438_WORLD_TARGET_TRIAL.md`.

## P0437 — Enemy HP underline removal (2026-11-10)

P0436 main `2982b30745828267f54a3ecaf3ba06800bc72f10` verified. Forever
screenshot accepts the enemy preview's 100/50 size/opacity, aligned combat
row, inherited V8 aura spacing, and absence of a false low-HP vignette.
User requests removing the thin gold rule below HP bars. P0437 removes only
that decorative accent on the owned synthetic fixtures and existing Logres
target fallback, retaining cast cues, health percentage, 25px aura offsets,
settings OFF, and native fail-open interaction. L-046 OPEN until scoped
Forever visual retest. No world nameplate attachment or confirmed live aggro;
D-042/L-011 still DEFERRED. See `docs/memory/evidence/P0437_ENEMY_HP_UNDERLINE.md`.

## P0436 — Enemy preview health separation and aligned aggro slot (2026-11-10)

P0435 main `9df287e50925d41989e2d62dad0f7f51ca1e428c` verified. User
screenshot visually accepts shared 100/50 enemy graphics and aura spacing,
but HUD Preview ON also forces 30% health tunnel vision, and scaled aggro
fixture shifts above the combat row. P0436 keeps health-preview actions
separate from HUD Preview and uses a full-scale combat-row slot around the
50% aggro fixture; shared 25px V8 aura offsets remain relative to each
unit. Settings default OFF confirmed by screenshot; shorten clipped hint.
No protected attachment, nameplate preference change, live aggro promotion,
or screen fallback suppression (D-042/L-011). Forever repair UNVERIFIED.
See `docs/memory/evidence/P0436_ENEMY_PREVIEW_LAYOUT_REPAIR.md`.

## P0435 — Shared enemy unit preview and saved preference (2026-11-10)

P0434 main `d3ca9cce3ae404949c692ea7f1e1e23dda2d54e4` verified.
Shared Logres name/percentage primitives with independent V8-spaced target
helpful/harmful fixture lanes: OOC selected 100%; combat selected 100% and
explicit synthetic confirmed-aggro example 50% size and alpha. Production
world attachment, secondary threat routing and protected action stay DEFERRED
under D-042/L-011. Saved screen-space enemy preference defaults OFF on new and
existing schema-3 saves; usable native/Logres fallback remains regardless of
preference until positive attachment proof. P0427 compass historical invariants
unchanged. See `docs/memory/evidence/P0435_ENEMY_DISPLAY_PREVIEW.md`.

## P0427 — Focused compass identity / role / yards (2026-11-09)

Verified P0426 main `32451c20b2a76bc6b689459251900c5e04b1fd6c`
(docs-only NPC visual acceptance and compass intake). Change only the
addon-owned focus-label string to `<Name> [role] - <N> yd` for ordinary
source identity and compatible world-yard distance. Keep role flags rather
than asserting a live service; unknown distance stays explicit, absent names
are not synthesized. Same glyph bearing, quest eligibility, optional provider,
source priorities, secret guards, and native fallback. L-043 remains OPEN
pending WoW Forever validation. P0428 L-030 / L-044 is separate. See
`docs/memory/evidence/P0427_COMPASS_IDENTITY_LABELS.md`.

## P0426 — P0425 visual acceptance and compass source intake (2026-11-09)

Verified P0425 main `5af8d14b496f4d96cedc3e09fc3f4dc51a2d64b5`.
User screenshots accept merchant Buyback alignment and seven-row compact
trainer visually; native merchant/trainer transactions, repair and fallback
remain UNVERIFIED (L-003 PARTIAL, L-033 OPEN). The user requests
`<NPC name> [role] - <yards> yd` focus labels instead of `Possible repair`;
L-043 OPEN. They also report real quest givers absent from compass markers:
L-030 PARTIAL, source-cause UNKNOWN. QuestieDB provider freshness is L-044
OPEN, independent of L-017 packaging constraints. Official stable v1.0.13
Forever released 2026-11-08, installed version UNKNOWN; docs were stale at
v1.0.6. P0426 updates evidence, dependency instructions and the P0427/P0428
investigation plan only. No runtime code or V8 geometry change, no WoW deploy.
See `docs/memory/evidence/P0426_NPC_VISUAL_AND_COMPASS_INTAKE.md`.

## P0425 — Merchant buyback alignment and compact trainer (2026-11-09)

P0424 pushed main `80b46f49dd71feb3a499b1885499b82ce744a2dd`.
The user's Forever `0.0.301-dev` session 84 screenshots/diagnostics show that
P0424 compact merchant shell is generally approved but the native buyback-item
button crosses the lower rule and the Merchant/Buyback tab group sits too low.
The trainer still uses 896×712, as P0424 deliberately excluded it. P0425
raises both tabs, capture/reanchors the native buyback-item root reversibly
within the existing OOC fail-open plan, and compacts the owned seven-row trainer
to 820×660. The five-bar HUD V8, native transaction ownership, trainer
purchase flow, and fallbacks remain unchanged. Runtime P0425 UNVERIFIED.
See `docs/memory/evidence/P0425_NPC_COMPACT_ALIGNMENT.md`.

## P0424 — Compact merchant within shared modular NPC panel (2026-11-09)

Verified P0423 main `f283202db47ddee9e9c3c2d7ba2c95e5d6e68d00`.
The user accepts V8 HUD visual placement as complete. Their live merchant
screenshot shows unnecessary outer and footer whitespace. The P0393 merchant
borrows the trainer's 896×712 panel although the trainer's seven-row catalogue
needs that full size. P0424 adds a 800×625 merchant-specific geometry profile
inside the shared panel config, preserving the common PanelSurface styling,
native vendor controls, original trainer geometry and fail-open restoration.
This is a layout candidate: **WoW Forever runtime UNVERIFIED**. The approved
V8 HUD, native PET STOCK, secure action routing and unrelated quest issues
remain unchanged. See `docs/memory/evidence/P0424_COMPACT_MERCHANT_PROFILE.md`.

## P0423 — Restore pet action bar; retain party-status shift (2026-11-09)

Pinned main P0422 `b8428a36fd091a7b70ed413afdd3434e082f1767`.
P0422 incorrectly interpreted the user's 1% rightward request as applying to
both the pet-action bar and pet/party status frame. User screenshot and follow-up
correct this: pet actions must return to P0421 X=9%; the allied pet/party status
frame remains at X=24%, 1% right of P0421. V8 supersedes V7 for runtime
placement, but V7 and P0422 remain preserved as observed negative evidence.
Only the owned `classPet` semantic anchor changes; five action-bar slots,
bindings, contextual alpha, pet driver/suppression, native access and OOC
fallback do not change. WoW Forever acceptance remains PENDING. See
`docs/memory/evidence/P0423_PET_PARTY_FRAME_CORRECTION.md`.

## P0422 — Final V7 pet/party spacing refinement (2026-11-09)

P0421 verified remote main `ac373444999aabc8309b212e746f213de9fb6384`. The
user reports the V6 whole-screen layout now looks effectively complete and asks
for one final runtime adjustment: shift the party/allies region and pet-actions
cluster 1% to the right to create slightly more spacing from the pet bar.
P0422 records V7 as the new runtime-position authority for only those two
centers. No action bar role/grid changes, bindings, key ownership, widget
resizing, Blizzard ownership, pet driver logic, or H.2 overlay behavior change.
WoW Forever runtime validation is PENDING; L-008 broader pet-edge coverage and
L-009 live editing both remain unchanged. See
`docs/memory/evidence/P0422_V7_FINAL_SPACING_REFINEMENT.md`.

## P0420 — H.2 semantic anchor and intrinsic-frame projection (2026-11-09)

Pinned main P0419 `c1e23fc264e413aaf00522e65c265454be1d1d01`.
User's 0.0.296-dev screenshot shows P0419 bar/pet action outlines now align,
but most other H.2 blue design envelopes still differ greatly from measured
intrinsic frame footprints. The screenshot shows that compass, Quest Dialogue,
Active Quest, group and resource/status frames largely share intended anchor
points; width/height mismatch alone does not justify changing live geometry.

P0420 retains the approved V5 authoring rectangles and gameplay anchors,
changes the H.2 blue rectangle for each remaining addon-owned region to the
**expected footprint at its approved semantic anchor** using secret-checked
intrinsic frame dimensions, and reports independent position offsets and design
size differences. Gold remains independent observed geometry. Missing/unsafe
measurements fail open to the original design envelope and are labeled `design`.
No runtime frame position, secure bar, keybind, pet driver, Blizzard ownership,
or UI polling changes. WoW validation PENDING; L-008 pet scope unchanged and
L-009 live editing still DEFERRED.
See `docs/memory/evidence/P0420_H2_INTRINSIC_ANCHOR_PROJECTION.md`.

## P0419 — H.2 action footprint calibration (2026-11-09)

P0418 verified GitHub main `e4fcc318c859cad7e6e31ec6a282eef71ed667f5`. User's 19-region overlay screenshot and Forever `0.0.295-dev` session show broadly approved placement, but blue/gold footprint-size mismatch for the five action clusters and Logres pet action grid. Pet native frame/bar remain absent and Logres pet buttons work: narrow regression PASS scoped, broader L-008 fallback/combat/Edit Mode remains OPEN. P0419 updates only developer H.2 action-overlay sizes, using addon-owned role/grid/style constants and UIParent viewport. It does **not** reposition runtime controls, touch secure actions, alter Blizzard fallback, or overwrite the approved V5 authoring map. WoW P0419 visual validation pending. See `docs/memory/evidence/P0419_H2_ACTION_FOOTPRINT_CALIBRATION.md`.

## P0418 — Approved whole-screen map translation (2026-11-09)

P0417 verified remote main `bc91448bcb3632e493c5c2d9b28dd57baff744c6`.
User now reports the Blizzard pet frame/bar regression seems fixed and uploads
`LOGRES_SCREEN_MAP_APPROVED.json` as the accepted whole-screen authority.
P0418 keeps P0417's pet readiness correction and P0416's five secure action
clusters, but translates the approved center-based viewport map into addon-owned
anchors for the five bars, quest/context/dialogue surfaces, player/target aura
lanes, allies, pet actions, passive status and Report Bug. The H.2 panel/overlay
now represent the full approved set instead of the original 13-rectangle sheet.
WoW runtime remains UNVERIFIED until the user applies and tests; L-008 stays
OPEN for broader pet-edge validation and L-009 stays DEFERRED for live editing.
See `docs/memory/evidence/P0418_APPROVED_SCREEN_MAP_TRANSLATION.md`.

## P0417 — Pet suppression readiness gate points at removed dock (2026-11-09)

P0416 verified remote main `d11b76ab786f3b08151c426e52502a3415fb4877`.
Uploaded Forever `0.0.293-dev` loadCount 92, session 73 incident 8609 and
four panel actions show pet probe armed/visible, eight occupied slots,
`petInteraction=true`, but P0209's stock visibility driver unarmed because
`native.buttons.pet` no longer exists after P0409 removed HUD dock controls.
`NativeSurfaceReplacement:Toggle("pet")` and the N-tab stock handler remain.
P0417 changes that readiness check only. No protected driver, action, slot,
keybinding or Blizzard frame mutation changes. Client behavior UNVERIFIED;
L-008 OPEN. Separate full-screen H.2 map is next for P0416 minor offsets.
See `docs/memory/evidence/P0417_PET_STOCK_GATE_REPAIR.md`.

## P0416 — Approved five-bar authored geometry (2026-11-09)

Main P0415 `43efc89` verified as exact pinned baseline. User approved
Bar 1 Primary 3x4 center 13/75; Bar 2 Secondary 2x6 5/75;
Bar 3 Utility 6x2 90/85; Bar 4 Secondary 6x2 10/95;
Bar 5 Utility 6x2 90/95 (scale 1). This candidate maps roles/grids/centers
through `Integration/Layout.lua` and existing secure clusters, preserves native
stock and binding/slot ownership, and protects out-of-combat anchor moves with
viewport bounds plus legacy fallback. Historic P0195/D-045 remain the
whole-screen precedent; D-032 limits generalized editing. L-009 remains
DEFERRED for live bar-content/profile editing, and L-008 recurrent native pet
frame remains OPEN / separate. FULL STATIC and WoW client results are
UNVERIFIED until tests run; see `docs/memory/evidence/P0416_FIVE_BAR_AUTHORED_LAYOUT.md`.

## P0415 — Replace registrar collage with existing Quest/NPC option pipeline (2026-11-09)

Pushed P0414 main `ae151e6` installed Forever 0.0.291; session 70 incident 8350 showed the native parchment/name still inside the stretched service canvas. This is VISUAL FAIL under L-042, not a successful UI integration. P0413 and P0414 created a second surface instead of the existing QuestDialogue/OptionSession/OptionList path. User explicitly rejected that design. P0415 removes the live native-geometry skin and routes registrar service labels through the accepted NPC option view with source revalidation, existing service lifecycle and specifically authorized reversible whole-root parking. Blizzard keeps the original purchase and registration scripts. Native purchase/edit/cost form remains stock as safe fallback; full form replacement is still unverified. No transaction is tested or asserted. WSL static checks and Forever behavior remain UNVERIFIED pending test. See `docs/memory/evidence/P0415_REGISTRAR_OPTION_ADAPTER.md`.

## P0414 — Repair guild registrar visual composition after Forever incident 8259 (2026-11-09)

Verified pushed P0413 `478752d`; Forever 0.0.290 session69 guild screen showed a Logres shell with duplicate native name, bright parchment/scroll and unreadable black choices (L-042 **OPEN / VISUAL FAIL**). P0414 guards and restores native label colors, named decorative elements and original button placement; no guild transactions touched. Full checker/client PASS not yet established. Evidence: `docs/memory/evidence/P0414_REGISTRAR_VISUAL_REPAIR.md`.

## P0413 — Guild registrar native-backed Logres presentation (2026-11-09)

Verified P0412 main 2032904; P0411 R0/R1 REFUSED, no runtime install. P0413 integrates source-gated GuildRegistrarFrame into existing merchant/trainer panel surface and the shared P preview cycle. Blizzard owns all charter actions and confirmations; unsupported Forever layouts remain stock. L-042 OPEN and WoW UNVERIFIED. See docs/memory/evidence/P0413_GUILD_REGISTRAR.md.

## P0412 — Accept exact Chat fragments and prevent stale author checks (2026-11-09)

Verified P0410 main 7f702f6. P0411 review rejected two exact edits for missing trailing LF. The format-only R1 exposed a pinned version and three stale check assumptions. P0412 accepts exact line-start fragments, keeps final LF and baseline guards, and fixes the stale issue and merchant checker boundaries. See docs/memory/evidence/P0412_CHAT_AUTHOR_PREFLIGHT.md.

## P0410 — Verify exact Chat package staging (2026-11-08)

Verified P0409 main 9c9ec52. User reports the HUD relocation and Report Bug styling worked on R1. R0 missed two historical contracts. R1 passed locally, but the first commit omitted those two checker files and a follow-up added them. P0410 lists direct checker references during review and verifies the exact staged package before commit. See docs/memory/evidence/P0410_CHAT_STAGING_AUDIT.md.

## P0409 — Move HUD native controls into /logres panel (2026-11-08)

Verified P0408 main `9a2df3b`. Ordinary Chat candidate replaces the nine native HUD buttons with panel N controls, preserves direct stock/fallback handlers and one-click styled Report Bug, and updates static contracts. WSL exact-candidate checks and Forever runtime remain UNVERIFIED. See `docs/memory/evidence/P0409_HUD_CONTROL_PANEL.md`.

## P0408 — Prevent stale Chat patch checks and enforce runtime opt-in (2026-11-08)

Verified P0406 main e093bed. P0407 failed before writes because P0381 required a P0406 roadmap heading. P0408 derives the active heading from CURRENT, retains the historical checks, adds a full local check command and requires explicit opt-in for runtime edits. Innkeeper work remains investigation-only. See docs/memory/evidence/P0408_CHAT_PREFLIGHT.md.

## P0406 — Logres checkout context and one-command Chat changes (2026-11-08)

Verified P0405 main 4aa464d. The original Chat handoff did not produce a usable diff. The user runs ordinary Chat and asked Work to build deterministic infrastructure. P0406 adds a scoped checkout receipt and a one-command WSL runner for one structured change from Chat. NPC work stays parked. See docs/memory/evidence/P0406_CHAT_CHANGE_RUNNER.md.

## P0405 — Deterministic Chat-to-ZIP builder (2026-11-08)

Verified P0404 main fab3259. Forever flight window layout PASS from user screenshot. Paid travel and P0403 late quest handoff remain unverified. Pause NPC expansion and use the existing merchant/catalogue or gossip/quest framework when it resumes. P0405 adds a guarded WSL builder for a reviewed Chat diff. See docs/memory/evidence/P0405_CHAT_TO_ZIP.md.

## P0404 — Centered flight master with native pins (2026-11-08)

Verified P0403 main 50ba114. Forever incident 7173 identifies 18 direct TaxiFrame pins beside the route map and close control. P0404 centers the shared service shell, moves only recognized map inputs with reversible state, and makes the guarded sidebar work with both observed and source-described pin parents. The P0401 readable layout is the fallback. L-004 and P0403 client quest validation remain OPEN. See docs/memory/evidence/P0404_CENTERED_FLIGHT_MASTER.md.

## P0403 — Late acceptance during quest progress and rewards (2026-11-08)

Verified P0402 main e8be49d7. Forever session 60 confirms late acceptance of quest 35 dismissed owned completion for 62, and acceptance of 61 dismissed owned progress for 107 (incident 7173). P0403 retains a different already-owned quest stage for the matching pending acceptance. L-001 remains OPEN pending Forever validation. Flight input inventory captured. See docs/memory/evidence/P0403_QUEST_STAGE_HANDOFF.md.

## P0402 — Flight child input inventory (2026-11-08)

Verified P0401 main bcb7353. Forever incident 6641 confirms the readable flight map and Ironforge 50c route recovered; the upper-left placement persists. The retired P0400 host refused 20 direct children against its cap of eight. P0402 records a bounded read-only child input inventory without changing the layout. See docs/memory/evidence/P0402_FLIGHT_CHILD_INVENTORY.md.

## P0401 — Flight route recovery and capture diagnosis (2026-11-08)

Verified P0400 main fc6c352. Forever session 58 incident 6551 confirmed capture refusal and oversized stock fallback. P0401 restores the earlier readable map and route list with a read-only diagnostic of the failed hosting checks. Centering remains open. See docs/memory/evidence/P0401_FLIGHT_RECOVERY.md.

## P0400 — Independent centered flight host (2026-11-08)

Verified P0399 main 706e7c1. The screenshot shows the reachable Ironforge route and 50c fare, but the flight window remains clipped at the upper left. P0400 removes the ineffective root reposition hook and places the native map and input in a centered Logres host, with reversible stock presentation and input. Forever unverified. See docs/memory/evidence/P0400_FLIGHT_HOST.md.

## P0399 — Centered flight window and selectable routes (2026-11-08)

Verified P0398 main bc560a5. User screenshot confirms improved scale and readable sidebar but an upper-left panel clips the header. P0399 preserves the Logres center anchor and adds a paginated list of reachable destinations with live fares and explicit native pin dispatch. Both map and list can choose travel. Forever P0399 UNVERIFIED. See docs/memory/evidence/P0399_FLIGHT_ROUTE_LIST.md.

## P0398 — Flight window scale and label layering (2026-11-08)

Verified P0397 main 8d9588a. The user screenshot shows the live Logres taxi panel enlarged beyond the viewport and dim sidebar text. P0398 uses UIParent scale for the supported taxi layout, verifies the effective scale, restores the original stock scale, and places labels above native backing. WoW retest pending. See docs/memory/evidence/P0398_FLIGHT_SCALE.md.

## P0397 — Logres flight-master window (2026-11-08)

Verified P0396 main 9597955. Forever session 52 records a merchant visit; user reports successful purchase and pager use. P0397 embeds the Classic taxi map and its original fare and destination controls in the shared Logres NPC window. Supported journeys use the map inside Logres. Stock fallback remains for unsupported cases. Flight runtime UNVERIFIED. See docs/memory/evidence/P0397_FLIGHT_WINDOW.md.

## P0396 — Shared Logres merchant page chevrons (2026-11-08)

Verified P0395 main fabc155. User confirms one label per merchant tab and asks for the existing Logres pager visual. P0396 shares the quest page chevron with live merchant and inert merchant preview, keeping native page inputs and availability. Shift-click quantity styling is deferred at the user's lower priority. Forever P0396 UNVERIFIED. See docs/memory/evidence/P0396_MERCHANT_PAGE_CHEVRONS.md.

## P0395 — Single-label merchant tabs (2026-11-08)

Verified P0394 main cc25d7d. Forever session 50 incident 5829 shows duplicate Merchant and Buyback labels while Goodbye and tab styling are active. User reports a successful sale and buyback. P0395 keeps one native localized label per live tab and draws the Logres selection accent behind it. Client retest pending. See docs/memory/evidence/P0395_MERCHANT_TAB_LABELS.md.

## P0394 — Merchant Goodbye and control styling (2026-11-08)

Verified P0393 main eb94093. The Forever screenshot shows trainer placement, live vendor rows and the native quantity picker with 2 entered. User accepted the basic concept and called out the stock X where trainer menus say Goodbye. P0394 matches the trainer Goodbye appearance on the native close button, styles supported merchant tabs and groups the pager. Final client appearance and transaction parity remain UNVERIFIED. See docs/memory/evidence/P0394_MERCHANT_GOODBYE.md.

## P0393 — Trainer-style merchant with native controls (2026-11-08)

Verified P0392 main e431643. The user rejected the offset catalogue preview and asked for the trainer layout and full merchant functions, including quantity purchases. P0393 uses the trainer frame geometry, surface and palette with the original Blizzard vendor controls in the window. Live layout is gated with stock fallback. Forever visuals and transactions UNVERIFIED. NPC flash remains deferred. Evidence in docs/memory/evidence/P0393_TRAINER_STYLE_MERCHANT.md.

## P0392 — Merchant catalogue preview and live trial (2026-11-08)

P0392 implements the first merchant browse surface for L-003 with one renderer for the P preview and explicitly requested live trials. Blizzard owns the vendor controls. Forever session 46 confirms a scoped P0391 profession purchase and catalogue refresh. NPC window flash remains OPEN and deferred by user direction. Merchant client trial pending, then flight master L-004. Evidence in docs/memory/evidence/P0392_MERCHANT_CATALOGUE.md.

## P0391 — Forever trainer receipt and player debuff placement (2026-11-07)

Verified P0390 main 6e14959. Session 45 confirms Cooking learned through Logres, followed by an unwanted stock trainer handoff. Both Bonus XP icons persisted. P0391 refreshes the owned trainer on TRAINER_UPDATE and selects one stock player harmful renderer with guarded placement. Evidence in docs/memory/evidence/P0391_FOREVER_SESSION_45.md. Candidate client UNVERIFIED.

## P0390 — Forever session 44 repairs (2026-11-07)

P0388 main verified. P0389 applied locally. Session 44 confirmed a two-quest greeting, Continue and quest 54 turn-in, but the user still saw stock quest flashes. Apprentice Tailoring costs 10c with 17c available, and Train stopped at an unconfirmed selection. Boosted Rest duplicates across the tracker and player harmful lane. P0390 repairs the trainer selection and confirmation path, quest transition timing, duplicate aura routing and one-click capture. Client validation is pending. Evidence: docs/memory/evidence/P0390_FOREVER_SESSION_44.md

## P0389 — Forever session 41 regression repair (2026-11-07)

P0388 main verified at 4b03024 and installed by the user. Session 41 is P0387. Late acceptance dismissed a parked Logres greeting twice; protect newer greeting and synchronous offer stages. Preserve native turn-in and trainer confirmation. Fix completion copy, binary objective status, insufficient-funds trainer controls and Report Bug overlap. L-001/L-002/L-027/L-033/L-041 OPEN, L-005 PARTIAL; candidate WoW UNVERIFIED. Evidence: docs/memory/evidence/P0389_SESSION_41_REGRESSIONS.md

## P0388 — scoped objective info notification gate (2026-11-07)

P0387 `2ad6f3a` verified main; 0.0.271-dev session40 screenshot incident Milly's Harvest 7/8 and Objective Complete 8/8 confirms yellow duplicate native information text alongside Logres pulse. First-party Forever `Blizzard_UIErrorsFrame/Mainline/UIErrorsFrame.lua` uses `UI_INFO_MESSAGE` and `ShouldDisplayMessageType`; native `ERR_QUEST_ADD_*` formats have client-version IDs. L-027 remains OPEN. P0388 candidate gates only known quest objective message types, exact currently displayed Logres objective rows and active quest identity, and logs addon-owned provenance in Report Bug without hiding UIErrorsFrame or removing quest/action/other system errors. Unsupported types/secret/unavailable source and user Immersion OFF fail open. A single scoped message-policy wrapper is installed only out of combat and removed on module disable when safe. Runtime ownership and usefulness remain UNVERIFIED; L-002 native quest selection/claim flash remains separate and OPEN. Evidence: `docs/memory/evidence/P0388_OBJECTIVE_INFO_GATE.md`.

## P0387 — late-accept event ownership over next quest (2026-11-07)

Verified P0386 `68232a43` on main. Forever 0.0.270-dev session36 sequence 3625–3639: Logres quest3903 accepted, QUEST_FINISHED, new quest6 rendered by Logres, then late QUEST_ACCEPTED unconditionally dismisses quest6 and restores stock; screenshot3639 Blizzard-only. P0387 preserves new owned detail and suppression only when ordinary accepted questID matches previous Logres Accept, differs from current detail, and current Logres offer is active. Secret/unavailable mismatch preserves stock fallback; native quest selection and reward claim unchanged. L-001 OPEN pending second-quest retest, L-002 popup OPEN. Evidence `docs/memory/evidence/P0387_LATE_ACCEPTED_QUEST_HANDOFF.md`; WoW P0387 UNVERIFIED.

## P0386 — guarded live QuestFrame multi-quest greeting (2026-11-07)

P0385 pushed `6722e282` and Forever session34 incident 3384 captured `QUEST_GREETING`, 2 available/0 active, ordinary names and text; Blizzard Deputy Willem list visible, Logres absent. This closes the event-source UNKNOWN, NOT L-001. P0386 candidate creates selectable Logres QuestFrame greeting via existing OptionSession/OptionList, validates the full ordinary list and native selectors, moves only an unprotected native QuestFrame offscreen after complete replacement exists, restores opaque anchor tokens before user-selected `SelectAvailableQuest`/`SelectActiveQuest`, on Goodbye, native hide and lifecycle dismissal; failures return visible Blizzard stock. No direct accept/claim, no polling, no secret inspection or native mouse-only hide. Separate L-002 flash remains OPEN: latest user test did not invoke a reward claim, and P0251 restore-before-claim remains unchanged. WoW client UNVERIFIED; never close L-001 without a live multi-quest choice test.

## P0385 — quest-greeting event and completion handoff provenance (2026-11-07)

P0384 verified pushed `c1c77e2`, 254 STATIC, client 0.0.268-dev: quest21 hover geometry aligned in incident 3196; L-005 PARTIAL. User reports transient native Blizzard QuestFrame during turn-ins (L-002 OPEN) and no Logres panel for two-quest NPC greeting after quest18 turn-in (L-001 OPEN). The native reward handler path intentionally calls `Restore("claim-invoked")` before `_G.QuestRewardCompleteButton_OnClick`; historical P0251/P0377 contracts require this ordering. Quest-only and mixed gossip presenter listens to `GOSSIP_SHOW` but not `QUEST_GREETING`; multiple-quest QuestFrame greeting is distinct. P0385 adds bounded, read-only `QUEST_GREETING` ordinary-count/title/text capability audit and records addon-owned pre-claim restore request. Report Bug retains last greeting audit; no quest choices invented, native frame parked, alpha mutated, protected/secret frame inspected, automated screenshots, polling, or native transaction changes. The existing Blizzard quest choice is functional fallback. Client probe: interact with a multi-quest NPC, attempt a normal supported Logres turn-in if available, then export diagnostics; no timing-sensitive screenshot necessary. Full static suite gate and runtime UNVERIFIED; next work is separate guarded QuestFrame greeting replacement and an explicit, reviewed native visual-handoff design. L-002/L-001 remain OPEN. See `docs/memory/evidence/P0385_QUEST_GREETING_PROVENANCE.md`.

## P0384 — live quest-action geometry provenance (2026-11-06)

P0383 pushed `cc783a0`: P0383 client 0.0.267-dev confirms quest 18 native click dispatch and `QUEST_TURNED_IN`, but user reports lower-than-visible hit region and Blizzard two-quest greeting after completion. `SCREEN_MAP_V4` maps HUD only; `ServiceElementIndex` maps service candidates, not quest action. P0384 captures bounded addon-owned button/label/cursor coordinates on Enter/Down into Report Bug for targeted L-005 repair, without native inspection, action routing or suppression changes. L-001/L-002 post-claim native fallback OPEN. 0.0.268-dev, checker #254; client UNVERIFIED. See `docs/memory/evidence/P0384_COMPLETION_GEOMETRY_PROVENANCE.md`.

## P0383 — isolated Logres completion input surface (2026-11-06)

Verified remote P0382 `79fb963` baseline (252/252 STATIC, WoW version 0.0.266-dev). User runtime: **L-002 scoped PASS**, Logres Continue advances without visible Blizzard popup; do not close L-002 broadly. **L-005 FAIL**: incident **2797**, session 29, 15:50:40 Eastern, quest 18 Brotherhood of Thieves. The bundled screenshot confirms a selected Militia Dagger and visible Complete Quest. The addon-owned snapshot shows completion applied, action root and button shown/mouse-enabled, frame level 10, Enter/Leave 2/2, Down/Up/dispatch 0/0/0, clickCount=0 and claimCalls=0. Thus the native claim was **never requested**. No evidence of a reward-ordinal or handler rejection. The root cause of lost mouse-down remains **UNCONFIRMED**. P0383 narrowly tests decoupling the **existing single action button** from `LogresQuestDialogue`'s mouse-disabled parent: create its root as an explicitly gated `UIParent` sibling with the same anchor/strata and add a parent-panel OnHide fail-open hide. No native UI mutation, polling, fabricated click or claim bypass; ordinary quest offer, progress, completion, fallback, and immersion OFF must remain usable. Static contracts are not runtime proof. L-005 remains PARTIAL/FAIL pending new screenshot and event-confirmed quest turn-in; see `docs/memory/evidence/P0383_COMPLETION_HIT_SURFACE.md`.

## P0382 — quest handoff, completion input and Eastern report timestamps (2026-11-06)

On verified P0381 `b672104` main, 251/251 PRE/POST STATIC. 0.0.265-dev session 27 reports successful native progress transitions after Logres Continue (including events 2563–2565), yet reports a stock quest-window flash at handoff; the source restores stock alpha before calling the handler. L-002 remains OPEN. Incident 2625 (13:03:22 EST) shows owned completion control, selected reward, button visible/Level 10, root mouse disabled, no Down/Up/dispatch or claim; L-005 remains PARTIAL/FAIL. R4 layering alone was ineffective. P0382 candidate retains captured native progress snapshot through the asynchronous event, with a SINGLE bounded 1.5-second fail-open stock restoration if neither event arrives. Only a proven Logres completion action receives enabled parent mouse interaction and an explicit higher child level; reset ownership on dismissal. No cloned button or native claim bypass. The read-only exporter adds Eastern time labels via America/New_York (EST/EDT) without changing timestamps or screenshot matching; L-040 OPEN pending tool validation. Scope is confined to those issues; no trader, camera, tracker or unsourced native suppression changes. Runtime results not claimed. Exact evidence: `docs/memory/evidence/P0382_QUEST_HANDOFF_AND_EASTERN.md`. Keep all historic checker refusals and P0381 native ownership rules.

## P0381 — Forever progress, completion input and gossip fallback (2026-11-06)

P0380 R4 main `ed11249f` verified. R0 refused at P0241 (77/251); R2 refused at new-checker ordering (217/251, zero writes); R3 refused at new-checker evidence assertion (217/251, zero writes). R4 verifies actual payload requirements before release. R4 explicitly updates the P0379 stock-owned progress checker to recognize a guarded native handoff while retaining the P0241 direct mutation ban. Candidate 0.0.265-dev adds capability-gated Logres Continue with stock restoration before the native progress handler, raises only the existing Complete Quest input surface, and prevents additive gossip duplication when native parking fails. No automatic transaction or widened native suppression. L-002/L-005/L-001 runtime UNVERIFIED; L-025/L-029/L-033/L-034/L-038/L-039 OPEN/PARTIAL (owner or transaction evidence insufficient for safe changes). Static checker #251 is a gate, not WoW acceptance. Source/evidence: `docs/memory/evidence/P0381_INTEGRATED_GAMEPLAY_IMPLEMENTATION.md`.

## P0380 R4 — Assistant-side pre-handoff audit rule (2026-11-06)

P0381 R0 **REFUSED PREWRITE 77/251** at historical P0241: assistant inserted forbidden direct `pcall(CompleteQuest)` and a contradictory new checker; no tracked writes. R3 docs applier also REFUSED before static checks on a brittle Markdown phrase assertion, with no tracked writes. R4 **DOCS ONLY** makes a complete, assistant-executed candidate contract audit mandatory before any future code ZIP. No gameplay fix or WoW PASS; L-002/L-005 remain unresolved. See `docs/memory/PRE_HANDOFF_AUDIT.md` and `docs/memory/evidence/P0380_INTEGRATED_GAMEPLAY_REPAIR.md`.

## P0380 — Three-batch Forever repair checkpoint (2026-11-06)

Remote P0379 `285be528` verified, manifest 249 PRE/POST STATIC; client 0.0.264-dev session 25 confirms L-002 native-only Continue and L-005 Enter/Leave without Down/Up/dispatch/claim. L-039 records tracker-internal collision separately from L-025 map/menu overlap. Batch 1 plan complete; Batch 2 P0380 **DOCS ONLY**, 250 PRE/POST static required; Batch 3 P0381 coordinates quest input/progress, safe NPC ownership and tracker/menu fixes. P0380 R0 PREWRITE REFUSED: unnecessary ActiveQuest.lua blob gate; no tracked writes. P0380 R1 PREWRITE REFUSED 27/250: new checker pinned runtime version; no tracked writes. No runtime code changed, no WoW PASS claimed. Details: `docs/memory/evidence/P0380_INTEGRATED_GAMEPLAY_REPAIR.md` and `docs/memory/roadmap/P0381_INTEGRATED_GAMEPLAY_IMPLEMENTATION_PLAN.md`.

## P0379 R2 — L-005 completion input provenance (2026-11-06)

P0378 main `4ffbe3b` verified; 12 screenshot images in the uploaded ZIP match incidents by inferred mtime, not client-confirmed IDs. Incident 2130 has Blizzard Continue with no Logres Continue; incident 2141 has visible Complete Quest with choice selected but zero controller clicks and claims. L-002 OPEN; L-005 PARTIAL/FAIL. P0379 R0 REFUSED 129/249 PREWRITE at P0292 due CURRENT >=10000 bytes; P0379 R1 REFUSED 191/249 PREWRITE at P0354 due HANDOFF >=8000 bytes; both zero tracked writes. R2 instruments only Logres-owned Enter/Leave/Down/Up/dispatch plus guarded geometry in Report Bug; native reward/Continue ownership unchanged. Compacted CURRENT and HANDOFF original prose archived verbatim in `docs/memory/handoffs/P0379_ACTIVE_MEMORY_COMPACTION_ARCHIVE.md`. Version 0.0.264-dev; 249 PRE/POST STATIC checks required in WSL and WoW UNVERIFIED. See `docs/memory/evidence/P0379_COMPLETION_INPUT_PROVENANCE.md`.

## P0378 — diagnostic image bundle and L-002/L-005 live failures (2026-11-05)

P0377 `c77b3c5` 247 STATIC PASS did not establish WoW completion. User tested `0.0.263-dev`: reward selection worked, Complete Quest did not, Blizzard Continue remained without a Logres action. Incident 1947 (QUEST_PROGRESS) and 1958 (quest 18 choice) requested screenshots, but the uploaded Lua had no image bytes. L-005 PARTIAL/FAIL, L-002 OPEN. P0378 adds read-only Forever SavedVariables + filesystem screenshot bundle export with clearly INFERRED mtime correlation. No native/UI mutation, no claimed client PASS; real screenshot matching UNVERIFIED. See `docs/memory/evidence/P0378_BUG_REPORT_BUNDLE.md`.

## P0377 — modular quest reward choice interaction, static candidate (2026-11-05)

Verified P0376 main `44d9269`; user reports item hover and near-quest compass worked but choice cards did not select and Logres Complete Quest was absent. L-005 PARTIAL/FAIL, L-002 OPEN. Code confirms preview-only RewardVisual click handler, non-choice CompletionControl gate and hidden fallback action in QuestDialogue. P0377 extends only these existing Quest modules: source-backed absolute choice indices; visual-emitted selection without native API calls; controller-owned choice validation + native-stock restoration + explicit handoff to QuestRewardCompleteButton_OnClick; shared Complete Quest button or visible Finish in Blizzard fallback. No new frame, TOC module, global hook, timer, protected source inspection or direct GetQuestReward. Every normal claim remains gated for quest identity, out-of-combat, zero cost, shown+enabled native button, complete reward card coverage and ordinary index. P0377 R0/R1/R2/R3 PREWRITE REFUSED (arity, missing view method, broad timer gate, R3 lost P0375 issue-history marker at 211/247); no tracked source writes. P0377 247 STATIC required; WoW UNVERIFIED, do not close L-005/L-002. Evidence `docs/memory/evidence/P0377_LIVE_REWARD_SELECTION.md`.

## P0376 — reward tooltip and near-quest compass gate (2026-11-05)

Baseline P0375 `5b45be8` static 245; uploaded 0.0.261-dev session9 confirmed quest33 fallback choices-or-unknown then QUEST_TURNED_IN, quest15 own handler then QUEST_TURNED_IN, quest21 accepted; incident IDs 914/918/928/939/969. User reports Blizzard XP plus Enchanting New Recipe Learned! toasts (L-027), Continue native frame (L-002), incomplete reward choice/claim (L-005), reload tracker overlap (L-025), no-tilde yards (L-031), near-quest jitter (L-035), NPC camera repeat rotation (L-036), missing quest-cycle arrows (L-037), and missing item stats/Shift hover (L-038). P0376 read-only item-link tooltip with guarded identity, preview-only choice gate unchanged, 3yd quest marker center with 4yd exit hysteresis, and no-tilde display. Native Continue, XP popups, camera, tracker selection, and reward claims unchanged; all unresolved; source static 246 required and WoW UNVERIFIED. Evidence: `docs/memory/evidence/P0376_REWARD_TOOLTIP_NEAR_COMPASS.md`.

## P0375 — quest UI ownership and turn-in provenance (2026-11-05)

Verified P0374 `c341230` / 244 STATIC. L-002 native Blizzard quest window at claim OPEN, L-005 reward/claim variants PARTIAL, L-034 unsolicited quest GUI OPEN. P0373 incident 764 (session 7) followed login with no quest/gossip journal events; actual visible window owner UNKNOWN, screenshot image not present in the Lua export. Earlier quests 7/91741/92124 recorded Logres completion-owned and native handler invocation but not reward receipt. P0375 introduces addon-owned `QuestDialogue` root OnShow/OnHide events, presentation intent/hide traces, Report Bug root snapshot and optional guarded `QUEST_TURNED_IN` identity observation. No native Blizzard frame inspection, suppression, quest action, polling, hidden click or reward claim changed. Static 245 PRE/POST required; Forever runtime UNVERIFIED; do not close L-002/L-005/L-034. Evidence `docs/memory/evidence/P0375_QUEST_PRESENTATION_PROVENANCE.md`.

## P0373 — trainer fail-open and completion diagnostic (2026-11-05)

P0372 `39f404c` 242/242 STATIC; 0.0.259-dev live incident journal confirms trainer handoffs and quest acceptances, but no trainer purchase guard or completion ownership reason. User reports L-033 Logres profession Train click FAIL, Blizzard quest completion popup L-002/L-005 OPEN FAIL, and screenshot shows recipe learned toasts (distinct L-027). P0372 follow-up: third client session 384 retained events/sequence 385, one dropped, seven screenshot-success incidents; quest 91741 accepted/event-confirmed; trainer and completion cause still not logged. P0373 R0 PREWRITE refused before writes because CURRENT lost P0371 (assistant candidate-memory error). P0373 R1 PREWRITE refused 133/243 at P0296 (train guard token removed); tracked writes none. P0373 0.0.260-dev preserves native fallback: a denied explicit trainer Train click restores native Blizzard controls and records exact guard reason, while completion events record source, view, ownership and fallback reason. Incident snapshots contain addon-owned trainer and completion counters. No new protected action, automatic purchase, timer/polling, blanket popup suppression or source assumption. 243/243 STATIC and live WoW UNVERIFIED; ongoing P0372 testing precedes deployment. Evidence `docs/memory/evidence/P0373_TRAINER_COMPLETION_HANDOFF.md`.

## P0372 — passive incident recorder / screenshot marker (2026-11-04)

P0371 main `d19273d` 241/241 STATIC; four live npcbatch captures expose the manual snapshot gap. P0372 adds bounded automatic addon-owned NPC/quest/state/preference transitions and one explicit Report Bug screenshot marker; no protected/native probing, timer, polling, telemetry upload or hidden clicks. Version 0.0.259-dev / checker #242, Lua94/actions120/previews38/schema3, D-046/047/048 unchanged. WSL 242/242 required; WoW UNVERIFIED. L-001/L-002/L-005 live FAIL, L-019 BLOCKED, full alpha diagnostic coverage remains OPEN. Evidence `docs/memory/evidence/P0372_PASSIVE_JOURNAL_BUG_MARKER.md`.

## P0371 — NPC incident batch for live failure isolation (2026-11-04)

P0370 main `f754f349aa54a3fd5c8d30f5247f07cb7d659c96`, 240/240 STATIC; user reports L-021 no-pet label PASS. P0371 groups eight existing read-only NPC/quest diagnostics into one `/logres npcbatch` saved incident with 110-line output bound. No new source probing, protected actions, gossip toggles, or Blizzard control suppression. Candidate `0.0.258-dev`, 241 static contracts, Lua94/actions120/previews38/schema3/D-048 and camera unchanged. Client P0371 UNVERIFIED; P0321/L-001 gossip and L-002/L-005 quest native UI remain live FAIL. P0369 R0/R1 refusals preserved; L-019 public release BLOCKED. Evidence `docs/memory/evidence/P0371_NPC_DIAGNOSTIC_BATCH.md`.

## P0370 — Pet hotkey plate leak on live Forever (2026-11-04)

P0369 R2 pushed `272fe00c8c488cff100f4c41cd185beec6241d3b` 240/240 STATIC; live screenshot shows L-021 no-pet hotkey labels. Source: independent feedback plates painted unconditionally before pet ready; gate by addon-owned module/armed/pet-bar/occupied state with refresh on state transitions. No secure/native pet state mutation or Blizzard frame suppression. Candidate `0.0.257-dev`, TOC/Bootstrap synchronized; 240 static checkers, Lua94/actions120/previews38/schema3 unchanged. Runtime UNVERIFIED until live `_forever_` deploy and pet/no-pet retest. P0321/L-001 gossip and L-002/L-005 native quest UI remain live FAIL, separate source owners. L-019 BLOCKED; historical negative evidence retained. Canonical evidence `docs/memory/evidence/P0370_PET_HOTKEY_PRESENTATION_GATE.md`.

## P0369 — live Forever exporter and first in-game failures (2026-11-04)

Verified pushed P0368 `a81e86ffa3a2cc093ef37f6af9c5d0c260a03546`, 239/239 STATIC. User's live `_forever_` test reports P0321/L-001 gossip FAIL, Logres quest click exposing native Blizzard UI (L-002/L-005) FAIL, and no-pet hotkeys visible (L-021) FAIL. Exact in-game ownership and secure/taint state UNVERIFIED. Python exporter proved beta-only and failed; the old Oct 23 copied Lua is stale. P0369 repairs external live SavedVariables export only; new checker #240, no addon Lua, native frame or saved-schema change. Require read-only panel diagnostics, `/reload`, new source time before diagnosing each failure. Do not re-run mutating gossip toggle without evidence; preserve stock control access. L-019 public release BLOCKED; L-022/L-027/L-028 OPEN; L-031 DEFERRED. Canonical details: `docs/memory/evidence/P0369_LIVE_DIAGNOSTIC_EXPORT_RECOVERY.md`.

## P0368 — November 4 internal-alpha version and release gate (2026-10-27)

Verified pushed P0367 `1f58cb641af0d04d35cf847d521faece7863a6b4` 238/238 PRE/POST STATIC; WoW UNVERIFIED. Regression matrix pinned obsolete P0343 dev version. P0368 requires actual installed version to match current verified main, TOC and Bootstrap, not a frozen candidate number; preserves P0321 FIRST client restoration gate, A0–A4 readiness and L-019 PUBLIC RELEASE NOT APPROVED. Add checker #239 and migrate P0367 exact #238 ceiling to floor >=238; no Lua/runtime/TOC/version/save/camera changes. L-022/L-027/L-028 OPEN, L-031 deferred; P0364 R0 201/235, P0365 R0 202/236, P0366 R0 27/237 refusals preserved. Nov 4 is contingent testing, NOT a release date. WSL 239/239 PREWRITE and POSTWRITE required; no WoW redeploy. Evidence `docs/memory/evidence/P0368_NOV04_FREEZE_GATE.md`.

## P0367 — P0140 WorldTargetProbe manual diagnostic owner (2026-10-27)

Verified pushed P0366 R1 `02fee2101b1fd6aef0dd4fae60a94d5e822679ec` 237/237 STATIC; R0 PREWRITE 27/237 REFUSED, P0365 R0 202/236 and P0364 R0 201/235 REFUSED retained. WoW UNVERIFIED. Move 73-line manual WorldTargetProbe diagnostic status and ordered detail into preloaded HUD/WorldTargetProbe; Commands wrapper, slash/Phase H and Run All exclusion retained. P0140 historical location assertions migrate without weakening native nameplate includeForbidden=false, secret-first, combat-safe anchor/fallback and no-polling restrictions. P0366 checker inventory #237 ceiling migrates to >=237; new P0367 checker #238, dynamic version parity, Lua94/actions120/previews38, schema3; D-046/D-047/D-048 unchanged. P0321 FIRST contingent client gate; L-022/L-027/L-028 OPEN, L-019 BLOCKED, L-031 deferred. No WoW deployment; WSL requires 238/238 PREWRITE/POSTWRITE STATIC. Evidence `docs/memory/evidence/P0367_WORLD_TARGET_PROBE_DIAGNOSTIC_SEAM.md`.

## P0366 — P0129 QuestInteractionProbe manual diagnostic owner (2026-10-27)

Verified pushed P0365 R1 `79e73cd0f5d8779f5bc5e7e373e18b8880847cd4` 236/236 PRE/POST STATIC; P0365 R0 PREWRITE 202/236 REFUSED; P0364 R0 201/235 REFUSED. WoW UNVERIFIED. Move existing 51-line manual quest interaction capture/status/detailed report unchanged except method declaration from Commands to Quest/InteractionProbe; Commands wrapper, slash/Phase H panel and exclusion from Run All retained. P0129 checker report-only location migrated, secret-first NPC quest sampling/native action prohibitions retained. New P0366 #237 checker verifies exact source owner, scoped wrapper, manual capture once, outputs, routing, native protections, Lua94/actions120/previews38 and schema3. Candidate `0.0.255-dev` with D-046 preview/D-047 frozen camera/D-048 offline selector unchanged. P0321 FIRST client gate; L-022/L-027/L-028 OPEN; L-019 BLOCKED; L-031 deferred. No WoW deployment or client check. 237/237 PREWRITE/POSTWRITE STATIC required; evidence `docs/memory/evidence/P0366_QUEST_INTERACTION_PROBE_DIAGNOSTIC_SEAM.md`.

## P0365 — P0136 AuraStatusProbe manual diagnostic owner (2026-10-27)

Verified pushed P0364 R1 main `c7d23cf671fbe44e6e5ed129c4d9dd1ea4a36cc1`, 235/235 STATIC; R0 PREWRITE 201/235 REFUSED and corrected, WoW UNVERIFIED. Original manual AuraStatusProbe capture/status + detail report moves to preloaded HUD/AuraStatusProbe, Commands wrapper and slash/Phase H retained; runAllChecks deliberately still excludes the contextual manual probe. P0136 checker moves only report location, preserves secret-first/opaque aura/event-payload/native fallback checks. P0364 #235 inventory ceiling becomes floor; new P0365 #236 contract checks output, capture once, routing, non-checkall policy, history, Lua94/actions120/previews38 and schema3. Candidate `0.0.254-dev`, D-046 preview/D-047 frozen camera/D-048 offline selector unchanged. P0321 FIRST contingent client gate; L-022/L-027/L-028 OPEN, L-019 BLOCKED, L-031 deferred; P0354 R0/R1/R2, P0355 R0/R1, P0358 R0, P0361 R0 negative evidence retained. No WoW deployment or client check. 236/236 PREWRITE/POSTWRITE STATIC required; evidence `docs/memory/evidence/P0365_AURA_STATUS_PROBE_DIAGNOSTIC_SEAM.md`.

## P0364 — P0137 helpful-aura diagnostic module ownership (2026-10-27)

Verified pushed P0363 main `921aeb7beae6e9e59df8a2413e3ffeab0576048c`, 234/234 PRE/POST STATIC, `0.0.252-dev`; WoW UNVERIFIED. Move existing read-only player helpful aura PASS/FAIL report to preloaded HUD/PlayerHelpfulAuras and keep Commands wrapper, one existing diagnostic Refresh, Run All/slash/Phase H panel, separate preview and output. P0137 historical checker migrates only report ownership and retains secret-first aura sampling, native fallback and asset checks; P0363 #234 ceiling becomes floor. Candidate `0.0.253-dev`, static checker #235, Lua94, actions120/previews38, schema3 and D-046/D-047/D-048 unchanged. P0321 FIRST contingent client gate; L-022/L-027/L-028 OPEN, L-019 BLOCKED and L-031 deferred. Historical P0354 R0/R1/R2, P0355 R0/R1, P0358 R0 and P0361 R0 handoff failures retained. No WoW deployment or in-client test; WSL 235/235 PREWRITE/POSTWRITE required. Evidence `docs/memory/evidence/P0364_PLAYER_HELPFUL_AURA_DIAGNOSTIC_SEAM.md`.

## P0363 — P0165 quest-offer stock suppression diagnostic seam (2026-10-27)

Verified pushed P0362 main `ea4077d00c71e1b6720a3e9b7286ec108fcb9ad7` (233/233 PREWRITE/POSTWRITE STATIC, `0.0.251-dev`), WoW UNVERIFIED. Move only 72-line quest-offer stock read-only status report to preloaded Quest/OfferStockSuppression, preserving Commands wrapper, exact two outputs, Run All/slash/Phase H panel and native stock fallback. P0165/P0168 checker migrates report-only location while keeping secret-capable alpha restoration and native QuestFrame safeguards; historical P0362 checker #233 ceiling becomes >=233. Candidate `0.0.252-dev`, checker #234, Lua94/actions120/previews38, schema3 and D-046/D-047/D-048 unchanged. P0321 FIRST contingent client gate; L-022/L-027/L-028 OPEN, L-019 BLOCKED, L-031 deferred. Earlier P0354 R0/R1/R2, P0355 R0/R1, P0358 R0 and P0361 R0 handoff failures preserved. No runtime deployment or WoW validation requested. WSL 234/234 PREWRITE/POSTWRITE STATIC required; see `docs/memory/evidence/P0363_QUEST_OFFER_DIAGNOSTIC_SEAM.md`.

## P0362 — stock replacement read-only diagnostic owner (2026-10-27)

Verified pushed P0361 R1 main `c5aa34c12939aaedefaf9a9bf86ad0536ca88936` 232/232 PREWRITE/POSTWRITE STATIC, `0.0.250-dev`; WoW UNVERIFIED. Original Bar 2–5 stockreplacecheck report moves unchanged except declaration to already-loaded Actions/StockReplacement; Commands preserves wrapper, Run All/slash/Phase C panel and five original emissions. Historical stock/P0170 checkers migrate diagnostic-only source assertions; native stock restoration, protected routing and event-based retry preserved. Candidate `0.0.251-dev`, checker #233, 94 Lua/120 actions/38 previews, schema3 and D-046/D-047/D-048 unchanged. P0321 FIRST contingent client safety gate; L-022/L-027/L-028 OPEN, L-019 BLOCKED, L-031 deferred. P0354 R0/R1/R2, P0355 R0/R1, P0358 R0 and P0361 R0 handoff failure evidence retained. No runtime deploy or WoW validation requested. WSL 233/233 PREWRITE/POSTWRITE STATIC checks required; see docs/memory/evidence/P0362_STOCK_DIAGNOSTIC_SEAM.md.

## P0361 — D.2 immersion diagnostic ownership (2026-10-27)

Verified pushed P0360 main `8963fb1d5ffc32d71291292e9e1192e16b68cf3b` 231/231 PREWRITE/POSTWRITE STATIC, `0.0.249-dev`; WoW UNVERIFIED. Original read-only immersioncheck report moves unchanged except declaration to already-loaded Immersion/Controller as RunDevImmersionCheck(emit, boolText); Commands keeps wrapper, Run All, slash and developer-panel route. Historical immersion checker retains its command wrapper, native fallbacks, combat-pending deferral and D.2 contract; P0360 #231 checker ceiling becomes >=231, new #232 contract checks all report output and dispatch. Candidate `0.0.250-dev`: Lua94, actions120/previews38, schema3, D-046 preview/D-047 camera/D-048 offline-only selectors unchanged. No native/protected mutation, secret-value read, new event, polling, or runtime behavior. P0321 FIRST contingent client gate; L-022/L-027/L-028 OPEN, L-019 public release BLOCKED, L-031 deferred. P0354 R0/R1/R2, P0355 R0/R1, P0358 R0 PREWRITE refusals preserved. P0361 R0 handoff incorrectly included contingent in-client deployment instructions; R1 is static-only; no R0 WSL result recorded. See `docs/memory/evidence/P0361_IMMERSION_DIAGNOSTIC_SEAM.md`. WSL 232/232 shadow and POSTWRITE checks are required; WoW UNVERIFIED.

## P0360 — D-026 TargetFrame diagnostic owner (2026-10-27)

Verified pushed P0359 main `6ec4b5ac3db1626c7273b8a2590d4492679b0c0c`: 230/230 PREWRITE/POSTWRITE STATIC, `0.0.248-dev`, WoW UNVERIFIED. Original TargetFrame read-only structural report moves unchanged except declaration to preloaded Immersion/TargetFrameReplacement; Commands retains Run All/slash/panel and exact PASS/FAIL. Target aura/context, target-of-target/focus/boss/party, secure click region, stock fallback and restored native controls stay unchanged. Historical TargetFrame checker relocates status fields and forbidden-field scan to owner, and P0359 static checker #230 exact count becomes floor. Candidate `0.0.249-dev`, #231 STATIC, 94 Lua, 120 actions/38 previews, schema 3; D-046 preview/D-047 camera/D-048 live selector unchanged. P0321 GossipFrame FIRST contingent client safety gate; L-022/L-027/L-028 OPEN, L-019 release BLOCKED. P0354 R0/R1/R2, P0355 R0/R1, P0358 R0 refusal evidence preserved. WoW runtime UNVERIFIED; see docs/memory/evidence/P0360_TARGET_FRAME_DIAGNOSTIC_SEAM.md.

## P0359 — read-only D-026 PlayerFrame diagnostic seam (2026-10-27)

Verified pushed P0358 R1 main `542ee03612bfcec299274dcecba5ed43b1302ad8`, 229/229 PREWRITE/POSTWRITE STATIC and `0.0.247-dev`, WoW UNVERIFIED. Move the command-invoked PlayerFrame structural status PASS/FAIL unchanged apart from declaration into preloaded Immersion/PlayerFrameReplacement, retaining Commands wrapper, Run All, slash, panel and combat-pending semantics. D-026 native suppression, secure interaction and child surfaces remain protected by historical checks; P0358 checker count #229 ceiling migrates to >=229. New checker #230; candidate `0.0.248-dev`, Lua94, 120 actions/38 previews, schema3/D-048/camera unchanged. P0321 FIRST contingent client gate; L-022/L-027/L-028 OPEN, L-019 public release BLOCKED. P0354 R0/R1/R2, P0355 R0/R1 and P0358 R0 negative prewrite evidence preserved; WoW not verified. Evidence `docs/memory/evidence/P0359_PLAYER_FRAME_DIAGNOSTIC_SEAM.md`.

## P0358 — read-only D.3 Quiet Mode diagnostic seam (2026-10-27)

Verified pushed P0357 main `36103d83c22f54a809bfffc1e28ab6fe9af2c12c`: 228/228 PREWRITE/POSTWRITE STATIC, `0.0.246-dev`; WoW UNVERIFIED. Move the existing Quiet Mode PASS/FAIL report intact except declaration into preloaded Immersion/QuietMode; Commands wrapper retains emitter, boolText, Run All, slash and developer panel. D.3 chat suppression/restoration controls and native fallback untouched. Historical P0357 checker #228 ceiling migrates to minimum >=228, old D.3 checker gains owner forwarding assertions; new P0358 checker #229 protects original output, order and native safety. Candidate `0.0.247-dev`, 94 Lua, 120 actions/38 previews, schema3/D-048 selectors, D-047 camera unchanged; no new events, polling, secret-capable reads, or protected mutations. P0321 GossipFrame restoration remains FIRST client safety gate; L-022/L-027/L-028 OPEN, L-019 BLOCKED. P0354 R0/R1/R2, P0355 R0/R1 PREWRITE negative evidence preserved. P0358 R0 misspelled guarded P0357 checker path; refused before tracked writes. Evidence `docs/memory/evidence/P0358_QUIET_DIAGNOSTIC_SEAM.md`.

## P0357 — F.6 objective progress diagnostic ownership (2026-10-27)

Verified pushed P0356 main `56afe0f9c99f522de8d1980994bf4b1dc2f21e1f`, 227/227 STATIC, `0.0.245-dev` and WoW UNVERIFIED. The original read-only `runObjectiveProgressCheck` body moves intact except signature from Commands into preloaded Quest/Progress. The F.6 source-location contract migrates only its diagnostic check; live quest API secret gates and native UI fallbacks remain enforced. P0356 checker #227 exact count becomes a floor; new #228 verifies report ownership, output, Run All/slash/panel and safety. Candidate `0.0.246-dev`; 94 Lua, 120 actions/38 previews, schema3 and D-048 selector absent, D-046 preview-first and D-047 camera frozen. No added runtime event, timer, protected/native mutation or secret probe. P0321 first in-client safety gate; L-022/L-027/L-028 OPEN, L-019 BLOCKED. P0354 R0/R1/R2 and P0355 R0/R1 PREWRITE refusals retained as negative evidence. Evidence `docs/memory/evidence/P0357_OBJECTIVE_PROGRESS_SEAM.md`.

## P0356 — F.3 read-only XP diagnostic ownership seam (2026-10-27)

Verified pushed P0355 R2 main `fac39a1e3960c7d9a238f76543027838647330ed` (226/226 STATIC, `0.0.244-dev`, WoW UNVERIFIED). Existing `runXPCheck` structural report moves byte-for-byte except signature to preloaded `Quest/XP.lua`. Commands keeps wrapper, Run All/slash/panel. F.3 static contract migrates report-only owner check and retains secret-checked live XP sampling, no native XP UI removal. P0355 historical checker #226 count ceiling becomes a floor without weakening other checks. Candidate `0.0.245-dev`, checker #227, 94 Lua, 120 developer actions/38 previews. No new behavior, camera, saved schema, native or protected mutation, secret probes, events or polling. P0321 first client gate; L-022/L-027/L-028 OPEN; L-019 release BLOCKED. Prior P0354 R0/R1/R2 and P0355 R0/R1 PREWRITE refusals preserved in original evidence, not client PASS. Evidence `docs/memory/evidence/P0356_XP_DIAGNOSTIC_SEAM.md`.

## P0355 — read-only P0173 primary action ownership diagnostic seam (2026-10-26)

Verified pushed P0354 R3 main `4254d0a80f2f8ffd98a708836482a093bed06e62` (225/225 PREWRITE/POSTWRITE STATIC, `0.0.243-dev`). Extract only the read-only `runPrimaryOwnershipCheck` body into earlier-loaded `Actions/Primary.lua`; Commands retains its original wrapper, Run All, slash and panel routes. Historical P0173 checker migrates only report ownership expectations, retaining stock root/12-button/unresolved-mode scrutiny and the prohibition on native stock suppression. Candidate `0.0.244-dev`, checker #226, 94 Lua and 120 actions/38 previews; no schema 3, D-048 live selector, native/secure mutation, camera, secret-value comparison or polling. P0354 R0/R1/R2 packaging refusals remain in their exact evidence; P0354 R3 has 225/225 STATIC but WoW UNVERIFIED. P0321 FIRST contingent GossipFrame safety gate; L-022/L-027/L-028 OPEN, L-019 public release BLOCKED. P0355 R0 REFUSED in candidate_files(): rendered handoff lacked exact P0354 R2 token required by its own preflight; zero tracked writes. P0355 R1 corrected handoff provenance but REFUSED 191/226 on the historical P0354 checker: check_memory_health.py was absent from the new handoff. Zero tracked writes. P0355 R2 preserves exact P0354 failure text and preflights the historical assertion. Evidence `docs/memory/evidence/P0355_PRIMARY_OWNERSHIP_SEAM.md`.

## P0354 — read-only HUD diagnostic ownership seam (2026-10-26)

Verified pushed P0353 R1 main `bac01ad18554157265e292fbf0c8982e3c3473d8` (224/224 PREWRITE/POSTWRITE STATIC; `0.0.242-dev`). Move the original HUD structural status PASS/FAIL report into HUD/HUD.lua, preserve original Commands wrapper, slash/Run All, phase-B panel action and output. Source-only checker #225, `0.0.243-dev`, 94 Lua and 120 actions/38 previews; no secret health inspection, native control, camera, schema, D-048 selector or polling. P0354 R0 REFUSED before PREWRITE due to a truncated Bootstrap Git blob guard SHA (39/40 hex); no tracked writes and no static checks run. P0354 R1 then REFUSED at 27/225 check_checker_version_policy.py because the new checker pinned a dev version; no tracked writes. R2 repairs dynamic version parity and runs policy preflight. P0354 R2 refused PREWRITE 55/225 at check_memory_health.py: handoff exceeded 15 KB; zero tracked writes. R3 archives the full P0353 handoff verbatim and limits the current handoff to a bounded, evidence-linked pointer. P0354 R1 corrected the guard; P0353 R0 1/224 historical PREWRITE refusal remains recorded. WoW UNVERIFIED; P0321 first contingent native safety gate. L-022/L-027/L-028 OPEN; L-019 release BLOCKED. Evidence `docs/memory/evidence/P0354_HUD_DIAGNOSTIC_SEAM.md`.

## P0353 — read-only H.2 layout diagnostic ownership seam (2026-10-26)

Verified pushed P0352 main `61f0f49c2cf990168c1415dd2100a0f286627a91`, 223/223 PREWRITE and POSTWRITE STATIC, `0.0.241-dev`; WoW UNVERIFIED. Original 16-role check and geometry/placement report move from Commands to Integration/Layout, preserving command wrapper, output and panel/Run All. Historical P0166 layout, P0192 geometry, P0195 placement and P0172 native source-owner checkers migrate only moved output/role-location checks, retain source safety and native fallbacks. Candidate `0.0.242-dev`, #224 static checker, 94 Lua and 120 actions (38 previews). No camera, Blizzard/protected mutation, schema, D-048 live switch or polling. P0321 first client gate; L-022/L-027/L-028 OPEN, L-019 release BLOCKED. P0353 R0 PREWRITE REFUSED 1/224 at checker 57/224 check_native_access_contract.py; zero tracked writes. R1 moves only the P0172 dock-role ownership check. Evidence `docs/memory/evidence/P0353_LAYOUT_SEAM.md`.

## P0352 — lifecycle diagnostic ownership seam (2026-10-26)

Verified pushed P0351 `e8b71bc59a04f3077925bb24f0d6850a71340841` with 222/222 PREWRITE/POSTWRITE STATIC, `0.0.240-dev`; client UNVERIFIED. Move only effectful lifecyclecheck body into preloaded Core/Modules; retain existing Commands probe registration/counters and wrapper so module startup order, enabled/disabled preference callback behavior, Run All/slash and phase-0 panel routes stay intact. Historical A.4 and P0175 checkers retained. Candidate `0.0.241-dev`, checker #223, 94 Lua, 120 actions/38 previews. No schema/D-048 live selector, native/protected frame, camera, extra events or polling. P0321 first contingent client gate; L-022/L-027/L-028 OPEN; L-019 release BLOCKED. Evidence `docs/memory/evidence/P0352_LIFECYCLE_SEAM.md`.

## P0351 — preference diagnostic ownership seam (2026-10-26)

Verified pushed P0350 `fd2d2676ffb41d509143b398b61b8474ecacf53d` with 221/221 PREWRITE and POSTWRITE STATIC, version `0.0.239-dev`; client UNVERIFIED. Move only existing preferencecheck body into preloaded Core/Preferences; preserve original command wrapper/emit/boolText, no-op and two real preference toggles with restoration, Run All/slash and developer-panel routes. P0175 regression checker remains unchanged. Candidate version `0.0.240-dev`, checker #222, 94 Lua, 120 actions/38 previews. No schema 3 or D-048 live selector, native/protected UI, camera, new event or polling. P0321 first contingent client safety gate; L-022/L-027/L-028 OPEN, L-019 distribution BLOCKED. See `docs/memory/evidence/P0351_PREFERENCE_SEAM.md`.

## P0350 — state/sensor diagnostic seam (2026-10-26)

Verified GitHub main P0349 R1 `4e59c8f2f03daf30b630fb15e3e14d5f38cc8da6`, 220/220 PREWRITE/POSTWRITE STATIC, `0.0.238-dev`, client UNVERIFIED. Extract original statecheck/sensorcheck bodies from Commands into preloaded Core/State; retain wrappers, output, temporary subscriber/no-op refresh behavior, Run All and phase-A panel routes. Matched candidate version `0.0.239-dev`, new checker #221, 94 Lua and 120 actions/38 previews unchanged. No native/secure frame access, camera, polling, preference migration or D-048 live switches. P0321 GossipFrame restore FIRST contingent client gate; L-022/L-027/L-028 OPEN, L-019 distribution BLOCKED; WoW UNVERIFIED. See `docs/memory/evidence/P0350_STATE_SENSOR_SEAM.md`.

## P0349 — native UI ownership report extraction (2026-10-26)

Verified pushed P0348 `4b7481d731d5f90e214b285bc7cce16ec826176f` with 219/219 PREWRITE and POSTWRITE STATIC, version `0.0.237-dev`; WoW UNVERIFIED. Move the unmodified read-only nativeuicheck report body from the 241 KB Commands dispatcher to preloaded Core/UIOwnershipAudit and delegate through its existing wrapper. Original 4 report lines, same Run All/slash/panel routes, same 94 addon Lua and 120 actions/38 P previews; no Blizzard/secure frame read/mutation, extra event, new settings, D-048 switch or camera change. R0 PREWRITE refused 2/220 at unmigrated P0174 native checker assertions (no tracked writes); R1 keeps those native safeguards and moves only the report-owner source reference. Version `0.0.238-dev`, checker #220, source change only, no FPS claim and no client PASS. P0321 gossip restore first contingent client gate; L-022/L-027/L-028 OPEN; L-019 public release BLOCKED. Evidence `docs/memory/evidence/P0349_NATIVE_AUDIT_SEAM.md`.

## P0348 — D-048 surface-level native handoff specification (2026-10-26)

Verified pushed P0347 R1 main `b94beb4706005757497002927d80845d5355037f` (218/218 PREWRITE and POSTWRITE STATIC; version `0.0.237-dev`), WoW UNVERIFIED. P0324 five-domain pure evaluator cannot independently authorize every protected/stock surface within a partially replaced domain. P0348 adds only an OFFLINE 19-surface model for all 32 domain selections, explicit stock-required controls, dual candidate capability/fallback attestations, and restoration-pending behavior; adds static checker #219 and durable memory. No addon/TOC/Camera, panel actions, save migration or Blizzard UI changes; live D-048 selectors do not exist. P0321 first client native-gossip restore gate; L-022/L-027/L-028 OPEN, L-019 distribution BLOCKED. Evidence `docs/memory/architecture/P0348_SURFACE_OWNERSHIP_MATRIX.md`.

## P0347 — bounded State/Preferences subscription lifecycle (2026-10-25)

Verified pushed P0346 `26370095bd092d076868cd3d2e5e6a74f6b845d3`, 217/217 STATIC, version `0.0.236-dev`. P0347 R0 PREWRITE REFUSED 1/218 at the P0346 historical checker because it pinned exactly 217 checkers; no tracked writes occurred. R1 migrates that prior checker to a 217 minimum while retaining its other guards. Source audit found State/Preferences unsubscribers leave inactive handler records in append-only arrays through repeat module enable/disable. P0347 compacts inactive listener entries in original order, deferring structural changes while callbacks dispatch, clearing handlers on unsubscribe, and propagating errors after cleanup; no new events, polling, saved-schema, domain, camera, native or protected-state changes. Version `0.0.237-dev`, checker #218. WoW UNVERIFIED, P0321 GossipFrame stock restoration first when contingent November 4 client returns; L-022/L-027/L-028 OPEN, L-019 distribution BLOCKED. Evidence `docs/memory/evidence/P0347_SUBSCRIPTION_LIFECYCLE.md`.

## P0346 — architecture source-health audit and next ownership gaps (2026-10-25)

Verified pushed GitHub `main` P0345 `626b22038d09e738bd3fa90684e3a95e36905d45`, 216/216 PREWRITE/POSTWRITE STATIC, `0.0.236-dev`; WoW UNVERIFIED. The 94 loaded Lua files match all 94 addon Lua sources; Commands.lua is ~241 KB / 6,581 lines, and its developer panel registers 120 actions (38 P previews). Existing P0323 module inventory and P0324 32-mask D-048 pure policy fixtures are retained; five independent live selectors remain unimplemented. P0346 adds read-only source inventory/negative-regression audit, checker #217, prioritized architecture gap register and memory pointers, with NO addon Lua/TOC/version, native/UI, camera or preference changes. L-022/L-027/L-028 OPEN, L-019 release BLOCKED; contingent November 4 runtime P0321 GossipFrame restoration FIRST. A source audit is not an in-client performance claim. Evidence: `docs/memory/evidence/P0346_ARCHITECTURE_HEALTH_AUDIT.md`.

## P0345 — L-028 cached native activation versus chosen rendering route (2026-10-25)

Verified pushed GitHub main P0344 `e44f66ba0838045ad6d44f1afe3e4afdb4a473ec`, 215/215 static PREWRITE/POSTWRITE, version `0.0.235-dev`, WoW UNVERIFIED. P0342's `nativeActive` reports the **chosen renderer route**, not necessarily the independently maintained Logres-owned native `state.active` during combat-deferred toggles. `StatusAuras:Refresh` now caches the existing SetActive reason and `GetDebugStatus` adds a cached native enabled token; existing Gameplay Snapshot appends one bounded additive line, retaining the P0342 route output. No extra aura API, secret/protected read, Blizzard inspection, native mutation change, action/preview, event, saved setting, camera or polling. Version `0.0.236-dev`, static checker #216. P0321 gossip restoration remains first contingent November 4 client gate. L-028, L-022, L-027 remain OPEN; L-019 public release BLOCKED; no runtime PASS. Evidence: `docs/memory/evidence/P0345_AURA_ACTIVATION_PROVENANCE.md`.

## P0344 — L-027 Forever native popup owner-family audit (2026-10-25)

Verified pushed P0343 R1 GitHub main `ef4d96040fa15c0fc1a49766b1e0efcec6fe1cb1`, version `0.0.235-dev`, 214/214 PREWRITE/POSTWRITE STATIC; all gameplay visual outcomes WoW UNVERIFIED. A targeted first-party Forever Blizzard UI source audit distinguishes (a) *interactive* OFFER/COMPLETE `AutoQuestPopUpBlockTemplate` quest controls, (b) `ObjectiveTrackerRewardsToastTemplate` created directly under `UIParent`, separately from Logres-folded `ObjectiveTrackerFrame`, and (c) a separate WorldQuest alert path. `ObjectiveTrackerTopBannerFrame` remains an unverified retail-derived candidate. No native popup is positively matched to the user's L-027 report, no suppression or native frame inspection is authorized. P0335 one-shot cached status remains the diagnostic; P0321 GossipFrame restoration remains first contingent November 4 client safety test. L-022/L-027/L-028 OPEN; L-019 public release BLOCKED. **P0344 DOCS+TOOLS ONLY**, 215 source static checkers, no addon code or version change. See `docs/memory/evidence/P0344_FOREVER_POPUP_FAMILIES.md`.

## P0343 R1 — L-022 existing Active Quest preview missing-progress coverage (2026-10-25)

Verified pushed P0342 R2 main `be3be5e80cf65cf1bf6d261b84b573f1f1effca2`, manifest 213/213 PREWRITE/POSTWRITE STATIC, WoW UNVERIFIED. P0343 R0 PREWRITE REFUSED 8/214 at fixed developer-panel registry/gallery inventory checkers: an extra P-tab action violated existing 108-action registry contracts. No tracked writes. R1 preserves byte-identical `Logres/Core/Commands.lua`, existing P-tab gallery, slash commands and normal/complete/live modes; append one synthetic missing-number objective to the **existing** `P — Active Quest Preview` normal fixture. That row invokes the existing `Render` fallback line, while measurable and completed rows remain. This is source-only preview isolation, NOT an identified L-022 visual fix. Version `0.0.235-dev` in TOC/Bootstrap parity, checker #214; no native/secure interaction, gameplay quest mutation, camera, saved settings, polling or renderer geometry changes. L-022 screenshot, L-027 `/fstack` frame owner, L-028 live target aura, P0321 first runtime restoration and L-019 license remain OPEN / WoW UNVERIFIED until contingent November 4. See `docs/memory/evidence/P0343_ACTIVE_QUEST_UNKNOWN_PREVIEW.md`.

## P0342 — L-028 target aura renderer route provenance (2026-10-25)

Verified GitHub main P0341 R1 `fb3b2658985e7f6d05f7730a3de6eb7b7dca6ad9` pushed, static manifest 212/212 PREWRITE/POSTWRITE, runtime UNVERIFIED. Source review found P0329's one-shot target aura count reflects **ordinary fallback candidate rows even while a native AuraContainer is active and fallback icons are hidden**. This is not proof of visible target harmful icons and could misdirect L-028 triage. P0342 adds one cached read-only `nativeReady`/`nativeActive`/`ordinaryFallbackShown`/`ordinaryFallbackRows` diagnostic line to existing Gameplay Snapshot, retaining its original output and the existing H Status Aura Check. Source logic, native frames, secure/secret values, target aura selection, layout, camera and saved variables are unchanged; version moves in TOC/Bootstrap parity to `0.0.234-dev`. New static checker #213; no runtime PASS claimed. P0342 R0 was safely REFUSED before writes at 25/213 PREWRITE checks (129–153) because the generated CURRENT exceeded the strict 10000-byte maintenance budget. R1 compacts historical CURRENT pointers below 9800 bytes, but user WSL PREWRITE REFUSED 1/213 at P0338 checker 175 because the new CURRENT omitted the literal L-031; 212/213 other static contracts passed and no tracked writes. R2 restores L-031, adds exact P0338 CURRENT/HANDOFF preflight and records both delivery failures; full checker suite remains required. P0321 gossip restoration remains the first November 4 in-client gate; L-028, L-022 quest screenshot, L-027 `/fstack` popup owner and L-019 licensing remain OPEN. No beta deployment requested now. See `docs/memory/evidence/P0342_TARGET_AURA_ROUTE.md`.

## P0341 R1 — cached generic focused compass marker diagnostics (2026-10-25)

Verified pushed GitHub `main` P0340 `27fb9eb69bae6b844433ed4bbf3170cae2542dc2` (2026-10-25) with 211/211 PREWRITE and POSTWRITE static checks; no WoW runtime PASS. P0338 already caches addon-owned generic marker kind, distance-availability and yards in `Compass:GetDebugStatus`, but Phase E **Compass Check** and Phase 0 **Gameplay Snapshot** only report older quest-focused values. P0341 adds one read-only cached detail line to each established diagnostic route; no additional WoW calls, no gameplay marker layout/source/position changes, no polling, secret readback, native/protected interaction, saved-preference migration or camera change. Correct P0339's historical checker/matrix stale assertion with a specific migration, add #212 static checker, bump version in parity to `0.0.233-dev`. R0 PREWRITE was REFUSED at checker 27/212 `check_checker_version_policy.py` because P0341 checker incorrectly pinned an exact runtime version; no tracked writes. R1 requires dynamic version parity and candidate policy preflight. The earlier handoff incorrectly supplied client deployment commands while beta access is deferred; R1 hands off no in-game test commands. November 4 remains contingent and first requires P0321 GossipFrame restoration; L-022 screenshot, L-027 `/fstack` popup owner and L-019 distribution license remain OPEN. P0330–P0338 in-game claims and P0341 diagnostic actual client behavior remain UNVERIFIED. See `docs/memory/evidence/P0341_FOCUSED_MARKER_DIAGNOSTICS.md`.

## P0340 — internal alpha prefreeze and README reconciliation (2026-10-25)

Verified GitHub `main` P0339 `8a5d3f86c557745de6b2e61bf7a5f0273930c129` pushed with manifest 210/210 PREWRITE/POSTWRITE static checks, WoW UNVERIFIED. Internal source review found `README.md` still inaccurately calling the QuestieDB integration diagnostic-only despite P0230–P0231 historical compass locations and P0337 native-offer eligibility gate. P0340 corrects installation guidance; adds offline read-only `tools/alpha_prefreeze_audit.py` to verify deterministic in-memory internal staged ZIP members and byte parity, CRC, 94 loaded Lua, bundled media, optional QuestieDB exclusion and LibCamera attribution. No runtime Lua, TOC/version, stage tool, saved preferences, camera, native UI or actual WoW deployment changes. Full 211 PREWRITE shadow and POSTWRITE static checks must run in WSL; client installation/P0321/P0330–P0338 remains UNVERIFIED until contingent November 4. L-019 project license is MISSING/public release NOT APPROVED. November 3 static freeze is a *proposed gate*, not a demonstrated WoW PASS or automatic public ZIP. See `docs/memory/evidence/P0340_ALPHA_PREFREEZE_AUDIT.md` and `docs/memory/patches/P0340_ALPHA_PREFREEZE_AUDIT.md`.

## P0339 — P0330–P0338 November 4 gameplay acceptance matrix (2026-10-25)

Verified GitHub `main` P0338 R1 `342cab97a8ad13478495f3247de155b50a5d4a05` pushed, version `0.0.232-dev` and manifest 209/209 PREWRITE and POSTWRITE static checks; P0338 visual and live focused yards remain WoW UNVERIFIED. This **DOCS + TOOLS ONLY** checkpoint prepares per-issue in-game Phase 0/B/C/E/F/H/P actions and precise PASS/FAIL/DEFERRED evidence for P0330–P0338 after the mandatory November 4 P0321 GossipFrame restoration gate. `Compass Check` still prints focused quest, not generic P0338 focus fields; do not invent UI diagnostics. Adds no addon code, version, protected/native control, camera, source query, saved settings or release claim. The client reopening, L-022 screenshot, L-027 `/fstack` popup attribution and L-019 release license all remain DEFERRED/OPEN. See `docs/memory/roadmap/NOV04_GAMEPLAY_REGRESSION_MATRIX.md`, `docs/memory/evidence/P0339_GAMEPLAY_RUNTIME_MATRIX.md` and `docs/memory/patches/P0339_GAMEPLAY_RUNTIME_MATRIX.md`.

## P0338 — L-031 focused compass approximate yards (2026-10-25)

Verified remote `main` P0337 R1 `cfdc07af9b082eca0051610711edf11190824bdd` pushed, version 0.0.231-dev; P0337 manifest reports 208/208 PREWRITE and POSTWRITE static checks, WoW still UNVERIFIED. P0338 source-prepares focused-name label with approximate same-map validated yards using existing candidate distance and separately validated manual waypoint yards, or explicit `distance unavailable`. Shared label renderer uses inert Compass Art Preview (synthetic 125 yd) and live focus. The existing 0.15-second refresh, true-bearing one-baseline placement, nearest focus policy for live POI/quest/service/tracking, priority/declutter, quest depth and user waypoint source remain unchanged. Only a visible manual waypoint that is angularly closer can take focus; never borrow a POI's distance for it. No new source API, polling, native UI mutation, camera or saved prefs. Full candidate PREWRITE/POSTWRITE static suite required; client appearance/accuracy, P0336 and P0337 runtime all UNVERIFIED until November 4. R0 was REFUSED safely by PREWRITE 8/209: seven handoff-history tokens (P0328, P0330, P0332, P0333) were missing from newly compacted handoff across P0329–P0335 contracts, and P0338's checker sought the inert role definition inside UpdateArtworkPreview although the roles are defined in OnInitialize. No tracked writes or client validation; R1 restores P0317–P0338 handoff markers and scopes role assertion to OnInitialize, retaining the real shared text-widget requirement. P0321 native gossip restoration remains first in-client task. L-027 popup source OPEN; L-022 screenshot-gated. See `docs/memory/evidence/P0338_FOCUSED_COMPASS_YARDS.md`.

## P0337 — L-030 native-corroborated QuestieDB offers (2026-10-25)

Verified remote `main` P0336 `d535906` pushed, static manifest 207/207 PREWRITE/POSTWRITE, runtime UNVERIFIED. Source evidence: historical QuestieDB `questStarts` NPCs were admitted to compass regardless of current availability. P0337 retains their underlying optional/read-only provider but permits a compass possible quest giver only if an ordinary native QuestMap `role="poi"` or availableQuestRows `eligible==true` references the same quest ID; uncorroborated rows are suppressed from Logres presentation and counted. Duplicates are claimed only after a usable positioned native row. QuestieDB services, world map/stock quest access, normal objective/vignette, waypoint, collision, focus, secure actions and camera unchanged. Native current-map feed is necessary but does not prove NPC dialogue prerequisites or client correctness; L-030 remains SOURCE-PREPARED / WoW UNVERIFIED until November 4. Full 208 PREWRITE/POSTWRITE static suite required. Next L-031 focused marker approximate yards; L-022 screenshot-gated, L-027 native popup attribution OPEN. Do not fabricate live quest eligibility from QuestieDB history.

**R0 source-package failure (2026-10-25):** User WSL PREWRITE refused **1/208 at checker 174**, P0337's own new contract required `if add(...) then` whereas source intentionally used `if not seenQuest[...] and add(...) then` under the current native-evidence gate. R1 corrects and strengthens that checker without relaxing duplicate/current-offer restrictions. No tracked writes by refused R0. Preserve this negative result; R1 208 PRE/POST and WoW remain UNVERIFIED.

## P0336 — compass L-032 one-baseline glyph declutter (2026-10-25)

Verified GitHub main P0335 `ffdbbca` pushed with 206/206 PRE/POST static checks; L-027 native XP/quest popup source still OPEN. P0336 **PREPARED / runtime UNVERIFIED**: source-proven layout has staggered y lanes and category offsets, causing the reported vertical stack. This patch places quest/local POI/possible service/tracking markers on one exact horizontal bearing tape, shares width-aware across-family collision reservation (also manual waypoint when known), and hides rather than shifts overlapping secondary markers. Count overlaps as addon-owned display decluttering, retain all native source families and stock minimap fallback. Existing art preview now draws all three role symbols on one baseline via shared reservation. Historical P0220/P0222 checkers migrate the exact retired lane formula; new P0336 checker raises total to 207. Static checks are not client proof; validate visually after November 4. L-030 eligibility and L-031 distance remain OPEN.

## P0335 — L-027 native XP/quest pop-up provenance (2026-10-25)

Verified P0334 `1b7b1ff` pushed with 205/205 PRE/POST static checks; PvP badges WoW UNVERIFIED. User-reported stock XP/quest pop-up duplication remains **OPEN**, with exact Blizzard transient frame ownership unproven. P0335 only extends the existing one-shot Gameplay Snapshot to include cached addon-owned `NativeAccess` objective/progress fold/refold diagnostic and QuestXP/QuestObjectiveProgress pulse summaries; no native frame observations, mutation, suppression, new event/hooks, settings, P-tab actions or gameplay flows. The F.3/F.6 historical pulses are additive and cannot authorize hiding stock pop-ups. Static source/checker 206 PRE/POST required; client evidence deferred to November 4, including screenshot and `/fstack` identification when naturally reproducible. This checkpoint is preparation for a later capability-gated fix, **not L-027 resolved**. Next L-032 compass overlap/source-proof work and L-030/L-031. See `docs/memory/evidence/P0335_NATIVE_POPUP_PROVENANCE.md`.

## P0334 — source-guarded player/target PvP badges (2026-10-25)

Verified pushed P0333 `68c0955` contains ordinary pet hotkeys and independent active outline with 204 PRE/POST static checks, runtime UNVERIFIED. P0334 PREPARED addresses L-023 with two inert PvP labels adjacent to player resource and target name, using independently secret-classified ordinary `UnitIsPVP` source and a single preview/live renderer via `/logres pvppreview on|off` and P — Previews tab. Only native ordinary boolean true shows the indicator; unknown/secret hides addon badge without removing stock controls. Event-driven `PLAYER_FLAGS_CHANGED`/`UNIT_FACTION`/`UNIT_FLAGS`/target/world refresh; no polling, secure native mutation, camera, health/aura arithmetic, new saves or D-048 ownership change. Source checker is #205; WSL PREWRITE/POSTWRITE and WoW runtime remain **UNVERIFIED** until performed. D-046 requires visual preview acceptance before live behavior is considered accepted. Next targeted L-027 native pop-up source review or L-030–L-032 compass, L-022 screenshot-gated visual artifact. See `docs/memory/evidence/P0334_PVP_BADGES.md`.

**R0 artifact failure / R1 repair:** The first ZIP was stopped safely at PREWRITE checker 91/205 (`check_p0256_preview_hub_contract.py`) because new PvP P-tab buttons were omitted from the reviewed-gallery set; no tracked files were changed. R1 explicitly migrates only this static registry set (retains P0256's 35 and P0310's additional trainer state; expands to 38 with exactly two new PvP fixtures). P0334 source remains runtime UNVERIFIED; full 205-checker WSL verification is still required.

P0334 R0 PREWRITE refused at P0256 91/205; R1 PREWRITE refused at P0271 104/205 (`exact registry 108/34`). R2 guards the same 36 legacy P previews plus exactly two newly reviewed PvP previews across P0256/P0271/P0272/P0273/P0274/P0276/P0289/P0310. The historical failures are integration failures, not WoW failures. Full 205/205 pre/post static suite and actual in-game behavior remain UNVERIFIED until tested.

P0334 R2 PREWRITE rejected exactly 1/205 at P0330 death tunnel initializer: PvP state inserted between `self.deathTravelMode = false` and `self.healthBands = {}`. R3 retains both adjacent lines and adds PvP state after `healthBands` initialization, with independent P0334 checker assertion. R0/R1/R2 failures remain evidence; no source PASS or client PASS is claimed without execution.
## P0333 — pet hotkey labels and active outline presentation (2026-10-24)

Verified GitHub main P0332 `cbc2015a87a91035b25e6ea65585164ef495f470` is pushed. P0333 prepares source corrections for L-021 missing pet keybind plates and L-024 doubled pet active outline. The only routing source remains the established P0152 secure pet adapter. In `PetActionExecutionProbe`, read only validated ordinary first `GetBindingKey("BONUSACTIONBUTTON" .. slot)` labels, render through shared hotkey plate, and refresh on `UPDATE_BINDINGS` plus secure arm. Do not install override keybinds, mutate native pet/Blizzard controls, or inspect protected action presentation. In `Actions/Button.lua`, an already-decorated pet button skips the redundant generic checked texture, retaining its ordinary active flag and standalone custom pet outline; undecorated fallback retains generic checked state. `PetActionPresentation` independently retains the active outline when autocast booleans are secret/unavailable rather than hiding valid active feedback. Historical P0152 checker is intentionally migrated; new P0333 static checker makes 204. No camera, native UI, save schema, quest, aura, action layout or D-048 ownership changes. All WSL static checks must pass and WoW remains UNVERIFIED/DEFERRED until November 4. Next offline gameplay issue work L-023 PvP indicators, then remaining quest/compass reported issues. See `docs/memory/evidence/P0333_PET_PRESENTATION.md`.

## P0332 — canonical target-harmful fallback and player-origin selection (2026-10-24)

Verified pushed P0331 `dce2355` records the L-025/L-029 layer source correction (202 static checks in manifest), but WoW remains closed to November 4. L-028 target aura fallback source used overlapping filtered views and an inadequate six-index scan. P0332 retains the native restricted aura container, stock aura surfaces, player harmful priority paths and target helpful paths, while selecting ordinary target harmful fallback data from one canonical HARMFUL scan (16 indices max, five displayed). When ordinary, player/pet-origin DoTs sort first; unknown origins remain eligible and same-icon/different-instance auras are not collapsed. A historical P0175 checker must be deliberately migrated. Source-level correction only, client behavior UNVERIFIED; no claim that native AuraContainer duplicate/missing symptoms are resolved. Next independent work: L-021/L-024 pet labels/outline and other reported Phase H fixes, then November 4 native acceptance.

## P0331 — game-only stratum separation and keybind/tunnel layering (2026-10-24)

Verified pushed P0330 `1f48bbe` has 201 static checkers recorded and death/ghost tunnel source logic, but no client PASS. P0331 moves ten Logres-owned gameplay frame roots to BACKGROUND below ordinary native menu strata; HUD level 20 is deliberately above independent action feedback/keybind level 10. Existing HIGH intentional quest dialogue and native-access fallback dock remain unchanged. Action feedback historical contract migrates, new checker makes 202. L-025/L-029 now source corrections PREPARED / WoW UNVERIFIED; player action clicks, aura tooltip, WorldMapFrame and second native menu must be checked after November 4. Native suppression, camera and secure action routes untouched; L-028 target aura next independent offline fix. See `docs/memory/evidence/P0331_GAMEPLAY_LAYERS.md`.

## P0330 — L-026 death/ghost tunnel recovery (2026-10-24)

GitHub `main` P0329 `126d165` is verified pushed with 200/200 static PREWRITE+POSTWRITE in its manifest. The diagnostic command and all thirteen issue reports are committed; their WoW runtime is UNVERIFIED due the beta closure until November 4. P0330 PREPARED / WSL and WoW UNVERIFIED: living 0–5% secret-safe tunnel curve unchanged; an explicit event-driven dead/ghost flag clears Logres-owned tunnel textures for corpse navigation and releases on safe alive or PLAYER_UNGHOST. Reload while dead uses a protected `issecretvalue` classification before any boolean branch; unknown retains cached event state. The gameplay snapshot adds only that cached status. Expected 201 PREWRITE/POSTWRITE static checkers. No native UI, protected action, CAM, D-048 preference, polling or new saved-variable fields. This candidate must not be called a runtime fix before tested. Next offline source patch L-025/L-029 strata/keybind layering; later L-028 aura reconciliation. Preserve P0321 November 4 gossip restoration priority, D-036 living perceptual mapping and all negative evidence. See `docs/memory/evidence/P0330_DEATH_TUNNEL.md`.

## P0329 — gameplay snapshot and regression intake (2026-10-24)

Verified `main` P0328 `ff46fd8` is pushed (CURRENT previously stale); P0329 R2 PREPARED adds a one-shot read-only `0 — Gameplay Snapshot` panel action plus `/logres gameplaycapture`, using existing bounded `LogresDiagnosticsDB` SavedVariables with no new native/protected/unit-health/aura reads, no polling and no gameplay changes beyond diagnostic code. New user-reported L-020–L-032 triage is preserved in ISSUE_REGISTER; only the snapshot capability is implemented for future test, none of the underlying gameplay defects is declared fixed. P0329 bumps Bootstrap/TOC to 0.0.223-dev and requires 200-checker PREWRITE/POSTWRITE, SHA baseline and manifest; WSL and WoW UNVERIFIED. R0 PREWRITE REFUSED at 155/200 P0318 historical CURRENT milestone check due to compressed range token; no tracked writes. R1 restored CURRENT markers, then PREWRITE REFUSED at checker 163/200 because rewritten CURRENT_HANDOFF omitted P0326; P0327 literal was also needed by checker 164. Both appliers refused without tracked writes. R2 retains handoff P0326/P0327 markers and adds its own compatibility checker; 200 full checks remain required. Next: user push verification, runtime deploy and panel/slash export test when client available; follow P0321 gossip runbook priority, then L-026 death-tunnel and L-025 menu strata investigation, L-028 target aura reconciliation. Camera D-047 frozen; Quest 237 reserved; root licensing L-019 open; five D-048 selectors remain unimplemented. See `docs/memory/evidence/P0329_GAMEPLAY_SNAPSHOT.md`.

## P0328 — internal alpha packaging preflight and November 4 regression runbook (2026-10-24)

Verified pushed P0327 `67c5818` created eight inert merchant/flight models; no production source was changed. P0328 implements **tools/docs only** internal deterministic AddOns ZIP staging and static checker, preserves 94 TOC Lua and runtime Media/LibCamera notice while excluding optional QuestieDB provider, developer tools/docs/manifests, and refuses unsafe paths/version mismatch/overwrite. **No project-root Logres LICENSE/COPYING is verified**: public redistribution terms are an OPEN L-019 release blocker. All staging is explicitly INTERNAL / **NOT APPROVED for public release**; client installation and runtime remain **UNVERIFIED**. November 4 `docs/memory/roadmap/NOV04_VALIDATION_RUNBOOK.md` orders P0321 native gossip restore first, read-only merchant/flight service audits second, then ACT/STATUS/NAV/CAM and installation regression evidence. P0321 remains WoW **UNVERIFIED / DEFERRED**, L-003/L-004 gaps open, Camera frozen D-047, Quest 237 reserved, five live D-048 selectors absent. No runtime Lua, native ownership, version, TOC or save mutation. P0328 guarded 199 PREWRITE+POSTWRITE static suite, candidate hygiene and manifest required; no WoW redeploy. See `docs/memory/architecture/P0328_ALPHA_STAGE_READINESS.md` and evidence record.

## P0327 — inert merchant/flight presentation model fixtures (2026-10-24)

Verified pushed P0326 `7949d7c` established source-only merchant/flight fallback boundaries. P0327 adds **tools-only Python synthetic service models**, eight nonactionable merchant/flight states, one isolated checker and records. This is **D-046 model preparation**, not an in-game P — Previews visual renderer or live data adapter. Blizzard retains merchant buy/sell/buyback/repair and flight map/fare/travel; `FlightMapFrame` versus `TaxiFrame` remains UNRESOLVED. Existing NPC service registry is trainer-only; gossip/trainer parking stays separate; Camera frozen D-047 and five-domain D-048 preferences are not live. P0321 native gossip parking **WoW UNVERIFIED / DEFERRED until November 4**; L-003/L-004 remain FEATURE GAP / runtime untested. No Lua, native source, camera, saved settings, TOC or runtime version changed. P0327 requires full 198-checker PREWRITE+POSTWRITE in WSL and user push verification. Afterward: client-native audits first; same-renderer in-game P — Previews acceptance separately gated. See `docs/memory/architecture/P0327_MERCHANT_FLIGHT_FIXTURE.md`, `docs/memory/evidence/P0327_MERCHANT_FLIGHT_FIXTURE.md`.

## P0326 — merchant / flight-master source ownership audit (2026-10-24)

Verified pushed P0325 `c596fe2` introduced only an isolated schema-3 migration proposal. P0326 is **DOCS + STATIC CHECKER ONLY**: source audit finds native `MerchantFrame` candidate for buying/selling/buyback/repairs; flight frame candidates conflict (`FlightMapFrame` service policy vs `TaxiFrame` Classic element index). `NPCServiceSession` registers **trainer only**; neither merchant nor flight has an authorized live presenter or parking. Shared visual primitives can be reused only after guarded source/identity proof; Blizzard retains all transactions, fares, travel and close controls. P0321 GossipFrame parking remains **WoW UNVERIFIED / DEFERRED until November 4**. `ISSUE_REGISTER.md` L-003/L-004 remain runtime untested; D-047 Camera/DynamicCam frozen, Quest 237 reserved. Next: inert service fixtures and November 4 H Native Service Frame Audit / Native NPC Services Check before any native ownership change. See `docs/memory/architecture/P0326_MERCHANT_FLIGHT_AUDIT.md`, `docs/memory/evidence/P0326_MERCHANT_FLIGHT_AUDIT.md`.

## P0325 — schema-3 staged domain migration dry-run (2026-10-24)

P0324 `bc56185` verified pushed; `tools/p0324_domain_policy.py` is an inert offline five-domain fixture with 32 requested-state combinations. P0325 adds **only** a Python staged migration-preview and static contract, plus architecture/evidence documentation. Legacy `immersionEnabled` and `activeQuestEnabled` remain unchanged; an unselected domain stays `legacy` and explicitly chosen draft overrides never alter another domain. CAM cannot be inferred from Immersion, and D-047 camera is frozen. No addon Lua, schema, saved data, TOC, runtime version, native suppression, action/pet control, NPC parking or camera change. Full **196-checker PREWRITE/POSTWRITE** WSL checks required; WoW runtime **UNVERIFIED** and no redeploy. P0321 gossip parking remains UNVERIFIED to November 4; merchant/flight native handoffs are the next read-only source assessment. Keep L-001–L-018 and all negative evidence. See `docs/memory/architecture/P0325_MIGRATION_DRY_RUN.md`.

## P0324 — five-domain pure policy fixture and regression tests (2026-10-24)

Verified pushed P0323 `386a7ef`: 94 TOC Lua modules audited and five D-048 ownership domains classified. P0324 introduces **only isolated Python policy fixtures**, not addon runtime code: NAV/ACT/NPC/STATUS/CAM requested/effective/fallback/pending reference outputs, all **32** Logres/Blizzard requested combinations, **160** one-domain noninterference checks, capability none/partial, deferred native restoration and schema-3 legacy preference passthrough tests. It changes no Lua/TOC/version/saved settings/native frame or camera, and does not expose live five toggles. P0321 gossip parking remains **WoW UNVERIFIED / DEFERRED until November 4**; merchant/flight native transaction handoffs untested. Camera frozen D-047, Quest 237 reserved, L-001–L-018 issue register preserved. P0324 requires full 195-checker PREWRITE+POSTWRITE, diff hygiene and user push/verify; no WoW redeploy. Next: separately gated backward-compatible migration design/Lua equivalence tests and merchant/flight source preparation. See `docs/memory/architecture/P0324_POLICY_FIXTURE.md` and `docs/memory/evidence/P0324_FIVE_DOMAIN_POLICY.md`.

## P0323 — full loaded-module ownership and modularity audit (2026-10-23)

Verified pushed `main` P0322 `272130e` establishes D-048 five independently selectable system contract and launch readiness/issue register. **P0323 DOCS + STATIC CHECKER ONLY / PREPARED** inventories all **94 Lua entries** in `Logres/Logres.toc` and maps NAV/ACT/NPC/STATUS/CAM/SHARED responsibilities. Source findings: Immersion still couples actions/player/target/Quiet Mode and compass; NPC source/model/render/controller separation already exists; separate gossip and trainer native parking are high-risk to generalize; camera/DynamicCam frozen; developer commands and dialogue are large coupling candidates but **no rewrite is authorized**. Preserve P0321 single-window gossip as **WoW UNVERIFIED / DEFERRED until November 4**, native merchant/flight handoff untested, all L-001–L-018 issue statuses and accepted D-046/D-047 fallbacks. Next: 194 PREWRITE+POSTWRITE checkers and Git push/verify; P0324 pure five-domain policy fixtures for 32 combinations, not live settings or native replacement. No runtime files, TOC, schema or version change. See `docs/memory/architecture/P0323_MODULE_OWNERSHIP_AUDIT.md` and `docs/memory/evidence/P0323_MODULE_OWNERSHIP_AUDIT.md`.

## P0322 — five independent systems and internal alpha-to-1.0 launch roadmap (2026-10-23)

GitHub `main` P0321 **pushed** `9a180c8` (v0.0.222-dev); P0321 native GossipFrame parking remains **WoW UNVERIFIED / DEFERRED to November 4**, despite earlier P0317–P0320 NPC dialogue/quest-link positive observations. P0321 R0/R1 SHA and R2 whitespace PREWRITE failures remain recorded. User defines public-alpha-quality near Forever launch and quality-gated 1.0 after launch as **internal goals**, not a promised date/post. Accepted D-048 defines exactly five **independently selectable Logres/Blizzard systems**: NAV compass/minimap, ACT action bars, NPC interactions, STATUS player/enemy health/resources/buffs/debuffs, CAM camera. Current `immersionEnabled` and `activeQuestEnabled` are NOT independent five-domain implementation. Preserve D-046 preview-first, D-047 frozen camera, native fallbacks, Quest 237, tested controls and 32-configuration future policy-test obligation. New canonical `docs/memory/roadmap/LAUNCH_READINESS.md` sequences P0322 baseline, P0323 repository-wide **read-only modularity audit**, bounded pure extraction, native merchant/flight prep, Nov 3 code freeze and Nov 4 client validation; alpha/1.0 release gates are explicit. New `docs/memory/investigations/ISSUE_REGISTER.md` indexes observed bugs, capability gaps, unreproduced issues and environmental deferrals without declaring them fixed. **P0322 R0 PREWRITE FAIL:** new checker incorrectly pinned a literal runtime version and failed the established checker-version policy; no tracked writes. R1 replaces the pin with a dynamic TOC/Bootstrap parity check. **P0322 docs/static checker only; no runtime file or version change; WoW redeploy not required.** Next P0323 source audit before speculative refactoring. See `docs/memory/decisions/D-048_FIVE_INDEPENDENT_SYSTEMS.md`, `docs/memory/roadmap/LAUNCH_READINESS.md`, `docs/memory/evidence/P0322_FIVE_SYSTEMS_LAUNCH_ROADMAP.md`.

## P0321 — guarded single-window gossip root parking (2026-10-23)

Verified pushed P0320 `bcc3cfa`: user screenshot shows native-backed Logres “A Donation of Wool” quest link; user reports dialogue interactions work. P0321 R0 and R1 baseline guards both FAILED on docs/ROADMAP.md due to a 41-character expected Git object ID, NO TRACKED WRITES; R2 fixed SHA but FAILED whitespace check on evidence EOF, NO TRACKED WRITES; R3 fixes terminal Markdown blank lines and adds preflight checks. User reports beta closed before validation; P0321 WoW runtime DEFERRED until November 4. P0321 PREPARED / 192-checker full WSL UNVERIFIED. Introduce isolated gossip-only native parking of SHOWN, ordinary, nonprotected GossipFrame (offscreen WHOLE root, not alpha/mouse suppression) with opaque GetPoint tokens and exact restoration before native choices/quest handoff, on Goodbye/context/native hide/H toggle/immersion OFF, regen deferral if combat. Only full-actionable validated Logres stages authorized; otherwise fail-open Blizzard. Native merchant, trainer, flight and quest detail remain owned by Blizzard. Developer H Gossip Stock Status/Toggle. P0317 P0318 P0319 P0320 historical evidence/checks retained. Next: exact clean P0320 baseline, PREWRITE+POSTWRITE 192/192, user commit/push verified, deploy and check runtime. See `docs/memory/evidence/P0321_GOSSIP_SINGLE_WINDOW.md`.

## P0320 — native quest links for universal NPC gossip (2026-10-23)

Pushed GitHub main P0319 `ee0e4cb`; screenshots visually confirm live guard dialogue, chosen directions response, text-only shaman trainer and Logres gossip options. **RUNTIME FAIL** at quest-offering NPC: P0319 displays narrative but no native quest link because source preserved only quest counts and did not include quest titles in the shared option model. P0320 PREPARED / WSL static and WoW UNVERIFIED: append separately validated bounded available/active questID/title rows to shared model, add separate direct-click native quest-opening controller with full fresh NPC/menu revalidation, and H questActions audit. Does NOT accept/turn-in/claim any quest or park Blizzard. Stock remains complete fail-open fallback. Next: 191 PREWRITE+POSTWRITE, user push/verify, deploy/reload, naturally click one Logres quest entry to open native quest detail. If beta unavailable record environment DEFERRED for Nov 4. Merchant/flight remain Blizzard-owned. Preserve original user report and screenshots as negative evidence. See `docs/memory/evidence/P0320_QUEST_GOSSIP_LINKS.md`.

## P0319 — universal no-option NPC dialogue stage correction (2026-10-23)

GitHub main P0318 `de325e6` verified pushed, user runtime diagnostics `0.0.219-dev` load 416/417 and screenshots: Grimnur Stonebrand one-choice live gossip Logres visible, Ironforge Guard multi-page options visible, but guard's selected direction response is **Blizzard-only**; Gerrig Bonegrip quest-only options=0 quests=1 (`model-ready`) and Eldrun Stormbreaker shaman trainer dialogue similarly missing from Logres. **RUNTIME PRESENTATION FAIL** for zero-gossip-choice stages due two explicit `#options` rejection gates, irrespective of NPC family. P0319 **PREPARED / static and WoW UNVERIFIED** removes those gates only for validated nonempty narrative body, uses SAME Quest text renderer, clears empty option list rather than fabricating quest actions. Blizzard retains real quest/services. P0318 guarded native option selection unchanged and still UNVERIFIED as direct client click. Next: guarded exact P0318 baseline, 190 PRE/POST checkers, user push, deploy/reload, test guard follow-up and quest-only/text-only naturally. If follow-up remains absent, distinguish GOSSIP_SHOW event delivery from source; no polling speculation. Preserve negative evidence and deferral through November 4. See `docs/memory/evidence/P0319_UNIVERSAL_GOSSIP_STAGES.md`.

## P0318 — guarded real NPC gossip choice implementation (2026-10-23)

GitHub main P0317 `f56c2cd` pushed; uploaded runtime `0.0.218-dev`, load 415 confirms deployed, but last test was prior quest-only NPC source sampling (Gerrig Bonegrip options=0/quests=1), **not** live gossip choice functionality. The user rejected further read-only checks and requested real implementation before beta ends 2026-10-23 10:00 PDT. P0318 **PREPARED / WSL static and WoW UNVERIFIED** implements direct-click-only native gossip via `Quest/NPCGossipChoice.lua`, combat/ordinary capability/status checks and full fresh NPC+menu snapshot comparison, keeps source options `enabled=false` and applies separate view clickability, routes success back to native service/session and updates H action audit. Blizzard stock always remains visible/usable, native quest acceptance/purchase/flight/camera unchanged. P0317/R0/R1 patch generation FAIL evidence preserved. Next: 189 PREWRITE+POSTWRITE checks, user push/verified main, deploy/reload, test one actual gossip branch through H panel; if beta unavailable mark environmental deferral for November 4. After real click proof, separately assess safe single-window restoration. See `docs/memory/evidence/P0318_GOSSIP_NATIVE_CHOICES.md`.

## P0317 — live additive gossip presentation on accepted P UI (2026-10-23)

Pushed P0316 `ae770b4` and user diagnostic `0.0.217-dev` confirmed quest-only source-model readiness (Gerrig Bonegrip, options=0, quests=1, nativeActions=0/nativeWrites=0). User rejected repeated NPC diagnostic requests because P branching/services/overflow/locked previews and shared Quest renderer are already accepted: **PROCESS FAILURE: delayed integration through overtesting. P0317 R0 APPLY FAIL: Visual:Paint anchor occurred twice; no tracked writes. R1 scopes the replacement and updates P0265 historical checker.** P0317 R1 **PREWRITE FAIL** (16 cascading memory/hand-off contracts: generated `CURRENT_HANDOFF.md` omitted required `CURRENT.md` reference, zero tracked writes). R2 repairs the authority pointer and remains **PREPARED / full WSL and WoW UNVERIFIED**; the intended patch connects real guarded `C_GossipInfo` models to that exact narrative/option UI on gossip events; one authoritative ordering retry, no polling. Ordinary live labels display without `[LOCKED]`, clicks remain Blizzard-only, native stock retained. Quest-only/empty stay existing Quest/stock; native selection, one-window stock parking, transactions, camera deferred. H live status/toggle support. Next apply R2 on clean P0316, 188 PREWRITE+POSTWRITE static checks, push, deploy and H panel live visual/stock fallback validation. Evidence `docs/memory/evidence/P0317_LIVE_GOSSIP_PRESENTATION.md`.

## P0316 — universal NPC gossip scope correction (2026-10-22)

Verified pushed P0315 `878235b` contains a nonquest-only restriction in its read-only source adapter. The user clarified gossip is a **current NPC interaction stage**, not an NPC-family whitelist: guards/directions, trainer/service preludes and mixed quest+gossip NPCs must be considered. **P0315 DESIGN FAIL** for mixed-source rejection. The P0315 R1 corrective ZIP was pinned to P0314 and refused on already-pushed P0315 with `unexpected commit baseline; no writes`: assistant **ARTIFACT BASELINE FAIL**, no source writes. P0316 **PREPARED / FULL STATIC+WOW UNVERIFIED** rolls forward on exact P0315, migrates the historical checker, adds 187th checker, classifies four gossip kinds, keeps native options disabled and Quest entries count-only, preserves Blizzard control and all trainer/Quest/camera code. Next: checker PREWRITE/POSTWRITE and user push, deploy, read-only H sampling, then stage-aware shared-renderer presentation gate. See `docs/memory/evidence/P0316_UNIVERSAL_GOSSIP_SCOPE.md`.

## P0315 — guarded live gossip source-model trial (2026-10-22)

GitHub main P0314 `f40a8e0` verified pushed; user reports latest single-window profession trainer change successful with no noticed issues (scope not exhaustively itemized). **P0315 PREPARED / WSL+WOW UNVERIFIED**: introduce one-shot H-panel **Gossip Source Check (READ-ONLY)** converting ordinary, bounded `C_GossipInfo` text/options into inert `NPCOptionModel.FromValidated` only when native active/available quest arrays are confirmed empty. Missing APIs, secret/truncated/ambiguous results or mixed quests leave Blizzard gossip entirely intact; no presentation or live click. Existing P option fixtures, trainer, quest 237, camera and transaction routes untouched. Next: 186/186 prewrite/postwrite checks, push, deploy, test a normal and mixed-quest gossip source; then gated shared-renderer read-only presentation. See `docs/memory/evidence/P0315_GOSSIP_SOURCE_MODEL.md`.

## P0314 — profession single-window restoration-backed trial (2026-10-22)

Verified pushed P0313 main `5824a1d`; user reports Enchanting and other profession source lists and class trainer stable, P current-trainer and complete Your professions sidebar accepted, Fishing owned Journeyman 61/150 shown. Remaining duplicate Blizzard profession window explicitly rejected. **P0314 PREPARED / WSL STATIC and WoW UNVERIFIED**: only after real Logres model, visible owned root and enabled **Blizzard UI** fallback control, permit one-shot guarded parking of the whole Blizzard trainer frame (still shown for source/API purchases). A normal left-click restores Blizzard anchors before Logres dismissal; parked profession Goodbye can restore then request one native CloseTrainer, but nonparked profession Goodbye stays Logres-only. Class router/transactions/opaque anchor semantics unchanged, no native alpha hide, timer or polling. Empty Fishing stock information remains reachable through one-click fallback. Purchased profession services may restore stock pending native update, so ongoing postpurchase single-window unverified. User asked to fix “See offered training” and “No listed training services” generic labels; replace focus detail wording without inferring a purchase offer. Next: full 185 checker PREWRITE/POSTWRITE, push verification and class/Cooking/Enchanting/Fishing runtime validation; after pass, begin guarded live gossip C_GossipInfo adapter over existing accepted P branching/overflow/locked/services UI. Evidence: `docs/memory/evidence/P0314_PROFESSION_SINGLE_WINDOW.md`.
## P0313 — separate current trainer and all player professions (2026-10-22)

Verified P0312 main `8776eb6`; user visual test confirms Enchanting and Cooking lists and the complete Your Professions block, class training stable, Fishing empty Logres fallback. P empty synthetic question-mark icon became bright yellow; **OPEN VISUAL REGRESSION**. User requests a distinct **Current trainer** summary *in addition to* all owned professions. **P0313 PREPARED / WSL STATIC and WoW UNVERIFIED**: source-backed trainer discipline from copied service requirements or guarded native NPC TooltipInfo/greeting on zero-service, known rank from P0312 owned-skill API, next rank threshold from native unavailable skill service; unknown remains unknown, no guessed profession identity. Shared P/live renderer holds two sidebar sections, unchanged action/layout semantics. Empty P fixture only adopts live dark-backed icon treatment, leaving regular P/live icons unchanged. Next guarded full static and runtime preview/Fishing/Cooking/Enchanting/class test, then trainer completion gate. Evidence: `docs/memory/evidence/P0313_TRAINER_FOCUS_ICON_PREVIEW.md`.
## P0312 — Profession sidebar context and source reconciliation (2026-10-22)

Verified main P0311 `8987489`. User screenshot at Thonys shows Blizzard five Enchanting services while Logres incorrectly displays ZERO: **P0311 RUNTIME FAIL**. User rejects P0311 profession Goodbye native close while Blizzard remains transaction/information fallback, requests informative Fishing Journeyman context and reusing blank area below search for ALL profession trainers. P0312 **PREPARED / FULL STATIC and WoW UNVERIFIED**: new guarded read-only GetProfessions/GetProfessionInfo adapter for known profession skill/cap and tier in left sidebar, same approved renderer and P — Trainer Empty Preview fixture, event-driven empty-to-nonempty native service reconciliation on TRAINER_UPDATE, profession Goodbye returns to Logres-only (class remains native close). Existing 36 P actions unchanged, source/TOC load-adjacency intact, no speculative profession learning or stock suppression. Historical P0311 native-close source/evidence retained and checker deliberately superseded. Requires 183-checker PREWRITE/POSTWRITE, push verification, WoW visual/function check. Evidence: docs/memory/evidence/P0312_PROFESSION_CONTEXT_RECOVERY.md.

## P0311 — profession native-close Goodbye and ordinary filter visibility (2026-10-22)

Verified P0310 main `cb1a83f`. User screenshots confirm the P — Previews empty fixture and live Grimnur Fishing empty-shell Logres renderer **PASS within visual/entry scope**; Blizzard retains the real `Journeyman Fishing — Already known` label while the native service count is 0. P0311 **PREPARED / WSL + WOW UNVERIFIED** separates an ordinary profession-only `CloseTrainer` Goodbye request (after successfully restoring Blizzard via Trial.Disable), from class close and all native purchases. A second read-only adapter copies `GetTrainerServiceTypeFilter` values and annotates a zero-row live explanation ONLY if Known filter is readable and OFF; nil/secret/unknown leaves generic copy. No native filter writes, no visual new P action, no native profession parking/transactions, no new ownable skill. Normal native profession UI remains visible prior to Goodbye. Runtime check: at profession (including zero-row Fishing), Goodbye closes both after a single request without stock flash, new interaction opens again, class unchanged. Historical P0303/P0307/P0310 static failures and P0304/P0306 runtime failures preserved. See `docs/memory/evidence/P0311_PROFESSION_CLOSE_FILTER_CONTEXT.md`. Then profession source coverage/safe presentation ownership; NPC gossip → merchants → flight masters.

## P0310 — shared zero-service NPC presentation for profession trainers (2026-10-22)

Verified P0309 main `5d27a06`, user confirms one real Logres-initiated Enchanting purchase PASS and class functionality unchanged. Fishing Grimnur remains source-empty (`services=0`, profession=yes) but should no longer be Blizzard-only visually. **P0310 R2 PREPARED / WSL and WoW UNVERIFIED**: shared data-only NPCServiceEmptyState, same production trainer renderer in an inert alternate empty fixture accessible from **P — Previews → Trainer Empty Preview** plus H zero-service profession model. One disabled informational display row, genuine `catalog={}`, no native service identity or actions. Blizzard remains shown for qualifications/learnability not provided by source; do not claim the character already knows or lacks the profession. Never synthesize a Learn Profession offer or park empty-source stock. Preserve all existing class/Enchantment/Cooking behavior, prior failures and D-046/D-047. R0 PREWRITE failed 9/181: 7 P-gallery inventory and 2 module adjacency contracts; **no tracked writes**. R2 preserves the existing 35 actions, authorizes a 36th P-panel action, and preserves exact P0303/P0304 TOC adjacency by placing the new data helper after the established service controller chain. Next inspect alternate inert preview and live Fishing after deployment; user reports runtime. Evidence: `docs/memory/evidence/P0310_TRAINER_EMPTY_CATALOGUE.md`.

P0310 R1 was NOT accepted: its slash-only preview violated the established P-panel workflow. P0310 R2 authorizes a dedicated **P — Previews → Trainer Empty Preview** action (36 total), deliberately migrates seven gallery inventory checkers, and preserves the existing native probe/catalogue/renderer load adjacency. R2 full static/WoW UNVERIFIED.

## P0309 — service-specific guarded profession one-skill training (2026-10-22)

Verified pushed main P0308 `78a0c03`. User P0308 runtime: class trainer Logres-only and native-close Goodbye **PASS**; Cooking/Enchanting readable Logres catalogue with Blizzard stock controls and Logres-only Goodbye **PASS within presentation scope**; Fishing source-empty **OPEN / BLIZZARD FALLBACK**. No Logres profession purchase or class purchase with native root parked was proven. P0309 **PREPARED / WSL + WOW UNVERIFIED** splits class single purchase from profession single purchase. Separate `NPCTrainerProfessionPurchaseTrial` revalidates ordinary profession family, trainer/source identity, skill prerequisites, money and extra cost fields, wallet and explicit one-click purchase; refuses unknown/positive extra resources and leaves native Blizzard visible. `NPCTrainerPurchaseTrial.Attempt` becomes class-only; bulk remains class-only. No UI art, camera, shared catalogue, native positioning or preview changes. Keep previous P0304 auto failure, P0306 profession fallback defect and P0307 R0 checker-count failure in historical evidence. After runtime proof, consider profession native parking only with safe replacement and rollback. Subsequent order: gossip → merchants → flight masters. See `docs/memory/evidence/P0309_PROFESSION_SINGLE_TRANSACTION.md`.

## P0308 — class Goodbye native-close request, profession source-empty evidence (2026-10-22)

Verified P0307 main `dad4c97`, user supplied one-shot trainer family output: Fishing Trainer Grimnur Stonebrand returned `type=7`, `profession=yes`, ordinary nonprotected/shown root and **zero native services**. Source `GetNumTrainerServices()` returned 0, so class catalogue is not a valid basis for profession replacement. **OPEN / SOURCE EMPTY** for this NPC; stock remains usable. The user also confirmed P0306 class native parking and exact Goodbye rollback: Blizzard native window visibly reappears, **RESTORE VISUAL PASS** (this was expected P0306 test behavior, not a regression). Native close was not implemented in P0306.

P0308 **PREPARED / FULL STATIC AND WOW RUNTIME UNVERIFIED**: implement a separate class-only `TrainerCloseTrial` guarded adapter using `CloseTrainer()` only on intentional Logres Goodbye after `Trial.Disable("goodbye")` restores native anchors successfully. Exclude profession/secret/protected/combat/deferred sessions; at most one request, no polling, stock fallback if capability absent/fails. Preserve existing class search/filter/selection/scroll/hover/single+bulk purchase and camera. A successful pcall is a request, not a confirmed native close. One historical R0 P0307 prewrite checker-count failure remains recorded; don't overwrite failures. D-046/D-047 and shared catalogue/session/parking architecture retained. Future service order: gossip, merchant, flight master after class trainer.

**Cross-family safety:** Enchanting and Cooking Logres read-only rows are visible, unlike the source-empty Fishing case. P0306 offscreen parking of profession stock leaves no usable learning control. P0308 gates parking on ordinary `IsTradeskillTrainer()==false`; profession/unknown families retain Blizzard visible alongside Logres until service-specific transaction controls earn runtime proof. This negative evidence remains OPEN, not falsely marked as profession transaction PASS.

## P0307 — trainer family classification before profession adapter (2026-10-22)

GitHub P0306 `5acc447` independently verified pushed. User screenshot and report show class trainer now using single visible Logres UI (**native parking visual PASS**) but profession Fishing Trainer Grimnur Stonebrand remains stock Blizzard. This is a **family-specific observed fallback**, not failure of class trainer. Exact profession `interactionType`, source API shape, and safe action eligibility remain **UNVERIFIED**. P0307 PREPARED: one-shot, read-only H-panel Trainer Family Check maps normalized NPC type, native root shown/protection, `IsTradeskillTrainer`, bounded native service count, first-row safe six-field shape and Logres session/visibility into addon-owned diagnostics. No class training/Train All, native parking, shared rendering, Quest or DynamicCam changes. No purchase and no parking change. After in-game result, route profession trainers through the existing approved Logres landscape where supported, with separate action and stock fallback gates. D-046/D-047 apply. User accepted sequence: trainer finalization, gossip, merchants, flight masters. Source evidence `docs/memory/evidence/P0307_TRAINER_FAMILY_DIAGNOSTIC.md`.

**P0307 R0 PREWRITE FAIL / R1 CONTENT REPAIR:** original applier incorrectly required >=179 checkers though verified P0306 contains 177 and P0307 adds one (178). Baseline/anchors/whitespace PASS; guard stopped before tracked writes. R1 compares exact checker filenames and runs all scripts, pending WSL and WoW verification. No in-client defect inferred.

## P0306 — trainer-only whole-root native parking and restoration (2026-10-22)

GitHub P0305 `c6ee091` independently verified pushed. User screenshot and report prove automatic Logres trainer entry and search/filter still work (scoped P0305 runtime PASS); Blizzard native trainer remains visibly duplicated. **P0306 PREPARED / WSL and WoW runtime UNVERIFIED.** Build `UI/NPCServiceNativeParking.lua` as a reusable but trainer-only authorized presentation primitive, borrowing established opaque-anchor snapshot/restore semantics from the guarded native-placement trial. Only after Logres is fully rendered, park the entire ordinary, nonprotected, shown Blizzard trainer offscreen while maintaining source and purchase APIs. Reject combat, unsafe root, competing native placement/skin, or missing hook; stock remains visible if parking cannot start. Restore original anchors BEFORE hiding Logres on Goodbye/OFF/native teardown; if restore is locked, keep Logres until an event-driven regen retry. No alpha-only hiding, invisible stock click regions, polling, native transactions, camera changes or trainer redesign. Test ordinary trainer entry with stock out of view, then Goodbye restoring stock, new-visit reopen and H OFF/ON. Native purchases while parked and native-closing Goodbye remain separate UNVERIFIED gates; prior P0304 auto-entry failure remains preserved. Order after trainer: gossip, merchants, flight. Evidence: `docs/memory/evidence/P0306_TRAINER_NATIVE_PARKING.md`.

## P0305 — correct missing automatic trainer readiness signal (2026-10-22)

Verified GitHub main P0304 `a493b9f` pushed; user confirms **P0304 AUTO ENTRY RUNTIME FAIL** (no Logres on normal trainer interaction), while H manual Live Trainer works. State-triggered P0304 session may have fired before lazy native frame visibility; initial native OnShow hook can miss that first presentation. P0305 **PREPARED / WSL STATIC AND WOW UNVERIFIED** adds narrowly scoped Forever `TRAINER_SHOW`/`TRAINER_UPDATE` event reconciliation and addon-owned readiness audit in the shared NPC session. No timers, broad hooks, native frame setters, camera or purchase changes. Stock remains visible until a separately verified recovery gate. Retest normal NPC opening before calling default entry PASS. Preserve P0304 negative evidence and older P0303 R0 static failures. See `docs/memory/evidence/P0305_TRAINER_READY_EVENT_REPAIR.md`.

## P0304 — shared NPC session and default trainer entry (2026-10-22)

Verified GitHub P0303 `4f7f9b5` pushed. User confirms P0303 catalogue extraction introduced no observed trainer regression; P0301 Train All purchase, P0302 hover, search/filters/selection/scroll/Goodbye previously PASS within tested scopes. **P0304 PREPARED / full WSL static and WoW runtime UNVERIFIED.** Add service-neutral `UI/NPCServiceSession.lua` for event-driven NPC opening, one native OnShow hook per ordinary nonprotected service frame, guarded state matching and per-visit Goodbye/OFF dismissal. Register trainer as first default-on consumer; leave stock `ClassTrainerFrame` VISIBLE and interactive, because `TrainerPurchaseTrial` still validates native `IsShown()==true`. No native suppression, geometry mutation, camera changes, input redirects, transaction changes, timers or polling. Preserve historical `.toc` trainer adjacency by loading session at end of addon list. Existing H ON/OFF remains. Test auto opening without panel, dismissal, fresh session and native fallback before attempting production stock suppression/restoration. Then native gossip, merchant, flight master. Evidence: `docs/memory/evidence/P0304_NPC_SESSION_AUTO_TRAINER.md`.

## P0303 — source-neutral NPC catalogue extraction and trainer completion order (2026-10-22)

Verified P0302 baseline retained. P0303 R0 PREWRITE FAIL 2/174: historical P0288 TOC adjacency broken by placing catalogue between native skin and live trial; new checker rejected missing uppercase UNVERIFIED marker in evidence. No tracked files written. R1 moves the catalogue before the intact trainer sequence and repairs evidence wording; full WSL suite and WoW runtime remain UNVERIFIED. Verified GitHub P0302 `05f8afc` pushed. User confirms all currently offered spells were purchased through Logres Train All (**scoped bulk runtime PASS**) and all hover feedback works. This supersedes prior quote-only status without fabricating purchase audit fields. P0303 **PREPARED / STATIC+WOW PENDING** extracts copied-record `Filter`, `Window` and `Find` to `UI/NPCServiceCatalogue.lua`, with trainer-specific search/eligibility callback and source-index purchase guard unchanged. No native writes, UI geometry, fixture, camera, transaction logic or stock hiding added. The accepted portrait-free parchment trainer is the sole visual authority; earlier generic merchant/flight mockups were rejected and must not be reused. Once no-regression tests PASS: automatic trainer presentation and safely recoverable Blizzard fallback, then native gossip, then merchant, then flight master. Full lifecycle and all client edge cases still unverified. See `docs/memory/evidence/P0303_NPC_SERVICE_CATALOGUE.md`.

## P0302 — live trainer pointer feedback (2026-10-22)

Verified pushed P0301 `07bc028`. User screenshot shows Logres's `Train all (4, 39s)` quote matching stock; **quote visual PASS, bulk purchase UNVERIFIED**. User requests interaction hover like Quest Accept/Decline. P0302 **PREPARED / FULL WSL AND WOW UNVERIFIED** adds gold-toned row hover wash (on owned row art), filter and scroll-arrow hover, and eligible-only Train selected / Train All hover wash, underline and brightened action label. Disabled/inert actions remain neutral; recycled/hid rows clear hover. Exact Quest visual system examined in `UI/DecisionVisual.lua`. Synthetic P, Blizzard stock, native data/geometry, all quote and transaction controllers unchanged. Guarded full-check, memory/version/whitespace and manifest gates apply. See `docs/memory/evidence/P0302_TRAINER_HOVER_FEEDBACK.md`; final native UI replacement and actual bulk purchase remain unverified and separate.

## P0301 — guarded class-trainer Train All (2026-10-22)

GitHub P0300 `73e3396` independently verified pushed; user confirmed trainer Goodbye works. Remaining user-requested items are bulk training and final stock-UI integration. **P0301 PREPARED / STATIC AND WOW RUNTIME UNVERIFIED.** A working third-party Forever Train All pattern establishes that explicit `BuyTrainerService(index)` iteration is feasible but does not replace independent safety checks. Add a complete bounded (≤384) ordinary class-trainer quote and one-click, revalidated set of at-most-once native requests, with total affordability and identity gates; stop on any mid-batch change and preserve partial result in audit. P fixture and earlier search/selection/single-purchase paths remain intact. Blizzard Train All stays available. Native presentation replacement/suppression is a separate immediate gate once in-game bulk behavior is known, not deemed complete by static code. Evidence: `docs/memory/evidence/P0301_TRAINER_BULK_TRANSACTION.md`.

## P0300 — match Quest Goodbye in live trainer (2026-10-22)

Verified pushed P0299 `b33bba2`; user screenshots show `curse`/`CURSE` yielding eight sampled matches, combined Available-only yielding one, and user reports all current live features functioning: **P0299 SEARCH RUNTIME PASS** within shown scope. User requested **Goodbye** matching Quest. `Quest/Dialogue.lua` already has an accepted upper-right 78×24 visual and presentation-hide semantic; `TrainerLiveTrial.Disable` clears search focus and owned interactions. P0300 **PREPARED / WSL and WOW UNVERIFIED** adds visually matched live-only top-right Goodbye hit region (owned Frame, ordinary LeftButton gate), calls `Trial.Disable("goodbye")` and leaves Blizzard's native trainer open and functional. Synthetic P, selection, scroll, filter, native service data, single purchase and camera unaffected. Native trainer closing and Train All are NOT authorized by this change; Train All remains DEFERRED. Test H trial on, hover, Goodbye, no stale hits, native stock usable, reopen search and OFF/close. See `docs/memory/evidence/P0300_TRAINER_GOODBYE.md`.

**P0300 R0 static failure / R1 repair:** User WSL PREWRITE reported 170/171 checkers PASS; `check_memory_health.py` rejected missing `## Do Not Reopen Without New Evidence` in generated CURRENT.md. No tracked source writes occurred. R1 restores that section and adds required-heading preflight to applier. P0300 Goodbye remains unverified in WoW; rerun full PREWRITE/POSTWRITE suites before staging.

## P0299 — live trainer local search, independent Train All gate (2026-10-22)

P0298 GitHub main `be13ce1` verified pushed. User screenshot/report establish **P0298 live trainer ICON VISUAL PASS** with visible list/detail art and working local skill selection, scrolling and local filter; one P0296 single-spell purchase was previously observed. The user identifies **Search and Train All NOT IMPLEMENTED**. Source confirms Search (stock) is inert text and `Visible services` is an inert category placeholder, while Train All is deliberately disabled. P0299 **PREPARED / WSL AND WOW UNVERIFIED** installs a live-only bounded case-insensitive name EditBox over the existing local search field, composes search with All/Available and scroll, retains selected service identity across hidden matches, clears focus safely on OFF, and relabels the noninteractive sidebar `Sampled skills`. Synthetic P and native APIs unchanged. Training of an excluded selection is locally disabled until filters include it again; native single-service guard remains independent. **Bulk Train All stays Blizzard-owned** pending a separately justified transaction/eligibility gate; never infer it is safe from one single-skill purchase. Full prewrite/postwrite checks and runtime search validation pending. See `docs/memory/evidence/P0299_TRAINER_LOCAL_SEARCH.md`.

## P0298 — separate live trainer icon texture layers (2026-10-22)

Verified pushed P0297 `aea974a`. User screenshot and statement establish **P0297 RUNTIME ICON VISUAL FAIL**: list and detail icon imagery nearly disappears under the live dark backplate; Blizzard native icons remain visible. The P0297 helper paints backing, image and subsequent edge textures on the same ARTWORK layer with no explicit priority. P0298 **PREPARED / STATIC AND WOW UNVERIFIED** isolates live texture layers (BACKGROUND fill, OVERLAY source art, higher OVERLAY edge) without editing native icon IDs, the reusable selected-detail painter, live selection, scrolling, filters, single-skill purchase or Blizzard controls. Synthetic P and reagent icons retain their fixture painter. If live artwork still fails, record FAIL and pursue a source-backed read-only diagnostic, not speculative recoloring. P0296 yellow-box failure, P0296 successful user-reported single-skill purchase, slider-drag deferral and the inert `Visible services` placeholder remain recorded. See `docs/memory/evidence/P0298_TRAINER_ICON_DRAW_LAYERS.md`.

## P0297 — live trainer icon backplate repair (2026-10-22)

P0296 `1a75351` verified pushed. User reports successful single-spell trainer purchase; before/after screenshot balances 1g20s58c → 1g14s58c and native available-list change corroborate one purchase (not Train All or general native replacement). **New P0296 runtime ICON VISUAL FAIL:** in the live trainer, Curse of Recklessness and Unending Breath appear as tan/yellow squares with faint icon imagery. The common live icon painter unconditionally places a filled `iconBorder` gold rectangle beneath each texture, allowing transparent/partial art to expose the fill; whether native IDs/alpha are independently at fault is UNVERIFIED. P0297 narrows the live-only painted backing to dark parchment plus four 1px gold outlines. Fixture P retains original art; no trainer source, selection, scrollbar, transaction, API, protected state or camera changes. PREPARED / WSL+WOW UNVERIFIED until user applies and tests. Current P0296 slider drag/track evidence is still unverified; `Visible services` remains inert. See `docs/memory/evidence/P0297_TRAINER_ICON_BACKPLATE.md`.

## P0296 — live trainer slider and single-service purchase trial

Prepared against verified pushed P0295 `7b1a459` on 2026-10-22. P0295 local selection has a user screenshot/runtime PASS; P0295 gold scrollbar thumb has user-reported **FAIL** (nonmoving, no click); category placeholder remains OPEN. This patch converts only the live rail to an addon-owned synchronized Slider and retains the accepted P fixture. A separate `TrainerPurchaseTrial.lua` capability-gates one physical user-initiated Train selected (TEST) click, checking live Forever six-tuple identity, cost, native service count, NPC, combat and Blizzard stock fallback before a single `BuyTrainerService` request. It never touches Train All or native selection/filter setters, does not retry, and cannot treat a successful `pcall` as training proof. Purchases/slider interactions await WoW validation. See evidence, CURRENT and D-046/D-047.

## P0295 — repair live trainer row click priority (2026-10-22)

P0294 `43802394` verified pushed. User screenshots show **RUNTIME SELECTION FAIL**: All sampled (64) / Available only (5) local filters and scrolling work, but clicking Logres skills does not change local selection or detail. P0294 drew independent wheel and row-hit siblings over the same input area without explicit priority. P0295 PREPARED / WSL AND WOW UNVERIFIED: seven row-hit frames become children of the addon-owned wheel and sit at a higher frame level; the wheel sits above inert rendered row art. Input geometry, native serviceIndex mapping, detail bindings, owner teardown, synthetic P and stock trainer remain unchanged. This frame-stack hypothesis requires WoW retest, not static success claims. The inert live sidebar `Visible services` remains an OPEN category/source UX placeholder, not real grouping. No native setter, protected mutation or purchase. See `docs/memory/evidence/P0295_TRAINER_ROW_HIT_PRIORITY.md` and `docs/memory/patches/P0295_TRAINER_ROW_HIT_PRIORITY.md`.

## P0294 — local selection and live detail binding (2026-10-21)

P0293 GitHub main `5e50fd2` verified pushed; user confirmed local All sampled/Available only filtering, seven rows and native selected-detail correspondence, but scrolling beyond seven is not conclusively verified. P0294 PREPARED / WSL AND WOW UNVERIFIED: seven narrow, live-only addon-owned click regions resolve sampled native service indices, preserve local selection through filter/scroll changes, and update reusable detail icon/name/requirements/description bindings in the accepted portrait-free landscape. Synthetic P remains inert. Blizzard trainer selection, source filters, purchase, Train All, geometry and stock controls remain unchanged. No native selection/purchase setter, polling or source reread is introduced. See `docs/memory/evidence/P0294_TRAINER_LOCAL_SELECTION.md` and `docs/memory/patches/P0294_TRAINER_LOCAL_SELECTION.md`. WoW OFF/close, empty state, click accuracy, scroll beyond seven and combat teardown require runtime proof.

## P0293 — local filtering and scrolling of captured trainer services (2026-10-21)

GitHub P0292 `a58cf78` verified. User screenshots with Blizzard's Unavailable filter OFF and ON show P0292 live source fidelity, not Logres-native filtering or scrolling. P0293 PREPARED / WSL AND WOW UNVERIFIED replaces the seven-row truncation with a bounded (64-sample maximum) one-shot catalogue and reusable seven-slot Logres painter. The only new mouse input belongs to narrow addon-owned filter, list-wheel and scroll-rail controls. "All sampled" does NOT override Blizzard's currently active source filter; Available only is a local view of the already-captured rows. Index identities, accepted parchment, source secret gates, native Trainer/Train All, selection and stock UI are preserved; no polling or native filter writes. Preview fixture is unchanged. P0285 sample-bound checker is migrated intentionally. Static tests and in-game result pending. See `docs/memory/evidence/P0293_TRAINER_LOCAL_BROWSE.md`.

## P0292 — trainer name, ability prerequisites and textual status (2026-10-21)

GitHub P0291 `0afc236` verified pushed; user runtime screenshot from `0.0.192-dev` confirms five Druid trainer skills with correct icons, ranks, level requirements, costs and selected description, with `live-read-only-visible`, three displays, no deferrals and zero reported native writes. **LIVE READ-ONLY DATA PARTIAL PASS**: Blizzard's `Wrath (Rank 2)` row includes prerequisite `Wrath (Rank 1)` absent from Logres. Logres heading remains generic; status is unclassified despite Forever's textual service type. P0292 independently reads bounded (`<=4`) ability prerequisites and safely available `UnitName("npc")`, and presents source-backed textual availability in the same mouse-inert view. Blizzard's selection, filtering, Train and Train All remain authoritative. Never use textual availability as purchase authorization. No general audit, polling, trainer purchase or visual refinement. STATIC/WSL/WOW P0292 UNVERIFIED pending checks and in-game evidence. See `docs/memory/evidence/P0292_TRAINER_INFORMATION_COMPLETENESS.md`.

## P0291 — Forever trainer six-field source correction (2026-10-21)

P0290 R2 `61838ba` verified on main; screenshot shows **LIVE 5-NAME DISPLAY PARTIAL PASS**, with icons/costs/requirements missing. Independent Blizzard Forever Mainline trainer UI source uses `name, serviceType, texture, reqLevel, serviceSubText, category = GetTrainerServiceInfo(index)`; previous Logres Classic interpretation of third/fourth returns as category/expansion was **WRONG**. P0291 prepared: independently secret-gated Forever branch copies valid texture file ID, requirement level/rank/skill, optional cost and description to the accepted read-only landscape. Classic fallback and Blizzard-owned action/stock UI retained. No numeric service enum guessing, purchase, filter or selection mutation; P/H interaction gates remain separate. WSL/WoW UNVERIFIED. Evidence: `docs/memory/evidence/P0291_FOREVER_TRAINER_DATA.md`.

## P0290 R2 — prewrite whitespace verification and EOF repair (2026-10-21)

R1 user WSL: pinned P0289 R1 baseline PASS; PREWRITE **161/161 PASS**, POSTWRITE **161/161 PASS**, final `git diff --check` FAILED (`docs/memory/CURRENT.md:38: new blank line at EOF`). R1 applier entered its rollback handler; no commit/push or WoW proof. The cause was `section()` appending an extra terminal newline at final CURRENT heading and shadow PREWRITE omitting Git whitespace validation. R2 fixes terminal newline generation, adds a candidate EOF assertion and prewrite `git diff --no-index --check` for every modified or added file. Keeps all R0/R1 failure evidence and identical native trainer Lua correction. Static/WoW results R2 pending.

## P0290 R1 — memory health limit repair (2026-10-21)

P0290 R0 failed WSL PREWRITE: user SHA verification and exact P0289 R1 baseline PASS; check suite 161, 1 failure in `check_memory_health.py` (CURRENT.md over 20,000 bytes). Refused before tracked write. R1 replaces overlong CURRENT state/history with a concise current-action summary, preserves all historical evidence in this ledger, and adds an explicit 10 KB memory-size candidate gate. Runtime source correction unchanged; WSL and WoW outcomes pending.

## P0290 — partial trainer source recovery after live-screen failure (2026-10-21)

P0289 R1 verified pushed `aee3f9d`. User `0.0.190-dev` H panel screenshot confirms both Live Trainer actions, but the live trial repeatedly returns `unsafe-or-incomplete-service-row` with displays=0 and purchases/filter/selection/geometryWrites=0. **LIVE PRESENTATION FAIL / OPEN**, row-specific source cause unproven. P0290 PREPARED / WSL AND WOW UNVERIFIED changes only guarded source copying and read-only model admission: independently ordinary service names survive unrelated field deferral, and four known probe row states render safe placeholders rather than suppressing the entire UI. No guessed numeric eligibility, native writes, reflow, purchase or polling. Existing D-046 shared renderer and D-047 stock fallback preserved. See `docs/memory/evidence/P0290_TRAINER_PARTIAL_SOURCE_RECOVERY.md`.

## P0289 R1 — repair P0289 R0 PREWRITE historical action counts (2026-10-21)

R0 verified archive and baseline but PREWRITE **FAIL: 6 of 160** linked static
checkers froze total 108 / H20, whereas the developer-panel H actions are now
110 / H22 / P35. No tracked writes; R1 candidate migrates nine checker
files in the full checker dependency graph to enforce minimum former inventory
while retaining exact 35 P previews. Native read-only trial unchanged.
WSL/WoW validation DEFERRED pending user apply. See P0289 evidence.

## P0289 — P0288 live trainer trial missing from H developer panel (2026-10-21)

Verified pushed P0288 `2e4b509`. **ASSISTANT IMPLEMENTATION/HANDOFF FAIL:** its read-only shared-landscape trial had slash `nativetrainerlive on|off` only; no `RegisterDevPanelAction` in existing H developer panel despite required in-panel validation. User explicitly flagged this. P0289 PREPARED / WSL AND WOW UNVERIFIED registers Live Trainer ON (TEST) and OFF in H and prioritizes these alongside existing H trainer skin actions on first page. No runtime source, renderer, native layout, stock transaction, selection or filter change. In WoW validate through H panel rather than another generic audit. See `docs/memory/evidence/P0289_TRAINER_LIVE_PANEL_ROUTING.md`.

## P0288 — read-only native trainer snapshot in shared landscape renderer (2026-10-21)

Verified pushed P0287 R1 `e80d2e8`, but latest user WoW diagnostic still P0286: known name/selection/wallet and numeric category type, **numeric semantic meaning still DEFERRED**. The repeated P0285–P0287 one-field audits did not deliver a usable trainer UI and P0287 R0 PREWRITE failed version-policy checker (no tracked writes). P0288 **PREPARED / WSL AND WOW UNVERIFIED** implements the bounded read-only source-to-model adapter using the same P0284 accepted 896×712 `NPCTrainerLandscape.Build/Render` and `PanelSurface.Paint`. `/logres nativetrainerlive on|off` is an explicit no-purchase visual trial. It displays live spell names, native indices, safely known costs, selected index and funds; category trainability stays unclassified, icons generic and Train/Train All disabled. Stock controls remain visible/functional; no native layouts, selection, filters, purchases, hooks or polling are changed; addon-owned panel hides on context exit/combat/world entry. See `docs/memory/evidence/P0288_TRAINER_LIVE_READONLY_TRIAL.md` and D-046/D-047.

## P0287 — raw numeric trainer category after P0286 runtime evidence (2026-10-21)

Verified pushed P0286 `cb8b756`. User's open-trainer H diagnostic from Forever 1.60.1 reads total=1, selected=1, wallet=12058, name `Enchant Chest - Minor Absorption`, and tuple types `string/string/number/number`. **NUMERIC CATEGORY SEMANTICS OPEN**, despite the documented Classic string category API. P0285/86 string-only interpretation is not applicable to this observed tuple. P0287 R0 **PREWRITE FAIL (user WSL, 1/158)**: `check_checker_version_policy.py` rejected a historical development-version literal frozen by the newly generated P0287 feature checker. ZIP and baseline passed; no tracked writes or runtime tests. P0287 R1 **PREPARED, WSL/WOW UNVERIFIED** repairs the checker only and adds a bundled-checker version gate. It captures ordinary bounded raw numeric category and expansion and optional safe cost/icon without assigning trainability; numeric rows keep status `numeric-category-unclassified` and entire source DEFERRED. No native mutation, polling, controller, stock suppression, camera, quest or accepted P preview change. See `docs/memory/evidence/P0287_TRAINER_NUMERIC_CATEGORY.md`.

## P0286 — native trainer service schema diagnosis after client negative result (2026-10-21)

Verified P0285 pushed `bbc9045`. User's current client H audit returned `total=1 selected=1 walletCopper=12058` with native APIs present and zero native writes, but row id=1 `unexpected-service-shape`: **SOURCE MODEL FAIL / OPEN**. P0285 did not record return field type signatures, so no shape hypothesis is proven. P0286 **PREPARED, WSL/WOW UNVERIFIED** retains one-shot trainer/out-of-combat/ordinary-secret gates and emits only safe type names and short ordinary category for rejected tuple returns. Any rejected sample marks the source status `service-row-shape-deferred`. No native layout, stock fallback, filtering, training, camera, quest or fixture changes. See `docs/memory/evidence/P0286_TRAINER_SERVICE_SHAPE_DEFERRAL.md`.

## P0285 — native trainer source feasibility, independent addon audit (2026-10-21)

Verified pushed P0284 `c773a94` and user screenshot: portrait-free Logres trainer P fixture visually accepted, deferred polish still OPEN. **Visual PASS is not native functionality PASS.** M highlights native control owners, but does not map stable service IDs to filtered/recycled slots, source costs or interaction permissions. ElvUI Forever's ScrollBox and `FilterDropdown` source, Aurora Classic fixed rows, Class Trainer Plus's separation of service index/filtered display position, and Skinner Forever directory were audited as external inspiration, not copied. P0285 **PREPARED, WSL/WOW UNVERIFIED** adds a one-shot bounded, secret-gated READ-ONLY service source sample through the existing H — Native Service Frame Audit. No Blizzard filter/selection/Train calls, no geometry/protected mutation, no hooks/polling. Real native service data availability, group/row identity and stock fallback remain **DEFERRED** pending client evidence. See `docs/memory/evidence/P0285_NATIVE_TRAINER_SOURCE_FEASIBILITY.md`.

## P0284 — trainer preview filters, funds and Train All (2026-10-21)

Verified pushed P0283 `b6d818b`; user screenshot and “Looks good” support **P-only VISUAL PASS** for selected vs ordinary spell hierarchy, warm parchment and no-portrait Logres design. Remaining native utility analogues — filter option, money display and Train All cost/count — are **OPEN / NOT PRESENT IN P**. P0284 **PREPARED, WSL+WOW UNVERIFIED** extends the existing pure fixture/model/renderer with synthetic Filters/Categorize, denominated Funds and a disabled Train All button. The five P component decorations use fixture-only recipes; native H continues its four mapped controls and Blizzard-owned transactions unchanged. Screen validation is required; no fabricated real funds or verified native Train All route. Single-fixture reagent-row overflow and true live adapter remain DEFERRED. See `docs/memory/evidence/P0284_TRAINER_UTILITY_PREVIEW.md`.

## P0283 — P trainer row color-state correction (2026-10-21)

Verified pushed P0282 `39acd57`; user screenshot: **VISUAL NEAR-PASS / ROW EMPHASIS FAIL**. Warm parchment layout, categories and integrated details now look very close to the approved reference, but all spells appear yellowish. Source establishes both indiscriminate `p.goldText` for every enabled name and default gold row motif for every P row. P0283 **PREPARED / WSL+WOW UNVERIFIED** adds explicit preview-only `normal`, `selected`, `disabled` wash/rule palettes and uses the SAME `paintRow` painter with optional fixture colors. Only selected row gets bright gold title/highlight; ordinary text ivory and wash neutral; disabled remains muted. Native H calls `paintRow(row, recipe)` without overrides; no Blizzard transaction, source, frame or geometry change. P visual screenshot proof still required. See `docs/memory/evidence/P0283_TRAINER_SELECTION_EMPHASIS.md`.

## P0282 — P parchment visual-fidelity correction (2026-10-21)

Verified pushed P0281 R2 `6b0501f`; user screenshot confirms the 896x712 landscape composition draws but reports **VISUAL FIDELITY FAIL**. Two full-size near-black child surfaces cover the sidebar and catalogue and can visually suppress parent-owned category labels, while P0280 selection fill creates an oversized bright brown slab. An earlier assistant recommendation to increase panel opacity was **incorrect and expressly withdrawn**; the user identifies the DARK BLOCKS as the defect. P0282 **PREPARED / WSL+WOW UNVERIFIED** replaces intrusive child washes with low-opacity warm owner artwork, keeps the shared parchment asset and geometry, adds a narrowly fixture-only recipe parameter to the existing component renderer (H native path unchanged), and fixes reagent quantity visual order. Visual acceptance requires a new P screenshot. Blizzard controls, training transactions, camera, Quest visuals and H geometry remain unchanged. Evidence: `docs/memory/evidence/P0282_TRAINER_PARCHMENT_VISUAL_FAILURE.md`.

## P0281 — complete landscape trainer fixture, after P0280 visual failure (2026-10-20)

Verified pushed P0280 `38cf5fc`. **P0281 R0 PREWRITE REFUSAL:** malformed 38-character Bootstrap hash embedded in applier; user's clean P0280 status and correct 40-character blob prove a patch artifact defect, not local source drift. No tracked files changed. R1 repaired the hash but PREWRITE ran 152 checkers and failed the newly introduced P0281 checker: it demanded `frame:EnableMouse(false)` while Lua used `f:EnableMouse(false)` in the same helper. This is a contract/source defect, not a UI runtime failure. R2 asserts created fixture frames are mouse-disabled independent of the local name. Both refusals wrote no tracked files; full R2 static and WoW validation pending. In-client screenshot and component diagnostics establish **P0280 VISUAL FAIL**: four painted controls and a free-floating small P shell do not deliver the approved landscape. P0281 first renders a complete 896×712 fixture with header, category sidebar, seven rows, selection, reagents and Train under one layout renderer, reusing shared P0278/P0280 paint paths and P0277 nine-slice. **PREPARED / WoW UNVERIFIED**; Blizzard-native H interactions, geometry, restoration and transactions remain untouched. D-046 preview acceptance is required before any guarded live adapter; native reflow viability and dynamic rows remain DEFERRED. See `docs/memory/evidence/P0281_LANDSCAPE_TRAINER_PREVIEW.md`.

## P0280 — shared trainer component styling, preview/live parity first tranche (2026-10-20)

Verified pushed P0279 R3 R1 `30e6af3`; user confirms portrait highlight Works now, newest `0.0.180-dev` diagnostics HIGHLIGHTED (highlight-visible-mapped-owner). This is scoped portrait mapping PASS, not automatic close restoration or a full trainer visual acceptance. P0280 adopts an identical addon-owned component art renderer for P fixtures and four indexed native controls (filter, selection, status, Train). Fails open for hidden/secret/protected/unavailable native controls; no native actions/text/geometry changed, no landscape reflow, no guessing about dynamic ScrollBox row identity or design-only controls. Source remains independent of ElvUI/Aurora. PREVIEW and live H appearance are WoW UNVERIFIED until user test; full PREWRITE/POSTWRITE static suite required. See `docs/memory/evidence/P0280_SHARED_TRAINER_COMPONENT_TRANCHE.md`. Existing P0274/P0275 VISUAL FAIL and P0279 R3 R0 checker failure remain authoritative historical negatives.

## P0279 R3 R1 — explicit portrait owner mapping after verified size-gate deferral (2026-10-20)

Original R3 PREWRITE refused before any tracked write: checker `27/150 check_checker_version_policy.py` flagged an exact historical dev-version literal in the new R3 contract checker; all other 149 static checks passed in user's WSL, not a runtime failure. R3 R1 removes the forbidden literal from checker source, retains the historical version in evidence, and preserves all R3 Lua/native behavior. See `docs/memory/evidence/P0279_R3_R1_PREWRITE_VERSION_POLICY_FAILURE.md`.

Verified pushed R2 `90198c5` (full `90198c5c26ca38e7a642e69e0ae5575c88ad38e4`). User's Forever `0.0.179-dev` M export returned `native-root-unavailable` before trainer availability, then twice `native-owner-outside-size-gate` with open trainer. This is not proof the parent is protected, nor that it is UIParent: its exact identity/dimensions were not exported. P0279 prior runtime also highlighted `trainer.frame` successfully, so a safe, candidate explicit overlay owner is the independently verified, ordinary unprotected visible `ClassTrainerFrame`. R3 makes that single service association declarative (`overlayOwnerPath`) and uses it ONLY if the immediate owner failed the size gate and the mapped root itself still passes the original Frame eligibility/protection/visibility/size checks. The original Texture remains the outline anchor. No global gate relaxation, native writes, hook/poll, action transaction or trainer UI reflow. R3 is not runtime accepted until WoW shows precise portrait highlighting and safe close restoration. Preserve R1 and R2 deferrals. See `docs/memory/evidence/P0279_R3_EXPLICIT_PORTRAIT_OWNER.md`.

## P0279 R2 — portrait owner gate diagnostic (2026-10-20)

Verified pushed P0279 R1 `e7c4430` (full `e7c443043fb018167bc32206e11bb5ca3bd56703`). User-provided `0.0.178-dev` M runtime shows title `trainer.title` and detail icon `trainer.detailIcon` HIGHLIGHTED, plus explicit Hide Highlight PASS. With native trainer open, `trainer.portrait` still DEFERRED (`native-owner-unverified-or-protected`); closed/unloaded portrait returns `native-root-unavailable` and is not a defect. No failure cause (protected/hidden/unavailable/dimensions) can be inferred from this combined result. This checkpoint keeps the exact native owner eligibility gate, adds only one-shot read-only reason labels on failure, and does not call native setters, add polling, relax protection, or reskin the trainer. Runtime reason unknown until next client diagnostic; previously successful mappings do not require retest. See `docs/memory/evidence/P0279_R2_PORTRAIT_OWNER_GATE.md`.

## P0279 R1 — observed mapping result and texture-owner repair (2026-10-20)

Verified pushed P0279 `7660395`; user reports most highlights worked. `0.0.177-dev` diagnostic export shows nine trainer HIGHLIGHTED, with texture portrait `overlay-anchor-deferred`, title/detail-icon outdated native globals unavailable, dynamic row identity DEFERRED and five explicit design-only UNMAPPED. Earlier root-unavailable attempts occurred before the native trainer loaded. The portrait failure is narrow: attempting to parent an addon Frame to a Blizzard Texture, which is not a Frame. R1 parents the mouse-inert addon outline to the eligible native Frame owner while keeping its anchor on the original Region; no native texture, geometry, action or owner is mutated. New paths `ClassTrainerFrameTitleText` and `ClassTrainerFrameSkillStepButton.icon` are upstream SOURCE_CANDIDATES, Forever runtime UNVERIFIED. M logs distinguish HIGHLIGHTED, UNMAPPED and DEFERRED reasons. All 9 prior successful mappings remain positive scoped evidence; outstanding row, Hide Highlight and UI layering remain OPEN. See `docs/memory/evidence/P0279_R1_MAPPING_RUNTIME_RECONCILIATION.md`.

## P0279 — durable service element index / M mapping verification (2026-10-20)

Verified pushed P0278 R1 `41826a9`; user-reported visual progress is PARTIAL, not final landscape trainer acceptance. Approved Enchanting landscape composition is a DESIGN TARGET. Before further native reskinning, P0279 adds declarative trainer/merchant/flight and future NPC service role-to-native candidate index (`Quest/ServiceElementIndex.lua`, `docs/ui/SERVICE_ELEMENT_MAPPING_INDEX.md`) and dedicated **M — UI Mapping** developer tab. Each entry records upstream/Logres source and SOURCE_CANDIDATE or UNMAPPED. M inspector resolves only ordinary, unprotected, shown native elements out of combat, draws removable mouse-inert addon-owned outlines, saves PASS/DEFERRED diagnostic evidence. Hide clears ONLY addon overlay; Blizzard controls/transactions unchanged. Dynamic Forever ScrollBox row identity and design-only sidebar/search/reagents/Train All remain DEFERRED/UNMAPPED. Global HUD/native overlap deferred to shared UI layering refinement. Full WSL and WoW verification pending. See `docs/memory/evidence/P0279_SERVICE_MAPPING_INDEX_AND_INSPECTOR.md`.

## P0278 R1 — historical trainer TOC assertion PREWRITE failure (2026-10-20)

User WSL P0278 R0: artifact SHA-256 verified; extraction succeeded; exact P0277 baseline, candidate memory/architecture and whitespace passed. Full PREWRITE 146 checker scan reported 1 failure: `check_p0276_r1_native_trainer_skin_contract.py` checker 109 required `NativeTrainerRegionAudit.lua` immediately followed by `NativeTrainerSkin.lua`, which rejected intentional insertion of `TrainerMotif.lua`. **R0 wrote no tracked files.** R1 updates the historical checker to preserve ordering without accidental adjacency, while new P0278 checker requires motif-before-skin; status remains WSL/WoW UNVERIFIED. No native behavior, protected actions or camera changed by this repair. See `docs/memory/evidence/P0278_R1_PREWRITE_ORDER_FAILURE.md`.

## P0278 — source-guided Forever trainer ScrollBox/row motif (2026-10-20)

Verified pushed P0277 `f042f311`; user screenshot of real Enchanting trainer shows a mostly BLACK Blizzard frame, not accepted Logres visual identity (**VISUAL FAIL**). ElvUI's Forever trainer skin addresses `.ScrollBox` and rows using `ForEachFrame`; Aurora Classic uses a structurally different fixed-index row template. Original P0278 `TrainerMotif.lua` paints mouse-inert, addon-owned ScrollBox parchment/rules and per-row gold accents with parameterized shared Logres palette. It never writes Blizzard control/geometry/transactions. H ON requires supported ordinary, unprotected ScrollBox and at least one row and otherwise rolls back stock, with explicit DEFERRED rather than a half-applied root skin. P preview draws the same row painter on inert fixtures. Row recycling proof OPEN; no polling/update hooks or landscape reflow. WSL static gate and WoW visuals/restore UNVERIFIED. Source code studied, not copied. See `docs/memory/evidence/P0278_FOREVER_TRAINER_MOTIF.md`.

## P0277 — shared panel art with separate Quest/Trainer parameters (2026-10-20)

Verified P0276 R4 pushed `b01cecf`; user's screenshots show two incompatible placements and independent painters despite the same texture asset. The prior assistant representation that sharing assets meant D-046 component parity was INCORRECT. New `UI/PanelSurface.lua` provides configurable stretch/nine-slice background and divider; quest and trainer each load their own geometry/input file; Logres Theme remains common visual vocabulary. Preserves accepted Quest position and stock native trainer controls/transactions, and does not claim native skin runtime success. Full WSL/WoW validation remains UNVERIFIED. See `docs/memory/evidence/P0277_PARAMETERIZED_PANEL_SURFACE.md`.

## P0276 R4 — R3 memory health PREWRITE failure (2026-10-20)

R3 shadow suite executed 144 checks and reported only 1 failure: `check_memory_health.py` rejected a generated handoff lacking `CURRENT.md` (checker 55/144). R3 wrote no tracked files. R4 fixes the exact handoff contract, adds a candidate preflight guard and preserves R0 byte-exact baseline reconciliation. R1/R2/R3 failures remain OPEN historical evidence; new WSL static and WoW runtime/visual checks remain UNVERIFIED. See `docs/memory/evidence/P0276_R4_MEMORY_HEALTH_FAILURE.md`.

## P0276 R3 — PREWRITE static checker self-mismatch (2026-10-20)

User R2 run: exact local R0 accepted, PREWRITE hygiene passed, checker 109/144 FAILED. Obsolete checker required unsafe `region ~= nil and ordinary(region)` while Lua and a later checker assertion correctly require ordinary-first. **R2 not installed; no WoW PASS**. R3 reconciles token, validates source/contract parity and collects ALL checker errors; R1/R2 workflow failures retained. WSL + in-client acceptance remain pending. See `docs/memory/evidence/P0276_R3_CHECKER_SELF_MISMATCH.md`.

## P0276 R2 — local guarded baseline reconciliation (2026-10-20)

P0276 R2 resolves a local-baseline guard mismatch: the R1 applier was designed only for clean P0275 even when an exact R0 local candidate may already be present. The observed R1 attempt refused on 13 tracked changes before making any writes. R2 also corrects the native texture creation call signature and guards a secret-capable region before nil comparison. R2 independently reconstructs R0 from pinned P0275 and permits upgrade only when every previous patch-owned file matches exactly, with no staged/unrelated tracked changes. WoW visual and runtime acceptance remain PENDING.

## P0276 R1 — native trainer skin / dedicated developer controls (2026-10-20)

Verified pushed P0275 `75e8024` visually FAILED: giant nine-slice wrapper leaves a native opaque trainer in an empty shell. Previous P0276 R0 diagnostic ZIP was uninstalled in reported WSL attempt and omitted dedicated tester controls — **assistant workflow FAILURE**, superseded by R1. R1 retires wrapper; P **Trainer Skin Art Preview** uses the exact same bounded nine-slice renderer as live; new H **Trainer Skin ON (TEST)** and **Trainer Skin OFF** opt into reversible native ClassTrainerFrame root decorative BACKGROUND/BORDER alpha snapshots only, with no geometry writes, no native child input/transaction edits and out-of-combat/unprotected gating. H now paginates without deleting its existing 18 actions. Existing H native frame audit becomes a read-only trainer region inventory. P0274/P0275 failure evidence retained. WSL and WoW visual safety/results PENDING. **Landscape reflow not authorized yet**. See `docs/memory/evidence/P0276_R1_TRAINER_SKIN_VISUAL_TRIAL.md`.

## P0276 — P0275 visual FAIL; native trainer read-only region feasibility (2026-10-19)

Verified pushed P0275 `75e8024`; user's trainer screenshot proves the large 640x540 additive quest-art shell produces a disjoint, empty wrapper around an opaque Blizzard trainer. **P0275 VISUAL FAIL**. P0274 small accent was visually insufficient despite activation counters. P0276 removes all live additive art (retired API shim) and extends existing H native frame audit with bounded secret-safe reads of actual Forever trainer controls and up to 16 direct regions, only while an ordinary unprotected trainer is open and out of combat. Blizzard lists, filters, money, Train, restoration and transaction machinery remain intact. No geometry, alpha, texture or hook writes. Historical P0274/P0275 negative records retained and checker contracts migrated; external Aurora/ElvUI patterns are evidence only. WSL shadow/postwrite and in-game runtime acceptance remain UNVERIFIED. In-client diagnostic controls + screenshot are required before any integrated native reskin or landscape layout. D-046/D-047; see `docs/memory/evidence/P0276_NATIVE_TRAINER_FEASIBILITY.md`.

## P0275 — actual quest-art merchant/trainer shell (2026-10-19)

Verified P0274 pushed `ac3f199`; user screenshot shows tiny accent visually insufficient. Subsequent 0.0.172-dev counters `accentShows=3`, `accentHides=2`, `accentFailures=0` prove activation, **not visual fidelity**. P0275 replaces ornament with 640x540 nine-slice true quest narrative panel + divider behind native merchant/trainer when opt-in placement is active. Native opaque core and all Blizzard controls stay visible, unmodified; panel uses BACKGROUND strata, mouse-disabled, restores on OFF/close. No native child resizing/reparenting/filter/search/spend logic, no gossip visual change, camera/other services frozen. Full 142 checker shadow/postwrite plus WoW panel-only screenshot required. P0272 original WSL proof still unavailable. See P0275 evidence.

## P0274 — additive native merchant/trainer accent; P0273 runtime accepted (2026-10-19)

Verified pushed P0273 `591ed52`; 0.0.171-dev client screenshots and saved diagnostics confirm native gossip/trainer centered, 3 starts/3 restores, gossip 2/2, autoDeferred=0, failures=0, pending=false, no native transaction, Run All complete with no reported FAIL. No separate panel-closed cosmetic validation. P0274 introduces one addon-owned, mouse-disabled gold accent on real merchant/trainer frames only while opted-in native placement is active, using the same restoration controller. Stock controls/textures/transactions stay Blizzard-owned; decoration failure is fail-open and separately counted; native gossip remains stock fallback. **Next** gated live gossip source/action adapter to existing D-046 Logres renderer; previews alone do NOT authorize native gossip action ownership. No camera, flight, bank or auction edits. WSL 141 checker and WoW runtime checks pending. P0272 original WSL static proof still unknown; do not fabricate. See P0274 evidence.

## P0273 — native gossip-to-service placement continuity and P0272 record repair (2026-10-19)

Verified remote main `c5ef384` contains 0.0.170-dev P0272 opt-in AUTO controller; 0.0.170-dev client diagnostics show 2 starts/2 restores/0 failures, while user screenshots show stock-left GossipFrame before centered ClassTrainerFrame. Type 3 gossip omitted from P0272 CANDIDATES: observed discontinuity OPEN. P0273 adds gossip using the same P0271/P0272 guarded anchor snapshot, OnHide, transition and OFF restoration; retains actual Blizzard gossip/service input, transaction and camera ownership. H panel action count unchanged 105/18/34. Native gossip movement runtime UNVERIFIED; use existing H AUTO TEST and 0 Run All. **Repo integrity finding:** P0272 runtime was pushed in commit labeled P0271, without original P0272 checker/evidence/patch record/manifest; P0273 restores missing checker/records with honest provenance; original generated manifest and original WSL gate remain UNVERIFIED. See `docs/memory/evidence/P0273_NATIVE_GOSSIP_CONTINUITY.md`.

## P0272 — opt-in automatic native service handoff (2026-10-19)

Verified P0271 main `993d9fb`, user merchant/trainer screenshots and 0.0.169-dev diagnostics: real native manual center/restore worked, starts=3 restores=3 native-hide=2 failures=0; Run All no reported FAIL. This is **not automatic positioning proof**. P0272 reuses the same guarded P0271 controller, adding an opt-in H AUTO ON/OFF TEST. Event-driven addon-owned interaction state and a scoped native OnShow hook trigger the same reversible merchant/trainer trial, with native OnHide/interaction-end/auto-OFF restoration. No polling, transaction/UI ownership expansion, permanent automatic default, bank/auction/flight move, camera edit or unrelated hooks. `TaxiFrame` present/unprotected in screenshot is frame metadata only. Historical P0270 R0 checker regression and P0268 D-047 deviation remain in their records. 139+ static checks + WoW auto lifecycle validation required. See `docs/memory/evidence/P0272_NATIVE_AUTO_HANDOFF.md`.

## P0271 — native service positioning trial and flight alias (2026-10-19)

Verified pushed P0270 `b33fdf6`, 0.0.168-dev metadata-only evidence: native MerchantFrame, ClassTrainerFrame, BankFrame and AuctionHouseFrame load, unprotected with GetPoint/SetPoint present; FlightMapFrame still not-loaded at a Flight Master (type=6); bank=67, auction=21. **Methods alone are not permission for mutation.** P0271 adds an explicit H TEST toggle for reversible whole-frame centering **merchant/trainer only**, gated on current addon-owned normalized context, `IsProtected`/`IsShown` safely readable, noncombat, complete opaque native anchor snapshot and restoration hook. OnHide restores, combat defers event-only. No automatic styling/move, no native child mutation, no transactions, no camera change. Add TaxiFrame to P0270 **read-only** alias audit; unknown until observed. Bank/auction/flight stay stock. All P0256/P0261/P0269/P0270 gallery contracts synchronized 105 total, P34, H18. P0271 runtime evidence pending; failure to restore/taint is a real failure. See `docs/memory/evidence/P0271_NATIVE_SERVICE_PLACEMENT_TRIAL.md`.

## P0270 — native service frame capability audit (2026-10-19)

Verified pushed P0269 `1588fb9` and user's 0.0.167-dev diagnostics: mock catalogue removal visually accepted, H policy reports Blizzard native ownership/mutations=0, Quest Dialogue and Offer Controls scoped PASS, 0 Run All no reported FAIL. However P0269 is **source-only** and does not establish real Blizzard frame availability, layout, protected status or styling safety. P0270 builds one on-demand, read-only H frame metadata audit for gossip, merchant/repairs/sales, trainer, flight, bank, auction, stable, tabard. It distinguishes unknown/restricted/lazy-loaded, checks only method presence and guarded IsProtected metadata; does NOT invoke SetPoint/GetPoint, IsShown, purchase/training/flight, protected mutation, timer, hook, polling, or change accepted camera. Frame identity and safe styling still OPEN until client verification. User need not travel; unavailable trainer/other NPC evidence is DEFERRED. No fake service preview. See `docs/memory/evidence/P0270_NATIVE_FRAME_CAPABILITY_AUDIT.md`.

## P0269 — D-047 native-service ownership restoration (2026-10-19)

Verified pushed main P0268 `53fe8ae`. User confirms 0.0.166-dev synthetic previews worked and provided F/H/Run All PASS within tested scope, but objected to replacing Blizzard merchant/trainer/service interfaces with Logres purchase quantity, filters, repairs or Sell Junk. Accepted D-047 already forbids rebuilding complete transaction UI when stock works. **ASSISTANT DESIGN FAILURE**: prioritized expanding a speculative P0268 mock catalogue rather than adhering to D-047. P0269 removes those four P demo actions/model/preview confirmations, retains actual NPC generic/quest/reward UI, adds read-only source-only native-service ownership policy and H action. Merchant/buy/sell/buyback/repair/Sell Junk, trainer filters/learning, flight travel, bank, auction are Blizzard-owned; optional Logres styling/positioning is UNVERIFIED pending safe in-client capability proof, not silently declared achieved. No Blizzard-frame mutation, camera, protected inputs, native transactions or quest 237 changes. Historical P0268 evidence retained. See `docs/memory/evidence/P0269_D047_NATIVE_SERVICE_RESET.md`.

## P0268 — multi-service catalogue states and symmetric header clearance (2026-10-19)

Verified pushed `main` P0267 `8e1e6f8`. User reports all P0267 interaction tests work, with 0.0.165-dev diagnostics showing option clicks=11/branches=8/backs=4/pageMoves=2/nativeActions=0, Goodbye=8, F/H/Run All PASS. Screenshot still shows Back/Goodbye intersect panel corner art at x inset 21px; this is OPEN visual evidence. P0268 integrates four authored service models (merchant 8 rows, trainer 6, flight 7, unavailable) via ONE shared `ServiceCatalogModel -> NPCOptionSession -> NPCOptionList` path: price/requirements, list paging, quote inspection, Back, inert confirmation result and safe Blizzard fallback. Preview-only confirmations can never invoke gameplay. Symmetric 45px inset with same vertical header location; historical checkers retain clearance/safety enforcement. Client runtime unverified until screenshot and P/F/H/0 tests. No protected transaction, stock action or camera change; quest 237 reserved. See `docs/memory/evidence/P0268_MULTI_SERVICE_CATALOGUE.md`.

## P0267 — combined NPC header navigation and one-step exit correction (2026-10-19)

Verified pushed main `2270e84` contains P0266. New user screenshot shows Back directly above/over narrative `1/2` paginator at lower center, while Goodbye is top-right. User accepts other tested buttons, but Farewell navigates to a redundant farewell screen instead of leaving, requiring another click. `0.0.164-dev` diagnostics show 20 branches, 14 Back actions, 10 Goodbye actions, no native option actions; F/H and Run All pass the checks actually run. P0267 aligns Back at upper-left (matching existing top-right Goodbye), keeps both paginator families in their existing bottom rails, and routes Farewell/Leave the watch to controller-owned Goodbye with one click. Preserve native stock restoration and untouched camera/claim behavior. P0266 is scoped functional PASS with remaining layout/semantic UX FAIL; P0267 runtime awaits explicit visual proof. See `docs/memory/evidence/P0267_NPC_NAVIGATION_AND_EXIT.md`.

## P0266 N6 — P0265 UI/session runtime failure and bundled correction (2026-10-19)

**Verified main `99c7294` contains P0265.** User screenshot at `0.0.163-dev` Services: 3rd option row near/overlaps `Options 1/2` pager and nav. User cannot return to original branch choices after selecting an option; no Goodbye across shared Logres NPC dialogue/reward previews. P0265 is PUSHED but user-visible RUNTIME FAIL, not accepted merely because preview commands show PASS. Root cause: `UI/OptionList.lua` originally hides entire frame during nonfinal narrative pages, removing Back along with choices; separate option/footer lanes insufficient (`y=-353` last row, `y=-351` pager, `y=-373` nav). P0266 moves pager to y=-391 and nav to y=-423, maintains Back on all narrative pages, remembers root navigation returns, and adds one universal shared-dialogue Goodbye that passes through existing HidePresentation/stock restoration. Synthetic actions inert; all native gossip, claims, transactions, camera/DynamicCam files frozen. Static candidate and WoW validation separate. See P0266 evidence.

## P0265 N5 — combined NPC interaction previews (2026-10-19)

Verified P0264 pushed `6b3ed96`, with user-observed reward-choice selection behavior and `0.0.162-dev` diagnostics (8 authored choice clicks, PASS quest/offer, native calls none). User explicitly requires larger coherent functional patches. P0265 introduces shared source-independent OptionModel/OptionList/OptionSession and FOUR P-tab experiences in one runtime checkpoint: branch/Back with long narrative, 7 service information choices, 11-entry option list with paging and back-to-page, and disabled/locked conditions. F read-only diagnostic audit; former P0256 gallery counts updated. Static shadow suite and in-client visual proof pending. Real gossip selection, bank/auction transactions, choice claiming, camera modifications remain unimplemented/deferred. Evidence: `docs/memory/evidence/P0265_NPC_OPTION_SESSION.md`.

## P0264 N4 — functional multiple-reward preview selection (2026-10-18)

Verified P0263 pushed `373c82b`. User `0.0.161-dev` export shows P tab previews and diagnostic checks PASS but reports **Multiple cards cannot be clicked** and no visible advancement. Root cause: `RewardVisual.lua` used mouse-disabled `Frame` cards. P0264 combines synthetic choice input on shared Button rows, renderer highlight, controller ownership/preview-only gates, choice-aware inert completion feedback, reset behavior, diagnostics and full-source checker in ONE patch. Live choice cards remain mouse-disabled and Blizzard owns native selection/claim; camera, native stock controllers and quest237 frozen. WSL / WoW regression pending. See `docs/memory/evidence/P0264_PREVIEW_REWARD_CHOICE.md`.

## P0263 N3 — shared decision-button visual extraction (2026-10-18)

GitHub `main` `36d43f6` verified P0262 pushed. User confirms long/short/generic narrative and Single/Multiple reward preview appearances, bidirectional page navigation and final-page action placement all expected. `0.0.160-dev` Quest Dialogue/Offer Controls/Run All exports PASS, with action click `preview-only` and no production probe call. **P0262 SCOPED VISUAL PASS**, not live quest claiming or all gameplay/camera contexts. P0263 relocates the ORIGINAL two shared Accept/Decline/Complete visual factory and cosmetic color/hover/press callbacks into `UI/DecisionVisual.lua`, with no new UI elements. `Dialogue.lua` continues to own all `OnClick` and action routing plus existing page geometry. No camera/native controllers/QuestieDB changed. N3 candidate needs full static and P-tab visual checks; generic option action fixtures and N4 integration remain pending. P0262 R0 static-checker failure remains historical. Evidence: `docs/memory/evidence/P0263_N3_DECISION_VISUAL_EXTRACTION.md`.

## P0262 N2 — shared narrative pagination view extraction (2026-10-18)

**R0 STATIC FAIL / NO TRACKED WRITE:** the P0255 quest action checker still required `-115,78` and `-115,17` page-indicator positions inside Dialogue.lua after they were moved verbatim into the shared painter. R1 follows both positions and ownership gates into the actual renderer; other P0255 action and stock safety checks retained.

Verified P0261 pushed `b439d4f`; user reports the five P-tab narrative/reward previews work as expected (scoped visual PASS). P0262 mechanically extracts page building and text/indicator painting from `Quest/Dialogue.lua` into `UI/NarrativePages.lua`; the exact production/preview `PresentText` path stays shared. Page-frame creation, geometry, offer/completion state, native restoration and **all camera source** remain unchanged. Historical P0130/P0254 checkers follow the relocated visual rail, and the new P0262 checker guards equivalence and safety. RUNTIME UNVERIFIED until P-tab long/short/generic and Single/Multiple reward tests, optional F/H diagnostic checks and no camera regression. No in-game action is required beyond existing inert previews. No bank/auction/native claim work. Details: `docs/memory/evidence/P0262_N2_NARRATIVE_PAGE_EXTRACTION.md`.

## P0261 N1 — narrative and decision model parity (2026-10-18)

Verified P0260 `1251434` pushed. First narrow modularity extraction: `Quest/NarrativeModel.lua` holds source-independent authored long/short/generic fixtures and plain narrative/visual decision fields; the live quest offer uses the same model before reaching the **unchanged** `QuestDialogue:PresentText` frame renderer. Short offer and generic text-only preview actions join P tab; existing long and reward fixtures stay available. Generic selection is NOT implemented and no false buttons are drawn. No changes to stock offer suppression, quest action probes, completion/claim, native frames, camera source, DynamicCam configuration or camera event handling. Full static shadow suite and WoW preview regression are REQUIRED; no client PASS yet. Source audit and all-NPC feasibility remain OPEN for later slices. Evidence `docs/memory/evidence/P0261_N1_NARRATIVE_MODEL.md`.

## P0260 — comprehensive UI/NPC modularity source audit (2026-10-18)

Verified `main` `669ec77` contains P0259 D-047. Docs-only P0260 inventories all 56 addon Lua modules by domain (with targeted source review), 54 provisional NPC interaction variants, current shared renderers and preview gaps, data/action/stock boundaries, and the separation between `Core/State` interaction type and existing camera frame/event predicates. **Result: PARTIALLY MODULAR.** Real reusable `Quest/RewardModel.lua` plus `RewardVisual.lua` exist, while `Quest/Dialogue.lua` still combines narrative, paging, source reads and action presentation. There is no shared NPC-session/service/catalog implementation yet. **Camera is explicitly FROZEN; no `Logres/Camera/*.lua` changes or revised DynamicCam behavior.** Proposed narrow next work is N1 plain narrative/decision model + deterministic read-only preview fixture contract, with no gameplay mutations. Bank/auction remain deferred to the POST-modularity feasibility assessment, not ruled out. No WoW runtime change/test is claimed. Read `docs/memory/evidence/P0260_MODULARITY_SOURCE_AUDIT.md` and `P0260_ALL_NPC_INTERACTION_ATLAS.md`; preserve quest 237, native claim flash and other OPEN bugs.

## P0259 — accepted modularity-first all-NPC program (2026-10-18)

GitHub `main` `edec5eb` verifies P0258 pushed; the user reports Multiple reward preview looks good. **D-047 accepted:** comprehensive scope covers ALL NPC interactions; prioritize a cohesive DynamicCam NPC-session/camera experience and consistent Logres styling over unnecessary full Blizzard UI reimplementation. Use preview-first D-046 components, preserving live adapters, safeguarded transactions and fail-open stock UI; native-backed presentation and hybrid integration are valid endpoints. Banks and auction houses remain **DEFERRED PENDING POST-MODULARITY ASSESSMENT**, not rejected. Mandatory order: **P0259 durable memory -> P0260 source modularity audit -> evidence-led modularity extraction/fixes -> post-modularity feasibility reranking**. The audit must separate visual complexity, transactional safety, immersion benefit, and cost; don't assume every NPC service exists in Forever. No runtime code changed in P0259. See `docs/memory/decisions/D-047_SELECTIVE_NPC_PRESENTATION_AND_MODULARITY.md` and `docs/memory/evidence/P0259_NPC_MODULARITY_SEQUENCE.md`. Real reward choices/claims, native frame flash and unspecified gameplay bugs remain OPEN/deferred.

## P0258 — multiple-reward preview action parity (2026-10-18)

Verified pushed P0257 `94635d3`. New user screenshot shows Multi sample four reward/choice cards correctly but unnecessary “Choose and complete in Blizzard quest window” footer and no Complete Quest visual. The user accepts other previews and requests the **same in-panel Complete Quest preview as Single**, with no extra text. P0258 updates only the Multi fixture and preview contract; both synthetic modes now use `action="preview-complete"` / `1050 XP | 7s`, retaining three non-interactive CHOICE cards. The existing shared view/button and preview-only click interception are unchanged. Actual multiple-choice selection/claim remains Blizzard-owned; native fallback/flash OPEN, quest237 reserved. **RUNTIME UNVERIFIED**; full D-046 preview coverage and NPC variants still OPEN. See `docs/memory/evidence/P0258_MULTI_PREVIEW_ACTION_PARITY.md`.

## P0257 — preview-first universal UI model pipeline; quest rewards first (2026-10-18)

Verified pushed P0256 `23307aa`. User screenshots show functional P tab and visually correct in-panel Accept/Decline preview but incorrect Single/Multiple reward preview parity: Single lacks the production Complete Quest control and both sample footers contain Blizzard guidance. P0257 adds separate fixture/guarded live reward models consumed by the same `RewardVisual:Present` view; Single uses the real in-panel Accept/Complete button as a **preview-only** interaction; Multiple remains non-interactive with stock choice fallback. D-046 makes preview-first modular source/model/view/controller mandatory for **every** Logres-owned UI element, with full domain coverage still OPEN. No native action or stock suppression modification. Quest237 reserved; actual claim and native flash unverified/OPEN. **P0257 RUNTIME UNVERIFIED**.

## P0256 — project-wide central visual preview gallery (2026-10-18)

P0255 pushed `fc74e14` (checked GitHub). **User requirement:** every Logres UI element needs a reproducible developer preview and **all preview controls must be collected in one new tab**. The current 94 action registry includes 26 visual previews scattered across phases, with at least 2 existing HUD preview commands lacking panel buttons. P0256 adds paginated P — Previews tab, migrating those 26 and registering the 2 HUD controls without changing game action semantics. Inventory and missing previews across every UI area are recorded in `docs/memory/evidence/P0256_UNIVERSAL_PREVIEW_GALLERY.md`; universal visual coverage remains OPEN, with NPC dialogue first. Recent user screenshot version `0.0.154-dev` predates pushed P0255 `0.0.155-dev`, so P0255 offer placement remains RUNTIME UNVERIFIED, not automatically FAIL/PASS. Native claim flash remains OPEN; user found many additional unspecified bugs in 20 min of play (DETAILS PENDING). No claim or protected-state change, quest 237 reserved. **P0256 RUNTIME UNVERIFIED**.

## P0255 — final-page quest actions and in-panel Accept/Decline (2026-10-18)

Verified pushed P0254 `2a7bc5d`, user screenshot of `0.0.154-dev` and “Much better!”: **Complete Quest inside panel VISUAL PASS (scoped)**, quest 237 preserved. Newly reported: completion rewards/action appear before narrative page 2/2; Accept/Decline remain below the panel. P0255 stages only addon-owned UI visibility and quest-offer layout corrections, without touching native claim logic. **RUNTIME UNVERIFIED**. The reported sub-second Blizzard reward-frame flash after Complete Quest is **OPEN**; code restores native frame before dispatching its handler as a safety invariant. Do not apply a timer/polling or conceal native controls without evidence and a safe replacement. See `docs/memory/evidence/P0255_FINAL_PAGE_AND_OFFER_ACTIONS.md`.

## P0254 — shared Complete Quest action outside the narrative panel (2026-10-18)

Verified pushed P0253 `3c0a017`, but user reports **visual still unchanged; P0253 VISUAL FAIL**. Source root geometry puts the shared Accept button ~26px below the reward panel over terrain. P0254 moves that same button within the narrative only after successful guarded stock suppression, shifts completion page controls to lower right, restores original offer position, and reserves panel height for zero-card rewards. No new visual asset, claim routing or native mutation. **RUNTIME UNVERIFIED**. Preserve quest 237; no claims. Evidence `docs/memory/evidence/P0254_COMPLETION_PANEL_ALIGNMENT.md`.

## P0253 — original Accept frame reuse; P0252 visual failure (2026-10-18)

Verified pushed P0252 `34274dc`: screenshot of reserved quest 237 confirms its dynamic reward card and XP/7 silver, duplicate instruction removed, but single Complete Quest action remains visually detached. **P0252 visual FAIL**, despite successful static changes. P0253 removes the separately created completion frame/button and reuses the actual Accept object and offer root, with guarded completion routing, exact same art and original offer restoration. Native claim logic and multi-choice fallback unchanged; final claim remains DEFERRED and quest 237 must not be completed. **P0253 runtime UNVERIFIED** pending offer/complete visual and OFF/ON validation. Evidence: `docs/memory/evidence/P0253_ACCEPT_CONTROL_REUSE.md`.

## P0252 — Complete Quest visual parity and P0251 R3 scoped acceptance (2026-10-18)

GitHub main `45d4654` confirms P0251 R3 pushed. Uploaded `0.0.151-dev`/load334 diagnostics and user "no issues" report: live quest237 completion is shown and native reward controls suppressed with captured snapshot after Immersion OFF→ON; `clicks=0 claimCalls=0`. **P0251 R3 restoration PASS (scoped)**; protected final claim and selectable reward selection remain UNTESTED/DEFERRED. User observes that Complete Quest still lacks visual coherence with the already-proven Accept/Decline button despite sharing its factory; the extra "Complete Quest below" reward footer is redundant. P0252 adjusts only completion rule draw layer and action-panel gap, removes that line only when Logres has a guarded actionable button, and keeps stock-owned guidance on all fallbacks. **P0252 visual runtime UNVERIFIED** until WoW test. Do not complete reserved quest 237. Evidence: `docs/memory/evidence/P0252_COMPLETION_ACTION_VISUAL.md`.

## P0251 R3 — quest completion Immersion OFF/ON recovery (2026-10-18)

User-provided screenshots and exported SavedVariables for `0.0.150-dev`/load332: natural quest 237, `questdialogue completioncontrol` reports `applied=true shown=true snapshot=true reason=applied clicks=0 claimCalls=0`. Blizzard was suppressed with Logres Complete Quest shown; after Immersion OFF, native Blizzard QuestFrame and Complete Quest control visibly returned. After Immersion ON, Logres panel did not return despite the same native completion being open. **RUNTIME FAIL (scope: toggling ON)**. Source cause: P0251 `HidePresentation()` clears `completionActive`; `ApplyPreferences()` re-presents only `activeDetail` quest offers, not completions, and ON does not emit another `QUEST_COMPLETE`. R3 caches an ordinary completion identity, requires native reward frame shown and a matching current ordinary quest identity before re-presenting, discards stale cache on lifecycle exit, preserves real event count, and promotes the existing button/underline layer. This is a proposed code correction, **runtime UNVERIFIED**. Claim clicks remain zero; the user explicitly retains quest 237. Remote GitHub main was P0250 `c17ef52` during R3 preparation, not a verified pushed P0251.

## P0251 — guarded quest completion control candidate (2026-10-18)

Verified `main` P0250 `c17ef52` and user live quest 237 screenshot `0.0.149-dev`/load330 show exact matching Logres/Blizzard Lesser Healing Potion x3, 1050 XP and 7s. This is scoped **live single guaranteed-item portrait presentation PASS**. User explicitly keeps quest uncompleted as a test fixture. P0251 adds Logres-styled Complete Quest button and capability-gated stock suppression, using the native reward completion handler only after complete native restoration and only for zero-choice/zero-payment ordinary nonprotected quests. Runtime and click execution UNVERIFIED; click must not be tested on quest 237. Native stock remains in place on any unsupported or secret-capable gate, and for all selectable/expensive completions. The earlier P0248 failures and intermittent reward name remain recorded.

## P0250 — P0249 preview runtime acceptance (2026-10-18)

Verified GitHub `main` P0249 `aaee288` and user-provided WoW `0.0.149-dev` / loadCount 328 screenshot plus diagnostics. Phase F `/logres questrewardpreview single` **PASS** (portrait, name, x3, sample 1050 XP / 7s) and `questrewardpreview multi` **PASS** (four cards, two columns, three `CHOICE` labels and x2 count). `questdialoguecheck` **PASS** with `shown=true`, `presentationReason=reward-preview`, `error=nil`. Therefore P0249 constructor-method repair is **RUNTIME ACCEPTED for synthetic preview rendering only**, correcting P0248's documented `Dialogue.lua:1258` error. Synthetic previews are not natural quest evidence; `rewardvisual cards=0` in quest dialogue diagnostic remains CANDIDATE, not an actual reward-source failure or live PASS. The developer panel obscures the right column in the screenshot; no independent intrinsic-clipping failure is established. Live guaranteed and selectable reward parity, native choice/claim behavior, previous intermittent missing name, and a fresh Phase 0 full-suite run remain OPEN/DEFERRED. See `docs/memory/evidence/P0250_REWARD_PREVIEW_RUNTIME_ACCEPTANCE.md`. Next: record scoped acceptance and await naturally available quest evidence or a distinct user-directed visual polish task, without requiring contrived gameplay.

## P0249 — Reward portrait runtime constructor repair (2026-10-18)

Verified GitHub `main` P0248 `cfd67be` (`0.0.148-dev`) was exercised in WoW loadCount 326. The exported diagnostic records `/logres questrewardpreview single` and `/logres questrewardpreview multi` both throwing `Dialogue.lua:1258: attempt to call a nil value`; after the failures, `questdialogue rewardvisual: CANDIDATE (cards=0 overflow=false stock=retained)`. This is a real P0248 runtime **FAIL**, not a passed preview. Diagnosis from the pushed source: `RewardVisual.New()` returned a plain `{root, objectiveText, slots}` table, whereas `Reset` and `Present` live on `Visual`; `PresentText` called `self.rewardVisual:Reset()` and failed. P0249 adds instance method lookup via `{ __index = Visual }` without changing reward source, choice/claim ownership, or geometry. A new static regression contract guards this invariant. R0/R1 prewrite failures and P0248 R2 runtime failure remain in evidence. P0249 runtime **UNVERIFIED**; next validate both synthetic previews and Quest Dialogue Check, without seeking a contrived quest. Earlier intermittent item-name failure and live multiple-choice parity remain OPEN/DEFERRED.

## P0248 R2 — Dynamic Logres reward portraits (2026-10-18)

Verified P0247 main `0f2d605`, 0.0.147-dev/load324 screenshot and Quest Dialogue Check: ordinary quest 237 `Lesser Healing Potion x3`, XP 1050, money 7s matching Blizzard; `gate=name-ordinary`, requests=0; accepted ordinary-source output, **not** proof item-data cache recovery. User wants Logres-consistent item portrait UI and dynamic multiple rewards. P0248 candidate builds up to six read-only source-derived item cards with icon, name, stack count, CHOICE label, XP/money footer, plus single/multi synthetic visual previews. Every Blizzard choice and Complete Quest control remains untouched; older intermittent missing source and multi-reward live scope stay OPEN/DEFERRED. Original P0248 R0 applier REFUSED prewrite because of ambiguous HidePresentation/OnInitialize anchor (no tracked writes); R1 narrowed the anchor, but added a local handler that violated the 60-local limit; R2 moves the preview runner onto the existing Logres namespace. Runtime acceptance **UNVERIFIED**. Evidence `docs/memory/evidence/P0248_REWARD_CARD_PRESENTATION.md`.

P0248 R0/R1 applier failures: R0 ambiguous Dialogue.lua source anchor; R1 shadow static audit detected 61 captured handleCommand locals versus limit 60. Both aborted before tracked writes. R2 namespaces reward preview runner; remains UNVERIFIED until full shadow suite and WoW tests.

## P0247 — P0246 item-data request not reached (2026-10-18)

Verified P0246 main `9eb711f`; natural quest 237 reward screenshot unchanged: stock potion x3 and Complete Quest, Logres fallback, XP1050/7s correct. Post-event diagnostics `0.0.146-dev` load321: completion=1/shown=1, reward item unavailable, `itemcache pending=false requests=0 signals=0 resolved=0 state=not-observed` despite both item-data events registered. This is a failed P0246 effectiveness result, **not** evidence that delayed data events failed; the request branch never ran. P0247 instruments the existing secret-safe source gates with developer-panel `gate=` without extra API reads or actions. Precise block reason requires in-client observation. See `docs/memory/evidence/P0247_REWARD_SOURCE_GATE_DIAGNOSTIC.md`.

## P0246 — P0245 immediate cache fallback still missing reward name (2026-10-18)

GitHub `main` P0245 R1 `1bf3423` verified. User screenshot on the **same quest 237** again shows Logres's "Review rewards in Blizzard quest window" while stock presents Lesser Healing Potion x3. Logres correctly retains 1050 XP, 7s, quest prose and the accessible native Complete Quest button. Latest diagnostics confirm `0.0.145-dev` loadCount 319, Quest Dialogue Check PASS and `checkall: complete`, but **completion counters were sampled before QUEST_COMPLETE**, so the log does not establish why the P0245 immediate GetItemInfo lookup was empty. Prior independent Quest Interaction Probe captures show ordinary itemID=858/count=3 while name/link may be empty, and some captures return the name. **Observed P0245 presentation failure: OPEN / INTERMITTENT.** Do not call R1 an effective live fix; no full Lua/taint log supplied.

Narrow hypothesis: immediate reward metadata and GetItemInfo cache are unavailable at the moment QUEST_COMPLETE is delivered, but item identity can become ordinary later. Public API describes GET_ITEM_INFO_RECEIVED (uncached GetItemInfo) and ITEM_DATA_LOAD_RESULT (explicit C_Item.RequestLoadItemDataByID); Forever 1.60.1 lists C_Item.RequestLoadItemDataByID. Both may carry secret-capable payloads, so guard before any inspection.

P0246 event-driven candidate (0.0.146-dev): only one guaranteed reward with ordinary itemID, bounded count and zero choices may be pending, and only when event registration succeeded. Preserve P0245 immediate read; if missing, send at most one guarded C_Item data-load request, register both item-data event sources, and update the **Logres-owned reward footer only** when the item ID, player-quest identity, active completion, presentation generation and ordinary resolved name all match. On missing/secret/failed/late event, clear or retain safe fallback. No timer, global polling, item assumptions, automatic claim/choice, stock mutation, or UI suppression. Existing XP and money remain in the footer. Developer panel records event registrations, requests, matching signals, resolutions and bounded state; no protected Blizzard UI inspection.

**Runtime UNVERIFIED:** static checks cannot prove the Forever item event response. Run F — Quest Experience -> Quest Dialogue Check, Phase 0 -> Run All, and on natural completion check post-event itemcache line and Logres item name. If no event, mark DEFERRED; if event returns ordinary but name remains absent, record FAIL with observed source, not a fabricated name. Blizzard Complete Quest retained until separately proven replacement.
## P0245 — P0244 money PASS and intermittent quest-item name (2026-10-17)

P0244 main `1ce1de1` verified. User screenshot confirms quest 237 Logres completion money **7s** and XP 1050 alongside native Complete Quest, but **Logres item name is missing** although Blizzard shows Lesser Healing Potion x3. Diagnostics `0.0.144-dev` loadCount 318, panel checks PASS and later natural QUEST_COMPLETE probe with itemID 858/quantity 3 but name empty/link nil, failures=0, mutations=0. Treat as **OPEN / INTERMITTENT metadata availability**, not total reward completion. P0245 adds one secret-safe guarded `GetItemInfo(itemID)` name read only when the quest item name is absent; absent cache fails open to stock. No polling, claim mutation, reward choice UI, or new suppression. Runtime cache result UNVERIFIED, full check suite required. Evidence `docs/memory/evidence/P0245_QUEST_REWARD_ITEM_NAME_CACHE.md`.
## P0244 — P0243 visual reward acceptance; add source-gated money payout (2026-10-17)

Verified P0243 R1 main `e8455bc`. User screenshot confirms visible paged Logres quest 237 completion prose, Lesser Healing Potion x3, 1050 XP, and available Blizzard Complete Quest. The Blizzard pane also shows 7 silver **missing** from Logres; this is an OPEN monetary reward omission, not completed reward ownership. Diagnostics 0.0.143-dev/load316 show checkall PASS, Quest Interaction Probe natural QUEST_COMPLETE quest237 failures=0/quest mutations=0; at a later capture item name/link were temporarily unavailable despite the screenshot's correct item. P0244 adds guarded ordinary `GetQuestLogRewardMoney` by validated quest ID and optional `g s c` payout to the two-line footer; stock claim and all choices retained. Source and safety static test mandatory, runtime money rendering **UNVERIFIED**. Future player-triggered Complete/Claim and choice/gossip capabilities separate. Evidence `docs/memory/evidence/P0244_QUEST_MONEY_AND_COMPLETION_VISUAL_ACCEPTANCE.md`.
## P0243 — reward UI gap, bounded readout candidate (2026-10-17)

Verified P0242 `18b0fa0` on GitHub main. User reports the Logres quest appears but lacks Complete and rewards. Load 315 QuestDialogue registers completion, but its diagnostic predates the observed event; separate read-only QuestInteractionProbe naturally records quest 237 reward prose, XP 1050, zero choices and one now-resolved guaranteed `Lesser Healing Potion x3`. No mutation; no secret/failures. P0242's lack of Logres rewards or Complete was by design, but is now an explicit **OPEN incomplete capability**; native Blizzard visibility was not captured, so its availability may not be inferred. P0243 R0 prewrite FAIL: P0242 checker rejected the changed completion footer literal; no tracked writes. R1 repairs P0242 static contract without changing its safety bans, and must re-pass complete shadow suite. P0243 candidate adds only secret-checked read-only one-item/XP summary or stock-review fallback to existing 50px footer. Complete/Claim/selection/gossip remain Blizzard-owned; no new suppression or polling. Runtime reward presentation **UNVERIFIED**. Evidence `docs/memory/evidence/P0243_QUEST_REWARD_VISIBILITY_AND_STOCK_FALLBACK.md`.
## P0242 — natural completion evidence and additive narrative candidate (2026-10-17)

P0241 `ee1cbd3` verified on main. Latest user diagnostics `0.0.141-dev` loadCount 313 give questdialoguecheck PASS, progress source registered with **zero observed progress events**, and an independent natural QUEST_COMPLETE for quest 237 with ordinary title, reward prose, XP 1050, zero choices and one guaranteed item. Its item name is empty and link nil despite itemID 858: incomplete reward information prohibits taking Blizzard reward/claim ownership. **P0241 progress appearance remains DEFERRED**. P0242 candidate adds only secret-safe ordinary completion narrative via existing QuestDialogue paging and stock controls intact; no reward rendering/mutation, polling or new stock suppression. Runtime renderer **UNVERIFIED** until natural event; no contrived travel. Evidence `docs/memory/evidence/P0242_QUEST_COMPLETION_NARRATIVE.md`.

## P0241 — additive quest-progress narrative (2026-10-17)

Verified P0240 `048cd77`. Candidate `0.0.141-dev` extends the existing QuestDialogue event frame with ordinary `QUEST_PROGRESS` identity/title/text, displays the source text in the accepted paged renderer without Logres controls, and clears stale presentation on `QUEST_COMPLETE`/`GOSSIP_CLOSED`; all Blizzard progress/reward/gossip controls remain accessible. Read-only `QuestInteractionProbe` remains separate; no new timers, polling, quest mutations, or stock suppression. No natural progress state has been observed: **runtime UNVERIFIED / environmentally deferred until naturally available**. Quest Dialogue Check adds a progress diagnostic; source/contract PASS alone is not an in-game PASS. P0236 compass and P0238 settings unchanged. Evidence `docs/memory/evidence/P0241_ADDITIVE_QUEST_PROGRESS.md`.

## P0240 — Quest lifecycle source/ownership delta audit (2026-10-17)

Verified P0239 pushed `22ba7ab`. D-035 requires eventual Logres-owned NPC quest progress/Continue, completion/claim/reward, and quest-related gossip, but **existing P0128 source audit and P0129 runtime evidence already resolved API existence and offered/gossip read samples**. Current `Quest/InteractionProbe.lua` already captures `QUEST_PROGRESS`/`QUEST_COMPLETE` read-only and bounded choice/reward/gossip rows; `Quest/Dialogue.lua` only renders `QUEST_DETAIL`, and `Quest/OfferActionProbe.lua` intentionally limits mutations to player-initiated Accept/Decline. No natural progress/complete events or Logres Continue, GetQuestReward, or gossip selection have been accepted as runtime proof. `CompleteQuest()` advances progress; `GetQuestReward(choice)` finalizes. **P0240 docs/source audit only**; no control suppression, no new probes/polling, no WoW redeploy. Next P0241: narrow fail-open/additive progress reading/presentation gate using existing observer, validated when a natural event exists; keep completion/reward/gossip stock. Evidence `docs/memory/evidence/P0240_QUEST_LIFECYCLE_CAPABILITY_AUDIT.md`.

## P0239 — P0238 settings UI accepted; next quest-lifecycle source audit (2026-10-17)

GitHub `main` P0238 `0eb1976` verified. User reports no settings UI issues. Latest uploaded Logres `0.0.140-dev` / loadCount 312 records `/logres settings`, `/logres preferencecheck` PASS (callbacks=2 revision=8 immersionEnabled=true), and both saved preferences ON at export. Individual button clicks and intermediate OFF states were not logged; user observation is the basis for visual acceptance. No full taint/Lua log supplied. **Accept P0238 limited two-choice settings panel for observed runtime scope**; final accessibility/settings polish remains OPEN. Preserve P0236 accepted POI compass and deferred historical quest relevance. Next distinct H.3 task: P0240 **read-only/source audit of NPC quest progress/Continue, completion/Complete, rewards and quest-gossip transition capability** under D-035; do not invent API proof or suppress stock. Evidence `docs/memory/evidence/P0239_SETTINGS_UI_RUNTIME_ACCEPTANCE.md`. Docs only, no WoW redeploy.

## P0238 — minimal persisted-settings access (2026-10-17)

Verified GitHub main P0237 R1 `bb1f772`; user accepted broad P0236 compass and explicitly deferred filters/color/size polish until whole-interface work. Current source offers only two persisted user preference choices (`immersionEnabled`, `activeQuestEnabled`); a full settings/accessibility design has no dedicated approved sheet. P0238 introduces a bounded user-facing Settings frame with these two controls through existing `GetPreference`/`SetPreference` and preference subscription, accessible via `/logres settings` and Phase D **Settings UI**. No new preferences, database schema, protected mutation, minimap control, poller, user layout editor or change to compass. Runtime UNVERIFIED; test panel value reflection, both OFF/ON paths, Immersion stock restoration, and errors. See `docs/memory/evidence/P0238_PLAYER_SETTINGS_SCOPE.md`.

## P0237 — P0236 nearby POI runtime pass, refinements deferred (2026-10-17)

GitHub main P0236 `e6179b8` verified. User-approved in-game broad POI display; uploaded Logres `0.0.139-dev` loadCount 311: QuestieDB area 1432 -> 38 index ready, 13,392 NPC IDs scanned, 13 service role kinds supported in this provider runtime, 5 kinds nearby, 31 cached service spawns, 9 nearby service spawn matches, final compass 4 service + 2 historical quest candidates shown; 6 local glyphs sized 0.8366–1.1874; Compass Check PASS. These are bounded, addon-owned runtime results, not all-map or active quest-service proof; gossip probe remains DEFERRED. **Accepted working P0236 baseline**. User requests POI filters, historical quest-giver relevance, density, colors and size polish be combined with rest-of-UI refinement later, not immediate P0237 runtime edits. Next: resume remaining Phase H integration/polish work from approved roadmap. Evidence `docs/memory/evidence/P0237_P0236_RUNTIME_POI_ACCEPTANCE.md`. P0237 docs only, no WoW redeploy.

## P0236 — wide historical POI discovery and distance-sized glyphs (2026-10-17)

Verified P0235 pushed `5c77b1e`; latest 0.0.138-dev loadCount 310 gives `compass nearby ready 1/1`, `compass services ready 1/1`, base compasscheck PASS, and user visually found flight master/innkeeper/repair. User also reports historical quest NPCs without current quest availability and no local POI distance scaling. P0236 prepares **all provider-supported service-flag categories** (including vendor/trainer/banker/auction/stable and more) without reading minimap tracking preferences, keeps independent quest and service qualification, radius 50 yards, one category per NPC, per-type bounded cache and at most 32 service glyphs in the finite viewport. Adds distance-dependent size to ordinary nearby POIs/services/tracking vignettes, not focused quest or manual waypoint. No claim of active services, current quest offers, minimap herb/ore blips, or universal map coverage. Filter UI deferred until the user inspects these categories. **Runtime not tested until deployed.** Evidence `docs/memory/evidence/P0236_POI_COVERAGE_AND_PROXIMITY_TEST.md`.

## P0235 — Quest-independent historical flight/inn/repair roles (2026-10-17)

Main P0234 `e10c79a` verified. User clarified current QuestieDB markers represent historical `questStarts` NPCs only: flight masters with quests may be mislabeled, while service-only flight masters/innkeepers/etc. are wholly absent. Existing `ScanChunk` gates NPC spawn indexing under quests; source coverage FAIL, not a live service-negative. P0235 prepares a guarded runtime fix: gate `NpcDB.npcFlags`/provider `Enum.npcFlags` at contract 4 separately from the proven contract 1 quest feed, share the finite 96-ID/frame zone scan, independently cache 50-yard service candidates with category caps, display four separate tinted possible service glyphs, and give dual-role NPC one service glyph, never a duplicate possible quest giver. No Blizzard pin introspection, fixed flag integers, login polling, hard dependency, map guessing, or radius changes. Runtime **UNVERIFIED**. See `docs/memory/evidence/P0235_INDEPENDENT_SERVICE_ROLES.md`.

## P0234 — Native POI priority and QuestieDB v4 service-source audit (2026-10-17)

GitHub main P0233 `27e9e36` verified. Current Logres source routes ordinary native area POIs, quest-map points, and positioned vignettes into finite compass lanes, with accepted focused quest routing and native before historical QuestieDB quest-giver candidates. Tracking filter definitions are not coordinates (D-043). Audited upstream QuestieDB v1.0.6: `NpcDB.npcFlags` role mask, `NpcDB.spawns` zone percentages and provider `Enum.npcFlags` active-flavor masks guaranteed by `RequireContract(4)` (`src/config.lua` v4, `src/types/Npc.t.lua`, `src/types/LibQuestieDB.t.lua`, `docs/api.md`). **Source finding only**, no live service evidence, no service glyphs added. Next P0235: bounded optional possible flight master/innkeeper/repair markers in existing zone index with v4 gate, low priority and separate runtime counters. Preserve 50-yard scope, hidden native minimap during immersion, earlier P0230 negative and P0233 positive evidence. Source audit at `docs/memory/evidence/P0234_NEARBY_POI_SOURCE_AND_PRIORITY_AUDIT.md`.

## P0233 — Unassisted compass startup and quest-giver wayfinding (2026-10-17)

Verified GitHub P0232 `ca639c9`. New 0.0.137-dev loadCount 307: `/logres compasscheck` was run without prior QuestieDB panel retry in this load and reports `provider=ready candidates=4 shown=2`. User followed an actual displayed glyph to a quest giver; one physical destination match is user-observed. Startup/source/glyph readiness PASS in this map; no universal zone, NPC ID, quest eligibility, services or live tracking coverage claim. User perceived more markers than immediate proximity, acceptable for this initial iteration; exported count is a snapshot; no radius bug proven. Earlier load 305 failure and load 306 manual-retry limitation remain recorded. Next H.3: audit missing POI source categories and glyph priority, not polling or radius changes. P0233 docs only. Evidence `docs/memory/evidence/P0233_UNASSISTED_COMPASS_AND_PHYSICAL_QUEST_GIVER_PROOF.md`.

## P0232 — P0231 runtime nearby markers confirmed after panel retry (2026-10-17)

GitHub `main` P0231 `968675a` verified. Fresh 0.0.137-dev loadCount 306 (`questiedbprobe` then `compasscheck`): QuestieDB 1.0.6 compatible; `questiedbnearby index=ready map=1432 area=38 scanned=13392 ids=13392 zoneNPCs=153 questNPCs=30 spawns=38 nearby=5 radius=50 truncated=false`; map `requested=1432 chain=1432 entries=54 failure=- trigger=panel-map-diagnostic`; compass `provider=ready candidates=4 shown=2`. Nearby source/index and addon-owned renderer state **RUNTIME PASS in this observed map after panel-triggered retry**; no visual accuracy or universal map proof. Prior P0230 zero-scan FAIL remains historical evidence. Because Phase E provider probe calls a manual StartIndex retry, **autonomous login/map-change indexing is UNVERIFIED**. Next: fresh `/reload` then **E → Compass Check first** (no manual provider retry) to distinguish startup readiness from panel recovery. No travel/polling. Evidence `docs/memory/evidence/P0232_P0231_RUNTIME_NEARBY_EVIDENCE.md`.

## P0231 — First P0230 WoW map-bridge failure and bounded trace (2026-10-17)

P0230 pushed to main `92de16d`, 0.0.136-dev loadCount 305. QuestieDB 1.0.6 Forever Baked remained contract-compatible. New `questiedbnearby` recorded `map-not-in-provider-zone-table`, cleared map/area, `scanned=0 ids=0 spawns=0 nearby=0`. Compass near candidates/shown=0/0; `compasscheck: PASS` certifies heading/policy only, **NOT** nearby marker coverage. This is **FEATURE FAIL / MAP RESOLUTION UNREPRODUCED DETAILS**, not zero nearby NPCs. P0231 extends the bounded parent walk to 12 and records ordinary map leaf, full ancestor chain, table count, and termination reason in existing Phase E panel output; one explicit button press re-evaluates bridge. No fabricated mapping and no native minimap visible fallback. Evidence: `docs/memory/evidence/P0231_DYNAMIC_MAP_BRIDGE_FAILURE.md`. New runtime remains UNVERIFIED until user probe.

## P0230 — Dynamic zone-selecting 50-yard QuestieDB candidates (2026-10-17)

Fresh 0.0.135-dev loadCount 304 establishes P0228 **provider compatibility runtime PASS** (`QuestieDB` 1.0.6 registered/loaded, Forever baked, contract 1), not quest location accuracy. User explicitly rejected assistant's Loch Modan-only suggestion; that unsent design is **ABANDONED**. P0230 candidate derives current map and canonical AreaID from QuestieDB's own Forever mapping, asynchronously indexes bounded NPC quest-start spawn coordinates in the selected map, and projects muted possible quest giver glyphs within 50 yards. Native positioned feeds take precedence; no unverified availability claim or changes to native minimap policy. The native minimap is hidden in normal immersion and is not an acceptable visible fallback for missing Logres glyphs. Blizzard lacks a supported public interface for arbitrary live individual tracking blip coordinates. WoW glyph/runtime still **UNVERIFIED** until Phase E panel result and in-game observation. See `docs/memory/evidence/P0230_DYNAMIC_NEARBY_QUEST_CANDIDATES.md`.

## P0229 — QuestieDB assistant failure and panel-first validation rule (2026-10-17)

User reports QuestieDB visible in WoW; assistant's `not-installed` assertion from one WSL directory and older loadCount 300 probe was not justified. It repeated an unchanged `/logres questiedbprobe`, failed to explain that **P0228 provider checks add no compass markers**, initially shipped P0228 with a pre-write EOF blank-line error, and omitted the existing Phase E developer-panel action. Source inspection confirms `/logres panel` → **E — Compass and Navigation** → **QuestieDB Location Probe** (fifth button). P0228 R1 provider runtime remains UNVERIFIED until fresh diagnostics. Future handoffs must be panel-first with expected result, no-change scope, export method, and evidence criteria. Canonical failure record: `docs/memory/evidence/P0229_QUESTIEDB_DIAGNOSTIC_HANDOFF_FAILURE.md`. P0229 is docs-only; no WoW redeploy.

## P0228 — QuestieDB optional load ordering and Baked flavor correction (2026-10-17)

User reports QuestieDB visible in WoW AddOns; previous `provider=not-installed` claim inferred installation absence incorrectly from an unrelated WSL path and an older 0.0.134-dev diagnostic. Official v1.0.6 Baked `ModeIndicator.GetStatus().expansion` is intentionally nil; package TOC `X-Flavor: Forever` is the source of baked flavor, and existing PlateSmith consumer uses `OptionalDeps: QuestieDB`. P0228 adds that optional load order and independently reports addon registry/load, provider contract and correct Source/Baked flavor before map/gossip checks. No additional compass production markers or UI removal. This is **PREPARED / WoW UNVERIFIED**; source positive proof remains DEFERRED. Evidence: `docs/memory/evidence/P0228_QUESTIEDB_LOAD_FLAVOR_REPAIR.md`.

## P0227 — QuestieDB manual install and future public dependency distribution (2026-10-16)

P0225+P0226 pushed in `45bbd0e`; the latest user 0.0.134-dev runtime shows `questiedbprobe: DEFERRED provider=not-installed`, gossip not observed, positive deferred, accepted-quest exclusion negative. No new compass items were expected: P0226 is diagnostic only and P0225 native POI feeds were ordinary-empty. User authorized QuestieDB as supplemental navigation data and requested an automated WSL install and public-release dependency documentation. Official v1.0.6 Forever package SHA-256, safe manual install, update/rollback and missing-provider policy now live in `docs/DEPENDENCIES.md`. This is optional today (not a hard TOC dependency), QuestieDB is distinct from CurseForge LibQuestDB, and the upstream package must not be bundled or auto-declared as a CurseForge requirement without project identity and license/redistribution proof. Database-only spawn coordinates do not establish currently available or hidden quests; preserve native Blizzard data priority and minimap fallback. Evidence: `docs/memory/evidence/P0227_QUESTIEDB_DEPENDENCY_DISTRIBUTION_CHECKPOINT.md`. Docs-only patch; no WoW redeploy.

## P0226 — QuestieDB candidate coverage and compatibility probe (2026-10-16)

P0225 live test: native force-visible/task/hub feeds each returned zero; no POIs on compass. User selected QuestieDB for external location coverage but fears hidden quests disappearing. QuestieDB 1.0.6 Forever supplies historical quest-start/spawn coordinates, not a live eligibility feed, so it CAN miss hidden, newly patched, phased or server-specific quests. P0226 adds a bounded read-only positive/negative QuestieDB public-API probe, gated on Forever flavor and a real gossip quest offer; no QuestieDB dependency or icon yet. Native position feeds and Blizzard minimap remain available. Evidence: `docs/memory/evidence/P0226_QUESTIEDB_SOURCE_ACCEPTANCE_GATE.md`.

## P0225 — Native-first optional map quest offers and quest hubs (2026-10-16)

P0224 source audit committed at `d4a39d1`; user prefers consistent Blizzard-fed dynamic navigation to QuestieDB updates. P0225 candidate adds read-only, bounded public force-visible quest, task-start and quest-hub positions to the existing NavigationSourceProbe. Current waypoint/focused quest renderer untouched. Only observed in-game markers can be accepted; native tracking/service engine blips remain source-blocked and the minimap remains stock. Evidence: `docs/memory/evidence/P0225_NATIVE_MINIMAP_OFFER_SOURCE_EXPANSION.md`.

## P0224 — QuestieDB optional navigation source feasibility (2026-10-16)

P0223 pushed/verified `27505f1`: focused quest bearing/name and some distance-scaling user PASS; close-range visual tuning deferred. POI/available quest/tracking position feeds remain zero or unavailable. Read QuestieDB public `docs/api.md` and Forever/support documentation: `QuestDB.startedBy`, `NpcDB.spawns`, contract version and zone data offer candidate positions, **not live quest availability**. Spawn AreaIDs differ from current UiMapIDs; public contract has no verified direct current-zone join, and client/game flavor, eligibility, phasing and enumeration budget remain blockers. P0224 records this as docs-only source research; third-party dependency and data are NOT added. Next: exact one-positive/one-negative real provider and map compatibility proof; if no viable provider, keep unsupported POIs omitted and Blizzard minimap available. Evidence: `docs/memory/evidence/P0224_QUESTIEDB_NAVIGATION_PROVIDER_AUDIT.md`.

## P0223 — First live quest markers; focused quest and distance-depth correction (2026-10-16)

P0222 pushed and verified `b1fa844`. User screenshot and 0.0.131-dev loadCount 295 confirm actual accepted quest markers and contextual name for three ordinary quest-map positions on map 1432; super-tracked focus quest 237. Positive live quest source is a PARTIAL PASS. Defects: all accepted quests show, and the major glyph has fixed size despite distances 663, 967 and 733 yards. P0223 candidate limits major quest drawing to the source-proven current super-track ID and reuses the existing waypoint's distance/size interpolation; source rows remain intact. Available quest starts, AreaPOIs and vignettes still returned zero; local POI and tracking are OPEN / SOURCE LIMITED. No native pin scanning, generic filter-as-position, polling, combat/secret UI reads, or minimap removal. Evidence: `docs/memory/evidence/P0223_COMPASS_FOCUS_DEPTH_RUNTIME.md`.

## P0222 — Native-position compass integration; P0221 negative result (2026-10-16)

P0220 `09175bc` verified. P0221 `0.0.130-dev` loadCount 293 was applied **locally, not pushed**: user still sees **no non-waypoint compass markers** even with a visible available quest giver. Navigation Source Probe returned availableQuestLines=0 after one `RequestQuestLinesForMap` attempt/event, AreaPOIs=0, four active *tracking filters* but no tracked object positions; no source failures/secrets. Preserve this as **OPEN / VERIFIED NEGATIVE**, not marker PASS. P0222 candidate uses distinct optional public positions from `C_QuestLog.GetQuestsOnMap` (`isQuestStart`, acceptance/completion gates) and `C_VignetteInfo` plus captured AreaPOIs, and shares the existing manual-waypoint bearing projection for multiple approved visual roles. Only location-qualified ordinary data can render; generic herb/ore tracking detections remain SOURCE LIMITED; native minimap stays available. See `docs/memory/evidence/P0222_COMPASS_NATIVE_MAP_PROVIDERS.md`.


## P0221 — Compass missing markers: zero-source and optional request (2026-10-16)

P0220 pushed GitHub `main` `09175bc` yet user reports no quest/POI/tracking live glyphs; source probe 0.0.129-dev loadCount 291 map 1432, radius 133.33y, AreaPOI count 0 and availableQuestLines API present but **ordinary zero rows**, with 0 secret skips and source errors; four tracking flags are choices, not detected positions. Result OPEN / SOURCE EMPTY / PRODUCTION MARKER NOT ACCEPTED. `compasscheck: PASS` covers heading/manual, not live POI coverage. P0221 optionally requests available quest lines once per ordinary current map and uses existing event/manual refresh to observe post-request counts; no timer, retry loop, source mutation/Blizzard presentation inspection or invented markers. Quest-line-only coverage remains limited; if still empty, different genuine source required. See `docs/memory/evidence/P0221_NAVIGATION_EMPTY_SOURCE_AND_REQUEST.md`.

## P0214 — Approved action asset family / bounded scaling policy (2026-10-15)

P0213 pushed as `18dee5f`; user found contrast fine but corrected the process: the twelve `docs/design/approved/` reference sheets are the **approved visual implementation contract**. P0214 candidate replaces only the five shared `Logres/Media/Action/` RGBA textures with sheet-03-derived default/hover/press/checked/flash art at existing size. Native icons/cooldowns, action routes/pet controls, 42px hitboxes, 5px gap, and D-045 v4 layout are untouched. No shadowing of native controls or speculative resizing. User permits limited size/placement adjustments **if actual in-client fidelity requires it**; such changes need separate geometry and click-surface proof. Latest P0213 `0.0.122-dev` loadCount 280 final Run All/Compass/Layout checks PASS in ordinary world; user visual `fine` is not full asset validation. P0214 remains WoW UNVERIFIED. See `docs/memory/evidence/P0214_APPROVED_ACTION_ASSET_FIDELITY.md`.

## P0213 — H.3 narrow compass contrast candidate (2026-10-15)

GitHub main `018ea0a` (P0212 including P0211) verified. Scope: Theme-driven brighter compass direction labels and dark, fixed pixel-offset FontString shadows; no change to compass texture, geometry, bearing, edge fade, manual waypoint, data source, action or pet state. P0202 screenshot reports faint labels/ticks over bright sky; this only addresses **labels**. 0.0.122-dev is a candidate requiring in-game visual and panel tests; do not label visual PASS from static source. Use Phase E Compass Check, Phase H H.2 Map Layout Check/Overlay, Phase 0 Run All; compare light and dark scenery. P0211 pet behavior remains accepted for tested paths, secure interactions/taint still deferred. Evidence `docs/memory/evidence/P0213_H3_COMPASS_CONTRAST_EVIDENCE.md`.

## P0212 — Pet visibility accepted for tested paths; panel-first and established addon research (2026-10-15)

User-confirmed P0211 `0.0.121-dev` loadCount 279: no native PetFrame/PetActionBar on Immersion-ON reload, return on OFF, disappear on ON, no duplicate in observed combat. P0211 diagnostics show first-world `worldArmed=no` while probe unavailable and subsequent `firstArmEvent=pet-probe-armed`, `armed=true`, driver failures=0. Close tested pet duplication/reload **presentation** defect; secure clicks, autocast, PET STOCK interaction, fresh Edit Mode exit and taint checks remain unverified. Do not modify working pet driver absent new failure. **Development process:** panel actions are the default for runtime checks; Bartender4/Dominos plus exact Blizzard Forever APIs should be reviewed before custom secure action/UI engineering (references only, no dependency or wholesale copying). P0211 GitHub push had not been confirmed when this docs checkpoint was authored (latest observed `main` `4076d25` P0210). See `docs/memory/evidence/P0212_PET_ACCEPTANCE_AND_WORKFLOW.md`; H.3 approved art/interaction integration is next.

## P0211 — Native pet reload startup defect
**P0211 INITIAL PET RELOAD FAIL (2026-10-14; NEW CANDIDATE, RUNTIME UNTESTED):** Correction to P0210: user reports Blizzard PetFrame/PetActionBar **visible immediately after `/reload`** despite saved Immersion ON. Explicit Immersion OFF -> ON hides both (PASS, user-observed), native stock stays suppressed in observed combat (PASS, user-observed), and Edit Mode displays native controls (PASS, user-observed). Full stock clicks/autocast/taint and Edit Mode exit remain unverified. P0209 R8 diagnostic loadCount 278 has `armed=true nativeDriver=true activations=7 failures=0` only AFTER OFF->ON, not at initial reload: startup failure mechanism UNATTRIBUTED. P0211 0.0.121-dev adds two one-shot addon-owned readiness handoffs from secure probe Arm and pet interaction setup to the existing Reconcile, plus first-world/first-arm source diagnostics. No polling, native Show/Hide, native visibility inspection, combat protected mutation, or change to secure hide/show driver. Validate on fresh reload BEFORE any Immersion toggle; do not claim startup PASS from static check. Evidence `docs/memory/evidence/P0211_PET_STARTUP_RECONCILIATION.md`.

## P0210 — Local worktree and bounded runtime-evidence reconciliation (2026-10-14)

**P0210 WORKTREE RECONCILIATION (2026-10-14; LOCAL, DOCS/IGNORE ONLY):** GitHub main is P0208 `f6b9a3a`; P0209 R8 `0.0.120-dev` remains uncommitted. User confirms Blizzard PetFrame/PetActionBar absent after initial Immersion-ON `/reload` and again after Immersion OFF -> ON: ordinary visible behavior observed. Combat, PET STOCK, Edit Mode, native secure interaction and taint remain UNVERIFIED by this report. Preserve prior pet failures and candidate source/checkers/evidence. P0210 ignores temporary patch extraction/Windows sidecars without deletion or staging. See `docs/memory/evidence/P0210_WORKTREE_RECONCILIATION.md`.

## P0209 R8 — Correct-direction immersive native pet policy (2026-10-14)

**P0209 R7 RUNTIME MECHANICS CONFIRMED BUT DESIGN REJECTED / R8 LOCAL CANDIDATE.** LoadCount 276: native bar moved on first ON, Logres controls disappeared on second ON, OFF reversed that handoff (`activations=1 restores=1 failures=0`), which inverted user-required UX. R8 reuses R2 client-observed secure state driver, but uses a constant `hide` for BOTH Blizzard PetFrame/PetActionBar and NEVER hides Logres secure pet buttons. Immersion OFF / PET STOCK release drivers; native Blizzard owner methods refresh after release. Runtime still UNVERIFIED, including unit frame driver, combat, interaction, Edit Mode and fallback; no commit/push. Prior P0209 R0-R7 and P0206/P0197 problems remain.

## P0209 R7 — Explicit staged native pet handoff (2026-10-14)

P0209 R7 LOCAL / MANUAL TWO-STEP NATIVE HANDOFF (2026-10-14): R6 0.0.118-dev loadCount 275 user-confirmed ON/OFF staging/restoration **PASS** (activations=1 restores=1 failures=0), with both native and Logres pet buttons retained in the ON visual. Interaction, combat, Edit Mode and native ownership still UNVERIFIED. R7 default-OFF candidate: first ON reproduces R6 staging without suppression; second ON (only outside combat, after explicit human visual inspection) calls existing addon-owned `PetActionExecutionProbe:HideProbe`; it never hides Blizzard buttons or invents a second action executor. OFF restores stock anchor and re-arms Logres. Repeat R5 visual disappearance is an explicit FAIL, not acceptance. Historical P0209 R0/R1 prewrite, R2 combat swap, R3/R4 activation, R5 visual and original R5 prewrite, and P0206/P0197 problems remain recorded. No commit/push. Evidence: `docs/memory/evidence/P0209_R7_TWO_STEP_HANDOFF_EVIDENCE.md`.

## P0209 R6 — Native anchor visibility isolation (2026-10-14)

P0209 R6 LOCAL / STAGED NATIVE VISIBILITY (2026-10-14): `0.0.117-dev` R5 R1 loadCount 274 activated ON (`requested=true armed=true activations=1`) and restored OFF (`restores=1`), but the user observed Logres pet buttons disappearing on ON and returning on OFF, with no native replacement visibly established. Source cause: R5 `Acquire()` called `probe.HideProbe` unconditionally after only `PetActionBar:SetPoint`. Blizzard native root has independent show policy. R6 (`0.0.118-dev`) retains the functional Logres cluster and allows rearm while attempting only out-of-combat native-bar anchor relocation. Default OFF; visibility proof and combat/click restoration UNVERIFIED. No commit/push; P0209/P0206/P0197 failures OPEN. Refer to `docs/memory/evidence/P0209_R6_NATIVE_ANCHOR_VISIBILITY_ISOLATION.md`.

## P0209 R5 — Initial Edit Mode nil state (2026-10-14)

**P0209 R5 local candidate / WOW UNVERIFIED (2026-10-14):** R4 (`0.0.116-dev`, loadCounts 272–273) **RUNTIME FAIL**: `petbardriver on` rejected `editmode-manager-state-invalid`, `activations=0`. Blizzard's verified `IsEditModeActive()` returns an uninitialized `nil` before the first Edit Mode entry; R4 misclassified it. R5 accepts only ordinary nonsecret initial `nil` as inactive, still rejects active/restricted/unknown states, and changes no pet-action ownership or combat logic. **R5 initial ZIP PREWRITE FAILED** before any tracked-file write: its generator wrongly required `docs/memory/investigations/ACTIVE.md` to start with `# `, despite the valid `## P0209 R4` heading inherited from R3/R4. This R5 R1 archive corrects that heading expectation with an exact R4 section anchor; runtime behavior is unchanged. P0209 R0/R1 static failures, R2 combat-swap failure, R3/R4 activation failures, and P0206/P0197 protected/combat defects remain recorded. No push. Evidence: `docs/memory/evidence/P0209_R5_EDITMODE_INITIAL_NIL_EVIDENCE.md`.

## P0209 R4 — Unloaded Edit Mode manager gate (2026-10-14)

**P0209 R4 local corrective / UNVERIFIED (2026-10-14):** P0209 R3 (`0.0.115-dev`, loadCounts 270–271) **RUNTIME FAIL — activation never armed**. Repeated `/logres petbardriver on` rejected `editmode-unavailable-or-active`, `requested=false armed=false activations=0`, including after `/reload` and outside combat. The guard required an initialized `EditModeManagerFrame`; that Blizzard_EditMode frame can be absent when the manager is not loaded, which also means its Edit Mode is not active. R4 treats ONLY an absent manager as inactive; a loaded manager still must explicitly and ordinarily report inactive. No native pet move has yet been runtime proven. Evidence: `docs/memory/evidence/P0209_R4_EDITMODE_GATE_EVIDENCE.md`. Keep P0209 R0/R1 static failures, R2 swap failure and P0206/P0197 failures OPEN. No push.

## P0209 R3 — Native secure pet-button reuse trial (2026-10-14)

P0209 R0 memory-health PREWRITE FAIL; R1 61/60 Lua upvalue PREWRITE FAIL; R2 applied and ran in WoW (`0.0.114-dev`, loadCount 269) but **RUNTIME FAIL for intended combat behavior**: pressing trial ON removed the Blizzard pet bar out of combat, then the `[combat] show; hide` native / `[combat] hide; show` Logres state drivers removed Logres pet actions and showed Blizzard's bar during combat. This was the authored reciprocal policy and contrary to user intent. No push. P0208 `f6b9a3a` remains the verified HEAD. P0197 combat duplicate remains OPEN. See `docs/memory/evidence/P0209_R3_NATIVE_REUSE_EVIDENCE.md`.

R3 (0.0.115-dev) is an **opt-in / default-OFF / runtime-UNVERIFIED** source-based native-button reuse trial. In the manner of Dominos, use Blizzard's own secure pet buttons, but unlike Dominos do **not** reparent secure children or hide their native ancestor. Instead move the intact stock `PetActionBar` to the existing Logres classPet layout anchor only out of combat, and hide the duplicate Logres pet-action probe. The native bar and buttons remain active through combat; no reciprocal driver and no stock Show/Hide. OFF, Immersion OFF, PET STOCK and Edit Mode enter attempt restoration of the original native anchor (captured and passed as opaque GetPoint(1) token). PetFrame remains fully Blizzard-owned. Existing 18 Phase H actions preserved. If a protected operation fails, retain native controls and mark RUNTIME FAIL; do not commit.

Sources reviewed: https://github.com/tullamods/dominos/blob/main/Dominos/bars/petBar.lua and https://github.com/Nevcairiel/Bartender4/blob/master/PetBar.lua . Native stock frame is deliberately **not** reparented or hidden; control of native anchor is a new out-of-combat experiment, unverified in Forever. Full native editing/restoration and any protected taint still require user runtime proof.

## P0209 — Reciprocal PetActionBar secure driver trial (2026-10-13)

P0209 R1 **PREWRITE FAIL / NO TRACKED WRITES**: `check_ui_ownership_audit_contract.py` rejected 61 captured locals in `handleCommand` (Forever cap 60). P0208 HEAD already uses 60; R1 added local `runPetBarDriverCheck` and missed the existing budget. R2 makes the diagnostic a `Logres` namespace method, reusing an existing captured local. R1 had no WoW runtime test. Full static and runtime validation remain separate.

R0 **PREWRITE FAIL / NO TRACKED WRITES**: generated `CURRENT.md` omitted required `## Verified State`; `CURRENT_HANDOFF.md` omitted the mandatory `CURRENT.md` authority pointer. The full shadow suite stopped at `check_memory_health.py`. R1 repairs these source-generation failures; the secure driver remains UNVALIDATED in WoW.

P0208 pushed `f6b9a3a`; stock pet frame/action visible in user loadCount 268 screenshots, but redundant native controls persist with Immersion ON. Source audit proves native PetActionBar event-driven Show and existence of secure visibility driver, not safe coexistence in Edit Mode. P0209 opt-in session-only default-OFF driver candidate uses paired `[combat] show; hide` Blizzard native and `[combat] hide; show` Logres pet cluster; only out-of-combat registration/release, native first on release. Separate PetFrame remains stock. Repurpose existing 18-button Phase H trial slots; legacy P0206 reparent remains QUARANTINED. **STATIC CANDIDATE / RUNTIME UNVALIDATED**. Edit Mode while driver ON is not approved; turn OFF before edit. Preserve R0-R6 P0206, R0/R1 P0208 and P0197 negative evidence. `docs/memory/evidence/P0209_RECIPROCAL_PETBAR_DRIVER_CANDIDATE.md` is authority. No claim of full combat-duplicate resolution until tested.

## P0208 — Fail-open Blizzard pet unit and action stock ownership (2026-10-13)

P0207 is PUSHED on `main` `f080661b`. R6 0.0.112-dev remained UNCOMMITTED / NOT ACCEPTED: loadCount 265 showed `petFrame:folded petActions:stock` and the user reported intermittent missing native UI even with Immersion OFF. P0208 R0 falsely rejected unchanged P0207 PATCH_INDEX due to an outdated author blob pin; R1 validated the correct HEAD blob but failed its uppercase-only quarantine predicate; R2 checks the actual R6 Lua file hash and preserves both failures. P0208 `0.0.113-dev` now prevents **both** stock pet domains from being folded in NativeSurfaceReplacement; world PET dock clearly labels `PET STOCK` and triggers only a one-shot reconciliation; Phase H Native Access Check reports `petPolicy=stock/stock` and `petVisual=UNVERIFIED` (snapshot policy, not Blizzard screen proof). No protected native visibility inspection, stock Show/Hide, reparent, new hooks or polling added. Full runtime visual/interaction validation is PENDING; do not mark PASS from source or `uiownershipcheck`. Preserve all 18 Phase H actions, P0206 R0–R6 failures and P0197 combat duplicate as OPEN. Evidence `docs/memory/evidence/P0208_PET_STOCK_FAIL_OPEN_EVIDENCE.md`.

## P0207 — Pet UI full ownership / restoration audit (2026-10-13)

Docs-only; LAST PUSHED main P0205 `79a8e230`, local uncommitted P0206 R6 `0.0.112-dev`. Latest loadCount 265 demonstrates **petFrame:folded** while **petActions:stock** and trial QUARANTINED; stock UI Ownership labels mean policy (`observed=not inspected`), not visible/clickable proof. User reports intermittent missing pet frames/ability bar despite Immersion OFF, temporary reappearance via Edit Mode/PET; no OFF-state native diagnostic. Exact Forever 70338 source: secure PetFrame belongs to PlayerFrame and has independent `UpdateShownState`; native PetActionBar is Edit Mode-owned, reacts to pet events. R6 did not release PetFrame; existing saved shown tokens can become stale. R0/R3/R4 delivery, R1 panel regression, R2 protected/restore, R5 and R6 native restore failures remain preserved. **Next**: narrow fail-open release of PetFrame plus existing PetActionBar stock-first, independently validate visually and with secure interaction, retain 18 Phase H actions. See `docs/memory/evidence/P0207_PET_UI_FULL_LIFECYCLE_AUDIT.md`. P0197 combat duplicate remains OPEN.

## P0206 R6 — stock PetActionBar fail-open safety (2026-10-11)

P0206 R5 runtime **FAIL**: `0.0.111-dev` loadCount 262 trial QUARANTINED/armed=false, but NativeSurfaceReplacement recorded `petActions:folded`, `folded=4`, `restores=0` at initial audit, with later `onShow=4 immediateRefolds=4`. User reported Blizzard pet bar still absent after Immersion OFF (no post-OFF native snapshot in diagnostics). The R5 correction disabled only the hidden-parent trial and left earlier stock fold active. R6 `0.0.112-dev` makes `Native:Ready("petActions")` return false, preserving Blizzard pet-action bar in both Immersion modes without new protected mutation. **RUNTIME UNTESTED / FAIL-OPEN CANDIDATE**; P0197 combat duplicate remains OPEN. Preserve R0 panel overflow, R1 rejected slash-only control, R2 protected/restoration failure, R3 version-pin failure, R4 missing payload, R5 restoration failure. Evidence `docs/memory/evidence/P0206_R5_STOCK_PET_RESTORE_FAILURE.md`; patch `docs/memory/patches/P0206_R6_STOCK_PET_FAIL_OPEN.md`.

## P0206 R5 — quarantined pet restoration after R3 and R4 prewrite delivery failures (2026-10-11)

P0206 R2 `0.0.110-dev` loadCount 261 produced an observed **FAIL**: stock pet bar was suppressed during combat, but Immersion OFF did not restore functional Blizzard pet controls; BugCatcher displayed generic `ADDON_ACTION_PROTECTED` text (specific function/addon/stack unavailable). Native parent arm/disarm counters (2/2, failures 0) were not proof of restoration. **DO NOT COMMIT R2.** R3 failed PREWRITE at `check_checker_version_policy.py`: the candidate checker froze `0.0.111-dev`. R4 failed PREWRITE with `FileNotFoundError`: the baseline R2 checker was omitted from the archive while still required by `r2.NEW`. R5 (`0.0.111-dev`) quarantines the hidden-parent trial, restores the P0205 native pet-fold code, retains all 18 Phase H controls but explicitly blocks ON. Exact native frame reparenting is rejected pending supported secure proof. After deployment `/reload`, validate manual PET, Immersion OFF stock fallback and no protected-action errors in ordinary play before committing. The original P0197 combat duplicate remains OPEN. Canonical evidence `docs/memory/evidence/P0206_R2_RUNTIME_FAILURE.md`; corrective record `docs/memory/patches/P0206_R3_CORRECTIVE_QUARANTINE.md`; R3 prewrite failure and correction `docs/memory/patches/P0206_R4_CHECKER_POLICY_REPAIR.md`; R4's failed payload and R5 correction `docs/memory/patches/P0206_R5_PAYLOAD_DEPENDENCY_REPAIR.md`.

## P0206 — opt-in pet-bar combat hidden-ancestor trial (2026-10-11)

GitHub P0205 baseline `79a8e230` verified. P0206 R0 failed prewrite (18 Phase H controls against 15 max); R1 slash-only workaround rejected by user because the panel is the required workflow. R2 retains all 18 Phase H controls in a six-row grid (3x6) and moves diagnostics down to prevent overlap. Candidate `0.0.110-dev` introduces a **DEFAULT-OFF, session-only** PetCombatCandidate trial, activated explicitly via `/logres petcombat on` when out of combat. After native pet-fold and secure Logres pet readiness, stock PetActionBar may be parented to a hidden addon-owned holder; PET open, Immersion OFF, candidate OFF, and lost readiness restore the captured parent (opaque token) outside combat. The existing P0197 OnShow counters and deferred recovery remain unchanged. Combat requests reject, no protected state inspection, no polling, no blanket state driver, no D-045 movement. **Source/planned checks only; in-game combat, PET interaction, fallback and Edit Mode behavior NOT YET VALIDATED.** Any restore error is a real FAIL. Pet bar duplicate remains OPEN / REPRODUCED until runtime proof. Canonical records: `docs/memory/patches/P0206_PET_COMBAT_CANDIDATE.md` and `docs/memory/evidence/P0206_RUNTIME_CANDIDATE_EVIDENCE.md`. NPC green name overlay, aura provenance, ObjectiveTracker flash and H.3 contrast remain separate OPEN items.

## P0205 — Exact Forever 70338 PetActionBar ownership source audit (2026-10-11)

P0204 verified pushed `566bb8b5`. Exact upstream `Gethe/wow-ui-source@943764493e6b16d63ded3ab304150d1f05e58b57` (`1.60.1.70338`) establishes Blizzard PetActionBar's pet-event `Show()`, interactive Edit Mode-owned `UIParent` root and secure visibility state-driver infrastructure. P0197 post-combat recovery PASS (one trace) but duplicate in combat remains FAIL/OPEN/REPRODUCED. Insecure combat Hide, periodic reassertion and blanket stock-driver takeover are rejected; a hidden-ancestor/reversible secure handoff is **source-plausible but not runtime proven** and must remain **default OFF** in any candidate, preserving manual PET access, stock fallback and precise restoration. Next: one capability-gated, reversible runtime prototype plus diagnostics; do not claim source-only runtime success. NPC label/quest overlap, ObjectiveTracker flash, target aura native ownership and H.3 contrast remain separate OPEN items. Source details: `docs/memory/evidence/P0205_FOREVER_PET_COMBAT_SOURCE_AUDIT.md`. **P0205 docs-only, Logres `0.0.109-dev` unchanged.**

## P0204 — P0197 combat deferral reproduced, post-combat recovery observed (2026-10-11)

P0203 pushed GitHub `main` `5c28c2df`. User's `0.0.109-dev` loadCount 260 trace: Phase H Native Access Check recorded `onShow=2 combatDeferred=1 immediateRefolds=1 recovered=0 awaiting=true` (native reconciliation deferred); later Phase 0 Run All recorded the same OnShow/deferral but `recovered=1 awaiting=false`, native pending=false, no errors. **P0197 post-combat recovery PASS in this one transition; combat dual Blizzard/Logres PetActionBar FAIL / OPEN / REPRODUCED.** Do not misread stored `petActions:folded` as stock visibility, and do not infer original native show event from `lastReconcile=PLAYER_TARGET_CHANGED`. Next narrow technical task is source/API audit for secure combat-safe interaction ownership/fallback, with no combat-time protected Hide, broad hooks, polling or v4 anchor motion. NPC green overhead-label quest occlusion, target harmful icon provenance and ObjectiveTracker flash remain separately OPEN. Canonical evidence: `docs/memory/evidence/P0204_P0197_COMBAT_RECOVERY_2026-10-11.md`. P0204 docs-only; `0.0.109-dev` unchanged.

## P0203 — combat stock PetActionBar REPRODUCED; dialogue-label occlusion observed (2026-10-11)

Two user screenshots show an extra small stock pet-action row overlaying the larger Logres pet grid during combat, plus green NPC overhead label text across the authored quest parchment. The user explicitly identifies the smaller row as **Blizzard PetActionBar** and reports the bar **returns in combat**: P0197 symptom now **OPEN / REPRODUCED IN COMBAT**, not unreproduced. Existing P0197 `OnShow` handling defers native Hide while InCombatLockdown and offers post-combat recovery; exact current `OnShow` counters are not yet supplied. Visible target status icons also occur in this combat image but their secure/ordinary owner and 2-column packing are unproven; no native aura-fit PASS/FAIL. Quest label occlusion is visually confirmed, render owner unresolved. Next: Phase H Native Access Check while stock row visible and after leaving combat, with no reload, and save addon-owned `petbar-reshow` counters. No protected visibility reads, polling, forced combat, suppression of native controls, source alteration, or v4 position change. Docs-only `0.0.109-dev` unchanged. Evidence: `docs/memory/evidence/P0203_COMBAT_PET_DIALOGUE_EVIDENCE.md`.

## P0202 — H.3 screenshot visual review (2026-10-11)

The user-supplied 1907x1192 (16:10) ordinary screenshot shows the implemented top-center compass, upper-right Active Quest parchment, separate/native access dock, lower action/pet clusters, sparse pet/target percentage bars, bottom-center resource, and retained single authored player buff. No obvious action clipping or quest/dock overlap in this still. **Observed concerns:** the compass glyphs/ticks are faint on pale sky; many empty gilded action slots create considerable visual weight. These are polish candidates, not proven runtime failures or permission to change hitboxes/source/anchors. The image does not show naturally populated harmful aura icons, native tooltip/click or combat/restoration states; these are DEFERRED. P0197 pet reappearance and ObjectiveTracker flash remain OPEN. H.3 whole-sheet visual acceptance remains OPEN. Exact evidence: `docs/memory/evidence/P0202_H3_SCREENSHOT_VISUAL_EVIDENCE.md`. No Lua/TGA/layout changes; `0.0.109-dev` unchanged.

## P0201 — P0200 R1 bounded diagnostic acceptance; H.3 visual review still open (2026-10-11)

GitHub `main` `9776cf9` verifies P0200 R1 `0.0.109-dev`. Uploaded loadCount 256: Phase 0 Run All complete, Layout 19/29/0 and v4 13/13 measured, Status Aura Preview ON/OFF PASS with secure native harmful inactive during preview and active afterward, Native Access PASS and 35-row UI Ownership 17 PASS / 18 STOCK / 0 FAIL. No new runtime Lua/protected failure reported. Native harmful membership and populated multi-aura fit remain DEFERRED; no new full-screen screenshot or direct visual acceptance. PetActionBar OnShow=0 this session does not close prior intermittent duplication; ObjectiveTracker flash and combat/special-control deferrals remain OPEN. **No code/art changes in P0201.** R0 prewrite failed on an invalid 39-character `docs/ROADMAP.md` SHA pin; R1 corrected it against the verified GitHub 40-character blob before writes. Next: one coherent screen-level H.3 visual review; no speculative new polish. Canonical evidence: `docs/memory/evidence/P0201_P0200_H3_RUNTIME_EVIDENCE.md`.

## P0200 R1 — coordinated H.3 visual implementation CANDIDATE (2026-10-11)

Verified P0199 R1 GitHub `main` `7064ea88` (docs-only audit). P0200 R1 **runtime UNTESTED** (`0.0.109-dev` proposed) aligns native harmful 25px artwork/target two-column fit with the approved aura frame, strengthens percentage and target/ally name readability, and quiets the native-access dock while retaining all action/secure hooks. No approved v4 anchor change, no player helpful artwork replacement, no new stock UI suppression or secret-value access. R0 failed safely in the shadow stage: check_h2_unified_placement_contract.py still demanded the obsolete 18px literal; no tracked files were changed. R1 updates that checker to test H.2 anchor and H.3 grid geometry. In-client multi-effect density, screen contrast, dock click/restoration, Phase 0 Run All and Phase H checks are PENDING; missing natural populated states are DEFERRED. PetActionBar duplication and ObjectiveTracker flash remain OPEN / INTERMITTENT / UNREPRODUCED. See `../patches/P0200_H3_VISUAL_IMPLEMENTATION.md`.

## P0198 — P0197 ordinary refolding observed; intermittent trigger still open (2026-10-11)

P0197 verified pushed on `main` `0a20eef`, version `0.0.108-dev`, loadCount 253. User did not see the duplicate pet bar. Four actual stock PetActionBar OnShow events were met by four immediate Logres refolds, no combat deferrals or deferred recoveries, no pending recovery, no native-surface error. Native Access PASS and Phase 0 Run All completed twice within observed scope; latest Layout 19/34/0. **Do not claim combat-recovery runtime PASS or permanent fix**: the prior duplicate stock bar remains OPEN / INTERMITTENT / UNREPRODUCED, cause unknown. Preserve event-driven counters, native PET access and protected fallbacks. Small target debuff icons join coordinated H.3 visual polish after H.2 observed-layout integration. See `docs/memory/patches/P0198_P0197_RUNTIME_OBSERVATION.md` and `docs/memory/evidence/P0197_PET_BAR_RESHOW_EVIDENCE.md`.

## P0197 — intermittent Blizzard PetActionBar duplication, post-combat recovery candidate (2026-10-11)

Verified P0196 R4 commit `c89692b`; user confirms target buffs and debuffs correct. Screenshot shows stock PetActionBar occasionally visible under Logres pet cluster, exact trigger unknown. Latest `0.0.107-dev` loadCount 251 `native-surfaces` reported `petActions:folded`, `pending=false`, `error=nil` despite user visual failure; this measures only addon-owned snapshot state, not stock frame visibility. Source of `NativeSurfaceReplacement.lua`: PetActionBar `OnShow` during combat sets pending without Hide; post-combat `Reconcile` calls `Fold` but its existing snapshot causes early success without re-hide. Blizzard PetActionBar also explicitly calls Show on PET_BAR_UPDATE, UNIT_PET, PET_UI_UPDATE, UPDATE_VEHICLE_ACTIONBAR. P0197 adds only event-verified deferred recovery and counters. Combat as trigger is INFERRED / UNREPRODUCED, not proven. No polling or blanket suppression. Runtime test OPEN; see `docs/memory/patches/P0197_PET_BAR_DEFERRED_RESHOW_RECOVERY.md` and `docs/memory/evidence/P0197_PET_BAR_RESHOW_EVIDENCE.md`.

## Historical H.1 reopening checkpoint — P0168 (superseded for current planning)

## P0196 R3 residual stock target aura — OPEN; R4 candidate (2026-10-11)

P0196 R4 is an **UNPUSHED RUNTIME CANDIDATE** addressing the R3 verified visual residual: the small Blizzard contextual target aura icon remains despite correct Logres player/target buffs. R3 `0.0.106-dev` loadCount 250 native-surfaces reported targetAuras:stock; Logres helpful and secure harmful lanes remain. Forever 1.60.1.70338 TargetFrameMixin:ConfigureAuraContainer source supports native 0/0 aura limits and restores, without the R1 forbidden OnShow hook. Existing pet/player buff replacement is untouched. TARGET opens the native aura container; Damage Meter and beta reporter unchanged. R1 visual/hook failure and R2 delivery failure remain recorded. Details: `docs/memory/patches/P0196_R4_TARGET_AURA_NATIVE_CONFIG.md` and `docs/memory/evidence/P0196_R4_TARGET_AURA_RUNTIME_EVIDENCE.md`. No R4 runtime PASS yet.


P0168 R0 failed in the shadow checker before tracked writes: the new contract demanded a non-existent `visualSnapshot =` assignment while generated source correctly used `local visualSnapshot, visualError =`. R1 corrects the self-mismatch and removes the unneeded `QUEST_ITEM_UPDATE` restore trigger, because Blizzard processes that event without leaving an ordinary quest offer. The prior failed delivery is preserved as negative evidence.

The user correctly identified that the previous closure counted D/C suppression as if Phase H itself had finished hiding the UI. P0165 suppressed only Accept/Decline. P0168 now targets the remainder of *supported ordinary quest-offer* presentation, not an unsupported quest state. This is candidate work; no runtime PASS until manually observed. Main/override/special actions, pet, party, minimap, persistent XP, full tracker, nameplates, class-resource, unsupported auras, and reward/continue/complete/gossip remain source/capability gated per D-023/D-031/D-044. No blanket frame hider is authorized. The existing P0164 matrix remains a blocker inventory, not a completed-removal claim.

# Active Investigations

## P0196 R1 native aura takeover — FAIL; R2 prewrite FAIL; R3 correction OPEN (2026-10-11)

P0196 R3 is the next **OPEN / RUNTIME UNTESTED** checkpoint after R1 visual/target-hook runtime FAIL and R2 pre-write memory-health FAIL. The original crafted `PlayerHelpfulAuras` art and old StatusAuras/native harmful sizing are restored; new native 18px helpful icons and override takeover removed. Pet secure replacement candidate retained. Stock BUFFS is manually accessible beyond four authored Logres slots. Target contextual aura suppression is DEFERRED because the R1 OnShow hook failed. Damage Meter and Issue Reporter untouched. See `docs/memory/patches/P0196_R2_BUFF_PRESENTATION_CORRECTION.md` and `docs/memory/evidence/P0196_R2_REGRESSION_EVIDENCE.md`. P0196 R1 and R2 were NOT pushed. R2 passed whitening/own contract and earlier repository checks, then `check_memory_health.py` rejected CURRENT_HANDOFF.md because it omitted CURRENT.md; no tracked R2 writes occurred. See `docs/memory/patches/P0196_R3_PREWRITE_MEMORY_REPAIR.md`.


## P0196 R1 — stock pet/buff/target-aura removal candidate (2026-10-11)

OPEN / RUNTIME UNTESTED. P0195 user visual composition PASS with native duplicate exceptions. User explicitly rejects assistant's P0196 R0 docs-only assertion that PetFrame should remain the intended UI; R0 not pushed. Logres pet name/percentage-health and ten secure pet buttons exist but pet actions were manual probe-only, right-click/menu replacement missing, and editing/bindings still need on-demand stock. HelpfulAuras previously limited to four HELPFUL|PLAYER; StatusAuras target helpful priority is partial, native HARMFUL is bounded. P0196 R1 creates source-gated full native helpful groups (24 icon limit) and standalone safe stock folds, pet secure interaction, pet auto-arm, PET/BUFFS/TARGET dock restore. Blizzard Damage Meter and beta Issue Reporter remain untouched. Target icon source in screenshot could include nameplate content; only contextual TargetFrame Auras explicitly targeted. Native secret/protected and combat rollback checks mandatory. See `../patches/P0196_R1_NATIVE_PET_AURA_GATE.md` and `../evidence/P0196_R1_NATIVE_PET_AURA_EVIDENCE.md`.

## H.2 P0194 R3 runtime panel map verified / P0195 unified placement (2026-10-11)

Status: **P0194 R3 USER-VISUAL PANEL PASS, P0195 PLACEMENT UNTESTED**. GitHub `main` `f7a67bc`; uploaded `0.0.103-dev` loadCount 245: Phase H map blue vs gold shown in full-screen capture; Layout Check 16/23/0 PASS, H2 13/13 measured, Run All complete in ordinary tested scope. Blue quest planning box intersects retained top-right native access; old bottom actions overlap intended bottom-center resource territory. R3 changed no gameplay positions. P0195 reflows all supported action clusters and translates anchors once, retains 2 separate native HARMFUL paths, keeps Bar4/5 in distinct satellites and relocates usable native-access dock below the quest box. It does not prove all native/stock overlaps safe. Requires in-client single-map screenshot, panel Layout Check and Run All before acceptance. Earlier R0 visual failure/R1 delivery failure/R2 user-rejected slash-only interaction remain negative history.


## H.2 P0194 R3 developer-panel integration (2026-10-11)

**R3 candidate / runtime OPEN.** P0194 R0 visual placement rejected (root cause not proven); R1 failed pre-write checker/source self-mismatch, R2 addressed checker but exposed the map only through slash, rejected by user. Phase H already holds 15 actions; R3 adds a dedicated H.2 Map subview without removing controls. Both viewport overlay and in-panel miniature use approved D-045 planning boxes and P0192 secret-safe actual named Logres proxy geometry. Next full screenshot and integrated in-game test, then ONE coherent screen-wide placement/reflow. Historical special/secure/native/Quest/Bar4-5 hazards remain OPEN.

## H.2 P0194 R0 visual rejection / R1 unified in-game map (2026-10-11)

Status: **R0 VISUAL FAIL / R1 SHADOW CHECKER DELIVERY FAIL / R2 READ-ONLY MAP CANDIDATE, RUNTIME PENDING**. User screenshot from P0194 iteration still shows resource percentage beside earlier action clusters rather than accepted v4 bottom-center; harmful lane not visibly established. Screenshot does not prove which Lua artifact was installed, so root cause is unproven. User explicitly rejects sequential one-widget layout experiments. P0194 R2 provides one in-game UIParent-percent blue-v4/gold-observed overlay for all 13 named Logres proxies, no protected/native control mutation, combat-deferred activation, mouse transparent. R1 failed before writing because its new checker demanded nonexistent `viewport.width`/`viewport.height` snippets instead of actual `viewportWidth`/`viewportHeight`; R2 repairs that self-mismatch. Accept exact prior R0 tree or clean P0193; preserve delivery/runtime failures. **Next:** one full-screen overlay screenshot, then one coherent supported whole-screen placement/reflow; no individual element trial series. Bar4/5, secure native harmful, dynamic Quest/native access, party/pet/special fallback remain capability gated.

## H.2 P0192 measured / P0194 implementation constraints (2026-10-11)

Status: **13/13 READ-ONLY GEOMETRY MEASURED, PLACEMENT/COLLISION OPEN**. Verified `main` `3777620`, user `0.0.102-dev` loadCount 242 Layout Check 16/23/0 PASS; Phase 0 Run All existing checks PASS. Canonical actual/planned pairs in `../evidence/P0193_H2_GEOMETRY_RUNTIME_2026-10-11.json`, caveats in paired Markdown. Primary 4x3 and Utility 3x4 must be coherently reflowed; target actual 16.9% width and aura 11.1% each cannot be centered in 13% + 6%+6% planning boxes without overlap. Quest/native dock not jointly probed; secure native HARMFUL anonymous containers and Blizzard special/group fallback remain unmeasured. P0192 R0 pre-write delivery FAIL retained. **P0193 R0 prewrite delivery FAIL** (historical version pin in evidence checker, corrected in R1 before tracked writes). **P0193 R1 delivery FAIL after shadow checks** (`git diff --check`: `docs/memory/CURRENT.md:79: new blank line at EOF`); transactional applier restored original tracked files and removed new files. R2 strips extra terminal newlines and checks candidate diffs before writing. **Next after P0193 docs checkpoint push: P0194 bounded, out-of-combat/fail-open placement beginning with eligible action and player reaction frames; do not call H.2 complete.**

## Historical H.2 P0192 diagnostic preparation (superseded by P0193 results)

Status: **SOURCE AUDIT COMPLETE / IN-CLIENT MEASUREMENT OPEN.** Verified user push P0191 `57c3112` makes D-045 and 13 literal v4 percentages durable. P0192 prepares a read-only `0.0.102-dev` extension to **existing Phase H Layout Check**, reporting actual normalized addon-frame geometry with MISSING/DEFERRED for absent/secret-capable/hidden/unlaid-out data; no combat measurement, protected/native visibility inspection, or geometry mutation. Source shows Primary 4x3 183x136, Secondary/Utility 3x4 136x183, pet 5x2 230x89, anonymous native harmful containers beyond named-frame probe, variable Active Quest height and stock native-access dock collision concerns. Source and mapping table: `../evidence/P0192_H2_GEOMETRY_AUDIT_2026-10-11.md`. Next: WoW Layout Check, Run All, screenshot and export; do not claim layout PASS. Historic ObjectiveTracker flash and special combat/vehicle/mode deferrals remain OPEN.

## H.2 approved v4 design geometry — P0191 (2026-10-11)

Status: **USER-APPROVED DESIGN / RUNTIME GEOMETRY OPEN**. The 13 percent rectangles, exact source export and last agreed Main Y 60.4% correction are canonical at `docs/design/layout/SCREEN_MAP_V4.json`; details and meanings in `.md` and D-045. Target fallback is right-offset with symmetrical left debuffs/right buffs; bottom-center Player Debuffs sit above Player Resource; left class/totem strip sits above Secondary/Main. Assistant's earlier wrong left-side resource/debuff and centered-target map interpretations are superseded design failures, not runtime evidence. This is a **docs-only** P0191 candidate with no Lua changes, actual collision PASS or WoW deploy. Next after verified push: P0192 map boxes to Logres P0166 anchors, assess full density and native fallback collisions, then narrow fail-open implementation/runtime proof. Preserve H.1 special environmental deferrals.

## H.2 authored whole-screen layout calibration (P0190 handoff)

Status: **OPEN / NEXT P0191.** Verified `main` P0189 `bd0c36a`; loadCount 239 and user confirm automatic Main normal screen, OFF restoration, ON reactivation and integrated checks. H.1 is accepted in observed ordinary scope; special combat/vehicle/possess/override/form/petbattle remain separate environmental deferrals. P0166 integration anchors are already implemented, but realistic crowded-screen default positions and collision/spacing remain uncalibrated. Start from existing `Integration/Layout.lua`, approved D-032/D-034 and actual screen evidence; preserve required Blizzard fallbacks. No broad hide, secure combat mutation or generic layout editor. Canonical P0190 evidence records bounded acceptance.


## P0189 — automatic normal Main startup (runtime candidate)

Status: **CLOSED FOR OBSERVED ORDINARY AUTOMATIC STARTUP / SPECIAL MODES ENVIRONMENTALLY DEFERRED**. GitHub `main` P0189 `bd0c36a` verified and user reports all tests worked. LoadCount 239 confirms fresh automatically armed `CANDIDATE` (1/0), manual OFF `STOCK` with optOut=true (1/1), manual ON `CANDIDATE` (2/1), and final integrated `CANDIDATE` 7/6 `error=nil` with 12/12 Primary routing and ownership 17 PASS / 18 STOCK / 0 FAIL. No intervening `mainreplacecheck` proves opt-out persistence after the toggle, but user accepted the instructed sequence. No direct Edit Mode/geometry/native special-mode trace was exported. Vehicle, override, possess, form, petbattle and combat transitions remain ENVIRONMENTAL DEFERRALS; fallback stays stock as required. Prior P0187 R0/R1 and P0188 R0 negative evidence remains recorded. P0190 evidence is authoritative for bounded acceptance.

## Phase H.1 — P0187 R2 manual Main re-arm accepted; startup integration OPEN (2026-10-10)

Latest P0188 evidence: verified `main` `41c7d97`; user confirms the `0.0.100-dev` fix worked. Fresh STOCK → ON CANDIDATE → OFF STOCK → repeat ON CANDIDATE → OFF STOCK; Run All final 7 activations / 6 restores, `error=nil`, Primary keys 12/12, 35-row ownership 17 PASS / 18 STOCK / 0 FAIL. R0 repeat-ON runtime failure and R1 original delivery mismatch remain recorded below, not erased. This CLOSES the observed manual re-arm regression only. Main remains STOCK in the existing policy-only audit. Persistent startup normal-mode ownership and secure special/combat/EDIT fallback remain OPEN / ENVIRONMENTALLY DEFERRED as appropriate; P0189 next. See `../evidence/P0188_P0187_R2_NORMAL_RUNTIME_2026-10-10.md`.

## G.5 — Taxi camera ownership

Status:
**CLOSED FOR OBSERVED TAXI ZOOM SCOPE — P0160 R2 RUNTIME PASS.**

Canonical Taxi investigation:
`G5_TAXI_CAMERA_OWNERSHIP.md`

P0160 R2 is durable at `ae75989b` / `0.0.79-dev`.

Observed normal Taxi:
- start about `4.0096`;
- requested/effective target `50`;
- final `50`;
- 347 samples;
- 346 toward / 0 away;
- 0 direction switches;
- 2 source rebases;
- failures=0.

After landing:
- World start `50`;
- target `5`;
- final about `4.9806`;
- 158 samples;
- 156 toward / 1 away;
- 0 direction switches;
- 2 source rebases;
- failures=0.

The user visually confirmed outbound zoom and return after landing.

The P0159 `0 <-> 50` / 80-switch failure does not recur. G.5 Taxi zoom convergence is therefore closed for observed scope.

## G.6 — Captured DynamicCam profile parity

Status:
**CLOSED FOR CLAIMED OBSERVED SCOPE — P0162 RUNTIME PASS.**

Canonical:
`G6_DYNAMICCAM_PROFILE_PARITY.md`

P0161 is durable at `2a959094` / `0.0.80-dev` and runtime-accepted for the observed Taxi/settings/shoulder-offset scope: Taxi target `50`, continuous yaw `-20`, City landing return about `4.97-5.01`, rotate-back completion, City max-distance factor `1` with original factor `4` retained, and zero profile settings/rotation/secret/runtime failures.

Teleport/NPC/Fishing/Gathering and unobserved AFK behavior remain environmental deferrals.

P0162 R3 is durable at `4628f49e` / `0.0.81-dev` and runtime-accepted. The bounded wheel gate exercised quick accumulation and direction reset, preserved same-context manual zoom, restored/reacquired CameraZoom ownership across OFF/ON, and ended with zero hook conflicts, secret skips, or reactive failures.

Phase G is closed for claimed observed scope. Teleport/NPC/Fishing/Gathering and unobserved AFK behavior remain explicit environmental deferrals. DynamicCam UI fades remain a Phase H presentation boundary.

### Current world-entry timeout regression

Status:
**CLOSED FOR OBSERVED NORMAL WORLD ENTRY — P0156 RUNTIME PASS.**

P0156 is durable at `e1be731b` / `0.0.77-dev`. LoadCount `187` passed Phase G Camera World/Combat Check at world zoom about `5.0795` toward target `5`, with `targetReached=true`, `failures=0`, `secret=false`, and `error=nil`. Separate Run All repeated the PASS and completed cleanly.

The accepted P0156 sample reported `firstDelay=0` and `switches=0`.

P0159 subsequently exercised the direction-switch branch heavily during the real Taxi landing failure (`80` switches). That newer evidence supersedes the earlier “unexercised” branch status while preserving the older P0154/P0155 failures.

No additional world-entry-specific patch is justified. P0160 R2 addresses the reproduced shared zoom-engine defect instead.

Canonical investigation:
`CAMERA_WORLD_ENTRY_TRANSITION_TIMEOUT_2026-10-06.md`.

## Active Quest

Status:
**CLOSED — P0126 RUNTIME + VISUAL PASS.**

P0126 is durable at `89b0c563d1ff5e12c61baa3e407725a90d9cefd4`
on `0.0.58-dev`.

The initial hover tooltip failure is preserved in evidence; R1 corrected it and
the final R3 composition passed. Whole-screen polish remains later calibration,
not an open Active Quest capability issue.

## NPC quest interaction ownership

Status:
**OPEN — OFFER SLICE ACCEPTED THROUGH P0133; LATER D-035 STATES REMAIN GATED.**

Canonical investigation:
`NPC_QUEST_INTERACTION_CAPABILITY.md`

P0129 runtime proves the naturally observed offer/detail path, one available
gossip quest row, and one two-choice reward metadata sample without secret/call
failures. Mutation function presence remained `invoked=0`.

`QUEST_PROGRESS` / `QUEST_COMPLETE` and other unobserved categories remain
environmentally deferred.

P0130 R1 closes the narrative lifecycle defect: OFF -> ON restores the same active
quest offer with `presentationReason=immersion-on-restore`, and integrated checks
remain clean.

P0131 final runtime evidence proves both tested offer mutations:
- Decline: `QUEST_FINISHED`, event-confirmed;
- Accept: matched `QUEST_ACCEPTED` after intermediate `QUEST_FINISHED`, with
  `finishedObserved=true` and no polling/timer.

P0131 is durable at `68233e64` / `0.0.63-dev`.

P0132 is durable at `671f9836` / `0.0.64-dev`.

Runtime/control behavior passes, including production Decline, production Accept,
non-mutating preview, Blizzard-visible fallback, and integrated checks.

P0133 is durable at `f2feead6` / `0.0.65-dev` and runtime + visual PASS:
Accept-left / Decline-right matches Blizzard while the fallback remains visible,
and integrated checks remain clean.

P0165 R1 is durable at `0e83af06` / `0.0.82-dev` and runtime-accepted for ordinary offer-control suppression/restoration. Stock Accept/Decline suppression applied with exact snapshot/restoration and zero observed suppression failures/secrets; production Decline remained event-confirmed. PvP-confirmation and auto-accept remain Blizzard-owned. Continue / Complete, rewards, gossip selection, and all broader Blizzard quest suppression remain separate gates.

P0166 moves the active Phase H work to integration-owned semantic layout anchors; it does not expand any suppression or quest mutation boundary.

## Closed Phase G investigations

G.1 DynamicCam profile capture:
**CLOSED — PASS.**

G.2 World/Combat camera zoom capability:
**CLOSED — RUNTIME + INTEGRATION PASS.**

G.3 production World/Combat camera ownership:
**CLOSED — RUNTIME + INTEGRATION PASS.**

G.4 City camera ownership:
**CLOSED — RUNTIME + INTEGRATION PASS on `0.0.43-dev`.**

G.5 target-50 without CVar mutation:
**CLOSED — CLEAN NEGATIVE on `0.0.44-dev`.**

G.6 captured DynamicCam profile parity:
**CLOSED FOR CLAIMED OBSERVED SCOPE — P0162 RUNTIME PASS on `0.0.81-dev`.**

## Other tracked non-blocking defects / deferred domains

- `D4_TARGETFRAME_REASSERTION_INTERMITTENT.md`
- `FUTURE_AURA_STATUS_PRESENTATION.md`
- `FUTURE_NAVIGATION_POI_TRACKING_CAPABILITY.md`

## Aura / status ownership

Status:
**OPEN — P0137 PLAYER HELPFUL PRODUCTION BASELINE ACCEPTED; HARMFUL/TARGET AURA CATEGORIES REMAIN DEFERRED.**

Canonical investigation:
`FUTURE_AURA_STATUS_PRESENTATION.md`.

No stock aura/status suppression is authorized.

P0135 resolves the source/policy layer and accepts D-041:
- `C_UnitAuras` is the source family;
- per-index aura secrecy preflight is mandatory;
- `UNIT_AURA` is invalidation only;
- urgent player harmful status outranks passive helpful status;
- target actionable status remains gated by world-target placement;
- private/group aura surfaces remain Blizzard-owned;
- no stock suppression is authorized.

P0136 is now implemented as a bounded secret-first diagnostic on
`0.0.66-dev`. It discards `UNIT_AURA` payload arguments, never queries a
secret/indeterminate aura index, and does not mutate or suppress Blizzard UI.

Runtime evidence now establishes ordinary populated player helpful data and safe
empty-state target scans with zero failures.

Populated player harmful and populated target categories remain environmental
DEFERRED, and no secret-skip branch was encountered.

Production implementation may therefore advance only for player helpful status,
with Blizzard completeness fallback preserved.

P0136 is durable at `ef769f6` / `0.0.66-dev`.

P0137 `0.0.67-dev` prepares only `HELPFUL|PLAYER` presentation:
- maximum four passive icons from a six-index bounded scan;
- native icon unchanged;
- minimal sheet-04 frame;
- ordinary lower-right stack count when >1;
- no duration/timer sweep/polling;
- event-driven `UNIT_AURA` invalidation;
- Blizzard player aura presentation untouched.

P0137 is durable at `2b578759` / `0.0.67-dev` and runtime + visual PASS.

The passive player-helpful lane is accepted. Populated player harmful/urgent,
populated target aura/status, private, and group ownership remain separately
gated/deferred. Do not manufacture those states solely to advance sequencing.

## World-attached target presentation

Status:
**OPEN / ENVIRONMENTALLY DEFERRED POSITIVE ANCHOR — P0140 FALLBACK/REACTION RUNTIME PASS.**

Canonical investigation:
`FUTURE_WORLD_TARGET_PRESENTATION.md`.

P0139 / D-042 source policy remains authoritative. P0140 is durable at
`f7e2c31d` / `0.0.68-dev`.

Runtime evidence proves:
- safe no-target/no-nameplate fallback;
- ordinary friendly reaction;
- ordinary `UnitIsTrivial=false`;
- zero probe failures / secret skips in the recorded samples;
- integrated `Run All` PASS.

No accessible target nameplate was observed, so behind-camera and hidden
addon-owned attachment paths remain environmental DEFERRED. Production relocation
remains blocked and the screen-space target remains canonical fallback.

## Navigation / minimap capability

Status:
**OPEN WITH ACCEPTED MANUAL-WAYPOINT BASELINE — P0148 RUNTIME + VISUAL PASS; QUEST/AREA-POI DEFERRED; TRACKING RESULTS BLOCKED.**

Canonical investigation:
`FUTURE_NAVIGATION_POI_TRACKING_CAPABILITY.md`.

P0142 / D-043 source policy remains authoritative.

P0143 proves current-map/player geometry, map world size, minimap view radius, and
multi-select tracking selector metadata/state. AreaPOI/current/quest destination
paths remain environmental DEFERRED; tracking-result/service-instance positions
remain source-blocked.

P0145 proves same-map manual-waypoint distance and clear fallback.

P0147 proves the live minimap-radius band mechanics but fails visual calibration.

P0148 is durable at `6f381a77` / `0.0.72-dev` and is runtime + visual PASS:
the stronger `1.20 / 1.05 / 0.85 / 0.70` scale anchors make close/medium/far depth
perceptible. Further amplitude tuning is deferred to later whole-interface polish.

P0123 remains off-tape runtime authority. Stock minimap ownership and unproven
quest/POI/tracking roles remain unchanged.

## Class / pet / special-control ownership

Status:
**P0152 R12 PET-ACTION RUNTIME + CONTROL + STATE-PRESENTATION PASS; FINAL VISUAL POLISH DEFERRED.**

Canonical investigation:
`FUTURE_CLASS_PET_SPECIAL_CONTROL_CAPABILITY.md`.

P0149 / D-044 source policy remains authoritative. P0150 R3 remains the accepted read-only source baseline.

P0152 is durable at `00aef4a90e5999140dc9082e68e934cfc854cb05` / `0.0.74-dev` and is accepted for the bounded pet-action slice. The final pet-state diagnostic recognized ten click-specific pet bindings, seven naturally readable/occupied slots, two active-state indicators, and one autocast indicator. Default-on arming succeeded, and the user confirmed both the visible state treatment and working pet button presses.

Stock PetActionBar remains available. Pet edit/reorder, binding replacement, PetActionBar suppression/restoration, PetFrame ownership, stance/form, totem, rune, alternate-power, discrete class-resource, and unsupported special-control ownership remain separately gated.

Exact pet-button ornament/contrast refinement is deferred to later whole-interface polish rather than treated as an open control defect.


## H.1 — Blizzard stock-surface ownership / suppression

Status:
**AUDIT COMPLETE — P0164; P0165 QUEST-OFFER CONTROL SUPPRESSION NEXT.**

P0164 classifies the current coexistence surface-by-surface. Existing runtime-proven suppression remains valid for Quiet Mode passive chat/social presentation, selective Player and Target shells, and conditional stock Bar 2–3 replacement. All incomplete information/control domains remain stock.

External UI-hider guidance was used narrowly: Hide Anything as a broad product reference and public MoveAny source for inspectable hide/restore mechanics. This does not authorize blanket hooks, parent locks, timer retries, or polling in Logres.

The next narrow investigation/implementation is P0165: identify the exact Forever stock quest-offer Accept/Decline controls and lifecycle, then suppress/restore only those controls while the proven Logres offer surface is ready. Progress/Continue, completion/Complete, rewards, gossip, and the QuestFrame root remain stock.

## P0166 — H.2 integration-owned anchors

Status:
**STRUCTURAL RUNTIME PASS — `a67e0cce`, `0.0.83-dev`.**

The integrated runtime reports 13 anchors, 15 binds, zero failures/missing/mismatches, clean Run All, and pet actions on the integration-owned `classPet` anchor. Objective Progress no longer depends on the detached target fallback.

Whole-screen visual spacing/collision calibration remains open.

Post-push tooling defect:
Layout Check was not registered in the Phase H developer panel even though the slash command and Run All integration existed. P0167 corrects the panel registration only; anchor geometry and capability policy are unchanged.

P0167 R0 delivery failure:
The first P0167 artifact failed during candidate construction before the checker suite or any tracked write because its applier assumed this P0166 section already existed in `ACTIVE.md`. The authoritative baseline did not contain that section. R1 used this append-only absence-gated update instead, but its own applier then failed before checker execution or tracked writes because an evidence `write()` call passed four positional arguments to a three-argument helper. R2 corrects that delivery-only defect and preserves both failures as evidence.

## P0169 — H.1 screenshot-backed stock Bar 4–5 integration (candidate, 2026-10-08)

A 1916×1198 production screenshot contradicts any claim that previous domain-level diagnostics established a visually clean interface. Previous assistant assertions that the Blizzard UI had almost entirely disappeared were inaccurate. Stock Main, PetFrame/PetActionBar, additional action bars, minimap, Objective Tracker, permanent XP, micro-menu are present; DPS/Issue Reporter may be addon surfaces. The lower-left conventional portrait is the pet and must not be classified as failed PlayerFrame suppression. Preserve this negative screenshot observation even if a later patch succeeds.

P0169 targets only source-backed and safely coverable ordinary native extra Bar 4/5 slots, matching secure button+binding+feedback and conditional stock visual/mouse restoration. Native source: Forever 70245 `Gethe/wow-ui-source@15666a6e67938a1ab5caf041406464251db111ca`, `Blizzard_ActionBar/Shared/MultiActionBars.xml` / `MultiActionBars.lua`. P0169 does not authorize blanket suppression of Main/Override/special action, PetFrame, tracker, minimap, XP, menu, party, class resource, or target status. Geometric move is an initial candidate, not approved visual final. Runtime result is pending; no Lua/protected/secret errors acceptable.

## P0170 — P0169 clean-login source readiness regression (OPEN — runtime candidate)

Verified main `74ff4156` / P0169 `0.0.86-dev`. In the uploaded 2026-10-08 diagnostics, immediately after `PLAYER_LOGIN`/reload, `stockreplacecheck` said PASS while stock replacement was `requested=false applied=false pending=false`, with `lastError=Bar 4/5 source configuration unreadable`; Bar 4 and Bar 5 Logres clusters were initially hidden. This was an actual startup regression, not a passing stock suppression state. After a `checkall` lifecycle/preference exercise, `requested=true applied=true`, native Bar 2–5 alpha/mouse and matching routing were correct, and the 15-anchor layout passed. The recovery was **induced by diagnostics**, not clean-login convergence.

Source cause: `StockReplacement:EnableReplacement()` cleared requested state when `Settings.GetValue(PROXY_SHOW_ACTIONBAR_4/5)` was not yet readable; `StockReplacement:HandleEvent()` retried only combat deferrals, not initial settings readiness; Stock Replace Check validated suppressed alpha/mouse only **if already applied**, then erroneously returned PASS for unapplied Immersion. `SecondaryUtility:RefreshExtraVisibility()` also replaced last-known true with nil on transient settings unavailability. P0170 corrects these narrow paths with event-driven retry and last-known safe visibility, plus a fail-closed diagnostic. Runtime CLEAN LOGIN GATE PENDING; no passive success inference from `Run All`.

## P0171 — repeated H.1 scope/delivery failures (OPEN, 2026-10-08)

Verified main `95aaa593` / P0170 `0.0.87-dev` fixes the observed first-login stock Bars 2–5 recovery (one deferral/one event retry; expected/requested/applied=true). It does **not** close screenshot-wide H.1. The user again rejected serial micro-slices and inaccurate claims that already-proven surfaces meant the remaining native interface was addressed. Current work is a **consolidated remaining-stock-UI capability, on-demand fallback, reversible suppression and Logres positioning integration**; require one whole-screen/interaction test. Open domains: normal/special Main, pet controls/frame/edit/bindings, minimap/navigation, full objectives/log, persistent XP, micro-menu; see canonical evidence `../evidence/P0171_H1_SCOPE_AND_DELIVERY_FAILURES_2026-10-08.md`. Do not suppress required/protected surfaces without safe replacement. Preserve P0169 initial false diagnostic PASS and P0167/P0168/P0170 preflight delivery failures. Status: **OPEN, not an audit-only task and not a runtime PASS**.

## P0172 — four native domains with on-demand stock access (2026-10-08)

P0171 is verified main `26fa1ef7`; the screenshot-wide H.1 objective remains open. One coordinated P0172 candidate `0.0.88-dev` folds actual Blizzard frame roots for minimap, all watched objectives, status/XP and micro-menu/bags, while providing a persistent small Logres dock that restores each stock information/control source on demand. `Hide()` is used instead of alpha-only hide to avoid invisible click regions; source snapshot and combat-safe restoration are required. Logs alone cannot prove that Blizzard never re-shows a managed root. Main/override/special action and pet secure/edit units are explicitly *unfinished* and stay stock; do not pretend this is all-UI completion. See `../evidence/P0172_NATIVE_SURFACE_SOURCE_AND_RUNTIME_GATE_2026-10-08.md`. In-game test pending; negative events and protected failures must be preserved, not treated as PASS. The next work stays part of one integrated H.1 objective, not independent polish.

### P0173 — primary stock ownership gate

After verified P0172 main `3a5028c8` / `0.0.88-dev`, the user reports dock controls working and primary Blizzard bar still visible. Source audit confirms native Main includes secure page/edit and MKB/gamepad/attachment behavior, with dedicated possess/vehicle/override/special controls; normal Primary secure button and manually available key routing alone do not imply complete Main ownership. Simple `MainActionBar:Hide()` without combat-safe special-mode restoration is a **DEFERRED/UNSAFE path**, not an accepted UI cleanup. Candidate P0173 `0.0.89-dev` records explicit read-only native source/mode gate and permits existing temporary Action Keys manual proof without default routing or suppression. Gameplay/runtime proof pending, H.1 OPEN.

### P0174 — action interaction, native cast and tracker coexistence (2026-10-08)

P0173 verified at `f9c99685` / `0.0.89-dev`: Primary read-only normal ownership PASS, optional routing ON `candidate=true`, routing OFF stock restored, all four original native domains folded, Run All clean. New user-reported limitations: action drag rearrangement absent, native cast bars still displayed, intermittent quest tracker return, Logres actions/aura tooltips absent. P0174 `0.0.90-dev` combines source-backed drag/swap and hover tooltips with reversible CAST native-access domain and event-targeted objective/cast re-fold; runtime candidate, all newly changed behaviors untested. Qualitative cast glyphs do not replace cast duration, so native on-demand CAST access is mandatory. No Main secure suppression or H.1 closure.

### P0174 R1 — failed pre-write shadow memory check (2026-10-08)

P0174 R1 SHA-256 `91146e93ad9c01a297976da316327ffc5325ea149cdff4b39aaca2b14f808c8d` reached the shadow static checker suite, then failed at `check_memory_health.py`: the generated `docs/memory/CURRENT.md` contained zero `## Success Criteria` and zero `## Relevant References` headings. User provided full terminal output proving this failure. R1 refused before tracked writes; the user's P0174 local changes remained in place. R1 is SUPERSEDED by P0174 R2; do not stage/reset/reapply R1. R2 restores canonical headings, validates the same combined candidate, and preserves the runtime issues as OPEN.

### P0174 R2 — tracker/cast native reappearance correction (2026-10-08)

P0174 `0.0.90-dev` was applied locally and its static manifest uploaded, but remote main remained P0173 `f9c99685`. First screenshot shows the native Objective Tracker visibly back over the native-access dock; user reports the tracker intermittently vanishes/reappears, while native player/target cast bars return in combat and Blizzard auras remain. The user's explicit report is negative runtime evidence, not a PASS. P0174's `Fold()`/`Refold()` policy holds an existing snapshot but event-only invalidation can miss later native `Show()` calls. R2 makes source-specific OnShow re-folds outside lockdown, preserving intentional manual dock opens and restoration, and adds accurate reappearance/combat-deferral counters. **No secure combat cast suppression is claimed.** Comprehensive player harmful/private and target aura visuals and suppression remain OPEN under D-041; no unsafe blanket aura hide. R2 runtime not yet tested. P0174 and R2 are one checkpoint, with no intervening Git push.

### P0174 R3 — combat cast visibility gate (2026-10-08)

The user tested P0174 R2 `0.0.90-dev`: the native Objective Tracker no longer reappears, accepted for the observed quest-update scope. **Native player/target cast/channel bars still reappear during combat.** Uploaded `LOGRES_DIAGNOSTICS_LATEST.lua` shows `nativeuicheck` 5 folded/0 open, source-specific tracker `onshow-refold`, `nativeShows=30/20`, `combatDeferred=2`, and `pending=0` after combat. The out-of-combat PASS does not prove combat-time native presentation. Remote main remains P0173 `f9c99685`; P0174 and R2/R3 are local, unpushed candidates. Preserve this negative evidence.

Pinned Forever Blizzard source `Gethe/wow-ui-source@15666a6e67938a1ab5caf041406464251db111ca` (`Blizzard_UIPanels_Game/Shared/CastingBarFrame.lua`, `Blizzard_UnitFrame/Mainline/TargetFrame.lua`) implements `CastingBarMixin:ShouldShowCastBar()` through `self.showCastbar` and offers `SetAndUpdateShowCastbar(showCastbar)`. R3 arms each of the three exact P0174 native cast sources' native show policy **out of combat**, before folding them; captures original flags only as opaque restoration tokens; and restores them through Blizzard's own setter when CAST is manually opened, Immersion turns OFF, or the module is disabled. No SetCVar, combat-time Hide/alpha, secure-handler snippets, reparenting, global hooks, or polling. If the setter is unavailable or fails, no cast folding authorization is granted, and stock remains the fallback. Native `OnShow` during combat while armed is recorded as a persistent escape, not a PASS after release. The existing CAST access dock is the explicit opt-in native casting-detail fallback (open before combat if exact progress is needed); Logres's production cast cue remains symbolic-only. Special-mode and combat-time CAST toggle are not claimed complete; full D-041 enemy/player aura replacement remains OPEN. Runtime validation of the new gate is PENDING; a source-backed hypothesis is not a PASS.

## H.1 P0175 — player harmful / target status presentation (2026-10-08)

P0174 R3 verified pushed at `996f6099`; user observed no issues, and native diagnostics show five folded domains and zero cast-gate escapes. This resolves the observed R2 combat-cast recurrence; preserve earlier R1/R2 failures. P0175 is additive prioritized aura presentation and not yet proven in client. D-041 stock/private/group aura preservation and D-042 world attachment gates stay open. P0136 missing populated player harmful/target evidence remains environmental deferral until naturally encountered; static sample preview does not resolve it. Main/special secure action bar remains a separate H.1 blocker.

### P0175 R1 — panel validation and target helpful coverage correction (2026-10-08)

The first P0175 delivery omitted the Status Aura Check/Preview controls from the developer panel despite panel-centric established validation; this was an integration failure. User also reports no visible enemy buff/debuff icons; P0175 source lacked an unqualified target `HELPFUL` fallback, while whether naturally populated enemy status was available remains unverified. R1 registers Status Aura Check, Preview ON, Preview OFF in Phase H and relocates the unchanged three pet-action execution probe buttons to Phase C (both phases stay within 15 buttons). It adds a general target `HELPFUL` fallback after urgent/priority target filters and distinguishes preview, populated live evidence, and environmental deferral in the status diagnostic. Blizzard aura frames remain stock, with D-041/D-042 gates unchanged. R1 is a corrective candidate until in-game validation; do not count static preview as populated runtime coverage.
### P0175 R2 — target debuff separation and loot flash (2026-10-08)

The user saw buffs on player and enemy but no debuffs after R1, plus one short quest-frame flash while looting. Runtime diagnostics proved preview icons (`2/3`) but did not prove populated live harmful data (player empty, target absent). A five-icon shared enemy status capacity could allow helpful effects to crowd out harmful effects. R2 splits target helpful/harmful into independent event-driven rows with separate category diagnostics, retains the existing player harmful row, source secret preflights, Blizzard aura fallback and Phase H status panel controls. It records the brief loot-associated Objective Tracker flash as OPEN / INTERMITTENT / UNREPRODUCED, not fixed by repeating Hide or polling; targeted cause and live harmful proof remain next acceptance gates. No blanket native aura or tracker suppression is authorized.

### P0175 R3 — preference-transition resource-bar regression (2026-10-08)

R2 failed in WoW: Phase 0 Run All stopped after Sensor Check with `StatusAuras.lua:273: attempt to index local 'rows' (a nil value)`, and persisted `immersionEnabled=false` hid the Logres mana resource bar. The R2 disabled aura snapshot omitted target `harmfulRows` / `helpfulRows` while the renderer always indexed those tables. P0175 R3 adds empty row tables on this disabled path and a new regression checker, retains player/target status visual features and Blizzard aura fallback. Runtime proof pending; no push. See `docs/memory/evidence/P0175_R3_PREFS_RESOURCE_RESTORE_2026-10-08.md`.

### P0176 — event-latched aura evidence and R3 runtime acceptance (2026-10-08)

P0175 R3 is now verified on `main` at `c55b6d7` / `0.0.91-dev`. Latest in-client `checkall` reached completion: Preference/Lifecycle/HUD and Status Aura checks passed; saved Immersion ON and HUD `visible=true`; no repeated nil-rows error. This closes R2's diagnosed Run All failure within its observed scope without erasing that failure. Live harmful samples remained empty/target absent and are DEFERRED, not PASS; brief looting quest flash remains OPEN/INTERMITTENT. P0176 `0.0.92-dev` is an untested read-only, event-latched per-category evidence candidate exposed in the existing Phase H Status Aura Check. Native aura fallback and all secure/protected boundaries remain unchanged.

### P0176 R1 — prewrite checker-compatibility correction (2026-10-08)

The original P0176 applier FAILED SAFELY before tracked writes after `check_status_aura_disabled_contract.py` could no longer isolate the disabled snapshot. The live-history instrumentation had been inserted within the active `elseif` branch. This prewrite failure is preserved, not counted as a WoW test or a successful patch. R1 moves the history call after the completed snapshot branch, gated on active/non-preview state, without modifying the R3 regression checker, rendering or aura sources. R1 requires fresh full-suite and WoW validation; original P0176 is superseded.

### P0177 — Independent Logres aura-source engine comparison (2026-10-08)

P0176 R1 is verified on main at `5379a9f` (`0.0.92-dev`). Runtime loadCount 224 confirmed two clean Run All completions and preview-excluded history; target helpful max=1 / positiveReads=4, player/target harmful max=0, final aggregate 456 secret skips across 53 scans (not unique auras), no source failures. Harmful-source capability is still DEFERRED. A source audit of WeakAuras (AuraUtil enumeration/trigger pipeline) and Plater (helpful/harmful separation, slot enumeration) informs P0177's *independently written* source engine, but their full code and restricted-source read strategies are not copied. Candidate `0.0.93-dev` adds a strictly read-only, per-index secret-preflight comparison of canonical HARMFUL/HELPFUL versus priority filters through the existing Phase H Status Aura Check. Preview and unsupported/absent targets defer; production renderers, stock aura coverage, native cast gate and quest native access remain unchanged. No renderer promotion or live harmful PASS until in-client evidence. The loot quest-tracker flash remains OPEN/INTERMITTENT.

### P0177 R1 — Recover uncommitted source files (2026-10-09)

The user pushed P0177 but GitHub `main` at `a2eed84` contains only the 12 modified tracked files: the TOC and Commands refer to a source engine not present on GitHub. The new `AuraSourceEngine.lua`, checker, patch/evidence and manifest were omitted. This is a real durability failure, not an in-game failure: client loadCount 225 at `0.0.93-dev` ran the local reader and completed Run All. Source compare observed target HELPFUL base ordinary=1 vs priority=0; HARMFUL remained empty/secret-restricted and hostile-only target proof remains deferred. P0177 R1 reconstructs missing files from the original ZIP and updates memory; no runtime logic changes. Verify the complete new-file set in the next user push before advancing. Loot quest flash and primary secure ownership remain open.

## P0178 — permanent Blizzard/Logres UI ownership checker (2026-10-09)

After GitHub verified P0177 R1 at `0f3f0b7`, the user requested a **flag-aware, expandable whole-interface** checker instead of repeated single-domain diagnostics, explicitly noting existing diagnostics already cover most behavior. P0178 adds a centrally registered, read-only inventory of Blizzard surfaces and Logres replacement/fallback (including deliberately stock domains), and displays the matrix in Phase 0 plus Run All. It consumes existing module debug snapshots; no new direct Blizzard presentation reads, polling or frame mutation. Classifications are PASS/FAIL/DEFERRED/STOCK; STOCK means intended retained fallback, not empirically verified visibility. Existing harmful-source limits, primary secure action fallback, and loot ObjectiveTracker flash remain open. Candidate `0.0.94-dev` requires full static and WoW validation before acceptance.

## P0178 R1 — Lua command-dispatch startup regression (2026-10-09)

Original P0178 `0.0.94-dev` failed in-client: `/logres` unavailable and another addon recorded `Commands.lua:4921: function at line 4566 has more than 60 upvalues`. Cause: added locally captured `runUIOwnershipCheck` exceeded Forever Lua's handler upvalue limit. The static checker and mock tests had missed whole-file compatibility. Preserve this as FAIL. Corrective R1 candidate `0.0.95-dev` dispatches via already-captured `Logres:RunUIOwnershipCheck()` instead, enhances the permanent audit checker to reject the local capture, and retains the same 35 ownership registrations. R1 requires exact-base/mixed-original-source validation, shadow static suite, deployment, `/reload`, restored `/logres`, UI Ownership Check, and Run All. This is a candidate, not runtime PASS. See `docs/memory/evidence/P0178_R1_SLASH_UPVALUE_FIX_2026-10-09.md`.

## P0179 — P0178 R1 verified ownership audit runtime (2026-10-09)

GitHub `main` `fd0dc88` contains corrected P0178 R1 `0.0.95-dev`. Uploaded loadCount 229 diagnostics confirm `/logres` registered, Phase 0 `uiownershipcheck` and Run All completed in Immersion ON and OFF (and ON again), plus lifecycle/preference PASS. Ownership matrix: ON **35 total / 17 PASS / 18 STOCK / 0 FAIL / 0 DEFERRED**; OFF **35 total / 16 PASS / 19 STOCK / 0 FAIL / 0 DEFERRED**. Five native fold domains and cast gate matched expected ON/OFF states; observed HUD visibility and player/target/chat/secondary action ownership cohered. `STOCK` means deliberately retained ownership and often `not inspected`, **not** verified Blizzard-frame visibility or replacement completeness. The original P0178 `0.0.94-dev` compile failure (`handleCommand` >60 upvalues; `/logres` absent) is still FAIL history; R1 fixes the observed startup regression.

The UI ownership registry must expand with future Logres UI ownership changes; existing specialized checks and Run All remain active. No new code or native suppression in P0179. Phase H.1 remains OPEN: naturally populated player/target harmful aura live/visual evidence still deferred, hostile-target buff classification unknown, loot-linked ObjectiveTracker flash intermittent/unreproduced, and primary/special/pet/party/minimap/full-quest stock coverage capability-gated. Canonical evidence `docs/memory/evidence/P0179_ACCEPT_P0178_R1_RUNTIME_2026-10-09.md`.

## P0180 — event-driven harmful-aura evidence checkpoint (2026-10-09)

GitHub `main` verified at `8f5d94f`: P0179 docs-only runtime acceptance durable; P0178 R1 `0.0.95-dev` UI ownership registry is an accepted ongoing regression gate (35 surfaces; Immersion ON 17/18 PASS/STOCK, OFF 16/19, zero FAIL for observed checks). P0180 candidate `0.0.96-dev` adds event-latched canonical-versus-priority aura *diagnostic* via existing `StatusAuras` events, with ordinary-safe friendly/attackable/unknown target classification. Preview and Immersion OFF excluded. No new renderer ownership, native mutation or polling; no harmful-aura runtime proof claimed. Stock fallback remains. Original P0178 >60-upvalue startup FAIL remains historical. Loot ObjectiveTracker flash remains intermittent/unreproduced and primary/special action ownership remains incomplete.

## P0181 — P0180 runtime acceptance and panel-only workflow correction (2026-10-09)

GitHub `main` `d45097c` contains P0180 (`0.0.96-dev`). User-uploaded `LOGRES_DIAGNOSTICS_LATEST.lua`, loadCount 232, has a complete Phase 0 **Run All** with no recorded Lua/command errors, and the 35-row UI Ownership summary ON **17 PASS / 18 STOCK / 0 FAIL / 0 DEFERRED**. Event history correctly distinguishes ordinary-empty, restricted, and one friendly-target HELPFUL general-filter candidate: prior P0180 session samples playerHarmful 2 empty, targetHarmful 9 with 6 restricted (8 hostile-classified/1 friendly), targetHelpful 9 with 1 ordinary positive on a friendly target and 6 restricted. No ordinary hostile target HELPFUL positive or player/target HARMFUL positive was proven. Restriction skips are not hidden-aura counts. P0180 is accepted **only for its observed diagnostic and regression scope**, with Blizzard aura fallbacks preserved; Phase H.1 remains OPEN.

**Process failure:** the assistant repeatedly gave slash commands despite the user requiring the developer panel and treated a not-yet-persisted Run All result as if the user had not run the test, wasting a duplicate test/reload. Correct future practice: use actual Phase 0 **Run All / UI Ownership Check**, Phase H **Status Aura Check/Preview** buttons; never demand repeated testing merely because an older SavedVariables snapshot lacks the run. P0181 changes documentation only. Historical P0178 >60-upvalue crash, P0175 R2 nil-rows, intermittent loot ObjectiveTracker flash, incomplete Main/special secure ownership, pet/party/class/minimap/full-quest/auras remain explicitly open as applicable. After P0181 acceptance, prioritize targeted Main/Override/special-action ownership capability review, not another generic aura scan.

## P0182 — restore target nameplate-only debuff filter coverage (2026-10-09)

Verified `main` `2adce36` contains P0181; event-history diagnostics passed but real player/hostile-target debuffs remain unproven, and user reports missing debuff display. Code review identified one concrete production filtering omission: target `HARMFUL|PLAYER` and `HARMFUL` omit the API's `INCLUDE_NAME_PLATE_ONLY` flag, excluding a legitimate nameplate-only class of effects. P0182 candidate `0.0.97-dev` adds nameplate-inclusive target harmful descriptors ahead of the existing fallbacks (which are retained), with bounded existing source enumeration, secret-first index preflight, deduplication and separate harmful/helpful rendering unchanged. No new diagnostics, unrelated action-bar work, native suppression or gameplay PASS is claimed. Existing player harmful lane remains separate; it may have additional unproven issues. Future verification exclusively through Phase H Status Aura panel actions and Phase 0 Run All / UI Ownership Check. Live harmful rendering and protected restrictions remain DEFERRED until observed. The P0181 Main/Override next-step prioritization was a planning error and is superseded by this debuff-first task; action work remains OPEN for afterward.

## P0183 — native secure-rendered Logres debuffs (2026-10-09)

P0181 is verified on GitHub `main` `2adce36` / `0.0.96-dev`. The user reports **Blizzard debuffs visible but no Logres debuffs**; P0182 nameplate-only filter trial did not resolve that. Prior P0176–P0180 scans filtered restricted indexed harmful auras out *before* Logres icon creation; repeated diagnostics alone cannot provide a rendered debuff. Source inspection of pinned Forever `Blizzard_CustomAuraContainer` and Forever-compatible WeakAuras/Musca-Auras shows a separate native aura-rendering route: addon-owned `CustomAuraContainerTemplate` with native aura buttons. P0183 `0.0.98-dev` implements player and target native HARMFUL containers in Logres's semantic positions while preserving the existing preview and ordinary-read fallback, target helpful / player helpful, private/group/native stock auras, and 35-row ownership audit. Native readiness ≠ live icon proof; in-game visual/runtime acceptance remains PENDING. Phase H.1 stays on functioning debuffs; Main/special secure actions remain open later. Validation is via developer panel only. P0182 failed to establish visual debuff coverage and must not be declared an accepted fix.

## P0183 R1 — prewrite packaging failure, corrected

The first P0183 delivery failed before reading the Git baseline or writing tracked files: `P0183 PAYLOAD missing/corrupt __pycache__/P0182_APPLY.cpython-313.pyc`. The packaging manifest had included a development-only Python bytecode cache that was not shipped. This is an artifact-delivery FAIL, not a WoW runtime test and not a gameplay result. P0183 R1 rebuilds the payload hash list from an explicit allowlist of shipped source files, disables bytecode creation during its internal P0182 candidate import, and includes an archive/hash integrity smoke test. Source, native debuff design, candidate version and runtime acceptance gate are unchanged. The corrected archive must still pass its prewrite complete checker suite before any tracked change; actual Logres debuff visibility remains unproven until the in-game panel/visual gate.

## P0184 — P0183 R1 visual/runtime acceptance (2026-10-09)

Verified `main` `11a342b` includes P0183 R1 / `0.0.98-dev` native Logres HARMFUL containers. User confirms **Logres debuffs now appear**; icon polish may wait for full Phase H visual calibration. Uploaded loadCount 234 Phase 0 Run All completed, `native debuffs: ready=true active=true`, UI Ownership 35/17 PASS/18 STOCK/0 FAIL, no recorded command errors. Ordinary-indexed harmful snapshot still reports no selected aura; native restricted aura membership is deliberately not inspected, so that is not evidence against observed secure rendering. **P0183 PASS in observed visual/setup/regression scope; do not claim full player-vs-hostile-target, combat or Blizzard aura suppression completeness.** Blizzard aura stock fallback remains. P0182 filter-only negative result and original P0183 prewrite ZIP `__pycache__` failure remain preserved. P0184 docs-only acceptance pending user push. The next separate H.1 gate is secure Main/Override/special action editing/routing/restoration; cosmetic debuff styling deferred to whole-screen Phase H polish. Preserve intermittent post-loot ObjectiveTracker flash as OPEN/INTERMITTENT/UNREPRODUCED.

## P0185 — current normal-screen H.1 MainActionBar-only delivery gate (2026-10-09)

GitHub `main` **`4e999b1`** contains accepted P0184; P0183 R1 Logres native harmful icons visibly appear, and `0.0.98-dev` loadCount 234 Phase 0 Run All and 35-row ownership audit passed (17 PASS/18 STOCK/0 FAIL). User says **only the normal Main action bar remains to remove**. This is current user-observed unwanted persistent normal-screen presentation; earlier P0168/P0183 entries above are historic checkpoint descriptions, **not** active work. Stock policy entries are intentional fallback and often `not inspected`, not additional visibility defects. H.1 next is capability-gated Main normal-mode replacement/suppression, edit/bind or accessible stock edit fallback, special/Override/vehicle/possess modes stock-retained, combat-safe exact restoration, and no hidden clickable stock buttons. No broad suppression, no scope creep to class/pet/party/aura/quest/native dock, no new debuff diagnostics. P0185 only reconciles memory; no WoW change. Earlier P0182/P0183 packaging failures and intermittent loot flash remain preserved.

## P0185 R0 packaging/baseline failure; R1 correction (2026-10-09)

The first P0185 ZIP passed its own synthetic transform/integrity tests but failed on the user's clean pinned P0184 checkout **before any tracked writes**: `P0185 APPLY FAIL — unexpected source blob docs/memory/investigations/ACTIVE.md: 29b3e0b4d347395c5e06214f23cb7df66c4aae97`. Re-query of the **same** GitHub `main` commit `4e999b1` established that P0185 R0 had pinned stale blob IDs for seven memory files changed by P0184. R0's `ACTIVE.md` expectation `1896d955...` was wrong; the committed blob is `29b3e0b4...`. The original pre-write check rejected this, correctly preventing partial edits. **R0 is INVALID / SUPERSEDED, not a runtime FAIL.** No Git reset, WoW change, or repeat acceptance test is justified.

P0185 R1 corrects all seven blob IDs, additionally verifies each expected blob against both `HEAD:path` and the worktree, preserves the existing exact-head/clean-tree and candidate-shadow full-checker gates, and retains the same documentation-only scope. This is a source-locking/delivery correction; no addon behavior changed.

## P0186 — pinned Main secure-transition gate (2026-10-09)

Verified GitHub `main` `60886bb` contains P0185 docs-only reconciliation; runtime remains `0.0.98-dev`. Against the pinned Forever 70245 `Blizzard_ActionBarController/ActionBarController.lua`, Main is the active actionpage host for multiple *unskinned* special states, and native `ValidateActionBarTransition` calls Main Show/Hide. Current Logres Primary `PRIMARY_PAGE_DRIVER` handles only bars 1–6 while overriding `ACTIONBUTTON1`–`12`, and cannot refresh bindings in combat. This specifically falsifies the hypothesis that extending Bar 2–5 alpha/mouse suppression alone is a safe normal Main replacement. **Source blocker / direct hide NOT AUTHORIZED; no WoW runtime probe or implementation claimed.** Next exact code: integrated secure mode-aware route + normal Main presentation and special/edit/combat/OFF restoration, with stock fail-open on incomplete capability. Other intentional STOCK domains and P0183 aura acceptance unchanged. See P0186 patch/evidence.

## P0187 — Main normal secure replacement session candidate (2026-10-09)

Verified P0186 at `2421040`. Direct Main alpha/mouse suppression remains source-blocked because native Main handles unskinned special states and secure Primary normal override keys would hijack them. Candidate `0.0.99-dev` instead temporarily reparents native Main to an addon-owned `SecureHandlerStateTemplate` gate (native alpha/mouse/page unchanged), secure-hides the entire stock subtree in ordinary mode, and secure-opens it while Primary secure keys delegate to stock ActionButtons in special modes. Outside combat, OFF/Immersion OFF/edit entry restores original Main parent *before* route release, with exact prior routing. Session explicitly OFF after reload; panel-only arming/test. Native special mode driver, taint and protected parent behavior need actual WoW validation. No standalone special proof from an ordinary check; missing mode is DEFERRED, any protected/Lua/taint error is FAIL. No broad stock suppression or aura reopening.

## P0187 R0 in-client ON/OFF/ON failure and R1 correction (2026-10-09)

User evidence (`LOGRES_DIAGNOSTICS_LATEST.lua`, loadCount 236, `0.0.99-dev`): initial `mainreplace on` CANDIDATE (`applied=true`, activations 1); `mainreplace off` STOCK (`applied=false`, restorations 1); subsequent ON repeatedly FAILED with `MainReplacement.lua:200: secure normal mode gate not established` (`armed=true`, `applied=false`, activations 1, restores 1). OFF afterward reported stale FAIL despite native stock already restored. This establishes a **reproducible re-arm failure, NOT a failed first release**. No special/combat mode was tested; no Lua traceback outside the intentional secure-gate assertion appears in the supplied panel diagnostics. This is not a test that stock was physically clickable afterward.

Narrow inferred cause, supported by secure state-driver implementation: unregistering `state-logresmode` stops updates but retains the `normal` attribute. After OFF explicitly shows the reusable gate, re-registering the same `normal` value does not trigger `_onstate-logresmode`, so Main remains visible under the gate and the fail-open assertion at line 200 fires. R1 clears only its own secure handler `state-logresmode` attribute out of combat when releasing and immediately before re-registering. Original Main parent restoration precedes release reset; routing release remains after native restoration. Failed-ON rollback also clears the addon state. OFF clears a stale failed-ON diagnostic if stock is already released. R1 adds order-sensitive static checker assertions for re-arm safety, without polling/hooks/native attribute mutation.

R1 `0.0.100-dev` is an **untested corrective runtime candidate** against the **P0187-applied but uncommitted** checkout at `HEAD` `2421040`. It has no runtime PASS until panel ON → OFF → ON → OFF is repeated and normal native visibility/click, Primary keys, Immersion OFF and Edit Mode recover. Native special states remain environmentally DEFERRED unless naturally observed. The earlier R0 runtime failure remains durable negative evidence; do not classify H.1 complete until restoration re-test.

## P0187 R1 package baseline failure / R2 delivery (2026-10-10)

The initial R1 applier **FAILED before tracked writes** with `unexpected P0187 applied source: tools/check_main_replacement_contract.py`. R1 had a correct hash for the R0 ZIP checker but the user's working copy differed; the local difference is not proven semantic. The user's checkout also has unrelated untracked files and `:Zone.Identifier` attachments; R1's blanket untracked-state rejection would have been an additional incorrect gate. R2 checks all 12 transformed tracked files against the exact R0 applier and the checker AST against shipped R0, preserves formatting-only differences, and ignores unrelated untracked files. R2 is a delivery correction, not an additional runtime PASS. If checker AST differs, abort and preserve it.

## P0215 — Approved percentage + Active Quest media candidate (2026-10-16)

P0214 pushed `1ae5948`; user observed coherent approved action frames and functioning button presses, with Action/Layout/Run All PASS in latest `0.0.123-dev` diagnostics loadCount 282. This is bounded P0214 visual acceptance, not universal hover/combat or protected proof. P0215 (runtime `0.0.124-dev`) derives 5 production TGA textures from approved sheets 02 and 10: one shared normal/compact percentage fill + diamond (resource/target/pet/ally/objective), and aged Active Quest panel/divider/glyph. No Lua behavior/Theme geometry/click/Blizzard/pet driver modification. New image hashes are guarded by the two existing canonical static contracts and a dedicated sheet-02/10 checker. **P0215 UNTESTED in WoW**, including dynamic panel sizing, text overlap and neutral-fill tint. Confirm in client before acceptance; retain any FAIL/DEFERRED result. Refer to `docs/memory/evidence/P0215_APPROVED_BAR_QUEST_MEDIA.md`.

### P0215 R0 PREWRITE FAIL / R1 corrective delivery

The original P0215 applier failed before tracked writes: `check_memory_health.py` rejected generated CURRENT.md, missing the three required headings `Success Criteria`, `Do Not Reopen Without New Evidence`, and `Relevant References`. User-reported `git status` showed only two unrelated/untracked PNG previews; original TGA source remained unmodified. **R1** corrects generated memory and asserts all seven heading contracts prewrite, preserves identical media payload. No WoW art or control PASS follows from fixing package delivery. Keep this negative result; see the P0215 evidence record.

## P0216 — H.3 resource-focus and completion distinction (2026-10-16)

P0215 pushed `8386e91`; user accepted the sheet-10 parchment and sheet-02 bar artwork, but screenshot/feedback exposed oversized opaque action cluster backing, under-scaled player-resource bar and weak ready-vs-in-progress contrast. P0216 removes ONLY the shared cluster backplate, retains individual approved action art/secure hitboxes, adds a dedicated wider player-resource bar style and a conditional ready/complete heraldic rule/seal/title/phrase in the already source-proven ActiveQuest renderer. Does not change global normal/compact bars, original assets, v4 anchors, pet/native visibility, secret-safe arithmetic, data or Blizzard fallbacks. Candidate until panel checks + WoW visual/interaction review. See `docs/memory/evidence/P0216_H3_SCREEN_COMPOSITION_POLISH.md`. Previous P0215 R0 prewrite CURRENT-heading failure remains recorded.

## P0217 — Approved dock and sparse target/pet/ally visual translation (2026-10-16)

P0216 pushed `905c847` and user accepted the visual result, but clarified that many approved H.3 elements remain unimplemented: do not declare H.3 near completion or repeatedly polish accepted resource/action/quest art. P0217 is a *bounded candidate*: two horizontal bronze dock TGA skins derived from accepted sheet-03 frame, six flat native-access tabs plus three generic red PET STOCK/BUFFS/TARGET addon-owned fallback buttons converted to this art, and quiet Theme-driven target/ally/pet title hairlines. All click surfaces, callback routing, unit sources/secret transport, Blizzard fallback policies, P0216 bar geometry, and v4 anchors unchanged. WoW proof is required via panel Native Access/HUD/Action/Layout/Run All and direct button/Immersion checks. See `docs/memory/evidence/P0217_H3_NATIVE_DOCK_TARGET_ALLY_ART.md`. P0215 R0 prewrite memory failure and historical pet/aura/runtime negatives remain recorded.

## P0218 — H.3 sheet-04 compact aura urgency and stack presentation (2026-10-16)

GitHub main P0217 `b841afa` verified, user reports native dock/target/pet/ally visual controls functioning as expected; latest `0.0.126-dev` loadCount 287 out-of-combat Run All PASS with 13/13 v4 envelopes and 35 ownership results (17 PASS, 18 deliberately STOCK, 0 FAIL). The test has positive target helpful source evidence but no populated harmful aura; do not count restricted aura transport or unavailable environments as visually passed. P0218 is a presentation-only sheet-04 candidate: add a small existing approved aura count-plate texture behind stacks and a restrained urgent-only top rule in addon-owned StatusAuras slots, via Theme. Keep native harmful renderer, secure membership, restricted data handling, player helpful and Blizzard fallback unchanged. No new aura inspection, changes to labels/sources, position, action bar, pet driver or stock controls. The existing approved P0200 frame and player-helpful count plate are reused, no speculative source/geometry redesign. P0218 R0 PREWRITE FAIL: prepared CURRENT_HANDOFF.md omitted the mandatory CURRENT.md authority pointer; check_memory_health.py rejected shadow candidate before tracked writes. R1 repairs the handoff and checks this contract explicitly. WoW status-preview, Native Access, Layout Check and Run All required. Historical failures remain. See `docs/memory/evidence/P0218_H3_AURA_STATE_PLATES.md`.

## P0219 — Compass approved sheet-12 art roles and missing capability correction (2026-10-16)

GitHub `main` P0218 `157e09c` verified; user corrects assistant's premature treatment of compass as mostly complete. P0219 visual-only candidate introduces approved quest pennon, local POI seal and tracking pip textures in distinct sheet-12 vertical lanes with explicit developer-only preview. Runtime compass still has real heading/manual waypoint only; the preview is NOT evidence that real quest/POI/tracking bearings exist. P0142/P0143 confirmed tracking-selection metadata and map geometry but no enumerated tracking result locations or observed safe quest/AreaPOI positions. Existing `NavigationSourceProbe.lua` remains the next source investigation action; full center focus/name fade/multiple real marker ownership also remain incomplete. Preserve stock minimap D-030, D-037/D-038 approved design, source secrecy, and protected interaction. No polling, fabricated bearings, or Gameplay/UI suppression. Validate Phase E Compass Art ON/OFF/Compass Check, Phase H Navigation Source Probe/H.2 Map/Layout, Phase 0 Run All; WoW UNVERIFIED. See `docs/memory/evidence/P0219_COMPASS_SHEET12_AND_CAPABILITY_GAP.md`.

## P0220 — Available unaccepted quests as local compass POIs (2026-10-16)

P0219 `63a7557` pushed and `0.0.128-dev` loadCount 290 Phase E Compass Art ON/OFF and Compass Check passed. Navigation Source Probe: map 1432, radius 133.33 yards, 23 tracking categories/4 active, no positioned AreaPOIs, no quest waypoint and zero reported failures. User extends D-037 local POI semantics to **nearby available but unaccepted quests**, separate from accepted/current quest major destinations. Forever 1.60.1 documents `C_QuestLine.GetAvailableQuestLines(mapID)` with quest-line x/y, name and questID; it is NOT an exhaustive quest-giver database. P0220 candidate (`0.0.129-dev`) adds optional, bounded (24), secret-gated read-only available quest-line capture with `C_QuestLog.IsOnQuest`/`IsQuestFlaggedCompleted` eligibility and ordinary view-radius checks. The live compass may render *only* ordinary, eligible, same-map, within-radius quest-line coordinates as tiny sheet-12 local POIs, with a source-backed name near exact center. No fabricated markers, new polling, or minimap hiding. Source population/accuracy/runtime safety remain UNVERIFIED. See `docs/memory/evidence/P0220_COMPASS_AVAILABLE_QUEST_POI_SOURCE.md`.

## P0494 — Keybind metadata action-button ownership (2026-11-19)

Verified P0493 main `d3c6578`. Forever session178 `0.0.359-dev`
#18442 icons without labels despite requested OOC0 (lockdown true),
combat transition journaled later; in-combat missing-tag snapshot absent.
P0118 R4 isolation solved .45/.20 unreadability, but current combat/
hover roles are 1/.85/.75. Deliberate P0494 moves only hotkey regions
to secure action button (shared reveal with icons); UIParent activation
feedback/press/flash stays independent. Historic P0118 alpha-isolation
tradeoff and generic addon warning stay OPEN/UNVERIFIED, no polling,
secure bindings or native controls changed. See
`docs/memory/evidence/P0494_KEYBIND_BUTTON_OWNER.md`.

## P0495 — L-054 combat-restricted player buffs (2026-11-19)

P0494 main `fd0e467` verified. Forever session179 v0.0.360-dev #18521
combat=true, helpful root hidden/0 icons/40 secrets; #18524 postcombat
root shown/7 icons/0 secrets, restriction-release. Player confirms
vanish in combat and return after; P0488 postcombat recovery works scoped.
P0495 prearms an addon-owned secure BUFFS combat visibility
fallback before native fold; missing setup fails open and manual access
unregisters before restoring stock. No stale-icon cache or combat-time
insecure native mutations. Runtime acceptance remains UNVERIFIED;
L-054 OPEN. Evidence: `docs/memory/evidence/P0495_PLAYER_BUFF_COMBAT_FALLBACK.md`.

## P0496 — Native helpful combat continuity and world cast handoff (2026-11-19)

P0495 main `768bb54` verified; session180 `0.0.361-dev` #18605 combat
buffs 0/40 restricted, native secure fallback *armed* but no visible
coverage; #18610/#18614 seven buffs after combat. **P0495 FAIL**, prior
brief user PASS rescinded. Cast icon mismatch and unwanted progress bars
reported on selected world nameplate; native bar source visually
inconclusive. P0496 precreates a Blizzard-managed HELPFUL AuraContainer
outside lockdown; stock may fold only when native mirror and ordinary
coverage are ready. Reuses existing world `enemyCastCue` and guarded
optional unprotected native `CastBarsContainer` alpha token. No poll,
secret read or unsafe stock suppression. L-054/L-057 OPEN and client
UNVERIFIED. Evidence: `docs/memory/evidence/P0496_NATIVE_BUFF_AND_WORLD_CAST.md`.

## P0497 — Player aura first-row anchor and world cast icon clearance (2026-11-19)

P0496 main `df6bae8` verified. User confirms native buff continuity and
world cast operation but rejects visual placement: former HELPFUL first
row shifted into bottom-right action controls; world cast icon overlaps
selected NPC. Forever 0.0.362-dev session181 #18691 combat native
HELPFUL active, 40 secret indices, world cast owner/dim true; #18694
post-combat native active, seven ordinary buffs, world cue owner/dim true.
Screenshot match inferred by export mtime. P0497 native HELPFUL mirror
anchors its BOTTOMLEFT first row to the previous `passiveStatus` root
LEFT midpoint, rather than independently centering the full 10-row
container. Selected-world 24px cast glyph moves above the nameplate
by 10px, screen cue and cast source untouched. No secret inspection,
secure behavior, source routing or native UI suppression change.
User client visual approval and protected/taint safety are UNVERIFIED;
L-054/L-057 remain OPEN. Evidence: `docs/memory/evidence/P0497_AURA_ANCHOR_WORLD_CAST_PLACEMENT.md`.

## P0504 — Source-gated quest and compass incident repair (2026-11-21)

P0503 is pushed (main `325f4dc`); reported P0502 user incident #20865
quest flash and #20897 Sergeant De Vries false quest marker. P0504 retains
P0503 service and P0502 camera behavior, adds one-shot validated quest-link
continuity and exact-NPC observed no-offer suppression of DB-only candidate.
L-002/L-030 remain client UNVERIFIED; see P0504 evidence.

## P0531 — Minimap drag coverage and parchment treatment (2026-11-30)

P0530 `cafcd4c` verified. Forever #30256 square first-open policy, fill, full header and footer scoped visual PASS; user reports limited drag FAIL and incomplete Logres style. P0531 exposed parchment drag plus visible Alt-drag mode, six native zoom stops, gold close, existing panel artwork and mouse-disabled warm wash. L-067/068 OPEN; full illustrated terrain/marker renderer not established. Client UNVERIFIED. Evidence `docs/memory/evidence/P0531_MINIMAP_DRAG_AND_STYLE.md`.

## P0530 — Automatic stock square mask and native minimap footer (2026-11-30)

P0529 `378d5b6` verified. #29991 first-open circle FAIL again; #29995/#30009 square/fit/header PASS scoped, zoom/drag visual PASS; user confirms manual rotation needed. P0530 bounded canonical stock mask policy on Forever 1.60.1/71139/16001 fixed recognized layout only, observed/getter tokens preferred; unobserved custom original NOT guaranteed. Relocate native Diel/coords, centered owned zoom if coords captured. #29905 map closed confirms fixed square icons independent of map; owner OPEN. L-063–066 OPEN; client UNVERIFIED. Evidence `docs/memory/evidence/P0530_MINIMAP_FIRST_OPEN_FOOTER.md`.

## P0529 — Independent minimap terrain and header layout (2026-11-30)

P0528 `25de9ece` verified; #29912 square capability PASS, fill/header FAIL, launcher PARTIAL; first-open #29908 mask unobserved. P0529 independent container/header lease, 328x328 requested terrain, expanded exact registry parents, explicit incident-only button inventory. Exact mask restoration unchanged; automatic acquisition BLOCKED, unknown buttons OPEN. Forever UNVERIFIED. Evidence `docs/memory/evidence/P0529_MINIMAP_TERRAIN_HEADER.md`.

## P0528 — Rectangular minimap capability and launcher isolation (2026-11-30)

P0527 `c1ce23d` verified; user rejects circle and addon launchers, wants Logres location text. L-064/065/066 OPEN. P0528 observes exact mask setter token, trials square only when reversible, hides named addon launchers and restyles native zone font. Preserve ring, controls, PvP colors and stock restoration. Forever UNVERIFIED; evidence `docs/memory/evidence/P0528_MINIMAP_SHAPE_AND_LAUNCHERS.md`.

## P0605 — Quest Journal and zone proximity focus (2026-12-07)

P0604 `90f33c5` verified; user relocation scoped PASS L-088. P0605 shared accepted-log manual/auto policy, QuestieDB full-zone unfinished/finisher points and guarded native destination fallback; nearest local auto, manual override, local cycle, 4-query existing compass cadence, 5yd movement/tie tolerance, one native setter including exact auto-owned clear. Fourth Quests medallion with paginated all-log selection and Auto, mutually exclusive Craft unfold. Unknown locations manual only; external provenance conservative. Client UNVERIFIED; L-025 deferred. Evidence: docs/memory/evidence/P0605_QUEST_JOURNAL_PROXIMITY.md.

## P0606 — Quest Journal lifecycle and compact scrolling (2026-12-07)

P0605 `9a3d170e` verified; Forever71309 session398 #48471/73/75/77 runtime FAIL, focus inactive/processed0, 36 accepted/0 local, overlapping parchment. L-089/090 OPEN. Correct preference initialization in ApplyPreferences (not PresentLines), consume owned changedRows; actual enable/pref/progress event tests. Shared Craft width/height (5 professions 460x296), fixed Auto, bounded wheel/slider scroll, no upward clamp into footer; minimum/cap/above fallback, better title contrast. Existing single setter/geography/waypoint/X contracts unchanged; client UNVERIFIED. L-025 deferred. Evidence: docs/memory/evidence/P0606_QUEST_SCROLL.md.

## P0607 — Shared journal opacity (2026-12-07)

P0606 `7b72a8f` verified; user approves journal except opacity. L-090 PARTIAL, L-089 OPEN (no separate functional proof). Remove only Quest Journal parent-alpha bypass, match Craft inherited opacity; same dimensions/scroll/focus/waypoint/X. Client UNVERIFIED. L-025 deferred. Evidence: docs/memory/evidence/P0607_JOURNAL_ALPHA.md.

## P0608 — Automatic focus checkbox (2026-12-07)

P0607 `44f184e5` verified; screenshot translucent journal, 1 local/34 accepted, Auto Selected, focused Explosive Consultation 694yd. L-089/090 PARTIAL; no comparative opacity or movement/manual/cycle proof. Match tracker [x]/[ ] in right-side Auto status, preserve Waiting/Unavailable, selected diamond, scroll, focus and waypoint. Client UNVERIFIED. L-025 deferred. Evidence: docs/memory/evidence/P0608_AUTO_FOCUS_CHECK.md.

## P0609 — Selected player menu and group-anchor capability (2026-12-07)
P0608 `ad7daf0c` verified; user approves checkbox. User requests group-only green world plates and player invite/whisper/inspect access; L-075 OPEN, L-091 BLOCKED on group-only anchor proof. Selected-player visible secure menu uses native togglemenu, OOC only, restore stock on refusal; no friendly CVar change, no group/raid frame suppression. Existing Phase H Nameplate Lifecycle now samples bounded roster anchors and group ADD evidence. Green renderer deferred, client UNVERIFIED. L-025 deferred. Evidence: docs/memory/evidence/P0609_PLAYER_MENU_GROUP_ANCHORS.md.

## P0610 — Instance navigation and group exit (2026-12-08)
P0609 `6689afa6` verified; #50474/50751 instance chart FAIL, no currentMapID; #50806 outdoor/indoor-zone recovery. Duplicate native/Logres group UI and missing leave reported. P0610 ordinary local map/instance basis gates instead of blanket instance rejection, native blips retained; existing compass/focus cadence in instances, explicit native Leave party/raid and SELF fallback OOC. Report Bug samples bounded group anchors. L-075/092/093 OPEN, L-091 BLOCKED; no stock group suppression or green world plates without proof. Client UNVERIFIED; L-025 deferred. Evidence: docs/memory/evidence/P0610_INSTANCE_GROUP.md.

## P0611 — Group and incident provenance (2026-12-08)
P0610 `c8b06204` verified. Session415 #51813 shows stock party and Logres roster, combat-deferred exit; #51844 ungrouped, one native leave request unconfirmed. Both screenshot requests succeeded; reported missing capture and death not established by journal. L-020/075/093 OPEN; L-091 BLOCKED; L-092 OPEN. P0611 logs input, early capture entry, snapshot assembly outcome, group/life events and owned leave transitions; no ownership or native action changes. Client UNVERIFIED. Evidence: docs/memory/evidence/P0611_GROUP_CAPTURE.md.

## P0612 — Shared ready-quest destinations (2026-12-08)
P0611 `9c059abc` verified. Forever 71309/0.0.467-dev session417 #52530/52535/52542: q92750 ready, native NPC question mark, no compass/chart turn-in, 29 accepted/29 processed/0 local/0 points, map1453, indoor and outdoor, manual focus also fails. All three incident captures succeeded; L-020 scoped capture PASS, prior missing click still OPEN. P0612 fixes missing required UnitFactionGroup("player") argument; publishes same complete bounded proximity generation to both renderers for ready quests missing native accepted rows. Existing native exact-map POIs first, qualified historical finisher, exact-map waypoint fallbacks; no new polling or native mutations. L-010 OPEN, L-089/L-074 PARTIAL; L-072 independent. Client UNVERIFIED. Evidence: docs/memory/evidence/P0612_TURN_IN_DESTINATIONS.md.

## P0613 — Quest information hover (2026-12-08)
P0612 `3f4ab5b4` verified; user reports worked, screenshot q92750 ready in Old Town, focused 483 yd/1 local of 29 and compass pennon visible. Scoped destination PASS; chart point outside view may not render, no post-claim/combat verification. L-010 OPEN, L-089/L-074 PARTIAL. User approves shared quest summary/rewards hover. P0613 on-demand QuestieDB objectives/base reputation plus accepted-ID native XP/coin/guaranteed/choice items/live progress; ordinary-only bounded reads, no writes or new driver, title fallback, existing input/geometry. Client UNVERIFIED. Evidence: docs/memory/evidence/P0613_QUEST_INFORMATION_HOVER.md.

## P0614 — Controller foundation (2026-12-08)
P0613 `6ef4cc95` verified; user approves quest hover, scoped visual PASS, native special reward coverage unverified. User resumes controller audit. Native Forever71309 gamepad mode, core context and secure SmartNavigation boundaries confirmed. P0614 read-only OOC capability/binding-context and glyph availability report, pure generation-gated focus model and H inert preview controls; no controller input capture, native focus calls, secure route or CVar changes. CT.1 client UNVERIFIED. Next CT.2 secure action layer/glyph proof, CT.3 native-compatible focus seam, CT.4–8 gameplay UI coverage. Evidence: docs/memory/evidence/P0614_CONTROLLER_FOUNDATION.md.

## P0615 — Controller observation roundtrip (2026-12-09)
P0614 `02dabbf3` verified. Forever71309/0.0.470-dev session421 Controller Check: enabled, 2 device IDs, native addon/manager and binding-text/mapped-state API present, ConsolePort not loaded; MKB mode/core false, all 72 commands readable with zero pad bindings. Observer armed then cancelled by panel-hidden; preview opened only. CT.1 PARTIAL, no controller execution proof. P0615 decouples explicit observation from panel visibility, captures at most entry/return edges with one deferred context read per edge and stale-ticket refusal, saves inert preview steps/counts. Cancel on combat, disconnect, logout, world transition, Immersion OFF or rearm. No binding/ownership writes. Client UNVERIFIED. Evidence: docs/memory/evidence/P0615_CONTROLLER_ROUNDTRIP.md.

## P0616 — Native controller action handoff (2026-12-09)
P0615 `206530f3` verified; Forever71309 session422 mock focus Down skipped unavailable to map, Confirm/Back saved (scoped model PASS), native roundtrip absent. Session424 active native interface/core true, native manager/addon present, 2 IDs, normal page1 routing true; old 72 ordinary commands readable, zero pad keys, observer ended PLAYER_LOGOUT. Nine new incidents captured, native crossbar/radials visible. CT.1 sufficient evidence for scoped CT.2, not execution proof. P0616 gates five keyboard clusters on ordinary OOC native action owner/core readiness; restores existing Main/Bar2–5 ownership before hiding owned roots/feedback, retains manual routes/fails open, restores roots before normal reacquisition. Native crossbar/target/possess/radials/glyphs untouched, pet unchanged. Adds 8 native action and 7 core command diagnostic rows. Native visual skin and hardware action/roundtrip tests deferred. Evidence: docs/memory/evidence/P0616_CONTROLLER_ACTION_HANDOFF.md.

## P0617 — Native controller decorative palette (2026-12-09)
P0616 `2ae84cd3` verified; Forever71309 session425 #53549 assembled/screenshot-succeeded, native crossbar visible (screenshot timestamp correlation inferred), two Controller Checks native interface/core true, ordinary route false, keyboard yielded=true/native-controller-owned; all 8 native action and 7 core commands mapped/labeled/active. Scoped ownership/binding PASS, no combat or return proof. P0617 exact-build OOC decorative palette on 28 bindable normal borders and 56 passive shadows, all-or-none preflight, restore tokens, no reserved controls/glyphs/layout/secure state changes. Native physical compact layout remains user-owned Edit Mode; whole-bar opacity/scale and actual replacement artwork deferred. Client UNVERIFIED. Evidence: docs/memory/evidence/P0617_CONTROLLER_PALETTE.md.

## P0618 — Forever 71346 compatibility (2026-12-09)
P0617 `8c92684d` verified. Forever71346/0.0.473-dev session428 #53798/803/808/813/818/823/828: native ownership true, palette build-unverified, 0 captured/leased. Gate refusal PASS, appearance UNVERIFIED. Exact Gethe source 71309→71346 one commit, six changes limited to raid-size Edit Mode/version metadata; 17 controller files identical. Chart shared policy also blocks canonical mask, clean/indoor projection, waypoint, prepared visibility, bag and shared foreground eligibility. P0618 adds exact 71346 to existing two allowlists, no other admission/restore changes; Controller Check distinguishes ordinary unset owned state from unreadable values. L-082 compatibility revalidation OPEN (no map-open proof in latest captures); CT.2 client UNVERIFIED. Evidence: docs/memory/evidence/P0618_BUILD_COMPATIBILITY.md.

## P0619 — Controller presentation separation (2026-12-09)
P0618 `e53799f8` verified; Forever71346/0.0.474-dev sessions429–430 #53913/53997/54002: native-controller-owned, palette-requested 84/84, no combat/roundtrip. Indoor square/fit and 12 services visible, prepared open/close, zero field/query failures; L-082 scoped PASS/PARTIAL. L-094 OPEN: resource (not XP) overlaps crossbar, native persistent legend overlaps chat, selected-player secure cue over chart. P0619 alternate shared resource lane only after OOC native handoff, exact-build ordinary nonprotected legend anchor lease, selected-player LOW and controller-chart native Inspect fallback with restored right-click on close. Preserve native action storage/routing, glyphs, layout and P0617 palette. Native compact/scale and actual artwork replacement deferred. Client UNVERIFIED. Evidence: docs/memory/evidence/P0619_CONTROLLER_LAYOUT.md.

## P0620 — Controller proportional presentation (2026-12-09)
P0619 `90c469bb` verified; user screenshot shows resource below native crossbar, scoped visual evidence only. L-094 remains OPEN for legend/menu/combat/return. User requests 125% controller-only Logres presentation and Quest & Maps radial replacement. P0620 owned-root scale groups, shared factor and viewport envelopes, OOC exact base restore, chart shell/terrain/overlay proportional lease and explicit reopen on mode change; native crossbar and global scale untouched. Mixed native merchant/flight/aura/tooltip roots deferred. Native radial replacement BLOCKED: 71346 private segmentOptions/map/page table and stick binding teardown, no verified public addon insertion seam; retain native Quest & Maps and existing Logres map binding (hardware mapping unverified). Client UNVERIFIED. Evidence: docs/memory/evidence/P0620_CONTROLLER_SCALE.md.

## P0621 — Opt-in radial map dispatch trial (2026-12-09)
P0620 `16c0a3bc` verified; Forever71346 session433 #54282, controller scale requested 1.25, 61 roots, zero refusals, chart acquisition 1.239215766059028; native palette84/84, resource and legend requests; chart visual/keyboard/combat unverified. L-095 BLOCKED direct radial replacement: exact source native segment trigger and world-map close tear down protected binding groups, no documented addon insertion API. P0621 explicitly armed one-shot secure post-observer of ordinary Segment5, exact center-page QuestLogMicroButton provenance, native show/close events; after user closes stock map normally, one deferred check of existing chart readiness/native core, then existing chart command. No native handler/label/page/binding mutation, no automatic native map close, no persistent redirection. Other wedges and failed provenance cancel. Controller trial UNVERIFIED; direct replacement still BLOCKED. Evidence: docs/memory/evidence/P0621_RADIAL_DISPATCH.md.

## P0622 — Opt-in one-selection native radial trial (2026-12-09)
P0621 `f5f9c0b2` verified; Forever71346 session434 #54365/#54371, exact center-west dispatch, radial close and user-driven native map close, chart-open-requested/visible; scoped PASS. L-095 direct replacement remains OPEN/BLOCKED pending native close proof. Exact 71346 public HideUIPanel permits OOC addon use and delegates registered panel closure to native code; WorldMapMixin registers its panel. P0622 opt-in Radial Direct Trial, existing provenance and one deferred callback AFTER radial dismissal; require ordinary nonprotected current native WorldMapFrame managed by GetUIPanel and no edit-mode manual show, existing prepared chart and native core; one public HideUIPanel call, require matching native close event, synchronous return and cleared priority before chart request. Cancel on blocked/forbidden, context/identity/owner failure; no retries or native handler/page/binding writes. P0621 manual trial retained. No label/icon change or permanent dispatch until live direct PASS. Transient stock map may render. Client UNVERIFIED. L-094 chart/tracker overlap observed; separate. Evidence: docs/memory/evidence/P0622_RADIAL_DIRECT.md.

## P0623 — Opt-in repeatable native radial dispatch (2026-12-09)
P0622 `7eb6dcc5` verified; Forever71346/0.0.478-dev session435 #54458, one direct arm, center-west dispatch, native panel close returned, direct-chart-open-requested, arm false. User observed brief stock map then Logres; next unarmed selection did not open Logres, stock screenshot timestamp-inferred; scoped direct PASS, flash visual FAIL, no second rearmed dispatch evidence. L-095 remains BLOCKED for permanent replacement. P0623 separately toggled session-only repeat trial resets owned stage after each successful existing direct handoff; requires closed prepared chart on next radial open; one consumed deferred callback per selection, no new hook/timer site, fail-open on any unrelated sequence/context/blocked/owner error, explicit stop; counts and journal transitions. P0621/22 one-shots preserved, no native label/binding/handler mutation. Repeat runtime UNVERIFIED. L-094 unchanged. Evidence: docs/memory/evidence/P0623_RADIAL_REPEAT.md.

## P0624 — Controller chart Back lease (2026-12-09)
P0623 `846b92f` verified; Forever71346/0.0.479-dev session439 #54779/#54788: one arm, two successful repeat handoffs, logout disarm; repeat scoped PASS, flash and controller-only close FAIL per user, explicit stop/stock/combat UNVERIFIED. P0624 independent chart Back override after successful repeat handoff only, exact native face-right, owned secure combat clear and explicit lifecycle release, existing chart close request; no native binding stack or handler writes, no flash workaround. Hardware priority/combat/taint UNVERIFIED; L-095 BLOCKED permanent replacement, L-094 separate. Evidence: docs/memory/evidence/P0624_CONTROLLER_CHART_BACK.md.

## P0625 — Qualified automatic controller chart route (2026-12-09)
P0624 `e56916b4` verified; Forever71346/0.0.480-dev session442: five radial handoffs, four Back closes, zero failures in #55105. Three consecutive closes, combat disarm with chart closed, stock map #55061, explicit rearm, native panel release 55109; scoped PASS. Earlier #54950 unarmed, not a demonstrated regression. P0625 automatically qualifies at native radial ShowMainMenu, reuses exact direct-repeat/Back path, recovers on next eligible radial after normal cancellation/combat; fails open, session circuit breaker on actual failures. Explicit manual trials suspend auto; Radial Auto Route toggles session suspension. Immersion OFF and unqualified clients stock. No native handler/label/binding changes, no new timer. Flash OPEN; L-094 separate, permanent native replacement BLOCKED. Client UNVERIFIED. Evidence: docs/memory/evidence/P0625_AUTOMATIC_CONTROLLER_RADIAL.md.

## P0626 — Qualified automatic chart toggle (2026-12-09)
P0625 `effe26b4` verified; user-supplied incident #55551 journal, Forever71346/0.0.481-dev session445: two automatic opens, first Back close, second chart still open when radial reopens; repeat-closed-prepared-chart-required, stock map priority suspends chart, auto enabled/latch clear. Partial PASS; already-open route FAIL; raw fresh journal/screenshots absent from tracked-only handoff. Source reproduction confirmed. P0626 automatic-only coherent visible prepared chart captures close intent; exact west provenance + public registered-panel validation + native priority suspension required before explicit chart-close request clears queued resume. Same native hide and synchronous teardown; no reopen for close intent. Cancel/other wedge retains chart; Back reacquires only after deferred teardown and original core/modal gates. Manual trials, explicit stock opt-out, combat and failure latch preserved; no new timer/override/native handler writes. Toggle closes separately counted; openings unchanged. Client UNVERIFIED. Flash OPEN, L-094 separate, permanent native wedge replacement BLOCKED. Evidence: docs/memory/evidence/P0626_RADIAL_TOGGLE.md.

## P0627 — Scoped automatic bag Back recovery (2026-12-09)
P0626 `3cce1760` verified; Forever71346/0.0.482-dev #55699/session446 auto opens8, wedge closes6, Back close1, Back requests7/failures0, context-refused/inactive with chart visible and latch clear. User reports bag alone closes and flash persists. Toggle scoped PASS, bag Back recovery FAIL, flash FAIL. P0627 exact auto chart-root token and native OpenBag/CloseBag callbacks; retain auto armed on confirmed bag interruption, defer one real close via existing dispatcher, require no bags, zero managed native focus, original core/ownership/combat/priority guards; reuse Back owner. Clear on chart/route lifecycle; stale/partial closure fail open, no polling. Other modal recovery deferred. Exact native Trigger->microbutton Click pre-open replacement seam not established; no handler/alpha suppression, flash remains OPEN/BLOCKED. Client UNVERIFIED. Evidence: docs/memory/evidence/P0627_BAG_BACK_RECOVERY.md.

## P0628 — Shared controller panel focus, live gossip adapter (2026-12-10)
P0627 `f6168074` verified; Forever71346/0.0.483-dev session447: seven automatic opens, four bag-back-restored (#55812/825/848/868), six Back closures (#55794/801/815/828/851/871), one explicit chart close #55833–34. Chart-before-bag and bag-before-chart scoped PASS. User confirms flash remains FAIL; no new pre-open seam. #55896 Innkeeper Brianna Logres gossip lacks focus marker/navigation, native footer remains; #55909 Bartender Wental merchant native-backed gold selection/focus/prompts. L-096 OPEN. P0628 shared addon-owned panel focus lease, authored targets and existing guarded gossip/quest-link actions, native source exact exclusive focus/parking/OOC/build guard, one show-derived deferred acquisition, six independent priority overrides cleared before native choice or restored-stock exit; secure combat clear, modal/lifecycle cancellation, stale target refusal and owned diagnostics. First adapter live GossipFrame only; no native focus stack/handler, map/camera/merchant or permanent bindings changed. Client UNVERIFIED. Native map flash OPEN/BLOCKED. Evidence: docs/memory/evidence/P0628_NPC_CONTROLLER_FOCUS.md.

## P0629 — Forever 71427 compatibility (2026-12-14)
P0628 `c45e9ae1` verified, runtime 0.0.484-dev. User reports new client patch, no new gameplay failure evidence. Gethe Forever `733304ddcbc8d5253be566457fd2e95f59985d76` → `28a0b3411eda620d36866662e04400b8d27cdd2f`, one commit, only version.txt (1.60.1.71346→1.60.1.71427). Admit exact 71427 to existing chart, palette, radial and live gossip gates; retain previous builds and all ownership/OOC/secret/protected/restore checks. L-082 compatibility revalidation, L-095 flash OPEN/BLOCKED, L-096 client UNVERIFIED. No new runtime acceptance. Evidence: docs/memory/evidence/P0629_BUILD_COMPATIBILITY.md.

## P0630 — Controller chart focus (2026-12-14)
P0629 `c2309685` verified. User reports NPC controller works (P0628/L-096 scoped PASS; exact choice/Back/combat coverage not separately reported); screenshot shows indoor Lakeshire chart and native controller bar, no new diagnostic export. User requests chart controller interaction. L-097 OPEN. Shared focus with explicit empty native panel/core-only chart gate; automatic radial and bag-return use the same owner, Back-only fallback. Directional selection, tracking, zoom, progression, Craft and Quest Journal, map marker inspection, exact captured native calendar/mail, header native map handoff; native modal return only on confirmed owned return. No native binding-stack or terrain changes. Candidate 0.0.486-dev, client UNVERIFIED. L-095 flash remains OPEN/BLOCKED. Evidence: docs/memory/evidence/P0630_CHART_CONTROLLER_FOCUS.md.

## P0631 — Visible chart controller selector (2026-12-14)
P0630 `18fb6864` verified; first failed report stale 0.0.485-dev/session451 #56318 (deployment omitted Forever; corrected), not P0630 evidence. User subsequently reports partial chart functionality, marker too faint/lost on repeated navigation, initial map icon selection undesired. L-097 PARTIAL. P0631 chart-only high-contrast selected-target outline/larger chevron, initial left tracking/header and fixed-target-only defaults, immediate recovery on existing invalidation notifications with first stale confirm refused. Map pin inspection retained; native routing, NPC and all ownership gates unchanged. Client UNVERIFIED; L-095 flash unchanged. Evidence: docs/memory/evidence/P0631_CHART_SELECTOR.md.

## P0632 — Radial pre-dispatch audit (2026-12-14)
P0631 `c42a9e7` verified. User reports selector looks good and works, but Blizzard map still flashes on radial minimap selection. L-097 scoped visual/navigation PASS; nested/native returns, stale-target variants and combat/taint not separately proven. L-095 flash FAIL; direct replacement BLOCKED. Exact Forever71427 source review finds native Trigger→QuestLogMicroButton click before radial Hide, no supported addon pre-dispatch registration. SetHandler changes native handler lifecycle; replacement/earlier close/axis interception not qualified. Preserve proven handoff and focus; no code or version change, existing direct keybinding bypasses radial (controller focus not certified there). Reopen pre-dispatch on new qualified seam. Evidence: docs/memory/evidence/P0632_RADIAL.md.

## P0633 — Same-dispatch radial closure (2026-12-14)
P0632 `5db3976` verified. L-095 flash FAIL; exact 71427 source reveals EndSelection runs after native radial Hide and focus restoration. P0633 optional secure posthook consumes the already qualified one-use direct-close ticket within the same dispatch, preserving public registered-panel closure, original deferred fallback, old manual paths and controller focus. No native handler/binding/visual masking; internal stock action still executes. New timing hypothesis, runtime UNVERIFIED; L-095 OPEN, L-097 scoped PASS. Evidence: docs/memory/evidence/P0633_RADIAL.md.

## P0634 — Controller HUD layout preview (2026-12-14)
P0633 `b8e9fd5` verified; user reports works great, scoped visible flash PASS; native pre-action still blocked. L-098 controller HUD design: approved keyboard anchors, base D-pad/face primary, L2/R2 secondary, others utility. H Controller HUD Preview uses existing Theme action artwork and anchor copies, bounded geometry, inert sample groups/opacity; no live native or keyboard changes. Client preview UNVERIFIED; review before capability-gated presentation work. L-094 remains OPEN. Evidence: docs/memory/evidence/P0634_HUD.md.

## P0635 — Controller preview anchor correction and pet radial (2026-12-14)
P0634 `a8edb4f` verified; screenshot lower-left clipping and offscreen right clusters, user requests actual keyboard anchors and pet radial. L-098 preview visual FAIL. P0635 isolates inert canvas from scaled DevPanel, uses six exact owned anchor centres/zero offsets, keeps bounds and lifecycle, adds native-source six-direction mock pet radial at classPet anchor. No live action/anchor/binding changes. Visual client UNVERIFIED. Evidence: docs/memory/evidence/P0635_HUD_ANCHORS.md.

## P0636 — Controller preview size refinement (2026-12-14)
P0635 `380c48d` verified; user approves placement, requests about 15% larger. L-098 preview placement scoped PASS; live OPEN. P0636 preserves accepted base plan, six centres and keyboard guides; adds up to 15% proportional growth, only clamped by screen and group clearance. No native or live action changes. Client visual UNVERIFIED. Evidence: docs/memory/evidence/P0636_HUD_GROWTH.md.

## P0637 — Full controller preview growth (2026-12-14)
P0636 `131b7f2` verified; user rejects small/clamped growth, placement remains approved. L-098 size FAIL/PARTIAL; live OPEN. P0637 all six exactly +15% versus P0635; minimal preview-only local shifts, fixed keyboard guides/anchors, no live action changes. Client visual UNVERIFIED. Evidence: docs/memory/evidence/P0637_HUD_FULL_GROWTH.md.

## P0638 — Uniform controller HUD tile size (2026-12-14)
P0637 `1ebd5b7` verified; user screenshot rejects unequal sizes and specifies bottom utility strip as size authority. L-098 size FAIL; P0638 all tiles match P0637 bar5 size exactly, preview-only local packing within HUD lanes, original keyboard anchors/guides unchanged. Client visual UNVERIFIED; live OPEN. Evidence: docs/memory/evidence/P0638_HUD_UNIFORM_SIZE.md.

## P0639 — Uniform controller preview size refinement (2026-12-15)
P0638 `c564125` verified; user approves uniform-size direction and requests 5% smaller. P0639 preserves P0638 packing and centres, multiplies all six tile geometries/spacing by .95; keyboard guides and native execution unchanged. Visual review pending; L-098 live OPEN. Evidence: docs/memory/evidence/P0639_HUD_SIZE.md.

## P0640 — Live controller HUD source integration (2026-12-15)
P0639 `9969c92` verified; user accepts final preview. P0640 shared approved geometry/renderer + actual 28 normal native action slots, core/utility and pet command presentation, page/modifier callbacks, owned comparison/fade; stock native controls and execution retained. H Controller HUD Live/Fade session trial, no native mutation; client UNVERIFIED, L-098 live OPEN. Evidence: docs/memory/evidence/P0640_CONTROLLER_LIVE_HUD.md.

## P0641 — Controller glyphs, active layer and pet handoff (2026-12-15)
P0640 `0ce4e36` screenshot live icons/count/cooldown visual scoped; user reports pet grid remains/radial absent/text keys and requests held-layer highlight. P0641 actual device glyphs, native active-layer gold outline, guarded pet token/path/class source and reversible OOC keyboard pet yield only with complete native coverage; stock action restore first, pet unit independent, native crossbar comparison retained. Client UNVERIFIED, L-098 OPEN. Evidence: docs/memory/evidence/P0641_CONTROLLER_FEEDBACK.md.

## P0642 — Subtle controller layer aura and independent pet command evidence (2026-12-15)
P0641 `7b07094` user reports glyph/layer works, pet grid/radial FAIL again and highlight obscures action feedback. P0642 soft gold background aura; independent ordinary pet command/token rendering and complete native route coverage gates, fixed per-slot refusal classes, existing OOC stock-first fallback retained. Client UNVERIFIED, L-098 OPEN. Evidence: docs/memory/evidence/P0642_CONTROLLER_PET_AURA.md.

## P0643 — Native pressed-button feedback and larger controller glyphs (2026-12-15)
P0642 `aabc382` screenshot pet radial visible (scoped PASS), keyboard grid overlaps (FAIL); user rejects aura, identifies missing press feedback, requests larger glyphs. P0643 restores P0641 outline, observes exact native pressed-style requests on 32 standard owners (bounded OOC secure post-hooks), independent inner press art and .68 tile glyphs; no native execution or pet handoff changes. Client UNVERIFIED; L-098 OPEN. Pet overlap needs exported slot/owner diagnostics. Evidence: docs/memory/evidence/P0643_CONTROLLER_PRESS_FEEDBACK.md.

## P0644 — Controller combat block isolation (2026-12-15)
P0643 `d69f4cf` session 467 incidents #57752/#57757 (combat) and #57763 (postcombat) record ADDON_ACTION_BLOCKED, HUD disarmed/hidden, 3 press downs/ups, 666 refreshes; exact blocked operation not recorded. P0644 withdraws native pressed-style hooks, gates duration-object query and setter to verified OOC, retains native HUD and approved geometry/glyph/layer art. Records classified blocked event identifiers and addon-owned stage; no automatic retry. Pet slot classes PPPUSPPPSS, owners true, coverage partial; retain keyboard fallback pending separate qualification. L-098 OPEN, combat safety first; client UNVERIFIED. Evidence: docs/memory/evidence/P0644_COMBAT_BLOCK.md.

## P0646 — Controller helpful-aura clearance (2026-12-15)
P0645 `b45b8f8` verified; user reports session471 #58169/#58174, 0.0.500-dev: one helpful aura, native active, tooltip visible, icon missing OOC with controller comparison. Source geometry confirms overlap in representative viewport. P0646 shared passiveStatus x83.6%, y65% controller only; existing resource lane transaction/reflow/rollback, keyboard y78%, both aura renderers and P0645 combat withdrawal unchanged. L-054/098 OPEN, client UNVERIFIED. P0644 combat FAIL retained; P0645 combat result not established by this report. Evidence: docs/memory/evidence/P0646_BUFF_CLEARANCE.md.

## P0647 — Controller player aura box parity (2026-12-15)
P0646 `6ca388e` verified; user screenshot shows two buffs above right controller utility, scoped visual clearance PASS; asks equal-size player buffs and debuffs. P0647 uses actual uniform controller plan tile size, groups owned helpful mirror/fallback and player harmful fallback/native scales, separately gates existing stock player-debuff placement lease on ordinary uniform structural button geometry. Keyboard restoration, native membership, P0645 combat withdrawal, enemy lanes unchanged. OOC only; unknown/protected/refused stock remains visible at native size. Client UNVERIFIED; L-041/054/098 OPEN. Evidence: docs/memory/evidence/P0647_PLAYER_AURA_SIZE.md.

## P0648 — Independent combat blocked-action attribution (2026-12-15)
P0647 `9073a6a` verified; session473 #58354, 0.0.502-dev Forever71427: user accepts aura size/appearance; screenshot combat interface-action failure despite comparison withdrawn (612 refreshes, zero HUD failures after unsubscribe). Stock debuff gate stock-slot-unadmitted, no harmful aura; size parity UNVERIFIED. P0648 lifetime passive event recorder, classified identifiers and addon-owned delivery stages/lease counts, independent of comparison withdrawal. No presentation, native routing, or secure driver change. Test fresh reload native-only then fresh reload OOC comparison, collect Report Bug and client taint log if failure. Exact taint origin unknown; L-041/054/098 OPEN. Evidence: docs/memory/evidence/P0648_COMBAT_ATTRIBUTION.md.

## P0649 — Secure pet row visibility (2026-12-15)
P0648 `b1700fd` verified; Forever71427 0.0.503-dev, session477 #58687: 9 Logres blocked events at capture after comparison withdrawal. Taint log 13 identical blocked Frame:Show calls, HUD.lua:797 UpdateAllyUnit → RefreshPetRow:804 → unit event:2950. NativeSurfaceReplacement:41–43 parents secure pet interaction to the ordinary health row; protected ancestor visibility was being mutated by health events. P0648 attribution PASS; runtime combat FAIL. P0649 isolates pet lane from HUD root at the shared allies anchor/scale, delegates row visibility to OOC-admitted secure pet-existence driver, keeps opaque values and click/menu behavior. No new stock suppression; restore existing stock pet lease before secure hide, defer locked transitions; refused setup retains native fallback. Controller/aura layout and P0645 withdrawal unchanged. Client UNVERIFIED; L-008/076/098 OPEN. Evidence: docs/memory/evidence/P0649_PET_ROW_COMBAT.md.

## P0650 — Controller combat continuity (2026-12-15)
P0649 `316653d` verified; Forever71427 0.0.504-dev session479 #58851/58856, user “Completely broken.” Native crossbar/keyboard pet fallback visible; controller comparison withdrawn by P0645 (76 refreshes, zero renderer failures). Pet row 100→84%, secure pet-exists, zero failures; independent recorder 0 blocked/forbidden events and supplied taint log no blocked actions. Pet health update scoped PASS; controller presentation FAIL, combat renderer UNTESTED. P0650 requalifies explicit OOC-armed comparison in ordinary combat, preserves native execution, P0644 hook/cooldown exclusions, P0649 pet row, aura/layout, partial pet fallback and fail-open stops. L-008/076/098 OPEN; client UNVERIFIED. Evidence: docs/memory/evidence/P0650_CONTROLLER_COMBAT_CONTINUITY.md.

## P0651 — Controller pet handoff (2026-12-15)
P0650 `c4daef6` verified; Forever71427 0.0.505-dev session483 #59169/#59203: armed/shown true in/postcombat, 301→828 refreshes, 28 slots, zero blocked/forbidden/renderer failures; combat continuity scoped PASS. User reports retained keyboard pet grid (FAIL), classes PPPUSPPPSS. P0150/P0151 recorded numeric isToken for six commands; exact 71427 native flyout uses truthy token + exact native name map. P0651 corrects ordinary numeric command classification and restores complete-coverage stock-first OOC pet handoff, preserves incomplete/unknown slot fallback, adds fixed per-slot refusal evidence. Slot4 route still UNVERIFIED. No new execution, geometry, hooks or cooldown path; L-008/076/098 OPEN. Evidence: docs/memory/evidence/P0651_CONTROLLER_PET_HANDOFF.md.

## P0652 — Touching controller layout (2026-12-15)
P0652 user supersedes P0639 placement with sketch and reference: left L2/R2 pairs above horizontal primary, right horizontal L2+R2 pair. Primary touches both upper groups at exact corners. Uniform P0639 tile size and P0647 aura parity retained; four cross pairs use zero inter-tile gap/overscan and empty centres, native binding indices unchanged. Rigid left layout and pet clearance fit; utility strip unchanged. P0651 prepared, not pushed at author time; its pet handoff runtime/tests are included in this cumulative candidate on verified P0650 `c4daef6`, no separate P0651 runtime PASS. L-098 OPEN; client UNVERIFIED. Evidence: docs/memory/evidence/P0652_CONTROLLER_TOUCH_LAYOUT.md.

## P0653 — Controller corner placement (2026-12-15)
P0652 `5adc6113` verified; user approves touching geometry but requests keyboard-like corner placement. P0653 prioritizes lower-left bounds before pet displacement, preserving size, contacts, slot identity, right utility and native behavior. L-098 OPEN; client UNVERIFIED. Evidence: docs/memory/evidence/P0653_CORNER.md.

## P0654 — Controller modifier labels (2026-12-15)
P0653 `fc5b2a94` verified; user screenshot accepts corner placement (scoped visual PASS), requests modifier labels and native crossbar removal. P0654 L2/R2/R2+L2 labels in the shared owned renderer; no geometry or input change. Native suppression BLOCKED pending complete cooldown, contextual and class-action coverage plus safe stock restoration. L-098 OPEN; docs/memory/evidence/P0654_LABELS.md.

## P0655 — Secure pet radial (2026-12-15)
P0654 `e4ece197` verified; session capture #59596 0.0.509-dev shows CCCUSCCCSS, slot4 NOIE (numeric token/noncanonical name/icon/no spell), native absent; keyboard grid retained in combat. P0655 repacks existing ten secure slots into one controller radial when native coverage is incomplete. No new execution or native suppression, L-098 OPEN; docs/memory/evidence/P0655_PET_RADIAL.md.

## P0656 — Controller ally alignment (2026-12-15)
P0655 `cbe0e7d1` verified; user confirms secure radial works, screenshot shows no duplicate keyboard grid (scoped visual PASS); requests ally row top aligned to action radial top. P0656 moves only existing shared allies semantic anchor OOC to admitted pet footprint; restores keyboard lane on stop. L-098 OPEN for native crossbar. Evidence: docs/memory/evidence/P0656_ALLIES.md.

## P0657 — Native crossbar presentation (2026-12-15)
P0656 `7f98090c` verified; user accepts ally alignment. P0657 bounds native normal crossbar concealment to complete visible OOC comparison, guarded mouse-owner capture and secure combat restoration. Native targeting/class/flyout/page prompts and combat stock remain intentionally visible; L-098 OPEN. Evidence: docs/memory/evidence/P0657_CROSSBAR.md.

## P0658 — Native controller auxiliary presentation (2026-12-15)
P0657 `b68c68ff` verified; user screenshot accepts normal OOC crossbar concealment, requests native bottom pet flyouts instead of Logres ring and no green/red shoulder art. P0658 prefers native class controls with existing stock-first pet yield, retains stock legacy fallback for missing routes, hides exact six decorative shoulder textures only. L-098 OPEN; docs/memory/evidence/P0658_AUXILIARY.md.

## P0659 — Controller pet and targeting continuity (2026-12-16)
P0658 `4dbf89de` verified; #60022 session492 0.0.513-dev combat FAIL, Logres disarmed after 100 blocked events; taint identifies stock PetActionButton/Container:SetShown from native PET_BAR_UPDATE/PetAttack. L1/R1 targeting also rejected. P0659 native event authority, no synthetic pet update, retain exact friendly/hostile targeting display with native controls. L-098 OPEN; docs/memory/evidence/P0659_PET_TARGET.md.

## P0660 — Targeting fade ownership (2026-12-16)
P0659 `8c262f18` verified; #60145/#60150 friendly/hostile OOC Logres remains armed/shown, zero failures/blocked events, stock normal duplicates visually reappear. P0660 exact native Shared.lua delayed root fade/restore conflict: lease stable eight normal child containers plus decoration, preserve native root alpha/input/target overlay, secure combat fallback. L-098 OPEN; docs/memory/evidence/P0660_FADE.md.

## P0661 — Controller pet lease and modifier prompts (2026-12-16)
P0660 `27cf8d3b` verified; #60233 in combat/#60239 after, 0.0.515-dev armed/shown true 228→341 refreshes, zero blocked/renderer failures. Pet keyboard restored in combat, native normal bars combat fallback expected; OOC standalone L2/R2/both prompts remain. P0661 preserve admitted native pet session lease over transient HUD refusal, hide exact three passive modifier prompts, native class controls unchanged. L-098 OPEN; docs/memory/evidence/P0661_PET.md.

## P0662 — Controller refusal attribution (2026-12-16)
P0661 `a3c854ac` verified; session515 #60323/#60331 combat and #60337 OOC: pet grid absent, petYielded true, 0 failures; standalone trigger prompts FAIL (modifier-owner-unadmitted), stock normal bars deliberately restored in combat under P0657. P0662 narrows existing refusal reason without relaxing checks. L-098 OPEN; docs/memory/evidence/P0662.md.

## P0663 — Exact native modifier ownership (2026-12-16)
P0662 `0148fd9c` verified; #60424/#60430 0.0.517-dev modifier-owner-unadmitted:LeftIcon:parent. Exact native PageUnit.lua:112-128 reparents the three prompts to normal bars and assigns modifierIcon backrefs. P0663 corrects exact owner admission and restoration, retains passive safety and native combat fallback. L-098 OPEN; docs/memory/evidence/P0663.md.

## P0664 — Controller combat cooldown qualification (2026-12-16)
P0663 `4b1e1e9f` verified; #60513/#60520 0.0.518-dev modifier PASS OOC/combat, pet PASS, normal combat stock duplicates remain (P0657 fallback). P0664 direct owned combat cooldown transfer qualification, no native hooks or concealment expansion. L-098 OPEN; docs/memory/evidence/P0664.md.

## P0665 — Native corner fallback (2026-12-16)
P0664 `0ccfcefa` verified; #60611 combat transfer 238, #60618 postcombat 1442, no failures, modifier/pet PASS; central combat stock duplicates FAIL. P0665 co-locates exact native normal controls with approved Logres corner tiles OOC; combat restores input/visual at corner, not center. L-098 OPEN; docs/memory/evidence/P0665.md.

## P0666 — Separate native corner session lease (2026-12-16)
P0665 `a942ab49` verified; #60713 OOC clean; #60719/#60724 combat center duplicates FAIL, stock lease absent (reason stock, pending=false); 924/966 cooldown transfers, no failures. P0666 separates geometry session lifetime from transient visual lease; retain stock input at corner on OOC release/combat, return original geometry on explicit stop or reflow. L-098 OPEN; docs/memory/evidence/P0666.md.

## P0667 — Single combat presentation owner (2026-12-16)
P0666 `63cabc86` verified; #60812/#60817/#60823 combat retained cornerGeometry=true but native/Logres overlap, visual FAIL. Native ActionBarStyles.lua rewrites per-button geometry on pressing/expansion/collapse. P0667 root-only transport and a single normal presentation owner: Logres mirrors only with admitted OOC concealment; native controls with Logres ornamental border during combat or refusal. L-098 OPEN; docs/memory/evidence/P0667.md.

## P0668 — Exact Logres controller combat continuity (2026-12-16)
P0667 `adb27b48` verified; #60909/#60914 native small combat visuals rejected, 266/1092 cooldown transfers, failures=0, pet/modifier PASS. User HARD requirement exact Logres normal bars OOC/combat. P0668 retire native geometry/skin, retain previously admitted mouse+alpha lease through combat; actual refusal restores native art and deferred OOC pointer. L-098 OPEN; docs/memory/evidence/P0668.md.

## P0669 — Controller quest progress/reward and direct chart binding (2026-12-16)
P0668 `607a1d71` verified, user ordinary combat controller bars work; session 502 #60999/#61019/#61033/#61046: P0668 scoped PASS, L-098 remains monitor for special contexts. #61019 combat stock World Map via intentional radial disarm, not chart renderer; exact native UIPanel protection prevents same-wedge addon close during combat. #61033 OOC Logres chart and visible focus, Back confirmed. #61046 quest89 controller-hidden native Continue misclassified as unusable. P0669 exact 71427 controller greeting/offer/progress/reward + shared focus; direct existing chart binding OOC focus or prepared combat view-only, native radial remains fail-open. L-005/095/096/097 PARTIAL; user requests all keyboard analogs, L-099 source audit and future parity gate in docs/memory/investigations/CONTROLLER_PARITY.md. Client UNVERIFIED. See docs/memory/evidence/P0669.md.

## P0670 — Shared controller lifecycle and presentation (2026-12-17)
P0669 `3fb10383` verified. Session503 #61163/68/79/89/61209/17 (0.0.524-dev): Continue and two progress-to-reward bridges, three reward choices, and controller Back PASS; no claim call or turn-in. Focus remained reward:3 after repeated confirms; visible Complete action not selected. Native crossbar and external SmartNavigation cursor visible under owned Logres panels; mouse Goodbye restored native without native close. P0670 reuse actual shared focus (normalized screen coordinates, explicit focus advancement after choice, next confirm invokes existing claim), one Goodbye for both inputs, exact decorative cursor texture restore, normal HUD existing model/lease only while positively owned focus. L-005/096 PARTIAL, L-098 scoped normal combat PASS, L-099 ongoing. Client UNVERIFIED. docs/memory/evidence/P0670.md.

## P0671 — Controller reward tooltip, follow-up and default HUD start (2026-12-17)
P0670 `80839422` verified. Actual session504 #61347, 0.0.525-dev: quest89 Continue, D-pad choices, explicit advance, claimCalls1 and QUEST_TURNED_IN quest89 + Smith's Trousers/1550XP screenshot PASS. Automatic quest98386 Alther's Mill reverted to stock at #61342 controller-offer-disabled-or-unknown; native hidden mouse Accept is disabled by native text fade, not source readiness. P0671 reuse single QuestOfferStockSuppression gate for ownership and actual controller focus, preserving ordinary autoaccept/PvP/identity/nonprotected snapshot. User requests item tooltip like mouse hover: same RewardVisual tooltip source on focus and retained selected item at Complete, exact owner cleanup. HUD never armed session504 (not-attempted), approved normal renderer still dev-only; P0671 one-shot automatic startup from existing qualified Context owner, explicit developer stop and actual refusal retained. L-005/096/099 PARTIAL, L-098 startup failure OPEN. Client UNVERIFIED. docs/memory/evidence/P0671.md.

R1: new-character P0670 #61920/62004/62009/62014: native class stance override mechanism explains R2 duplicate and trigger fallback, exact source-qualified stance model/lease; keyboard special-gate evidence missing, record Main admission. P0671 original uninstalled; R1 replaces it. Client UNVERIFIED. See docs/memory/evidence/P0671.md.

## P0672 — Late native controller startup (2026-12-17)
P0671 R1 `d69fdc10` verified. #62132 stance group/duplicate conceal and quest accept scoped PASS; autoReason native-modal, automaticAttempted false. #62331/36/41 reload FAIL: Context native-context-unverified, keyboardYielded false; manual HUD native-interface-unavailable though its preceding live native capability gate passed. Main keyboard secure mode nonnormal, bonus active (intentional fallback, parity gap). P0672 one shared post-native lifecycle edge rechecks actual ownership even after initial negative; native PageUnit and modal-return callbacks wake unarmed pending owner only; manual Start invokes same OOC gate. No new renderer/binding/native mutation, stance kept. Client UNVERIFIED; L-098/099 OPEN. docs/memory/evidence/P0672.md.

## P0673 — Forever 71542 compatibility
P0672 `cb7ff776` verified. Session516 #62612/17/23/34/42: automatic startup PASS, chart opens and Back closes; HUD returns stock after chart close (logres-panel-focus, still armed). User explicitly pauses controller work. P0673 compatibility ONLY for installed Forever 1.60.1.71542: pinned UI source comparison confirms one commit, only subscription/store and languages/interface metadata changes. Admit exact 71542 at existing qualified gates; retain older build and every safety condition. No controller behavior changes. Client UNVERIFIED. Controller return issue L-098 OPEN/PAUSED. docs/memory/evidence/P0673.md.
