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

## P0591 — Exact Combined Backpack foreground (2026-12-05)

P0589 R1 `8aeec52` #44576–82 combat toggles PASS scoped L-083; L-084 corpse UNVERIFIED. P0590 `2b4add54` LOW chart runtime FAIL (all artwork gone per user), revert `3d702b9` exact P0589 tree/user restored. P0591 exact Combined Backpack MEDIUM/HIGH count -> DIALOG only while chart visible, OOC guarded tokens/restore, no map layer changes or combat setters; L-025 PARTIAL, client UNVERIFIED. docs/memory/evidence/P0591_CHART_FOREGROUND.md; retained P0590 evidence.

## P0590 — Unified chart stacking (REVERTED)

Runtime FAIL. User-reported missing Logres artwork; immediate revert verified identical P0589 tree. docs/memory/evidence/P0590_CHART_STACKING.md.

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

## P0558 — OpenMap suppression audit (2026-12-03)

P0557 verified; OpenMap only toggles entire QuestPOIs, no available-only capability or restoration proof. No runtime changes. See docs/memory/evidence/P0558_OPENMAP_MINIMAP_SOURCE_AUDIT.md.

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

Runtime 0.0.401-dev. Live-only folio, title width, native utility artwork leases and clock palette. Preserve native geography, shape, input, progression and rejected experimental chart. L-072 stock reproduction OPEN.

## P0539 — Compact native minimap and brown-terrain isolation (2026-11-30)

P0538 `f414ad7` #32330/session271: XP/rest ordinary, Camp Benefits direct positive PASS scoped; user reports intermittent brown terrain and header/layout FAIL. L-072 OPEN. P0539 447-height compact footer, gold centered owned title, remove decorative dots and terrain wash; no renderer/drag change. Same-location stock comparison on recurrence. L-073 guarded complete-list hearth absence/cold art candidate. Client UNVERIFIED. See `docs/memory/evidence/P0539_MINIMAP_CLEANUP.md`.

Runtime 0.0.400-dev. Compact live-only header/footer; remove full terrain wash; capture render intent. No native renderer/drag/XP changes. L-072 remains OPEN.

## P0538 — Native minimap progression and positive Camp Benefits (2026-11-30)

P0537 `74fc681` verified; native live shell only: 68-unit progression row, passive XP/rested medallion and positive Camp Benefits 1229741; unknown never absence. Native local terrain, controls and drag fallback retained. L-067/068/069/071 OPEN; L-070 inactive prototype. Client UNVERIFIED. See `docs/memory/evidence/P0538_LIVE_PROGRESSION.md`.

Runtime 0.0.399-dev. Add original chart emblems and live-only XP/hearth row; reuse passive XP sample, positive-only direct aura lookup. Native writers and rejected chart unchanged. Full author audit and client validation separately.

## P0537 — Reject world-map quick-map renderer; return to native minimap (2026-11-30)

P0536 `80aa6e5` #32050/#32127/#32129: regional tiles render, XP/rest ordinary, Camp Benefits 1229741 observed; user rejects lack of local detail. P0535/36 renderer REJECTED (L-071); P0534 artwork retained, renderer plan superseded. Resume P0532/33 native-backed map; L-067/068 OPEN, L-070 unclosed/inactive prototype. See `docs/memory/evidence/P0537_NATIVE_MINIMAP_REBASE.md`.

## P0536 — Chart refresh and progression refinement (2026-11-30)

P0535 `4e46229` #31796/session266 0.0.397-dev: owned drag 3/3 PASS scoped; level15 XP/rest ordinary PASS; blank map `Map changed - refresh` FAIL, L-070 OPEN. P0536 event revalidation, identical sample reuse, failure/history diagnostics, 72-tick XP ring; native unchanged. Client UNVERIFIED. See `docs/memory/evidence/P0536_CHART_REFRESH.md`.

## P0535 — Independent chart prototype (2026-11-30)

P0534 `a3ab0c7` verified. P0535 isolated chart prototype: real zone-map tiles, north-up yard-scaled snapshot, owned left drag, six local zooms, passive XP/rested sample, explicit aura identity probe. Native minimap unchanged; no density or waypoint writes. Client UNVERIFIED; L-067/068 OPEN. See `docs/memory/evidence/P0535_CHART_PROTOTYPE.md`.

## P0534 — Adventurer's Chart design (2026-11-30)

P0533 `0986ccd` #31016 direct gate FAIL, 0 direct events; palette visual FAIL. P0534 chart design approved; real tiles/transform/XP/waypoint/density/campfire gates; P0535 owned prototype; no runtime change. See `docs/memory/evidence/P0534_ADVENTURERS_CHART.md` and `docs/design/navigation/P0534_ADVENTURERS_CHART_ARCHITECTURE.md`. Docs and approved reference only.

## P0533 — Direct terrain drag and restrained minimap palette (2026-11-30)

P0532 `8f5aa6f` verified. Forever #30420/session259 0.0.395-dev: user reports functionality good; 10 starts/stops/saves, 5 Alt down/up, 0 failures; square fit, no duplicate zoom visual PASS scoped, owned header/shape provider active. User prefers ordinary left-drag. P0533 exact three-slot native mouse binding lease (no drag registration writes), stationary native clicks, optional Alt over pins/fallback, known native artwork palette and compact title. L-066–069 OPEN; full renderer deferred. Client UNVERIFIED. Evidence `docs/memory/evidence/P0533_MINIMAP_DIRECT_DRAG.md`.

## P0532 — Minimap interaction and reversible control isolation (2026-11-30)

P0531 `15557db` verified. Forever #30338/session258 0.0.394-dev: square/fit/ring scoped visual PASS, user confirms footer zoom PASS; native +/- visible, native header style/drag FAIL, Alt-left FAIL despite prompt. P0532 adds explicit higher-strata mouse handling, owned header/territory tooltip, exact button parking and square shape provider. L-066–069 OPEN; full renderer deferred. Forever UNVERIFIED. Evidence `docs/memory/evidence/P0532_MINIMAP_INTERACTION.md`.

## P0531 — Minimap drag coverage and parchment treatment (2026-11-30)

P0530 `cafcd4c` verified. Forever #30256 square first-open policy, fill, full header and footer scoped visual PASS; user reports limited drag FAIL and incomplete Logres style. P0531 exposed parchment drag plus visible Alt-drag mode, six native zoom stops, gold close, existing panel artwork and mouse-disabled warm wash. L-067/068 OPEN; full illustrated terrain/marker renderer not established. Client UNVERIFIED. Evidence `docs/memory/evidence/P0531_MINIMAP_DRAG_AND_STYLE.md`.

## P0530 — Automatic stock square mask and native minimap footer (2026-11-30)

P0529 `378d5b6` verified. #29991 first-open circle FAIL again; #29995/#30009 square/fit/header PASS scoped, zoom/drag visual PASS; user confirms manual rotation needed. P0530 bounded canonical stock mask policy on Forever 1.60.1/71139/16001 fixed recognized layout only, observed/getter tokens preferred; unobserved custom original NOT guaranteed. Relocate native Diel/coords, centered owned zoom if coords captured. #29905 map closed confirms fixed square icons independent of map; owner OPEN. L-063–066 OPEN; client UNVERIFIED. Evidence `docs/memory/evidence/P0530_MINIMAP_FIRST_OPEN_FOOTER.md`.

## P0529 — Independent minimap terrain and header layout (2026-11-30)

P0528 `25de9ece` verified; #29912 square capability PASS, fill/header FAIL, launcher PARTIAL; first-open #29908 mask unobserved. P0529 independent container/header lease, 328x328 requested terrain, expanded exact registry parents, explicit incident-only button inventory. Exact mask restoration unchanged; automatic acquisition BLOCKED, unknown buttons OPEN. Forever UNVERIFIED. Evidence `docs/memory/evidence/P0529_MINIMAP_TERRAIN_HEADER.md`.

## P0528 — Rectangular minimap capability and launcher isolation (2026-11-30)

P0527 `c1ce23d` verified; user rejects circle and addon launchers, wants Logres location text. L-064/065/066 OPEN. P0528 observes exact mask setter token, trials square only when reversible, hides named addon launchers and restyles native zone font. Preserve ring, controls, PvP colors and stock restoration. Forever UNVERIFIED; evidence `docs/memory/evidence/P0528_MINIMAP_SHAPE_AND_LAUNCHERS.md`.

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

## P0520 — L-001/L-005 NPC stage and item readiness (2026-11-30)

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

## P0516 — L-062 trainer profession sidebar fit (2026-11-29)

Verified P0515 main `3b6b2546` tree `804b2c61`. Forever session221
0.0.379-dev incident #26312: Arnold Leland empty fishing trainer, five
owned professions; Cooking row overlaps status label. P0516 reserves
footer and fits 1–6 rows, compact only for 5–6; native transactions,
item detail, seven lesson slots and fallback untouched. Client UNVERIFIED;
L-062 OPEN, P0515 debuff gate pending (capture predates it).
Evidence: `docs/memory/evidence/P0516_TRAINER_PROFESSION_SIDEBAR_FIT.md`.

## P0515 — L-041 player debuff anchor continuity (2026-11-29)

P0514 main `0070812d` verified. Forever session219 #25414 0.0.379-dev
native timed debuff overlaps tracker despite cached placement request.
P0391 one-time guard has no recovery. Same-root exact original ordinary
anchor recovery on world/regen/restriction transitions only, OOC;
external/unknown/secret/protected anchors remain stock. No aura routing,
spell reads or polling; cached recovery requests not visual proof.
L-041 OPEN, client UNVERIFIED. L-005 q579 intermittent failure/revisit
recovery retained; no speculative quest retry. P0510/11 PENDING; L-061 OPEN.
Evidence: `docs/memory/evidence/P0515_PLAYER_DEBUFF_ANCHOR_RECOVERY.md`.

## P0514 — L-005 unfinished quest footer removal (2026-11-23)

Verified P0513 main `7f0812d9`, tree `6cb1366f`. User screenshot
Forever 0.0.378-dev build 71037 shows Testing the Wells NPC narrative,
not-ready text, three required items and Goodbye in Logres: P0513
scoped visual PASS. User requests removal of View in Blizzard.
P0514 hides the read-only footer and its mouse region on all pages,
rejects read-only Continue dispatch, retains normal pager, automatic
stock fallback and restore-before-Goodbye. Ready Continue unchanged.
L-005 PARTIAL; P0514 runtime UNVERIFIED. L-061 OPEN; P0510/11 pending.
Evidence: `docs/memory/evidence/P0514_INCOMPLETE_PROGRESS_FOOTER.md`.

## P0513 — L-005 unfinished NPC quest progress (2026-11-23)

Verified P0512 `0963499b`, tree `10e9b733`. Forever #23224 q92742
native-only `progress-not-completable`: Logres displayed then dismissed.
Separate guarded read-only progress panel for ordinary disabled Continue;
required item/money text, exact optional bag counts, explicit native view
and restore-before-Goodbye. Unknown/protected/changed data fail open;
ready Continue and completion bridge unchanged. P0512 trainer scoped
positive; L-061 missing stats OPEN, no guessed item mapping. P0510/11
natural test PENDING; P0513 client UNVERIFIED. See P0513 evidence.

## P0512 — Trainer item facts in selected lesson (2026-11-23)

P0511 `80813b22` main verified. New `GetTrainerServiceItemLink` source
copy and guarded tooltip-data summary place client item stats in the
existing selected-lesson text box, with full native tooltip on hover.
Uncached data refreshes only on matching item-load result; missing
item link keeps native description. Shared renderer, native stock and
Train transaction unchanged. Static candidate audit required; Forever
UNVERIFIED; prior unrelated natural test PENDING. See P0512 evidence.

## P0511 — L-022/L-039 tracker divider and objective wrapping (2026-11-23)

Verified P0510 R1 `5b40770`. User screenshot shows center diamond artifact
and one-line objective truncation. New plain divider texture retains original
approved asset; five-line wrapped labels measure their height and move row
hit regions, progress bars and panel height. In-game UNVERIFIED, L-022 and
L-039 OPEN. Two new quest compass no-giver reports lack identities; L-030
PARTIAL, no suppressive change. See P0511 evidence.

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


## P0509 — L-030 Lunar Festival event eligibility gate (2026-11-21)

Forever 0.0.373-dev incident #22357: Lunar Emissary NPC15892 quest8870
shown `[quest]` in November without a native offer; provider categorizes
quest as -366 (Lunar Festival). P0509 read-only same-day realm calendar
holiday check on DB-only lunar eligibility, native offer first; unknown
calendar excludes DB inference, and quest35 preserved. Static candidate,
Forever runtime UNVERIFIED; L-030 PARTIAL. Evidence:
`docs/memory/evidence/P0509_LUNAR_QUEST_EVENT_GATE.md`.

## P0507 — L-060 restrained compass marker color hierarchy (2026-11-21)

P0506 main `d726645` verified. The local 9x9 POI art serves quest
and service rows. Add gold only to quest-linked POIs; nonquest POIs
neutral; 16 service colors softened within their current hue family.
No size, shape, bearing, alpha, focus, source, eligibility, or
native UI changes. Scoped static palette/legacy checks required;
WoW contrast and distinction remain UNVERIFIED. Evidence:
`docs/memory/evidence/P0507_COMPASS_QUEST_SERVICE_PALETTE.md`.

## P0506 — L-030 quest eligibility exceptions (docs only; 2026-11-21)

P0505 main `3bf5a2c` verified. Source audit found existing level,
class/race, player quest-state, prerequisite/exclusion/chain and
conservative conditional gates. QuestieDB does not guarantee
offer-time possession or server event/phase eligibility. P0502
NPC955 quest91738 false-positive remains possible pre-interaction;
P0504 exact-NPC observed-no-offer gate retained. User accepts such
exceptional triggers; no runtime change or general blacklist.
L-030 PARTIAL. Evidence:
`docs/memory/evidence/P0506_QUEST_ELIGIBILITY_EXCEPTIONS.md`.

## P0505 — Flight-only map and sidebar containment (2026-11-21)

P0504 main `6e4ea974` verified. L-004 screenshot evidence: native 580-square
map at (279,100) overran trainer-sized flight shell (820x660) on right/bottom.
P0505 raises only flight art to 900x720 and guards viewport fit; map, native
pins, fares, interaction and camera untouched. Client route and layout
verification pending; historical P0404 PASS remains scoped, not overwritten.
Evidence: `docs/memory/evidence/P0505_FLIGHT_PANEL_BOUNDS.md`.

## P0503 — L-001 transient native gossip option handoff audit (2026-11-21)

Release logistics: initial P0503 Chat author-receipt ZIP REFUSED before writes due to reconstructed author kit missing tracked `P0502_MANIFEST.txt`. P0503 R1 reissues the same bounded handoff via the separate canonical guarded payload route with apply-time exact baseline and source checks. See evidence for negative result; no WoW PASS claimed.

P0502 main `07f98c56` verified; user reports camera pacing/visit quality scoped PASS. Forever 0.0.368 session189 #20395 unparked GossipFrame **before** native option; #20399 CLOSED 0.174s later; #20400 class trainer. Flash before #20401 screenshot not pixel-identified; L-001 OPEN. P0503 holds only direct validated gossip option root parking for a single event-or-0.8s handoff, preserving restore-first for quest/unsupported paths and all native services. Legacy test-contract updates retain original safety gates. Lua source fixture and complete candidate audit required; client UNVERIFIED. Evidence: `docs/memory/evidence/P0503_NPC_INTERACTION_HANDOFF_AUDIT.md`.

## P0502 — L-036 NPC camera visit continuity and slower movement (2026-11-21)

P0501 main `04431587` verified. Bounded quest/gossip close grace guards consecutive prompt handoff while explicit interruption releases; fixed-duration camera motion becomes 1/0.65 longer and continuous rotation speed 0.65, without changing camera targets or sampling. P0502 is client UNVERIFIED; L-036 OPEN. See `docs/memory/evidence/P0502_CAMERA_VISIT_PACE.md`.

## P0500 — Corpse compass and bag equipment backlog (2026-11-20)

Verified P0499 main `c5f0aad` and user scoped action-bar positive;
L-055 under observation. L-058: compass adds guarded death-only corpse
position from native map API, prioritized visible tombstone/edge cue,
optional map-derived distance; no Blizzard tracking/waypoint writes.
L-059: bag-slot equipment requires Immersion OFF, follow-up deferred
pending safe native access owner. Runtime unverified. See
`docs/memory/evidence/P0500_CORPSE_COMPASS_AND_BAG_BACKLOG.md`.

## P0499 — Independent combat alpha roots (2026-11-20)

Main P0498 `40b0201` verified. L-055 P0498 session184 #19127 and
#19139/#19143/#19149 recurrent in-combat missing bars, registered
central driver with unproven execution and delayed world policy. Add
six direct secure root handlers plus immediate combat-event requested
policy; preserve central feedback, hover, secure actions and OOC alpha0.
OOC-only acknowledgement and transactional fail-open; actual-source and
historical tests required. L-055 remains OPEN until in-client PASS.
See `docs/memory/evidence/P0499_COMBAT_BAR_DIRECT_ROOT_DRIVERS.md`.
R0 PREWRITE REFUSED twice with zero tracked writes: Lua unavailable
(359/360), then Lua 5.4 exposed an outdated P0460 HUD selected-removal
fixture missing P0496 `hideCastCue` (358/360, P0463/P0470). R1 repairs
only that fixture, preserving P0499 runtime bytes and all checks.

## P0498 — Quest stage handoff and action event evidence (2026-11-20)

Main P0497 `4a3437ce2716`. L-002: guarded ordinary same-quest
Progress→Completion native-restoration token transfer; native claim
restoration unchanged; unsupported/changed protected state fails open.
L-055: one-only combat-bar report; read-only combat transition counters,
no polling or visual mutation. See P0498 evidence. WoW UNVERIFIED.

## P0486 — Ordinary Classic quest flags are not offer gates (2026-11-18)

P0485 main `4de7567`/tree `a7ce0a0`. Forever session169
0.0.352-dev quest35 Dughan FAIL `conditional-quest-flags`. P0486
explicit allowlist of informational bits including SHARABLE 8, preserve
other current eligibility and native/secret/fallback controls. Actual
source + historical checker/guarded package validation REQUIRED, WoW
UNVERIFIED, L-030 OPEN. `P0486_INFORMATIONAL_QUEST_FLAGS.md`.

## P0487 — P0486 quest35 Forever scoped PASS evidence (2026-11-18)

Docs-only checkpoint against verified main `2c42525`: session170
`0.0.353-dev` #17450–#17482 reports NPC240 quest35 eligible1,
available marker1, seven historical candidates excluded, native offers0;
quest35 native Logres offer captured and user confirms visual result.
L-030 stays PARTIAL pending other actual/future/completed quest tests;
L-035 PARTIAL and L-002 OPEN; P0483–P0485 failures retained.
No source/runtime version change and no WoW redeployment.
See `docs/memory/evidence/P0487_QUEST_MARKER_RUNTIME_PASS.md`.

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

## P0490 — Hover-reveal action clusters, primary resting 50% (2026-11-18)

P0489 main `fc821c3` verified, user OOC visual PASS scoped. P0490
changes primary OOC to0.5, uses existing secure-button hover callbacks
to restore the hovered addon-owned cluster to combat alpha, including
pet and external feedback plates. P0489 nonprimary rest alpha0 remains.
No protected/native actions or click overlay, L-055 OPEN until gameplay.
See `P0490_ACTION_MOUSEOVER_OPACITY.md`.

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

| P0480 | 2026-11-18 | PREPARED — P0479 untargeted NPC snap FAIL; WoW UNVERIFIED | Add passive softinteract and event-observed nameplate identity+range sources to 3/4yd compass; retain exact P0479 visual contract, all prior L-035 negatives. |
| P0479 | 2026-11-17 | PREPARED — P0478 VISUAL FAIL, WoW UNVERIFIED | Restore no-tilde/service-name compass; remove generic floor caption/dimming, hold last ordinary bearing <4yd without false 3D claim; L-031/L-035 OPEN. |
| P0478 | 2026-11-17 | PREPARED — L-035 P0477 floor-aware map-only recovery, WoW UNVERIFIED | P0477 `2c5de81` verified, #16476–#16482 prior visual FAIL (near candidate 0/0/1/3 withheld); map-only qualified bearings, fallback caption, no new native UI suppression; P0476 2yd false positive retained. |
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

## P0476 — NPC near-center and handoff provenance (2026-11-17)

Verified baseline P0475 `6447b50`, runtime candidate 0.0.343-dev.
Quest-linked 3/4yd unchanged, safe identified service NPCs gain identical
sticky center. L-002 gains addon-only handoff diagnostics, not stock flash
suppression. L-035/L-002 OPEN until actual Forever test. See evidence.

## P0475 — Backlog memory sync (2026-11-17)

P0474 `e476b90` quest-cycle user-positive scoped, L-037 PARTIAL.
Docs-only roadmap/issue intake; no runtime or settings changes. See
`docs/memory/roadmap/POST_P0474_WORKSTREAMS.md` and P0475 evidence.

## P0474 — Quest cycle header zero and ADDONS category repair (2026-11-17)

P0473 `0679b09` Forever 0.0.341-dev #16018 VISUAL FAIL, 16 failed cycle
attempts, candidate0, invalid header source. P0474 skips zero quest-log
headers and categorizes keybind; exact-source tests/static/installer audit
recorded in PRE_HANDOFF_AUDIT. L-037 OPEN, client UNVERIFIED.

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

## P0463 — Aura layout, observed activation and tracker repair

Baseline `b849955961944b9b62a879b360c6f27612686370`, runtime 0.0.332-dev.
Source tests and full canonical suite; client UNVERIFIED. L-028/L-048 OPEN.
Evidence: `docs/memory/evidence/P0463_AURA_ACTIVATION_TRACKER_REPAIR.md`.

## P0462 — COMBAT-ON DRAFT; NOT A RELEASE (2026-11-16)

Main `56861f5` P0461. Report Bug #13659 aura visual FAIL; #13661
stock OFF restore scoped PASS; #13663 combat ON deferred without intent.
Draft candidate implements event-driven pending ON and cancellation, while
retaining native aura fallback (crowding remains OPEN). No complete author
kit/checker suite/guarded ZIP verification; do not stage or deploy as a
released patch. Full details in P0462 evidence.

## P0461 — Native nameplate aura fallback without visual duplication (2026-11-16)

P0460 main `edf37197`/tree `fe8063ed` verified. Forever #13580
user HP/nameplates PASS scoped, L-028 target aura OPEN with 40 skipped
secret index reads, ordinary rows 0/0, native world icon visibility
unobserved. Retire P0450 unsafe readiness-as-visibility inference;
leave actual native nameplate aura lists untouched, disable competing
selected world-child/ordinary icon lanes; retain existing addon-owned
screen target alpha handoff only for ordinary structurally present stock
nameplate lists. Selected/secondary HP and protected cast/click unchanged.
P0449 world icons PASS, P0450 duplicate FAIL and other failed trials
retained. Full candidate preflight required; WoW aura result UNVERIFIED.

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

## P0459 — World enemy appearance/aggro separation (2026-11-16)

Verified P0458 main `6739cf2`; incident #13250 VISUAL FAIL shows
native Forest Spider when 0/1 threat triggered native restore. P0459
skins safe attackable enemy plates independent of threat, preserves
selected and native control/cast/aura fallback, records limitations.
321 prior checks + 1 new contract. WoW UNVERIFIED.

## P0458 — Secondary per-nameplate continuity (2026-11-15)

Verified P0457 `ff860151` baseline. Gated multi-secondary 50%/50%
OOC frame pool, positive vs inconclusive vs confirmed negative threat,
ADD/GUID identity, same-owner updates, native restoration quarantine,
secondary-focused Report Bug diagnostics; selected 100% unchanged.
P0454/P0455 visual FAIL preserved. WoW P0458 UNVERIFIED.

## P0457 — Selected world owner continuity (2026-11-15)

P0456 main `267bb947`/Forever #12792 confirms secondary takeover
suspended. Selected refresh source nevertheless reacquires owner on
non-identity events. Guard redundant updates; restore on transitions;
report continuity/reanchor/last detach. No secondary arming. L-011
PARTIAL, L-028 OPEN; WoW 0.0.326-dev UNVERIFIED.

## P0456 — Fail-open suspension of secondary takeover (2026-11-12)

P0455 main `9317229` user Forever #12628/#12630 visual FAIL; 22
unrelated updates ignored, secondary still 2 attaches/detaches, selected
8 attaches/detaches, 0 restore failures. P0456 stops auto-arming the
50% visual trial on World Enemy ON, retains selected 100% and threat
provenance. Client UNVERIFIED; further continuity investigation OPEN.

## P0455 — Unrelated secondary update flicker repair (2026-11-12)

Verified P0454 `1424fd7` main. Runtime Forever 0.0.323-dev incidents
#12547/#12549 had repeated native/Logres handoffs (9 attaches,
9 detaches, 9 native restores), 0 reported API/restore errors; user
observed flicker. Source branch hid on non-nameplate UPDATE token.
P0455 ignores these irrelevant updates, retains strict nameplate
removal and same-unit threat-loss restoration, adds counters/last
actual detach reason, no opacity or selected layout change. Static
and Forever acceptance pending; P0454 VISUAL FAIL, L-011 PARTIAL.

## P0454 — Single secondary aggro developer-only trial (2026-11-11)

Baseline verified P0453 `7050f9c`/tree `5fc10c8`; P0453 Forever
#12307 basic status ordinary 18, 11 primary, 8 eligible; detailed
18 secret. P0454 source gate uses basic 2/3 and all same-event
eligibility; one OOC-precreated mouse-disabled 50% scale/opacity
secondary display only while developer World Enemy ON. Native name/
health alpha capture/restore and fail-open deferrals; stock auras,
casts, hit regions untouched. P0450 selected 100% unchanged.
0.0.323-dev, new P0454 static contract; WoW UNVERIFIED.

| P0453 | 2026-11-11 | AUTHOR CANDIDATE — BASIC/DETAILED SECONDARY THREAT SOURCE PROVENANCE | P0452 main `e96506e`; P0451 #12124 12 secret deferrals do not identify which source is restricted. Separate same-event read-only basic/detailed event categories; World Enemy 50% disabled; Forever UNVERIFIED. |
| P0452 | 2026-11-11 | PREPARED — CHAT RELEASE AUDIT / EVIDENCE PROVENANCE | P0451 main; recent ZIP parity, repeated-upload diagnosis, offline evidence inspection and guarded ZIP staged verification. Tools/docs only. |
| P0451 | 2026-11-11 | AUTHOR CANDIDATE — SECONDARY AGGRO SAME-EVENT PROBE | P0450 main `55af0b9` selected world HP/aura visuals PASS scoped in Forever session 113, no recorded handoff failures. 8 secondary-anchor and 2 player-targeting samples do not prove aggro. P0451 records ordinary primary threat status and independent tanking cross-check only on the same event, with secret/unknown refusals and no 50% production frame. |
| P0450 | 2026-11-11 | FOREVER SELECTED VISUAL PASS (SCOPE LIMITED) | P0450 pushed `55af0b9`; 4 selected world attaches, 4 native aura handoffs, 4 screen handoffs, 3 detach/restores and no reported failures in session 113. No evidence for OFF, taint or protected edge cases. Secondary still gated. |
| P0449 | 2026-11-11 | AUTHOR CANDIDATE — NATIVE WORLD AURA DELEGATION | P0448 pushed main `55f7cb7`: Forever session 111 #11882 aura source restricted (40 index skips, 0 ordinary rows), no world icons; HP attaches. New addon-owned native AuraContainer HARMFUL/HELPFUL children, OOC capability-gated, +/-25px, no secret payload reads or stock target/cast/click mutation. L-011 PARTIAL; L-028 OPEN; native icons UNVERIFIED. |
| P0448 | 2026-11-11 | AUTHOR CANDIDATE — WORLD TARGET AURA ATTACH REFRESH | P0447 main `dca2b0a`, user confirms selected world health visual PASS but buff/debuff icons missing. Event-time ordinary target source scan and separate Logres-owned icon render counters, preserved native fallback/alpha restoration and +/-25px layout. L-011 PARTIAL/L-028 OPEN; Forever aura result UNVERIFIED. |
| P0447 | 2026-11-11 | CANDIDATE — HOSTILE ELIGIBILITY / NATIVE DECOR TRIAL | P0446 `4ad16a6` user reports fail; `not-hostile` gate could reject engaged attackable neutral. Selected-only native decorative alpha claim is guarded, opaque-token reversible, with no full plate/cast/aura/click/CVar or 50% secondary. Full static and Forever visual/taint/click gate pending; L-011 PARTIAL. |
| P0446 | 2026-11-11 | AUTHOR PREFLIGHT — WORLD/SCREEN TARGET HANDOFF | Verified P0445 `53d74f9`; P0444 user confirms black backing removed, session 108 one attach zero fails, but native and Logres overhead still double. Hide only Logres screen fallback while world attached, restore on detach/failed attach; Report Bug counters; no native mutations. Forever P0446 UNVERIFIED. |
| P0445 | 2026-11-11 | AUTHOR PREFLIGHT — NATIVE NAMEPLATE OWNER INVESTIGATION (DOCS ONLY) | P0444 main `2281af2` verified; P0442 overlapping native name/HP/level and P0443 matte rejection retained. No native ownership mutation authorized; preserve P0444 Forever validation, selected transparent 100%, safe clicks, fallback and 50% aggro gate. |
| P0444 | 2026-11-11 | AUTHOR PREFLIGHT — TRANSPARENT WORLD ENEMY ROLLBACK | Verified P0443 `2bc9afc`; Forever black 208x44 backing and unchanged duplicate native plate VISUAL FAIL; remove matte/creation gate/diagnostics, preserve existing target HP/aura/layout, ON/OFF panel and safe native fallback. Native visual replacement still OPEN; runtime P0444 UNVERIFIED. |
| P0443 | 2026-11-11 | AUTHOR PREFLIGHT — OWNED WORLD ENEMY NAME/HP BACKING | P0442 main `32da2ec`, Forever session 106: 2 combat attaches/2 detaches/0 failures but visible native/Logres overlap. OOC-created addon-owned opaque noninteractive backing masks only name/HP, leaves stock child/CVar/interaction untouched, fail-open. Client cast/visual safety UNVERIFIED. |
| P0442 | 2026-11-11 | AUTHOR PREFLIGHT — COMBAT WORLD ENEMY CO-LOCATION / REMOVAL | P0441 `a300d229` live hostile combat attachment PASS scoped, one attach/failures=0; native duplicate visual PARTIAL. Move owned frame to native-anchor center, conservative target switch/nameplate removal, addon-owned panel evidence; no stock mutation, full visual/runtime UNVERIFIED. |
| P0441 | 2026-11-10 | AUTHOR PREFLIGHT — OPT-IN WORLD ENEMY LIVE TARGET | P0440 main `bec4038`/Forever #11161 target + secondary anchors read; target-only 100% addon-owned event-time attachment experiment, real aura lanes, Phase H controls, native/screen fallback. Secondary threat and attachment runtime UNVERIFIED. |
| P0440 | 2026-11-10 | AUTHOR PREFLIGHT — EVENT-TIME NAMEPLATE LIFECYCLE | Separate nameplate event-token anchor and player-targeting evidence; Phase H button and Report Bug; no production world attachment or confirmed aggro. Baseline P0439, Forever UNVERIFIED. |
| P0439 | 2026-11-10 | PREPARED — PANEL WORLD TARGET TRIAL CONTROLS | Remedy P0438 chat-only trial: Phase H ON/OFF/Status, readable saved output; no change to protected anchoring or usable fallback. L-047 OPEN, L-011 DEFERRED, Forever UNVERIFIED. |
| P0438 | 2026-11-10 | PREPARED — OOC WORLD TARGET TRIAL | Explicit developer-only addon-owned world preview after OOC hidden attachment proof, secure combat hide, 25px safe aura lanes and unchanged native/screen fallback; L-011 DEFERRED; Forever UNVERIFIED. |
| P0437 | 2026-11-10 | PREPARED — ENEMY HP UNDERLINE REMOVAL | P0436 screenshot accepts corrected preview and auras; user requests no gold 46x1 HP underline. Remove it from preview and screen fallback, preserve casting/percent/spacing, D-042/L-011 deferred; Forever UNVERIFIED. |
| P0436 | 2026-11-10 | PREPARED — ENEMY FIXTURE PREVIEW REPAIR | P0435 visually approved except red simulated health vignette and offset aggro row; separate HUD/health preview, align half-scale aggro via unscaled slot, shorten setting hint. D-042/L-011 no world attachment; Forever UNVERIFIED. |
| P0435 | 2026-11-10 | PREPARED — SHARED ENEMY DISPLAY FIXTURE | P0434 main; full author-check required; saved OFF preference and 100/50 synthetic preview only. L-011 safe attachment still DEFERRED. |
| P0434 | 2026-11-10 | PREPARED — PORTABLE CHAT AUTHOR PREFLIGHT | P0432 main; exact tracked author kit and receipt-bound Chat apply. P0433 refusal retained. WoW code untouched. |
| P0432 | 2026-11-10 | AUTHOR PREFLIGHT DRAFT — EVENT-TIME WORLD TARGET DIAGNOSTICS | Event capture/Report Bug, no production relocation. P0427 stays active; full exact-candidate checker suite NOT RUN by author. L-011 DEFERRED. |
| P0431 | 2026-11-10 | PREPARED — DEBUG/REPORT BUG WORLD-TARGET CAPTURE | Draft refused 295/296; R1 adapts H.3 click contract. P0427 stays active, L-011 DEFERRED, Forever UNVERIFIED. |
| P0429 | 2026-11-10 | DOCS-ONLY — COMPASS BUG INTAKE | L-045 OPEN, intermittent and unreproduced. Screenshot and recurrence criteria recorded. |
| P0428 | 2026-11-10 | DOCS-ONLY — CHAT WORKFLOW REPLICATION | P0427 main `aef719b`; audits recent delivered ZIPs, commits, refusals and visual feedback. Standardizes author checks and guarded apply. QuestieDB investigation remains next. |
| P0427 | 2026-11-09 | PREPARED — SOURCE-BACKED COMPASS FOCUS LABELS | Verified P0426 `32451c20`; role/name + rounded world-yard focus text only; L-043 runtime OPEN, P0428 provider investigations distinct. |
| P0426 | 2026-11-09 | DOCS-ONLY — P0425 VISUAL PASS / COMPASS INTAKE | P0425 main `5af8d14`; merchant buyback/trainer visual PASS scoped; L-030 missed giver remains PARTIAL, new L-043 label/L-044 provider freshness OPEN; v1.0.13 release docs; compass runtime untouched. |
| P0425 | 2026-11-09 | PREPARED — MERCHANT BUYBACK ALIGNMENT / COMPACT TRAINER | P0424 main `80b46f4`; fix separate native buyback item overlap, raise native tabs together, compact trainer 820×660 with 7 rows and full control fit; runtime UNVERIFIED. |
- **P0424** — Merchant-specific 800×625 compact profile within shared trainer
  PanelSurface configuration. Preserves 896×712 trainer, native merchant
  purchase/quantity/buyback/repair, secure HUD V8 and stock rollback. Client
  acceptance pending.
- **P0423** — Correct P0422 pet/party interpretation: V8 restores pet-actions cluster X=9% (P0421), retains allies/status frame X=24%; no pet secure logic or action-bar changes. P0422 visual misplacement kept as evidence.
- **P0422** — Final V7 pet/party spacing refinement; moves only `allies` and `petActions` 1% right from P0421, preserving action routing, pet suppression, and H.2 diagnostics.
| P0421 | 2026-11-09 | PREPARED — USER-APPROVED V6 SCREEN REFINEMENTS | P0420 main `bd55e34`; 15 source-exported viewport-center adjustments translated to real owned anchors (four semantic non-center widgets delta-shifted), bar source/routing/pet ownership intact; WoW UNVERIFIED. |
| P0420 | 2026-11-09 | PREPARED — H.2 SEMANTIC ANCHOR PROJECTION | P0419 `c1e23fc`; screenshot evidence of size-vs-placement mismatch. Compute expected blue frame extents from approved anchors and addon-owned intrinsic sizes; show independent offset and design-size deltas. No gameplay placement or stock changes. |
| P0419 | 2026-11-09 | PREPARED — H.2 ACTION FOOTPRINT CALIBRATION | Baseline P0418 `e4fcc31`; user-approved layout and functional pet actions observed. Align developer overlay blue action footprints with exact Logres action cluster sizes, preserve runtime positions and protected-action behavior. |
| P0418 | 2026-11-09 | R0 REFUSED 283/286 PREWRITE; R1 PREPARED — APPROVED WHOLE-SCREEN MAP TRANSLATION | Baseline P0417 `bc91448`; user reports pet frame/bar regression seems fixed and uploads approved whole-screen layout. Translate the center-based map into addon-owned anchors, widen H.2 plan/audit to 19 approved regions, move Report Bug onto its own anchor, preserve P0416 secure bar routing and P0417 pet readiness repair. |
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

## P0374 — canonical issue ledger / resolution status (2026-11-05)

Verified baseline P0373 `2a97a77` (243/243 STATIC, 0.0.260-dev); **docs-only** first lookup `docs/memory/investigations/ISSUE_LEDGER.md`. Index L-001–L-034, preserve L-033 trainer failure and new L-034 unsolicited quest GUI user report, retain L-002/L-005 claim/open branches, mark L-021 RESOLVED only for observed no-pet scope. Separate patch attempts, negative evidence, actual in-client verification and resolution. Add issue-first AGENTS/CURRENT/handoff/register links and a strict ledger checker (#244). No runtime Lua, version, SavedVariables, native suppression or client deployment. Evidence `docs/memory/evidence/P0374_ISSUE_LEDGER_FIRST.md`; patch record `docs/memory/patches/P0374_ISSUE_LEDGER_FIRST.md`. WoW unchanged / no new gameplay PASS.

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

## P0334 — PvP badge implementation and guarded preview (2026-10-25)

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

## P0330 — L-026 corpse-navigation tunnel correction (2026-10-24)

P0329 `126d165` is verified pushed, 200/200 PREWRITE+POSTWRITE reported in its committed manifest, WoW runtime UNVERIFIED. P0330 PREPARED introduces an event-driven dead/ghost display override in the HUD, guarded ordinary death observation for login/reload and PLAYER_ALIVE, cached gameplaycapture diagnostics and 201st regression checker. Preserve living D-036 native secret-safe health curve, no camera/native/protected changes. Static and WoW tests remain UNVERIFIED until WSL / November 4, respectively. See `docs/memory/patches/P0330_DEATH_TUNNEL.md` and evidence.

## P0329 — gameplay snapshot and thirteen-issue intake (verified pushed 2026-10-24)

GitHub `main` `126d16526ebc68525abed4565d3812d9332fec76` contains bounded read-only `/logres gameplaycapture`, `0 — Gameplay Snapshot`, issue register L-020–L-032 and manifest 200/200 PREWRITE+POSTWRITE static checks. R0 PREWRITE failed at P0318 historical marker compatibility; R1 PREWRITE failed at P0326 handoff marker; R2 preserved milestones/upvalue budget and was pushed. No client runtime proof or gameplay defect resolution yet. See `docs/memory/patches/P0329_GAMEPLAY_SNAPSHOT.md`.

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

# Patch Index

| ID | Date | Result | Description |
| --- | --- | --- | --- |
| P0284 | 2026-10-21 | PREPARED / WSL+WOW UNVERIFIED | P-only Filters/Categorize, denominated Funds and disabled Train All; native transaction ownership unchanged. |
| P0283 | 2026-10-21 | PREPARED / WSL+WOW UNVERIFIED | P-only selected vs ordinary vs disabled trainer row text and gold motif; native H unchanged. |
| P0282 | 2026-10-21 | PREPARED / WSL+WOW UNVERIFIED | P-only low-alpha parchment material and overlay-order repair after user-confirmed P0281 dark-block VISUAL FAIL; H/native unchanged. |
| P0281 R2 | 2026-10-20 | PREPARED / WSL+WOW UNVERIFIED | Repair R1 false-positive fixture mouse contract via constructor-local check, preserve all native H and preview behavior. |
| P0281 R1 | 2026-10-20 | PREWRITE FAILURE / NO TRACKED WRITES | 151/152 checkers passed; new contract asserted `frame:EnableMouse(false)` but source uses local `f`. Source/contract mismatch. |
| P0281 R0 | 2026-10-20 | PREWRITE REFUSAL / NO TRACKED WRITES | ZIP SHA matched but assistant applier held invalid 38-character Bootstrap Git SHA; user proved correct clean HEAD/index/worktree. |
| P0280 | 2026-10-20 | PUSHED 38cf5fc / VISUAL FAIL | Four native control decorations attach, but screenshot shows fragmented 560x430 P fixture and narrow stock trainer; not landscape acceptance. |
| P0275 | 2026-10-19 | PREPARED / CLIENT UNVERIFIED | Quest-art nine-slice shell behind native merchant/trainer; P0274 visually insufficient despite activation. Stock opaque controls and fallback unchanged. |
| P0274 | 2026-10-19 | PUSHED ac3f199 / VISUAL INSUFFICIENT | Tiny accent activated in 0.0.172-dev (3 shows, no failures), but user screenshot looks stock; preserve negative visual outcome. Superseded by P0275 quest-art shell trial. |
| P0273 | 2026-10-19 | PUSHED (591ed52) / SCOPED CLIENT PASS | Native gossip→trainer center continuity accepted, starts/restores 3/3 gossip 2/2 failures=0; controls native. P0272 archival reconstruction remains honest; original WSL static gate unknown. |
| P0272 | 2026-10-19 | SOURCE PUSHED c5ef384 (MISLABELED P0271) / SCOPED CLIENT PASS; WSL GATE UNVERIFIED | User 0.0.170-dev AUTO tests: starts=2 restores=2 failures=0; screenshot reveals left gossip → centered trainer discontinuity. Original checker/records absent on main, reconstructed by P0273; original P0272 manifest absent, not fabricated. |
| P0271 | 2026-10-19 | PREPARED / RUNTIME UNVERIFIED | Explicit reversible merchant/trainer native center TEST + close/regen restoration; TaxiFrame read-only alias; D-047 stock transactions/camera retained. |
| P0270 | 2026-10-19 | PREPARED / RUNTIME UNVERIFIED | D-047 guarded native stock frame metadata audit across eight services; no native styling, position or transactions; on-demand H panel. |
| P0269 | 2026-10-19 | PREPARED / RUNTIME UNVERIFIED | Restore D-047: retire speculative service catalog/confirm previews, preserve native transaction ownership; add read-only native-service policy and H check; styling/placement deferred to safe proof. |
| P0268 | 2026-10-19 | PREPARED / CLIENT UNVERIFIED | One shared service catalogue with merchant, trainer, flight, unavailable fixtures; quote/requirement/confirmation interactions; P/F diagnostics; matched decorative-header clearance. |
| P0267 | 2026-10-19 | PREPARED / CLIENT UNVERIFIED | Combined NPC header Back/Goodbye alignment and one-step Farewell/Leave exit, grounded in P0266 screenshot and diagnostics. |
| P0266 | 2026-10-19 | PREPARED / CLIENT UNVERIFIED | Combined fixes for option pager/row overlap, branch Back/navigation, and universal Goodbye; P0265 screenshot runtime FAIL preserved. |
| P0265 | 2026-10-19 | PREPARED / RUNTIME UNVERIFIED | Combined branching NPC options, Back, 7 service previews, 11-entry overflow, locked states, diagnostics; all synthetic/no native mutations. |
| P0264 | 2026-10-19 | PUSHED (6b3ed96) / SCOPED FUNCTIONAL PASS | User accepted preview reward selection, highlighting and reset; 8 selection clicks and Quest checks PASS; R0 and R1 static delivery failures preserved in evidence; native claim remains stock. |
| P0263 | 2026-10-18 | PUSHED (373c82b) / PREVIEW DIAGNOSTIC PASS; NO NEW PLAYER FUNCTION | Shared original decision button artwork/cosmetics, no new UI behaviors; user reported insufficient progression; N4 choice cards still inert. |
| P0262 | 2026-10-18 | PUSHED (36d43f6) / SCOPED VISUAL PASS | Shared narrative pagination, five previews and pager arrows visually accepted; preview-only controls; R0 static failure preserved; live claims deferred. |
| P0261 | 2026-10-18 | PUSHED (b439d4f) / SCOPED PREVIEW VISUAL PASS | N1 shared source-independent narrative/decision model, live offer + long/short/generic previews in same original renderer; no camera/action changes. |
| P0260 | 2026-10-18 | PUSHED (1251434) / SOURCE AUDIT | Code-level modularity map + all 54 provisional NPC variants, camera-frozen regression policy and N1-N6 extraction sequence; no runtime changes. |
| P0259 | 2026-10-18 | PUSHED (669ec77) / DOCS-ONLY | D-047 modularity-first all-NPC program, DynamicCam/NPC-session continuity, selective native/hybrid/full integration and deferred bank/auction feasibility. |
| P0258 | 2026-10-18 | PUSHED (edec5eb) / PREVIEW VISUAL ACCEPTANCE (SCOPED) | Multi reward preview uses the same in-panel Complete Quest visual and amount-only footer as Single; choice cards remain inert, live native fallback untouched. |
| P0257 | 2026-10-18 | PUSHED (94635d3) / PARTIAL PREVIEW VISUAL ACCEPTANCE | D-046 preview-first pipeline; shared reward model and in-panel inert Single preview, stock-choice fallback unchanged. |
| P0256 | 2026-10-18 | PUSHED (23307aa) / GALLERY VISUAL PASS (SCOPED) | Central 28-control paginated preview tab, universal UI preview coverage audit, NPC dialogue first; no gameplay mutation. |
| P0255 | 2026-10-18 | PUSHED (fc74e14) / RUNTIME UNVERIFIED | Final-page completion reward/action visibility, in-panel Accept/Decline; native claim flash OPEN and untouched. |
| P0254 | 2026-10-18 | PUSHED (2a7bc5d) / VISUAL PASS (SCOPED) | In-game Complete Quest inside narrative visually accepted; actual claim and choice interactions deferred. |
| P0253 | 2026-10-18 | PUSHED (3c0a017) / VISUAL FAIL | Original Accept button reused, but action still appears outside panel because the shared root remains anchored below the narrative. |
| P0252 | 2026-10-18 | PUSHED (34274dc) / VISUAL FAIL | Duplicate guidance removed, but separate Complete Quest button remained visually detached; shared original Accept planned in P0253. |
| P0251 | 2026-10-18 | PUSHED (45d4654) / RESTORATION RUNTIME PASS (SCOPED) | R2 ON restoration failure corrected by R3; user reports no issues, load334 OFF/ON re-present and stock re-suppressed; claim still untested. |
| P0250 | 2026-10-18 | DOCS-ONLY / PREPARED | Record pushed P0249 preview runtime PASS, keep natural quest and historical errors OPEN/DEFERRED. |
| P0249 | 2026-10-18 | PUSHED (aaee288) / PREVIEW RUNTIME PASS (SCOPED) | Single and multiple synthetic reward previews rendered without nil-method errors; natural reward source/choice/claim still unverified. |
| P0248 R2 | 2026-10-18 | PUSHED (cfd67be) / RUNTIME FAIL | Two preview commands error at Dialogue.lua:1258 (missing instance method); cards=0, stock retained. Earlier R0/R1 prewrite failures preserved. |
| P0247 | 2026-10-18 | PREPARED / RUNTIME UNVERIFIED | Read-only diagnostic for the source gate preventing P0246 item data request. |
| P0246 | 2026-10-18 | INSTALLED / PUSHED (9eb711f); ITEM NOT RESOLVED, REQUESTS=0 | Item-data events registered but request path never entered; natural quest 237 still shows fallback. |
| P0245 | 2026-10-17 | INSTALLED / PUSHED (1bf3423); ITEM STILL MISSING | Cache one-shot did not improve quest 237 item readout in screenshot; XP/7s and stock Complete Quest intact. |
| P0244 | 2026-10-17 | INSTALLED / PUSHED (1ce1de1); MONEY VISUAL PASS, ITEM INTERMITTENT | Quest 237 7s and 1050 XP match stock with native Complete Quest visible; Logres item name fallback despite stock potion x3. |
| P0243 | 2026-10-17 | INSTALLED / PUSHED (e8455bc); VISUAL PASS LIMITED | Quest 237 completion prose, item x3 and XP match Blizzard; native Complete Quest visible. Cash 7 silver missing; P0244 evidence. |
| P0242 | 2026-10-17 | INSTALLED / PUSHED (18b0fa0); PARTIAL / NARRATIVE ONLY | Load 315 registered; Logres quest shown, no Logres Complete/rewards; completion prose not independently checked post-event (P0243 evidence). |
| P0241 | 2026-10-17 | INSTALLED / PUSHED (ee1cbd3); REGISTRATION PASS / PROGRESS DEFERRED | Load 313 questdialoguecheck PASS; zero natural progress; QUEST_COMPLETE read-only event observed (P0242 evidence). |
| P0240 | 2026-10-17 | INSTALLED / PUSHED (048cd77); DOCS-ONLY | Quest lifecycle source gate: progress, completion, gossip runtime conditions still deferred. |
| P0239 | 2026-10-17 | INSTALLED / PUSHED (22ba7ab); DOCS-ONLY | P0238 settings UI runtime acceptance; next quest lifecycle source delta audit. |
| P0238 | 2026-10-17 | INSTALLED / RUNTIME ACCEPTED (0eb1976) | First player settings panel; load 312 user-observed PASS, preferencecheck PASS; detailed UI toggles not independently logged (P0239 evidence). |
| P0237 | 2026-10-17 | INSTALLED / PUSHED (bb1f772); DOCS-ONLY | P0236 runtime acceptance and preserved R0 manifest EOF failure; compass polish deferred. |
| P0001 | 2026-09-30 | INSTALLED / PUSHED | Initial repository-native memory bootstrap (`353c5b0`) |
| P0002 | 2026-09-30 | INSTALLED / PUSHED | I-001 source audit + runtime probe (`48a7d28`) |
| P0003 | 2026-09-30 | INSTALLED / PUSHED | First Forever runtime evidence + Lua compatibility fix (`ad3a660`) |
| P0004 | 2026-09-30 | INSTALLED / PUSHED | Runtime pass 02, close I-001, advance to Phase 0.3 (`477df5b`) |
| P0005 | 2026-09-30 | INSTALLED / PUSHED | First real addon skeleton + deployment/static-check tooling (`ce4f1b0`) |
| P0006 | 2026-09-30 | INSTALLED / PUSHED | Record Phase 0.3 proof, close Foundation, open Phase A (`25bc9da`) |
| P0007 | 2026-09-30 | INSTALLED / PUSHED | A.1 private state + snapshot/subscription consumer contract (`e2f3d17`) |
| P0008 | 2026-09-30 | INSTALLED / PUSHED | Record A.1 proof; advance to A.2 context sensors (`c7dd8e8`) |
| P0009 | 2026-09-30 | INSTALLED / PUSHED | A.2 current source review and sensor selection (`dd6c4d7`) |
| P0010 | 2026-09-30 | INSTALLED / PUSHED | Implement A.2 mounted/resting/taxi/interaction sensors (`a1f119a`) |
| P0011 | 2026-09-30 | INSTALLED / PUSHED | Record A.2 proof; close A.2 and open A.3 (`7ff61b0`) |
| P0012 | 2026-09-30 | INSTALLED / PUSHED | A.3 separate persisted user-preference contract (`6a01f85`) |
| P0013 | 2026-09-30 | INSTALLED / PUSHED | Record A.3 proof; deployment workflow lesson; open A.4 (`73a8494`) |
| P0014 | 2026-09-30 | INSTALLED / PUSHED | A.4 lightweight module lifecycle contract (`2b40d0c`) |
| P0015 | 2026-09-30 | INSTALLED / PUSHED | Fix lifecyclecheck cleanup-count false negative (`f5a12d4`) |
| P0016 | 2026-09-30 | INSTALLED / PUSHED | Record A.4 proof; close A.4 and open A.5 (`7296d1f`) |
| P0017 | 2026-09-30 | INSTALLED / PUSHED | Record PvP transition; close Phase A; open Phase B (`840b40f`) |
| P0018 | 2026-09-30 | INSTALLED / PUSHED | B.1 production HUD root + secret-safe health vignette (`fa342ad`) |
| P0019 | 2026-09-30 | INSTALLED / PUSHED | Record P0018 visual failure; strengthen vignette + add preview (`5ae500d`) |
| P0020 | 2026-10-01 | INSTALLED / PUSHED | Record B.1 proof; close B.1 and open B.2 (`893ab6c`) |
| P0021 | 2026-10-01 | INSTALLED / PUSHED | B.2 secret-safe primary resource percentage (`66b27a3`) |
| P0022 | 2026-10-01 | INSTALLED / PUSHED | Record B.2 proof; close B.2 and open B.3 (`f89f43f`) |
| P0023 | 2026-10-01 | INSTALLED / PUSHED | B.3 sparse target name + secret-safe health percentage (`67acfa9`) |
| P0024 | 2026-10-01 | INSTALLED / PUSHED | Record B.3 proof; correct B.4 player + target cast scope (`8fb567f`) |
| P0025 | 2026-10-01 | INSTALLED / PUSHED | B.4 event-driven player + target cast/channel cues (`4c27c6c`) |
| P0026 | 2026-10-01 | INSTALLED / PUSHED | Record B.4 proof/target deferral; close B.4 and open B.5 (`8a89a35`) |
| P0027 | 2026-10-01 | INSTALLED / PUSHED | B.5 compact pet + party1–party4 name/health rows (`42aa8d6`) |
| P0028 | 2026-10-01 | INSTALLED / PUSHED | Record B.5 proof; close B.5 and open B.6 (`22e1ff1`) |
| P0029 | 2026-10-01 | INSTALLED / PUSHED | B.6 reusable in-game developer/control panel (`90491fe`) |
| P0030 | 2026-10-01 | INSTALLED / PUSHED | Record B.6 integrated proof; close Phase B; open Phase C; clarify stock-UI suppression ownership (`74ccfc3`) |
| P0031 | 2026-10-01 | INSTALLED / PUSHED | Resolve C.1 secure action architecture; open C.2 primary action cluster (`6d0a5b1`) |
| P0032 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME FAILED | C.2 secure primary action cluster + P0029 slash fallback fix (`9f9f97d`) |
| P0033 | 2026-10-01 | INSTALLED / PUSHED | Fix C.2 secure execution; add fail-open key routing (`405c599`) |
| P0034 | 2026-10-01 | INSTALLED / PUSHED | Record C.2 secure execution proof; cast-cue color debt; open C.3 (`daf6a56`) |
| P0035 | 2026-10-01 | INSTALLED / PUSHED | Resolve C.3 secondary/utility slot, binding, reuse, and layout contract (`fccaabd`) |
| P0036 | 2026-10-01 | INSTALLED / PUSHED | C.3 shared action primitive + Secondary/Utility secure clusters (`f192557`) |
| P0037 | 2026-10-01 | INSTALLED / PUSHED | Record C.3 proof; add action-layout customization direction; open C.4 (`d1a6527`) |
| P0038 | 2026-10-01 | INSTALLED / PUSHED | Resolve C.4 contextual alpha and secure Primary paging contract (`1dbc3cf`) |
| P0039 | 2026-10-01 | INSTALLED / PUSHED — CONTEXT PASS | C.4 context alpha + secure normal Primary paging (`9ca10a7`) |
| P0040 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME VISUAL FAIL | Add per-button pressed/activation feedback (`6c21344`) |
| P0041 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME PASS | Fix activation feedback with independent overlay + manual diagnostic (`c020ab1`) |
| P0042 | 2026-10-01 | INSTALLED / PUSHED | Close C.4; record routed-key proof; open C.5 stock replacement (`8f5326a`) |
| P0043 | 2026-10-01 | INSTALLED / PUSHED | Resolve selective stock Bar 2–3 replacement contract (`66ea513`) |
| P0044 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME PASS | Implement session-only selective stock Bar 2–3 replacement (`1d4f811`) |
| P0045 | 2026-10-01 | INSTALLED / PUSHED | Close C.5; record live editing gap; open C.6 integration validation (`e3c8602`) |
| P0046 | 2026-10-01 | INSTALLED / PUSHED | Close Phase C; open Phase D / D.1 (`8ad0f01`) |
| P0047 | 2026-10-01 | INSTALLED / PUSHED | Resolve D.1 immersion orchestration and unit-frame capability gates (`d24fcba`) |
| P0048 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME PASS | Add Immersion Controller and automatic proven action replacement (`ed5af75`) |
| P0049 | 2026-10-01 | INSTALLED / PUSHED | Close D.2; resolve D.3 Quiet Mode runtime suppression contract (`c06d9cd`) |
| P0050 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME PASS | Implement D.3 runtime Quiet Mode without saved chat mutation (`57c682c`) |
| P0051 | 2026-10-01 | INSTALLED / PUSHED | Close D.3 with instance deferral; open D.4 unit-frame source review (`d25430f`) |
| P0052 | 2026-10-01 | INSTALLED / PUSHED | Resolve D.4 selective unit-frame contract; open Player shell implementation (`f5bda1e`) |
| P0053 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME PASS | Implement secure Player interaction and selective PlayerFrame shell suppression (`361cea7`) |
| P0054 | 2026-10-01 | INSTALLED / PUSHED | Record Player shell runtime PASS; open Target selective suppression review (`d971459`) |
| P0055 | 2026-10-01 | INSTALLED / PUSHED | Resolve Target selective suppression contract and open runtime implementation (`0c46f19`) |
| P0056 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME DIAGNOSTIC FAIL | Target selective replacement (`4d7b6b1`); Target Frame Check hit secret boolean branch |
| P0057 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME PASS | Make TargetFrame restoration/diagnostics secret-safe (`fc848b9`) |
| P0058 | 2026-10-01 | INSTALLED / PUSHED | Record P0057 pass; close D.4; track Target reappearance and aura domain; open D.5 (`eba9998`) |
| P0059 | 2026-10-01 | INSTALLED / PUSHED | Resolve D.5 orthogonal context/PvP/instance orchestration matrix (`b245170`) |
| P0060 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME PASS | Add integrated D.5 Context Policy Check (`9608634`) |
| P0061 | 2026-10-01 | INSTALLED / PUSHED | Record P0060 runtime PASS; close D.5; open D.6 restoration validation (`01665d1`) |
| P0062 | 2026-10-01 | INSTALLED / PUSHED | Resolve D.6 integrated restoration/recovery validation design (`13c5339`) |
| P0063 | 2026-10-01 | INSTALLED / PUSHED — USER-REPORTED RUNTIME PASS | Add integrated D.6 Restoration Check and addon-owned recovery diagnostics (`20b1bf55`) |
| P0064 | 2026-10-01 | INSTALLED / PUSHED | Record assistant delivery workflow failures; restore standard patch procedure (`770f9f30`) |
| P0065 | 2026-10-01 | INSTALLED / PUSHED | Record P0063 runtime PASS; close Phase D; open Phase E / E.1 (`46271f97`) |
| P0066 | 2026-10-01 | INSTALLED / PUSHED | Resolve E.1 compass/navigation capability contract; open E.2 heading compass (`586d188d`) |
| P0067 | 2026-10-01 | INSTALLED / PUSHED — USER-REPORTED RUNTIME PASS | Implement E.2 heading-only world compass + Compass Check (`931f068e`) |
| P0068 | 2026-10-01 | INSTALLED / PUSHED | Record P0067 runtime PASS; close E.2; open E.3 waypoint-bearing proof (`740ebe15`) |
| P0069 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME PROOF PENDING | Add E.3 temporary waypoint capability probe (`9e637d5a`) |
| P0070 | 2026-10-01 | PREPARED — RUNTIME PROOF PENDING | Integrate E.3 waypoint probe with developer panel |
| P0071 | 2026-10-01 | INSTALLED / PUSHED — VERSION METADATA DEFECT | Auto-persist developer-panel diagnostics (`7976d34e`) |
| P0072 | 2026-10-01 | INSTALLED / PUSHED | Correct P0071 version mismatch and record E.3 runtime evidence (`1fc48777`) |
| P0073 | 2026-10-01 | INSTALLED / PUSHED — RUNTIME PASS | Correct E.3 bearing proof to current-map coordinates (`4d4ea878`) |
| P0074 | 2026-10-02 | INSTALLED / PUSHED | Record P0073 PASS; close E.3; open E.4 (`04d79317`) |
| P0075 | 2026-10-02 | INSTALLED / PUSHED — RUNTIME + VISUAL PASS | Implement manual user-waypoint compass marker (`51763025`) |
| P0076 | 2026-10-02 | INSTALLED / PUSHED | Record P0075 PASS; close E.4; open E.5 (`ebb4bbc7`) |
| P0077 | 2026-10-02 | INSTALLED / PUSHED | D-030 minimap stays stock; close Phase E; open Phase F / F.1 (`bf73fcf4`) |
| P0078 | 2026-10-02 | INSTALLED / PUSHED — CAPABILITY EVIDENCE; RESTORATION FAIL | Accept D-031; F.2 quest/XP probe (`8b38fe64`) |
| P0079 | 2026-10-02 | INSTALLED / PUSHED — TARGETED PASS / PRIOR FAILURE UNREPRODUCED | Detail P0078 Restoration Check settle failure (`1aad7bad`) |
| P0080 | 2026-10-02 | INSTALLED / PUSHED — XP RUNTIME PASS / RESTORATION FAIL | Close F.2; implement F.3 contextual XP pulse (`cde9b726`) |
| P0081 | 2026-10-02 | INSTALLED / PUSHED — TARGETED PASS / FAILURE NOT REPRODUCED | Expose TargetFrame restoration reason/error (`ef8fa310`) |
| P0082 | 2026-10-02 | INSTALLED / PUSHED | Record P0081 repeated targeted PASS; F.3 visual acceptance pending (`c6395f10`) |
| P0083 | 2026-10-02 | INSTALLED / PUSHED — F.4 RUNTIME PASS / RESTORATION FAIL | Close F.3 visual PASS; implement F.4 additive NPC quest detail presentation (`484323bb`) |
| P0084 | 2026-10-02 | INSTALLED / PUSHED — RUNTIME PASS | Replace secret IgnoreParentAlpha restoration with selective contextual alpha restoration (`a74329a`) |

| P0085 | 2026-10-02 | INSTALLED / PUSHED | Close F.4 after P0084 runtime + user visual PASS; open F.5 objective/progress proof (`f6a30d8`) |

| P0086 | 2026-10-02 | INSTALLED / PUSHED — PARTIAL F.5 PASS | Record populated incomplete/completed objective rows; same-quest transition pending (`d4e8c39`) |

| P0087 | 2026-10-02 | INSTALLED / PUSHED | Close F.5 same-quest refresh proof; open F.6 contextual objective progress pulse (`4aecb22`) |

| P0088 | 2026-10-02 | INSTALLED / PUSHED — RUNTIME/INTEGRATION PASS; VISUAL FAIL | Implement F.6 contextual objective progress pulse (`228b467`) |

| P0089 | 2026-10-02 | INSTALLED / PUSHED — LIVE SOURCE PASS; PREVIEW REGRESSION; PRODUCTION PULSE UNPROVEN | Move F.6 pulse off action cluster; live source verified (`1781c038`) |

| P0090 | 2026-10-02 | INSTALLED / PUSHED — LIVE PREVIEW PASS; DUPLICATE-COUNT VISUAL FAIL | Show current live objective rows without baseline mutation (`afcc37c`) |

| P0091 | 2026-10-02 | INSTALLED / PUSHED — INTEGRATION PASS; PRODUCTION IDENTITY DEFECT EXPOSED | Normalize objective progress labels (`a2c5e863`) |

| P0092 | 2026-10-02 | INSTALLED / PUSHED — RUNTIME + VISUAL PASS | Use stable count-prefix-free objective identity for production change detection (`5f8e9e96`) |

| P0093 | 2026-10-02 | INSTALLED / PUSHED — DOCS-ONLY | Record P0092 PASS; close Phase F; open Phase G / G.1 (`de30c6f3`) |

| P0094 | 2026-10-02 | INSTALLED / PUSHED — G.1 PASS | Capture current DynamicCam RPG profile; close G.1; open G.2 (`9db11d2b`) |

| P0095 | 2026-10-02 | INSTALLED / PUSHED — OOC CAMERA PASS; COMBAT CLASSIFIER FAIL | Correct DynamicCam zoom semantics; add isolated Camera Zoom Probe (`b65ea1af`) |

| P0096 | 2026-10-02 | INSTALLED / PUSHED — G.2 RUNTIME + INTEGRATION PASS | Use DynamicCam-equivalent live combat classification in camera probe (`a556a19a`) |

| P0097 | 2026-10-02 | INSTALLED / PUSHED — DOCS-ONLY | Record world-first layout, target, status, Active Quest, and action-role direction (`86d062d3`) |

| P0098 | 2026-10-02 | INSTALLED / PUSHED — DOCS-ONLY | Record parallel World Ghost art direction and visual-system workflow (`903e65c8`) |

| P0099 | 2026-10-02 | INSTALLED / PUSHED — DOCS/EVIDENCE ONLY | Record P0096 PASS; close G.2; open G.3 production World/Combat camera ownership (`10c7255f`) |


| P0100 | 2026-10-02 | INSTALLED / PUSHED — FIRST RUNTIME OBSERVATION DEFERRED | Implement G.3 production World/Combat camera ownership (`31a2a7f`) |

| P0101 | 2026-10-02 | INSTALLED / PUSHED — DOCS-ONLY | Record Selective Hybrid E, percentage-bar direction, and full visual component inventory (`86660959`) |
| P0102 | 2026-10-02 | INSTALLED / PUSHED — RUNTIME UI CORRECTION | Organize developer diagnostics by roadmap phase tabs; remove camera checker global version pin (`20ad55ba`) |
| P0103 | 2026-10-03 | INSTALLED / PUSHED — DOCS/EVIDENCE ONLY | Record G.3 runtime + integration PASS; open G.4 City camera ownership review (`4adf400a`) |
| P0104 | 2026-10-03 | INSTALLED / PUSHED — DOCS/SOURCE EVIDENCE ONLY | Resolve G.4 City camera contract; authorize narrow City zoom implementation (`0b676083`) |
| P0105 | 2026-10-03 | INSTALLED / PUSHED — G.4 RUNTIME + INTEGRATION PASS | Extend production camera ownership with City/resting conditional target 5 (`69560080`) |
| P0106 | 2026-10-03 | INSTALLED / PUSHED — DOCS-ONLY | Make full player-facing quest interaction an intended Logres-owned domain; retain Blizzard fail-open fallback until capability-proven (`b2fce832`) |
| P0107 | 2026-10-03 | INSTALLED / PUSHED — DOCS/EVIDENCE ONLY | Record G.4 runtime + integration PASS; open G.5 Taxi camera ownership contract review (`ab83882f`) |
| P0108 | 2026-10-03 | INSTALLED / PUSHED — DOCS/SOURCE EVIDENCE ONLY | Resolve G.5 Taxi source/profile contract; gate production ownership on target-50 capability proof (`19efaad6`) |
| P0109 | 2026-10-03 | INSTALLED / PUSHED — CLEAN NEGATIVE CAPABILITY RESULT | Add Phase G Taxi target-50 read-only-CVar capability probe; target 50 unavailable at factor 1.2 / ceiling 18 (`affb1ace`) |
| P0110 | 2026-10-03 | INSTALLED / PUSHED — DOCS/EVIDENCE ONLY | Record P0109 clean negative; open G.5 camera-distance CVar ownership review (`51c6fbc`) |
| P0111 | 2026-10-03 | INSTALLED / PUSHED — DOCS-ONLY | Freeze health-tunnel visible-field contract; record four-role future navigation/minimap direction and deferred POI/tracking capability audit (`bd0a9da3`) |
| P0112 | 2026-10-03 | INSTALLED / PUSHED — READ-ONLY RUNTIME PASS | Camera Distance Info: current/default 1.2/1, ceilings 18/15, target-50 support false/false (`dea48e04`) |
| P0113 | 2026-10-03 | INSTALLED / PUSHED — DOCS-ONLY | Record D-038 compass visual focus/depth contract (`19c0d1ff`) |
| P0114 | 2026-10-03 | INSTALLED / PUSHED — DOCS/EVIDENCE ONLY | Record P0112 default negative; open above-default account-scoped ownership policy (`f89efd53`) |
| P0115 | 2026-10-03 | INSTALLED / PUSHED — DOCS / DESIGN ASSETS / STATIC CHECKER ONLY | Preserve twelve approved visual sheets; accept D-039; add visual implementation audit (`4ba63931`) |
| P0116 | 2026-10-03 | INSTALLED / PUSHED — CORE RUNTIME + VISUAL PASS; STATE COVERAGE DEFERRED | Establish production media/tokens and wire approved action-button state assets (`c64fcc97`, `0.0.46-dev`) |
| P0117 | 2026-10-03 | INSTALLED / PUSHED — RUNTIME PROOF PENDING | Correct DynamicCam target-50 parity semantics; add production Taxi zoom (`82bdb4f3`, `0.0.47-dev`) |
| P0118 | 2026-10-03 | INSTALLED / PUSHED — RUNTIME + VISUAL PASS | Polish action keybind tag contrast/modifier labels and increase buttons to 42 px (`6fad23f`, `0.0.48-dev`) |
| P0119 | 2026-10-03 | INSTALLED / PUSHED — RUNTIME RETEST PENDING | Replace constant-rate camera motion with frame-shaped MoveView driver (`c342bc17`, `0.0.49-dev`) |
| P0120 | 2026-10-04 | INSTALLED / PUSHED — CORE RUNTIME + VISUAL PASS; ORNAMENT DEFERRED | Add reusable normal/compact percentage-bar primitive (`6c5f8901`, `0.0.50-dev`) |
| P0121 | 2026-10-04 | INSTALLED / PUSHED — PLAYER CAST RUNTIME + VISUAL PASS; TARGET DEFERRED | Translate approved cast-state cue frame/glyph family (`fc928d99`, `0.0.51-dev`) |
| P0122 | 2026-10-04 | INSTALLED / PUSHED — RUNTIME + PREVIEW PATH PASS; COMPLETION VARIANT DEFERRED | Translate approved Context line/diamond visual primitive (`62353ecf`, `0.0.52-dev`) |
| P0123 | 2026-10-04 | INSTALLED / PUSHED — RUNTIME + VISUAL PASS | Assetize approved heading/manual-waypoint Compass treatment while preserving proven source scope (`1721eb4d`, `0.0.53-dev`) |
| P0124 | 2026-10-04 | INSTALLED / PUSHED — RUNTIME + VISUAL BASELINE ACCEPTED; FINAL POLISH DEFERRED | Replace procedural player-health rectangles with organic tunnel masks and deterministic D-036 preview matrix (`1e7e27e`, `0.0.54-dev`) |
| P0125 | 2026-10-04 | INSTALLED / PUSHED — DOCS-ONLY | Synchronize authoritative state through accepted P0124; Active Quest next (`72d2f040`) |
| P0126 | 2026-10-04 | INSTALLED / PUSHED — RUNTIME + VISUAL PASS | Active Quest one-focus presentation; count-free objective labels + bar-only progress + hover exact detail (`89b0c563`, `0.0.58-dev`) |
| P0127 | 2026-10-05 | INSTALLED / PUSHED — DOCS-ONLY | Record P0126 acceptance; open D-035 NPC quest-interaction capability audit (`ef56075d`) |
| P0128 | 2026-10-05 | INSTALLED / PUSHED — DOCS / SOURCE EVIDENCE ONLY | Resolve NPC quest-interaction source layer; P0129 read-only runtime probe next (`0ec74fe5`) |
| P0129 | 2026-10-05 | INSTALLED / PUSHED — READ-ONLY RUNTIME PASS FOR OBSERVED SCOPE | Read-only NPC quest interaction probe; offer/gossip/reward-choice reads PASS, progress/complete deferred, mutation `invoked=0` (`e50676b9`, `0.0.59-dev`) |
| P0130 | 2026-10-05 | INSTALLED / PUSHED — RUNTIME + VISUAL PASS | Bounded/paged quest-offer narrative; R1 restore correction accepted (`ab6473b2`, `0.0.61-dev`) |
| P0131 | 2026-10-05 | INSTALLED / PUSHED — ACCEPT + DECLINE RUNTIME CAPABILITY PASS | Decline proven on `0.0.62-dev`; Accept proven on corrected `0.0.63-dev` with matched event correlation (`68233e64`) |
| P0132 | 2026-10-05 | INSTALLED / PUSHED — RUNTIME + CONTROL PASS; VISUAL ORDER CORRECTION REQUIRED | Production quest-offer controls; mutation/fallback path passes, left/right order opposite Blizzard (`671f9836`, `0.0.64-dev`) |
| P0133 | 2026-10-05 | INSTALLED / PUSHED — RUNTIME + VISUAL PASS | Align offer controls to Blizzard fallback order: Accept left / Decline right (`f2feead6`, `0.0.65-dev`) |
| P0134 | 2026-10-05 | INSTALLED / PUSHED — DOCS-ONLY ACCEPTANCE CHECKPOINT | Record P0133 acceptance and open P0135 aura/status source + priority-policy audit (`93b43d4`) |
| P0135 | 2026-10-05 | INSTALLED / PUSHED — SOURCE + PRIORITY-POLICY LAYER RESOLVED | Pin Forever aura/secrecy source contract, accept D-041, open P0136 read-only runtime probe (`b69eb109`) |
| P0136 | 2026-10-05 | INSTALLED / PUSHED — RUNTIME PROBE PASS WITH ENVIRONMENTAL DEFERRALS | Player helpful ordinary payload/metadata proven; player harmful and populated target categories deferred (`ef769f6`, `0.0.66-dev`) |
| P0137 | 2026-10-05 | INSTALLED / PUSHED — RUNTIME + VISUAL PASS | Production player `HELPFUL|PLAYER` passive aura lane accepted at real UI scale (`2b578759`, `0.0.67-dev`) |
| P0138 | 2026-10-05 | INSTALLED / PUSHED — DOCS-ONLY ACCEPTANCE CHECKPOINT | Record P0137 acceptance; preserve aura deferrals; open P0139 world-attached target source + anchoring/fallback audit (`6392b2e4`) |
| P0139 | 2026-10-05 | INSTALLED / PUSHED — SOURCE + FALLBACK POLICY LAYER RESOLVED | Pin conditional nameplate anchor/reaction/triviality policy; accept D-042; open P0140 read-only runtime probe (`b0122136`) |
| P0140 | 2026-10-05 | INSTALLED / PUSHED — RUNTIME PASS WITH ENVIRONMENTAL ANCHOR/ATTACHMENT DEFERRAL | Safe no-nameplate fallback + ordinary friendly reaction proven; no accessible plate/attachment observed (`f7e2c31d`, `0.0.68-dev`) |
| P0141 | 2026-10-05 | INSTALLED / PUSHED — DOCS/EVIDENCE ONLY; INITIAL ARTIFACT FAILURE PRESERVED | Record P0140 runtime result; preserve world-anchor deferral; open P0142 navigation/minimap source audit (`44720c22`) |
| P0142 | 2026-10-05 | INSTALLED / PUSHED — DOCS / PRIMARY-SOURCE EVIDENCE ONLY | Resolve D-037 navigation/minimap source layer; accept D-043; open P0143 read-only runtime probe (`82682ece`) |
| P0143 | 2026-10-05 | INSTALLED / PUSHED — RUNTIME PASS WITH ENVIRONMENTAL DESTINATION/AREA-POI DEFERRALS; INITIAL ARTIFACT FAILURE PRESERVED | Current-map/player geometry, view radius, and 23/23 tracking selector metadata PASS (`b9b2f90b`, `0.0.69-dev`) |
| P0144 | 2026-10-05 | INSTALLED / PUSHED — DOCS / RUNTIME-EVIDENCE CHECKPOINT | Record P0143 result; open P0145 manual-waypoint comparable-distance / bounded-depth slice (`47534363`) |
| P0145 | 2026-10-05 | INSTALLED / PUSHED — DISTANCE + CLEAR-STATE PASS; DEPTH VARIATION LATER REOPENED | Same-map manual-waypoint distance and clear-state PASS; all accepted samples hit only old near endpoint; cross-band visual depth superseded by P0147 (`60244841`, `0.0.70-dev`) |
| P0146 | 2026-10-05 | INSTALLED / PUSHED — DOCS / RUNTIME-EVIDENCE CHECKPOINT; DEPTH ACCEPTANCE PARTIALLY SUPERSEDED | Record raw P0145 runtime result; depth acceptance later corrected by P0147 (`9606379c`) |
| P0147 | 2026-10-05 | INSTALLED / PUSHED — RUNTIME/MECHANICAL PASS; VISUAL FAIL | Live minimap-radius depth bands work across real samples, but `1.05 -> 0.90` scale is barely perceptible (`c274a9d1`, `0.0.71-dev`) |
| P0148 | 2026-10-05 | INSTALLED / PUSHED — RUNTIME + VISUAL PASS; LATER POLISH DEFERRED | Stronger `1.20 / 1.05 / 0.85 / 0.70` depth amplitude accepted (`6f381a77`, `0.0.72-dev`) |
| P0149 | 2026-10-05 | INSTALLED / PUSHED — SOURCE/CAPABILITY LAYER RESOLVED | Resolve class/pet/special-control source/fallback policy; accept D-044 (`dbe468f7`) |
| P0150 | 2026-10-05 | INSTALLED / PUSHED — R3 RUNTIME PASS WITH ENVIRONMENTAL DEFERRALS | `46e06295`, `0.0.73-dev`: 22/22 events/APIs, pet 10/7 populated, one safe secret skip, zero failures, Run All PASS; initial runtime fail plus R1/R2 pre-write artifact refusals preserved |
| P0151 | 2026-10-05 | INSTALLED / PUSHED — DOCS / RUNTIME-EVIDENCE CHECKPOINT | Record P0150 R3 PASS, 70235 source continuity, and open P0152 secure pet-action execution probe (`b62397b1`) |
| P0152 | 2026-10-06 | INSTALLED / PUSHED — R12 RUNTIME + CONTROL + STATE-PRESENTATION PASS; FINAL VISUAL POLISH DEFERRED | `00aef4a9`, `0.0.74-dev`: default-on pet controls; 10 bindings / 7 readable; 2 active + 1 autocast indicators; user-confirmed button execution; stock PetActionBar retained |
| P0153 | 2026-10-06 | INSTALLED / PUSHED — DOCS / EVIDENCE CHECKPOINT | Record P0152 acceptance and preserve initial world-entry camera timeout (`7ad9be7e`) |
| P0154 | 2026-10-06 | INSTALLED / PUSHED — DIAGNOSTIC PASS; DIRECTION-SWITCH DEFECT IDENTIFIED | `40dec187`, `0.0.75-dev`: timeout preserved; 145 samples, range 0->50, 142 inward + 1 outward command |
| P0155 | 2026-10-06 | INSTALLED / PUSHED — RUNTIME FAIL; REVERSAL PATH NOT EXERCISED | `e9be312d`, `0.0.76-dev`: camera remained at 50; first OnUpdate after ~23.523s; 1 sample, 0 commands, 0 switches |
| P0156 | 2026-10-06 | INSTALLED / PUSHED — OBSERVED NORMAL WORLD-ENTRY RUNTIME PASS | `e1be731b`, `0.0.77-dev`: world ~5.0795 -> target 5, targetReached=true, failures=0; Run All clean |
| P0157 | 2026-10-06 | INSTALLED / PUSHED — DOCS / EVIDENCE + MEMORY-SCHEMA CHECKER HARDENING; TWO DELIVERY FAILURES PRESERVED | `328f1543`: record P0156 observed pass; count actual CURRENT heading lines; temporary-checkout preflight; return G.5 to normal-Taxi landing retest |
| P0158 | 2026-10-06 | INSTALLED / PUSHED — DOCS / ROADMAP SEQUENCING CHECKPOINT | `27670624`: Camera -> Phase H safe suppression/coexistence -> authored positions -> final polish |
| P0159 | 2026-10-06 | INSTALLED / PUSHED — PROFILE/BASE + TAXI ENTRY PASS; DESTINATION ZOOM FAIL | `8ddcf098`, `0.0.78-dev`: Taxi ~49.756/50 PASS; landing City -> 0 with 80 switches; initial pre-write delivery failure preserved |
| P0160 | 2026-10-07 | INSTALLED / PUSHED — RUNTIME PASS; G.5 TAXI ZOOM CONVERGENCE CLOSED FOR OBSERVED SCOPE | `ae75989b`, `0.0.79-dev`: Taxi ~4.01->50 PASS; landing 50->~4.98 PASS; 0 switches; source rebase exercised both ways; delivery failures preserved |
| P0161 | 2026-10-07 | PREPARED — CAPTURED PROFILE ROTATION + CAMERA-SETTING PARITY | Candidate `0.0.80-dev`: five source-backed rotations + rotate-back; dynamic-pitch/focus; shoulder curves; City max factor 1; exact CVar restoration |
| P0187 R0/R1/R2 | 2026-10-09/10 | R0 RUNTIME FAILED ON/OFF/ON; R1 DELIVERY FAILED; R2 CORRECTIVE CANDIDATE, WoW PENDING | First ON/OFF succeeded, repeat ON failed stale `state-logresmode` / Main gate; R1 resets addon-owned secure state out of combat, `0.0.100-dev`; preserve failure and retest |
| P0188 | 2026-10-10 | DOCS ACCEPTANCE — P0187 R2 MANUAL NORMAL-MODE RUNTIME PASS | P0187 R2 verified `41c7d97`, `0.0.100-dev`; repeat ON/OFF succeeds, Run All Main 7/6 no errors; special/default H.1 still gated; P0188 R0 whitespace prewrite FAIL, R1 repaired; preserve P0187 R0/R1 failure |
| P0189 | 2026-10-11 | INSTALLED / PUSHED — OBSERVED AUTOMATIC NORMAL MAIN RUNTIME PASS | `bd0c36a`, `0.0.101-dev`, loadCount 239: automatic CANDIDATE, OFF STOCK/ON CANDIDATE; Run All Main 7/6 error=nil, Primary 12/12; special/combat modes deferred |
| P0190 | 2026-10-11 | PREPARED — DOCS ACCEPTANCE; H.2 OPEN | Accept bounded P0189 normal startup, preserve special deferrals/history; next P0191 realistic whole-screen layout spacing/collision audit |
| P0191 | 2026-10-11 | INSTALLED / PUSHED — APPROVED V4 DESIGN, NO RUNTIME GEOMETRY | Save exact v4 13-rectangle percent map, D-045, layout contract + memory; Main Y=60.4 matches Secondary; runtime translation P0192 pending user push |

| P0192 | 2026-10-11 | INSTALLED / PUSHED — R1 READ-ONLY GEOMETRY MEASUREMENT PASS; R0 DELIVERY FAIL RETAINED | `3777620` / `0.0.102-dev`, loadCount 242; Phase H Layout Check 16/23/0 PASS, H2 13/13 actual geometry measured, Run All complete; no anchor mutation or collision proof |
| P0193 | 2026-10-11 | INSTALLED / PUSHED — R2 EVIDENCE ACCEPTED; R0/R1 DELIVERY FAILS RETAINED | `213c526`: P0192 13/13 runtime measurement durable; no geometry moved; R0 version policy/R1 EOF fail kept |
| P0194 R0/R1/R2/R3 | 2026-10-11 | R0 VISUAL FAIL / SUPERSEDED; R1 CHECKER DELIVERY FAIL / R2 SLASH-ONLY VIEW REJECTED / R3 PANEL MAP CANDIDATE | User screenshot rejected isolated player-only placement; R1 shadow checker expected wrong viewport variable names (no tracked writes); R3 integrates all 13 approved+actual regions in Phase H panel without removing any existing actions; fullscreen overlay remains mouse-transparent; R0 visual/R1 prewrite failures retained |

This index is initially maintained manually. If patch volume grows, replace manual transcription with a generated index and record that decision.
| P0195 | 2026-10-11 | PREPARED — ONE-PASS H2 V4 GEOMETRY / RUNTIME PROOF OPEN | `f7a67bc` panel-map PASS; viewport anchor translation and action/aura reflow; secure/native fallback retained; WoW screenshot / interaction checks pending |
| P0196 R0/R1 | 2026-10-11 | R0 DOCS-ONLY REJECTED/UNPUSHED; R1 NATIVE GATE CANDIDATE | `9097f43` v4 user visual accepted; suppress stock pet/auras only with Logres secure/native replacement; native restore buttons; no Damage Meter changes; runtime OPEN |
| P0196 R2 | 2026-10-11 | PREWRITE FAIL — check_memory_health.py missing handoff CURRENT.md / NOT PUSHED | Intended: Restore P0195 authored Logres player buffs and target lanes, remove 18px native takeover; target contextual fold deferred, pet candidate retained, user acceptance OPEN |
| P0196 R3 | 2026-10-11 | CORRECTIVE CANDIDATE — R2 checker-memory prewrite FAIL / NOT PUSHED | Preserve R1 runtime failures and R2 prewrite failure, fix handoff authority pointer, restore P0195 authored buff art; runtime acceptance OPEN |
| P0196 R4 | 2026-10-11 | INSTALLED / PUSHED c89692b — TARGET AURA VISUAL PASS; PET RESHOW OPEN | R3 player/target buffs visually restored but Blizzard contextual target aura persisted; replace failed OnShow approach with target native ConfigureAuraContainer 0/0 and opaque restore; tests OPEN |
| P0197 | 2026-10-11 | INSTALLED / PUSHED `0a20eef` — ORDINARY RE-FOLD OBSERVED; COMBAT RECOVERY UNTESTED | `0.0.108-dev` loadCount 253 four OnShow/four immediate refolds, zero combat deferrals/recoveries, user no duplicate; original intermittent issue OPEN. |
| P0198 | 2026-10-11 | PUSHED `ed6ca7b` — DOCS-ONLY OBSERVATION RECORDED | P0197 ordinary refolds observed; combat recovery not exercised and original intermittent pet-bar recurrence remains open. |
| P0199 R0/R1 | 2026-10-11 | R0 PREWRITE FAIL / R1 PUSHED `7064ea88` — DOCS-ONLY FIDELITY AUDIT | R0 truncated expected PATCH_INDEX blob SHA (39 instead of 40 hex chars), no tracked writes; R1 corrects SHA and guards pinned hashes. Audit all 12 approved sheets; no runtime edits. |
| P0200 R0/R1 | 2026-10-11 | R0 SHADOW PREWRITE FAIL / R1 PUSHED `9776cf9` — NORMAL DIAGNOSTIC PASS, VISUAL REVIEW OPEN | `0.0.109-dev` loadCount 256 Run All complete, Layout 19/29/0, Status Aura Preview ON/OFF, Native Access PASS, UI Ownership 17/18/0; no screenshot/multi-harmful visual proof; R0 obsolete 18px checker prewrite FAIL retained |
| P0201 R0/R1 | 2026-10-11 | R0 PREWRITE FAIL / R1 PUSHED `826ff576` — DOCS-ONLY P0200 BOUNDED RUNTIME RECORD | `9776cf9` pushed; accept actual diagnostic checks only, preserve H.3 visual and harmful-population deferrals; R0 truncated 39-digit ROADMAP blob pin rejected before writes; R1 fixed; no code/art/coordinate change or redeploy |
| P0202 | 2026-10-11 | PUSHED `3aa21829` — DOCS-ONLY H.3 SCREENSHOT VISUAL REVIEW | P0201 R1 `826ff57` baseline; 1907x1192 ordinary visual evidence: quest/dock separated, player-buff art intact, no obvious clipping/duplicate pet bar; faint compass labels and visually heavy vacant action slots are bounded polish candidates. Harmful native two-column fit and interaction still DEFERRED; no runtime change. |
| P0203 | 2026-10-11 | PUSHED `5c28c2df` — DOCS-ONLY COMBAT PET BAR REPRODUCTION + DIALOGUE OBSERVATION | P0202 `3aa21829` baseline. User combat screenshot and report confirm smaller Blizzard PetActionBar row reappears in combat over Logres controls: P0197 OPEN / REPRODUCED IN COMBAT. Existing native OnShow hook defers Hide in combat; exact event/counters unknown. NPC green label obscures dialogue text, ownership unknown; target effect icons visible but native two-column provenance untested. Request Phase H Native Access Check during visible overlap and post-combat; no runtime change/deploy. |
| P0204 | 2026-10-11 | PUSHED `566bb8b5` — DOCS-ONLY P0197 COMBAT RECOVERY EVIDENCE | P0203 `5c28c2df` baseline; loadCount 260 nativeuicheck DEFERRED with onShow=2/combatDeferred=1/immediate=1/recovered=0/awaiting=true, later Run All recovered=1/awaiting=false. Recovery PASS bounded; combat duplicate FAIL/OPEN, secure combat-safe source audit next; no runtime changes. |
| P0205 | 2026-10-11 | PUSHED `79a8e230` — DOCS-ONLY EXACT FOREVER PET COMBAT SOURCE AUDIT | P0204 `566bb8b5` baseline, exact upstream Forever `943764493e6b` build 70338: native PetActionBar OnEvent Show, Edit Mode protected root, secure visibility driver available; unsafe combat Hide rejected, hidden-parent or visibility handoff requires default-OFF runtime proof and fallback. No Lua/art/version change. |
| P0206 R0–R6 | 2026-10-11 | R0 PREWRITE FAIL / R1 REJECTED / R2 RUNTIME FAIL / R3 CHECKER PREWRITE FAIL / R4 PAYLOAD PREWRITE FAIL / R5 RUNTIME RESTORE FAIL / R6 RUNTIME FAIL / INTERMITTENT PET RESTORE | Last pushed P0205 `79a8e230`. R5 loadCount 262 trial quarantined/armed=false but older NativeSurfaceReplacement still petActions:folded; user reports no Blizzard pet bar after Immersion OFF. R6 returns false for petActions native readiness to stop folding stock bar; source-only candidate `0.0.112-dev`, complete static and WoW confirmation still needed. Preserves six-row Phase H and all failures. Original P0197 duplicate OPEN. |
| P0207 | 2026-10-13 | PUSHED `f080661b` — DOCS-ONLY PET UI FULL LIFECYCLE AUDIT | P0205 pushed baseline, P0206 R6 local uncommitted runtime failure; exact 70338 PetFrame and PetActionBar / Edit Mode source, user loadCount 265, intermittent native restoration and all P0206 R0–R6 negatives preserved. Next fail-open PetFrame+PetActionBar and visual interaction proof. No runtime edits. |
| P0208 | 2026-10-13 | R0 PREWRITE FAIL (WRONG HEAD PATCH_INDEX BLOB PIN) / R1 PREWRITE FAIL (INCORRECT QUARANTINE SOURCE CHECK) / R2 PUSHED `f6b9a3a` — STOCK PET FALLBACK VISUALLY RETURNED; IMMERSION ON DUPLICATE OPEN | Based on pushed P0207 `f080661b` and local uncommitted R6; 0.0.113-dev disables both stock pet surface folds, retains 18 Phase H controls and separate dock PET STOCK label, records native source policy but physical visibility UNVERIFIED. R6 intermittent pet restore and P0197 combat duplicate remain OPEN; no native protected mutation added. |
| P0209 | 2026-10-13 | R0 PREWRITE FAIL (INVALID MEMORY SCHEMA) / R1 PREWRITE FAIL (61/60 LUA UPVALUES) / R2 RUNTIME FAIL (COMBAT SWAP REJECTED) / R3 RUNTIME FAIL (EDIT MODE GATE) / R4 RUNTIME FAIL (EDITMODE INITIAL NIL) / R5 RUNTIME VISUAL FAIL / R6 STAGING PASS / R7 MECHANICS PASS BUT WRONG DIRECTION / R8 PREPARED CORRECT DIRECTION | Parent pushed P0208 `f6b9a3a`; native bar `[combat] show; hide`, Logres pet cluster `[combat] hide; show`; no direct Hide, no hidden ancestor, preserved native PetFrame. Reuse 3 of 18 Phase H trial buttons; no auto-arm or protected mutation in combat. Native release, Edit Mode, clicks and combat remain runtime UNVERIFIED. All prior failures preserved. |
| P0210 | 2026-10-14 | LOCAL / DOCS+GITIGNORE ONLY — R8 VISIBILITY OBSERVED, OTHER RUNTIME UNVERIFIED | Ignore temporary appliers/payload/Zone.Identifier files without deleting any source; preserve all P0209 implementation, evidence and manifest files; R8 stock already absent after immersion-on reload and after OFF/ON; combat and full interaction unverified. |
| P0211 | 2026-10-14 | PREPARED / RUNTIME UNTESTED — RELOAD PET VISIBILITY FAIL OBSERVED | Correct P0210 false reload-PASS; R8 off/on, combat, Edit Mode presentation preserved. Add readiness-edge handoff + startup reason diagnostics, without native protected-state inspection or polling. See P0211 evidence. |
| P0212 | 2026-10-15 | PREPARED DOCS-ONLY — P0211 VISUAL ACCEPTANCE | Accepted P0211 tested reload/Immersion/combat pet visibility; recorded first-world readiness evidence and panel-first/Bartender4-Dominos source-first process; no runtime mutation. Upstream P0211 push still unverified at preparation. |
| P0213 | 2026-10-15 | PREPARED / H.3 RUNTIME UNTESTED | Compass label contrast/shadow polish; preserves geometry and pet-state ownership |
| P0214 | 2026-10-15 | PREPARED ASSET CANDIDATE — WoW UNVERIFIED | Derived five shared 64px action state assets from approved sheet 03, no hitbox/layout/pet changes; P0213 pushed `18dee5f`, source-first visual fidelity required; panel validation pending. |
| P0215 | 2026-10-16 | R1 REPAIRED CANDIDATE — R0 PREWRITE FAIL, WoW UNVERIFIED | Approved sheet 02 neutral shared percentage bar fill/diamond and sheet 10 one-focus parchment/divider/glyph derivatives; P0214 pushed and visually accepted in observed scope; 5 existing TGA assets, no gameplay/geometry/pet changes. |
| P0216 | 2026-10-16 | PREPARED VISUAL CANDIDATE — WoW UNVERIFIED | User-directed removal of cluster-wide backplate; separate 268px player resource style without target/quest bar growth; clear ready/complete Active Quest rail/seal/title, secure/stock policy unchanged. |
| P0217 | 2026-10-16 | PREPARED VISUAL CANDIDATE — WoW UNVERIFIED | Sheet-03-derived bronze dock and native fallback skins; sparse target/pet/ally identity accents; no native interaction, bar, secure source or v4 geometry changes. |
| P0218 | 2026-10-16 | PREPARED VISUAL CANDIDATE — WoW UNVERIFIED | Approved sheet-04 StatusAuras: lower-right stack backing plate and urgent-only thin accent; existing assets reused; no aura membership/secret/stock controls change. |
| P0219 | 2026-10-16 | PREPARED COMPASS VISUAL/CAPABILITY GATE — WoW UNVERIFIED | Add approved sheet-12 quest/POI/tracking glyphs + developer-only vertical-lane art preview; no unproven production positions, stock minimap unchanged. |
| P0220 | 2026-10-16 | PREPARED NAVIGATION SOURCE PROBE — WoW UNVERIFIED | Classify nearby available unaccepted quests as local POIs; optional bounded quest-line API and live compass local-POI candidate; no invented location, unsupported quest offers, or minimap suppression. |
| P0221 | 2026-10-16 | PREPARED SOURCE-EMPTY CORRECTION — WoW UNVERIFIED | P0220 loadCount 291 returned 0 availableQuestLines/AreaPOIs and user saw no live markers; one guarded map-keyed quest-line request, no polling, explicit negative-evidence and fallback. |
| P0222 | 2026-10-16 | PREPARED MULTI-SOURCE NAVIGATION CANDIDATE — WoW UNVERIFIED | P0221 locally showed no non-waypoint markers after quest-line request; add GetQuestsOnMap and vignette position providers, consume AreaPOIs and quest line fallback with exact waypoint bearings; no native pin inspection, timers or minimap suppression. |
| P0223 | 2026-10-16 | PREPARED RUNTIME CANDIDATE — WoW UNVERIFIED | First user-verified accepted quest bearings and quest name from P0222; fix excess major quests by rendering only supertracked focused ID and add waypoint-derived distance scale; POI/tracking source coverage remains OPEN. |
| P0224 | 2026-10-16 | INSTALLED / PUSHED (`d4a39d1`) | QuestieDB source feasibility audit; no runtime dependency. |
| P0225 | 2026-10-16 | INSTALLED / PUSHED WITH P0226 (`45bbd0e`); LIVE POIs NOT PROVEN | Native force/task/hub feeds returned ordinary-empty in live test; no visible POI markers. |
| P0226 | 2026-10-16 | INSTALLED / PUSHED (`45bbd0e`); QUESTIEDB DEFERRED | Optional read-only database source compatibility probe; 0.0.134-dev reports provider not installed and no gossip positive proof; no markers expected. |
| P0227 | 2026-10-16 | INSTALLED / PUSHED (`7c6850b`); DOCS-ONLY | Document exact QuestieDB Forever installation, optional-dependency status, hidden-quest coverage limitations and CurseForge/license/public packaging gates. |
| P0228 | 2026-10-17 | INSTALLED / PUSHED WITH P0230 (92de16d); PROVIDER RUNTIME PASS | QuestieDB optional load ordering, standalone provider state, and Baked X-Flavor verification; no new compass markers. |
| P0229 | 2026-10-17 | INSTALLED / PUSHED (d010f64); DOCS-ONLY | Record QuestieDB installed-state misdiagnosis, stale/no-op probe, missing Phase E panel handoff, P0228 R0 failed pre-write hygiene, and panel-first instruction rule. |
| P0230 | 2026-10-17 | INSTALLED / PUSHED (92de16d); INITIAL MAP FAIL, LATER SOURCE PASS AFTER PANEL RETRY | Dynamic QuestieDB canonical-map 50-yard possible-quest-giver source; abandon Loch Modan-only proposal, native-first fail-open, no live blip claim. |
| P0231 | 2026-10-17 | INSTALLED / PUSHED (968675a); LIVE SOURCE / RENDER STATE PASS AFTER PANEL RETRY | P0230 failure recorded; bounded canonical map ancestry and provider-count diagnostics; no invented AreaIDs or hidden minimap fallback. |
| P0232 | 2026-10-17 | INSTALLED / PUSHED (ca639c9); DOCS-ONLY | Verify P0231 0.0.137-dev nearby candidate scan + 2 glyphs; automatic startup remains OPEN |
| P0233 | 2026-10-17 | INSTALLED / PUSHED (27e9e36); DOCS-ONLY / UNASSISTED STARTUP PASS | Record load 307 provider ready before manual retry, two addon-owned glyphs and one user-observed physical quest-giver route; preserve remaining coverage limits. |
| P0234 | 2026-10-17 | PREPARED / DOCS-ONLY / UPSTREAM API AUDIT | Native-first glyph priority, QuestieDB v4 NPC service role masks and bounded possible service implementation plan; no runtime changes. |
| P0235 | 2026-10-17 | PREPARED / RUNTIME UNVERIFIED | Fix quest-only gate for flight master, innkeeper, repair; separate v4 service glyphs, one marker per dual-role NPC; preserve quest v1 and hidden minimap. |
| P0236 | 2026-10-17 | INSTALLED / RUNTIME PASS | Verified pushed `e6179b8`; load 311 nearby services and proximity scaling passed; historical quest relevance and final styling OPEN (see P0237 evidence). |
| P0275 | 2026-10-19 | PUSHED (`75e8024`), VISUAL FAIL | 640x540 quest-art wrapper produced a disjoint empty surround; see P0276 evidence. |
| P0276 | 2026-10-19 | PREPARED / WSL & WoW UNVERIFIED | Disable failed overlay; reuse H native frame audit for secret-safe bounded trainer inventory; preserve stock UI and restoration. |
| P0276 R1 | 2026-10-20 | PREPARED / WoW UNVERIFIED | Correct diagnostic-only R0; H ON/OFF native trainer skin trial, P same-painter preview, H pagination, native audit, guarded reversible root decoration alpha and no transactions. |
| P0276 R2 | 2026-10-20 | PREPARED / WoW UNVERIFIED | R1 refusal on dirty P0275 worktree: support exact prior R0 candidate only, preserve unrelated files; same R1 opt-in trainer skin/panel tests; full WSL and WoW gates pending. |
| P0276 R3 | 2026-10-20 | PREPARED / WSL & WoW UNVERIFIED | R2 prewrite failed checker 109/144 on contradictory stale secret-order assertion; fixed source/checker parity and aggregate failure reports. R1/R2 assistant failures preserved. |
| P0276 R4 | 2026-10-20 | PREPARED / WSL & WoW UNVERIFIED | R3 PREWRITE 1/144 checker failure: CURRENT_HANDOFF.md lacked CURRENT.md; repair generated reference + preflight, no runtime changes, preserve failures. |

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

## P0495 — Secure native player-buff combat fallback

`docs/memory/evidence/P0495_PLAYER_BUFF_COMBAT_FALLBACK.md` — P0494
main `fd0e467` verified; L-054 session179 #18521 combat 40 secret,
#18524 OOC seven ordinary; prearmed addon-owned secure native BUFFS
combat fallback candidate, client UNVERIFIED. No stock/aura secret reads.

## P0496 — Native player helpful combat continuity + cast cue world handoff

`docs/memory/evidence/P0496_NATIVE_BUFF_AND_WORLD_CAST.md` — verified P0495
`768bb54`, session180 #18605 combat P0495 FAIL, #18610/#18614
OOC recovery PASS; precreated native HELPFUL renderer, stock-first gate,
selected-world cast cue and guarded native cast strip; CLIENT UNVERIFIED.

## P0497 — Restore HELPFUL first-row placement and clear enemy cast icon

Verified P0496 `df6bae8`; 0.0.363-dev. Existing aura native engine
and combat-source continuity retained; mirror anchored to old passiveStatus
first-row midpoint rather than center of ten-row maximum container.
World cast cue moves above selected nameplate (10px gap). Historical
contract check revised with stronger anchor assertion, new P0497 geometry
contract and actual-source fixture, evidence/ledger/handoff synchronized.
Runtime placement and taint UNVERIFIED until client. No Git write by assistant.

## P0501 — Guarded quest stage subtree rebase (2026-11-20)

P0500 main `e3eb5a7` verified. L-002 two Quest83 bridge fallback traces despite subsequent completion-owned. Preserve original root alpha and prior input tokens; validate new children nonprotected, merge bounded restoration tokens, and disable newly introduced input only while a verified completion is immediately taking ownership. Full stock restore on partial failure and before native claim. Lua contract and client validation required; L-002 OPEN. See `docs/memory/evidence/P0501_QUEST_STAGE_DYNAMIC_CHILD_REBASE.md`.

## P0504 — Validated quest-link transition and native no-offer compass gate (2026-11-21)

P0503 R1 verified pushed baseline `325f4dc`; P0503 R2 old-baseline
draft **not released**. P0504 0.0.370-dev: extend guarded gossip lease to
quest links and record exact-NPC observed native zero-offer to gate only
DB-inferred quest markers. Full native transaction fallback and P0502 camera
unchanged. L-001/L-002/L-030 client UNVERIFIED.
`docs/memory/evidence/P0504_QUEST_HANDOFF_AND_FALSE_QUEST_GIVER.md`.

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
