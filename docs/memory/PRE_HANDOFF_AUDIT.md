## P0604 — Native waypoint readback correction (2026-12-07)

P0603 `3aecfd2a` verified, Forever71309 session396 #48300/02/04: relocation FAIL, 12/13/14 attempts, input ready/active, `waypoint-source-unverified`; existing waypoint visible. L-088 OPEN. Separate constructed-point check from native map-coordinate accessor; preserve prior waypoint on prewrite refusal, one setter, no clear-before-set/retry, unchanged projection/input/art. Client UNVERIFIED. Next P0605 proximity focus/Quest medallion (P0604 design in P0603 evidence renumbered; feature not implemented). L-025 deferred; L-086 visual scoped PASS/motion OPEN. Evidence: docs/memory/evidence/P0604_WAYPOINT_READBACK.md.

Author gate: exact reconstructed P0603 tree `f36dfd621af4af5263898682ba223b383847816d`. Historical P0603 single native mutation, fresh gesture, combat/rule/capability, no native scripts/polling, projection, and fail-open contracts retained. P0573/P0601 chart detail and compass mapped waypoint reader contracts retained. Actual-source fixture distinguishes constructed token from native readback and passes relocation, clear, cross-map, inaccessible direct member, restricted/missing/malformed mapped positions, setter refusal and mismatched readback. New fixture on original P0603 fails at first native readback assertion; it detects the source defect rather than relying on a setter mock alone. Full exact-candidate suite (444 checkers), runtime-version policy, 99 Lua syntax, diff hygiene and deterministic ZIP/rollback gate required before code handoff. Client UNVERIFIED.

## P0603 — Explicit chart waypoint placement (2026-12-07)

P0602 `2141e9a7` verified; user reports artwork looks great, scoped visual PASS, movement retest not separately reported (L-086 remains OPEN/PARTIAL). Ctrl-held visible owned terrain plane with left place/replace and right clear; no native script change, guarded inverse projection, fresh same-context click, native capability/rule, OOC and readback. No independent waypoint or quest-focus mutation. Existing direct native click lease unavailable in earlier capture; modifier plane independent of that lease. Client UNVERIFIED. Next P0604 proximity focus/Quest medallion design approved in chat; see P0603 evidence. L-025 DEFERRED. Evidence: docs/memory/evidence/P0603_CHART_WAYPOINT_INPUT.md.

Author gate: exact reconstructed P0602 tree `f0cddb3fdb788124cdf6e63be758946186d39738`. Inspect historical P0533 native script ownership, P0535/36 rejected renderer hash, P0542/44 projection and owner, P0570/72 clean input and P0589/P0595 prepared visibility. New modifier-only owned plane, no direct native script dependency or changed historical art/geometry. Actual-source projection/input fixture and existing full suite, real Lua syntax, diff, canonical ZIP/readback, wrong-baseline/tamper refusal and rollback required before delivery. Client UNVERIFIED. Initial full candidate 442/444: P0546/P0548 color-call guards rejected the independent input-mode border. Preserve every density/connector/detail guard, explicitly scope the single border color call to the owned P0603 mode; rerun the exact candidate. No tracked writes.

## P0602 — Shared engraved waypoint and stable edge cue (2026-12-07)

P0601 `3de7062` verified; Forever71309 session393 #48047/48049: waypoint art/edge true, 15 X hover shows, user reports X hover works scoped, waypoint too small/low contrast and glitches on move. L-086 OPEN, L-087 RESOLVED-SCOPE. Shared gold/dark engraved diamond-and-stem texture for chart and compass, 18x28 chart glyph with 20x28 reservation, 14x22 compass base and retained depth/edge scaling. Off-chart cue follows true clamped bearing without discrete offsets; quest/corpse pins remain above it, later details reserve it. Diagnostic edge conflict; actual jitter cause/client result UNVERIFIED. L-025 DEFERRED. Evidence: docs/memory/evidence/P0602_SHARED_WAYPOINT.md.

Author gate: exact reconstructed P0601 tree; historical P0123/P0148 compass art and depth, P0577/P0579 chart service art/collision, P0581/P0589 hover/lease and P0601 waypoint/X contracts inspected. Preserve old asset digest and corpse fallback; pin new asset digest. Canonical byte-payload builder uses existing applier template and staged ZIP verifier, including binary texture; full exact candidate and rollback gates required. Client UNVERIFIED.

## P0601 — Chart waypoint art and objective X hover (2026-12-07)

P0600 `606856e1` verified, user reports chart looks great (scoped approval; screenshot journal folded, no new diagnostic export). P0601 reuses compass manual waypoint texture on existing guarded chart detail rows, W fallback, same projection/edge placement. Carry all admitted quest IDs through X overlap, ordinary title/open-objective text, bounded owned motion-only glyph hover; original pins, source admission, density and native input ownership preserved. L-086/087 OPEN, client UNVERIFIED; L-025 DEFERRED. Evidence: docs/memory/evidence/P0601_CHART_WAYPOINT_HOVER.md.

Author gate: exact reconstructed P0600 tree, historical P0559/P0571 source/geometry and P0573/P0581/P0589 art/input/lifecycle contracts inspected; motion-only setup fail-open and existing source guards retained. Actual-source fixture extensions and new P0601 checker; full exact-candidate regression, Lua parse, diff hygiene and canonical ZIP/rollback required. Client UNVERIFIED.

## P0600 — Craft Journal locality and zone (2026-12-06)

P0599 `8859a107` verified; user reports artwork looks really good (scoped visual PASS, no new export). P0600 retains the existing verified QuestieDB area-to-client-map name and appends it to distinct enUS locality hints for trainer/book/quest routes. No duplicates, stale moved-vendor locality, invented zone, or instance policy change. No geometry, artwork, progression or lifecycle change. Client UNVERIFIED; L-025 DEFERRED. Evidence: docs/memory/evidence/P0600_CRAFT_JOURNAL_ZONE.md.

Author gate: exact reconstructed remote tree, P0597 catalog/resolver and P0598/P0599 behavior and artwork contracts inspected. Narrow location formatting only, preserve original source/instance/faction and chart guards. Expanded exact-source regression; full historical suite, Lua parse, diff hygiene, canonical ZIP/readback and rollback required. Client UNVERIFIED.

## P0599 — Shared profession medallion art (2026-12-06)

P0598 `a3a142e` verified; user approves Cooking correction, L-085 RESOLVED-SCOPE (reported, no new export). User requests same glyph as minimap profession marker. P0599 reuses Theme.minimapServiceArt.coords.Pt in existing ring, 30x24 native atlas aspect, Pt fallback. No route/geometry/lifecycle change; artwork client UNVERIFIED. L-025 DEFERRED. Evidence: docs/memory/evidence/P0599_PROFESSION_MEDALLION_ART.md.

Author gate: verified exact reconstructed P0598 tree; inspected P0577/P0578 art and atlas contracts, P0538 chart lifecycle, P0597 journal/source fixture and additive inventory requirements. Reuse existing policy with optional fallback; all old assertions retained. Exact candidate full suite, Lua syntax, diff hygiene, canonical ZIP/readback, baseline/tamper refusal and rollback required. Client UNVERIFIED. Initial prepared memory exceeded the handoff byte budget (8008); compacted shorthand before packaging. No tracked writes. First full candidate 431/442: eleven historical active-checkpoint and bold-heading contracts rejected formatting compression. Restored exact baseline heading formats; only compact next-action and handoff tokens changed. All historical contracts remain mandatory; no runtime failures or tracked writes.

## P0598 — Craft Journal book guidance (2026-12-06)

P0597 `2e018272` verified; Sentinel Hill screenshot user visual PASS scoped, Cooking 146/150 book-ownership fallback FAIL (L-085 OPEN). P0598 known positive Study, known zero Purchase, unknown Obtain from independently verified vendor; retain route uncertainty for missing/mismatched provider/item/vendor. No chart, catalog, reader or lifecycle change. Client UNVERIFIED; L-025 DEFERRED. Evidence: docs/memory/evidence/P0598_CRAFT_BOOK_GUIDANCE.md.

Author gate: exact reconstructed remote tree; inspected P0597 catalog, source and historical fixture contracts before modification. The obsolete P0597 unknown-ownership veto test is replaced only for the approved semantics, with expanded all-book/faction/error and independent source-failure cases. No old guard or lifecycle assertion removed. Exact full suite, syntax, diff hygiene, deterministic ZIP/readback, wrong-baseline/tamper refusal and rollback simulation required before handoff. Client UNVERIFIED.

## P0597 — Craft Journal implementation (2026-12-06)

P0596 `2111758` verified, exact exported tree `048153514ed010acaa812a991e02db4bffbb556e`. Forever session385 #46408 0.0.452-dev is pre-implementation evidence only. P0597 implements catalog-backed 12-profession journal, shared guarded native identity/rank/cap/modifier, composed Forever trainer/book/quest relationships, three evenly spaced medallions, hover and attached next-action sheet, event-only refresh/close. Unknown/restricted/mismatched sources stay uncertain. No native map/stock/transaction changes; L-025 remains OPEN/PARTIAL DEFERRED. Client UNVERIFIED. Evidence: docs/memory/evidence/P0597_CRAFT_JOURNAL.md.

Author gate: exact baseline Git tree and outer/inner archive SHA verified. Reviewed P0312/13, P0517, P0535/38/39, P0589, P0591/93/94/95 and related source and fixture contracts; no changes to native lifecycle, geometry, stock routing or transaction ownership. Actual-source P0597 fixture covers 72 faction transitions, skill and character gates, terminal mastery, source mismatch/restriction, modifier corroboration, tooltip, event refresh, and close. First suite 390/442 rejected on 97-source inventory/mapping and gossip adjacency. Append both NAV sources, preserve exact prior order and mapping/hash, migrate only 97→99 contracts. Full exact reconstructed candidate suite, real Lua5.4 syntax, diff, canonical ZIP and guard/rollback simulation required before release; client remains UNVERIFIED.

## P0596 — Deterministic Craft Journal catalog (2026-12-06)

P0595 `8180fb7` session385 #46406/08 residual overlap user-reported, L-025 OPEN/PARTIAL DEFERRED; no layering edits. User approves minimap Profession medallion, hover all learned levels/caps, click attached immersive next-rank journal. QuestieDB 1.1.11 Forever contract5 provides world entities and quest prerequisites, not complete curriculum. Source-corroborated 12×4 rank catalog (36 learned transitions), trainer/book/quest IDs, both factions, exact minimum skill vs cap, no gathering level gate, native five-slot source, composed DB resolver with unknown/faction/instance safeguards. Client curriculum UNVERIFIED; docs only. Next implement full journal. Evidence: docs/memory/evidence/P0596_CRAFT_JOURNAL_CATALOG.md; catalog: docs/design/navigation/P0596_CRAFT_JOURNAL_CATALOG.json.

Exact docs-only catalog audit: baseline tree `61d356de42274c624dc283456e91b9ec88ca82d4`; no runtime files changed. First author memory size gate refused CURRENT 9810 bytes; compacted wording without removing historical IDs; CURRENT 9799, handoff 7994; memory health PASS. Structural catalog validation 48 rows/96 faction routes PASS. Complete historical suite and canonical archive guards required; no WoW runtime claim.

## P0595 — World-map presentation priority (2026-12-06)

P0594 `3307c36` session383 #46215/18/21/23: native quest-list restored scoped PASS, chart covers pane or independent markers escape above native map; L-025 PARTIAL/FAIL. Foreground count 0, no lease mutation failure. User approves temporary chart priority behind UI, action bars untouched. P0595 exact WorldMapOnShow/Hide callbacks suspend/resume the existing chart pair/overlay, keep prepared lease, separate queued user selection, OFF/native access/rotation invalidate, combat-safe/refuse and one regen edge only. P0594 native hierarchy exclusion and P0591/P0593 successful foreground remain; no renderer or strata change. Client UNVERIFIED; docs/memory/evidence/P0595_WORLD_MAP_PRIORITY.md.

## P0594 — Native world map and quest-log ownership (2026-12-06)

P0593 `078ccf13` Forever71309 #45815/18/21/45958: world-map lease blanks quest list, close restores; merchant/trainer/flight visual PASS, user confirms foreground works. L-025 PARTIAL/FAIL. P0594 excludes WorldMapFrame/QuestLogPopupDetailFrame (QuestMapFrame native child), no chart/lifecycle/other panel changes; native ownership and zero map layer access; overlap variants/client UNVERIFIED. docs/memory/evidence/P0594_WORLD_MAP_NATIVE_OWNERSHIP.md.

Exact P0593 baseline tree `0d1ff6c79fd0ba5a8d388272bc8645b60332af43`. Historical P0593 exact registry deliberately narrows two owners; no relaxation of restoration, combat, bag or other layer gates. New MEDIUM/HIGH/LOW world-map fixture checks zero map calls, including direct excluded requests and load/mode transitions. Complete exact candidate suite, real Lua 5.4 syntax, canonical ZIP/diff/guards/rollback audit required; no runtime PASS.

## P0593 — Shared chart foreground (2026-12-06)

P0591 `7e1bf3d` backpack scoped PASS user 2026-12-06; Astranaar Maliyyn screenshot confirms Logres live merchant obstructed by complete chart, L-025 PARTIAL/FAIL. P0592 unpublished bag-only candidate rejected/discarded. P0593 common exact-root foreground leases (16 native panel families + explicit taxi recovery), bounded ordinary subtree strata tokens, OOC lift/restore; dialogue/action DIALOG; unchanged chart/combined bag, combat deferral, no polling. Trainer/host/settings already DIALOG; source-only other owners, client UNVERIFIED. docs/memory/evidence/P0593_SHARED_CHART_FOREGROUND.md.

Exact baseline tree cf439ff07caeebe4b80b11d33fb4c2c597d33b71; historical P0331/P0383 migrate only the two intentional dialogue layers to DIALOG, preserve all ownership, input and BACKGROUND invariants. P0525–P0529 map-only button audit unchanged; new bounded exact foreground owner capture separate, not general map traversal. P0591/P0589 unchanged. Actual-source scoped Lua 5.4 fixture, canonical exact candidate, complete checker suite and syntax, diff, transaction guards/rollback required. No client pixels/taint PASS asserted.

## P0591 — Exact Combined Backpack foreground (2026-12-05)

P0589 R1 `8aeec52` #44576–82 combat toggles PASS scoped L-083; L-084 corpse UNVERIFIED. P0590 `2b4add54` LOW chart runtime FAIL (all artwork gone per user), revert `3d702b9` exact P0589 tree/user restored. P0591 exact Combined Backpack MEDIUM/HIGH count -> DIALOG only while chart visible, OOC guarded tokens/restore, no map layer changes or combat setters; L-025 PARTIAL, client UNVERIFIED. docs/memory/evidence/P0591_CHART_FOREGROUND.md; retained P0590 evidence.

Audit exact reverted tree `4d1eac6bc90c9666faff113166dedeaae6b08817`. Historical P0525/32/38/45/72/89 layer/restore/visibility gates preserved; renderer byte-identical, no historical checker relaxation. New actual-source scoped native fixture, Lua 5.4 (not texlua-only), all historical checks, exact canonical candidate and syntax/diff/transaction guards required. No runtime pixels or taint PASS asserted. Initial new fixture reused the historical unprepared overlay Stop mock, which asserts no clean owner during combat and invalidated the prepared close. Use the same actual clean-owner notification mock as P0589, retaining all new assertions; targeted Lua 5.4 rerun PASS. No runtime source change for this harness correction.

## P0589 — Prepared chart visibility and corpse art (2026-12-05)

P0588 `3bed7ec` Forever71309 session368 #43489 compatibility PASS scoped: square, clean, tracking and player art active, zero query/field failures; L-082 RESOLVED-SCOPE. Corpse API and compass marker present, distance70.86yd, one chart live detail rendered as C, L-084 visual FAIL. User reiterates immediate combat open/close (L-083, P0563/64 failures retained). P0589 OOC prepared ordinary native lease, explicit paired root visibility only, no combat layout/scale writes, stock-only fallback for original shown fold token, preserve intent at regen; tombstone atlas/distance/edge/fallback. Runtime UNVERIFIED; combat projection/taint/floor limitations remain. docs/memory/evidence/P0589_COMBAT_MAP_VISIBILITY_AND_CORPSE.md.

Audit: exact P0588 tree `e90bb300b5bf1e8b39e3d8bc15520aaebd9a8d70`; review P0525/32/33/44/63/64/69/72/73/80/82/83/86/87/88 owner and restoration contracts. Existing unprepared fixtures retained; actual prepared native and renderer fixtures add locked first-open/repeat/restore, setter rollback and protected/unknown refusal, hidden input, visibility intent, stock fallback, corpse atlas/distance/edge and reuse. Exact canonical full checker suite, syntax, diff, ZIP hashes/rollback required before delivery. Client visibility and taint UNVERIFIED.

First completed P0589 author audit REFUSED 436/437: P0538 progression contract assumed a single stop at layout release. Prepared visibility close also requires progression teardown. Scope the historical check to both separate close paths, retain release ordering and require initial hidden preparation not to start progression; no runtime source change. Rerun exact full suite before handoff.

R0 user PREWRITE REFUSED 419/437 on WSL Lua 5.4: all 18 failures share test_p0544_live_minimap_quests.lua:868, main chunk exceeds 200 locals. No tracked writes reached; no runtime result. Author used texlua and missed the compiler limit. R1 reproduces the exact error with system liblua5.4 using a minimal C script runner, then moves the P0576–P0579 mailbox/service tests and P0589 test block into separate immediately invoked functions, preserving assertions and captured state. All runtime payload bytes identical to R0. Re-run the full exact candidate suite with Lua 5.4 available for Lua-5.4-preferring checkers; no test bypass.

R1 author setup: compact handoff initially 8001 bytes (preflight refused), shortened below 8000; C runner initially lacked sufficient stack reserve for the 97-file parse, corrected with lua_checkstack. First full Lua 5.4 audit 434/437: all 18 user-failed contracts now passed except P0571/P0572 were separately blocked by missing historical literal identifiers in the compacted CURRENT; P0567 also required its literal ID. Restored all historical full IDs from R0, retained compact R1 marker; re-audit exact candidate. No change to runtime or test assertions.

## P0588 — Minimap build compatibility (2026-12-05)

P0587 `4d6c273` accepted by user on 71139 (scoped). New 71309 session366 #43290/93/95: shape-unverified, stock-build-unverified, render0, clean inactive; startup build regression L-082 OPEN. P0588 shared exact-build admission 71139/71309 based on pinned upstream source diff; preserve version/interface, method/layout, OOC, ordinary and replacement readiness, restore and default indoor ON. 71309 runtime UNVERIFIED. docs/memory/evidence/P0588_MINIMAP_BUILD_COMPATIBILITY.md.

Audit: exact baseline tree `b51662c6078f397efbc0efbbf5ff49eb4c24358f`; historical P0530/P0572/P0584/P0586 literal build assertions migrated to shared exact policy; all other gates retained. Actual native and renderer fixtures, full candidate checker suite, syntax, whitespace, payload, guard and rollback audit required before release. No native runtime PASS claimed.

## P0587 — Default-on indoor clean chart (2026-12-04)

P0586 `35be3f4` Forever71139 session361 #42805/08/11/14/17/19/21/24 scoped PASS with indoor enabled: clean, shared player art and tracking active in all eight; indoor/outdoor transitions and zoom PASS, recovery attempts0. Initial session default OFF caused reported no change; user confirms works when ON. P0587 defaults indoor chart ON once per UI load, explicit OFF/Keep stock retained; all capability gates and rendering unchanged. L-081 PARTIAL; floor/live coverage, combat and manual fallback runtime unverified. docs/memory/evidence/P0587_INDOOR_DEFAULT_ON.md.

## P0586 — Opt-in indoor clean chart trial (2026-12-04)

P0585 `749c6dd` Forever71139 session358 #42557/62/65: indoor service0/18/0 (outdoor middle), indoor geometry withheld; overlapping player cues reported. P0585 indoor coverage FAIL; outdoor scoped PASS. User directs restore P0584 projection and test clean native lease indoors. P0586 opt-in ordinary indoor clean trial shares P0572/P0582 ownership, no extra player cue; floor/live coverage UNVERIFIED; stock fallback retained; L-081 OPEN. docs/memory/evidence/P0586_INDOOR_CLEAN_TRIAL.md.

## P0585 — Indoor marker eligibility (2026-12-04)

P0584 `2fb717e` Forever71139 session357 #42466/70/73/76: indoor projection/zoom/outdoor recovery scoped PASS; native retained indoors, historical services18/5/18/16; floor coverage unverified, trial OFF not sampled. P0585 withholds zone density/objectives/quest anchors and unqualified services indoors; only fresh native nearby NPC proof plus <=3yd historical X/Y admits passive candidate art. Stock retained; L-081 OPEN; client UNVERIFIED. docs/memory/evidence/P0585_INDOOR_MARKER_ELIGIBILITY.md.

Audit: exact P0584 tree `0519740`; P0480 proximity/floor and P0551/P0569/P0573/P0580/P0583/P0584 ownership reviewed. Exact candidate full suite, Lua syntax, diff, payload/guard/rollback verification required; no native coverage or runtime PASS claimed.

## P0584 — Passive indoor chart comparison (2026-12-04)

P0583 `410db87` Forever71139 session353 #42103/06/09/14/17 clean 1/0/1/0/1, attempts 1/1/2/2/3; L-079 RESOLVED-SCOPE. Session354 #42197 indoor probe ordinary zone1433, radius150 zoom0, residual0.044yd, 11 accepted rows; alignment/floors UNVERIFIED. P0584 opt-in passive indoor comparison, stock retained, no native writes or indoor clean acquisition. L-081 OPEN; client UNVERIFIED. docs/memory/evidence/P0584_INDOOR_CHART_COMPARISON.md.

Audit: verified reconstructed P0583 tree `64ad1b8`; reviewed P0544/P0580/P0583 and native/overlay ownership contracts. Exact candidate full suite, Lua syntax, diff, ZIP guard/payload/rollback verification required. Preliminary new fixture incorrectly required the normal indoor-loss reason even on explicit build/source refusal; corrected the fixture to accept the guarded reason and retain no-view assertion. Initial full candidate 430/432: P0560/P0561 rejected compacted literal P0560 hatch scoped PASS in CURRENT. Restore that historical token and P0572 scoped wording; rotate superseded P0583 direct reference into the linked ledger/evidence (prior evidence unchanged). Rerun entire suite. Passive comparison only; no WoW client PASS.

## P0583 — Indoor-first clean map recovery (2026-12-04)

P0582 `164e4ce` Forever71139 session352 #42005/08/11 active clean 1/0/1, pending 0/1/0; #42016/19 indoor-first stock remains after outdoor return, wanted true, pending false, attempts 2/2. #41995/97 manual stock/clean scoped PASS. P0583 arms same-lease token only on confirmed ordinary indoor initial open after existing readiness refusal; reuse P0580 consumption/cancellation/combat gates. L-079 OPEN; client UNVERIFIED. docs/memory/evidence/P0583_INDOOR_OPEN_RECOVERY.md.

## P0582 — Chart tracking consolidation (2026-12-04)

P0581 `f219880` user visual PASS scoped: Lakeshire screenshot arrow and Karen Taylor/Vendor tooltip; no new diagnostic export. P0582 removes service provenance line from visible tooltip, moves stock/clean and indoor cancellation to developer toggle, replaces native tracking magnifier with owned shared menu only during a guarded clean lease; restore stock before withdrawing replacement. No native filter writes or reassertion; refusal retains usable stock. L-025/072/074 PARTIAL, L-075/076/078 OPEN; client UNVERIFIED. docs/memory/evidence/P0582_TRACKING_CONSOLIDATION.md.

Audit: exact P0581 tree verified, screenshot-only scoped visual intake; existing stock owner guarded ordinary visibility/type/parent capture, hide/restore transaction plus owned menu tests, historical UI-label checks superseded only where required. Complete historical suite, Lua syntax and canonical ZIP baseline/payload/rollback checks required; no actual user checkout or client claim.

## P0581 — Engraved player marker and hover (2026-12-04)

P0580 `e6e52b7` Forever71139 session348 #41520/22/24/26 clean 1/1/0/1, services18/18/0/18; indoor suspended, one outdoor reacquire, zero sampled field/perimeter/query/art fallback; L-079 RESOLVED-SCOPE. P0581 original 24-unit engraved player arrow rotates with existing facing, fallback diamond; optional motion-only owned hover for player/services/live labels, historical names/roles, no native input or geometry change. L-025/072/074 PARTIAL, L-075/076/078 OPEN; client UNVERIFIED. docs/memory/evidence/P0581_PLAYER_MARKER_HOVER.md.

Audit: exact reconstructed baseline tree matches remote; initial full suite 428/429, P0535 historical controller digest failed because new hover helper was placed in archived source range. Move helper unchanged into the later live-chart section, preserve historical digest/checker. Rerun all checkers on exact candidate. Full syntax, asset alpha/radius, ZIP binary/hash/path/rollback simulation and byte verification required; no client PASS.

## P0580 — Clean map indoor recovery (2026-12-04)

P0579 `66e9f4f` Forever71139 session347 #41434–41442 FAIL: clean active/18 services outside; indoor restores stock; outside ordinary projection resumes but clean0/services0, wanted true. Both initial captures cap18/collision offsets0, omitted23/24; cluster runtime unverified. P0580 one-shot same-lease recovery only after confirmed indoor non-instanced loss and OOC ordinary ready return; Keep stock cancels, restoration unchanged, no new polling/native setters. Failed acquire consumes token; other loss remains manual. Terrain L-072 and layering L-025 separate; L-078 OPEN; L-079 OPEN, client UNVERIFIED. docs/memory/evidence/P0580_CLEAN_MAP_RECOVERY.md.

## P0579 — Bounded service collision placement (2026-12-04)

P0578 `01c9cb4` Forever71139 session346 #41326–41340 user visual PASS scoped; all rendered services art, 11/18 counts, zero art fallback/query/field/perimeter/density failures; cap reached seven of eight. P0579 extends existing bounded leader placement to service-only collisions, direct anchors before deferred hints; preserve player/quest/live priority, cap18/24, unchanged atlas/source/lease. Optional saturation omission is intentional. Client UNVERIFIED; L-025/072/074 PARTIAL, L-075/076 OPEN; see docs/memory/evidence/P0579_SERVICE_COLLISIONS.md.

## P0578 R1 — Expanded chart service marker family (2026-12-04)

P0577 `25dbc5a` Forever71139 session344 #41106–41128 sampled illustrated markers PASS; 11 incident snapshots, art 1–14, fallback/query/field/perimeter failures zero; V/T etc remain lettering by design, user requests full family. P0578 R0 PREWRITE REFUSED: handoff 8293 bytes, missing P0360/P0362 continuity; user confirms clean P0577 HEAD. R1 adds eight supplemental symbols, retains all eleven approved RGBA cells exactly, fixes invalid texture path escape, restores memory/guards and version. Art-only; geometry, data, quest art, live labels, native lease unchanged. New artwork client UNVERIFIED; L-025 overlap OPEN/PARTIAL; NPC clustering deferred, L-074 PARTIAL; L-075/076 OPEN. docs/memory/evidence/P0578_SERVICE_MARKER_EXPANSION.md.

Audit: exact P0577 tree verified. R0 unaudited package superseded; R1 canonical binary packer, memory continuity/size preflight, version, alpha and UV preservation, actual-source all-19/label fallback tests, full historical suite, Lua parse, diff and simulated applier rollback required. No runtime PASS for R1.

## P0577 — Approved engraved ink chart service art (2026-12-04)

P0576 `46cb179` verified; Forever71139 session343 #41020/22/24/26 mailbox continuity scoped PASS (visible 4/4/3/3, displaced 0/1/1/1); L-077 PASS scoped. P0577 integrates approved eleven engraved-ink SVG derivatives with 20x16 transparent atlas art, original labels on texture failure; G signpost, unapproved supplementary categories retain distinct abbreviations. Placement, quest art, source, native lease and live labels unchanged. NPC-to-NPC offset design deferred. Client UNVERIFIED; L-074 PARTIAL; L-075/076 OPEN. docs/memory/evidence/P0577_SERVICE_MARKER_ART.md.

Audit: verified complete P0576 tree from archived baseline and payloads. Preserve exact approved SVG paths, normalize within original footprint, inspect alpha/UVs, reuse bounded marker pool, fail open to previous label. Source of art, historical runtime evidence and authoring generator retained. Binary TGA uses canonical guarded applier and ZIP packer (text-only diff builder cannot stage a binary); explicit path/hash/byte checks and whole candidate diff hygiene. Actual-source art bind/refusal/reuse/leader tests, full checker suite and Lua syntax required. Initial full suite rejected roadmap first-heading order and noncanonical ledger status; corrected to retain P0486 heading and RESOLVED-SCOPE. Removed unnecessary default-white per-pin SetVertexColor after the P0548 global per-pin tint exclusion flagged it; baked atlas color is unchanged. Require full rerun. No WoW pixel validation or actual user checkout apply claimed.

## P0576 — Near-player service marker continuity (2026-12-04)

P0575 `4f4098e` verified; Forever71139 session342 #40924–40942: stock/clean, mailbox and split trainer symbols/menu sampled PASS; user reports mailbox disappears on approach (visual FAIL), L-077 OPEN. P0576 reuses bounded leader placement for fixed service labels colliding with player cue only; other decluttering, live priorities, data, quest art and native lease unchanged. Exact in-client withdrawal reason inferred, not instrumented in P0575. Client UNVERIFIED; L-074 PARTIAL; L-075/076 OPEN. docs/memory/evidence/P0576_MAILBOX_APPROACH.md.

Audit: exact baseline tree reconstructed from P0567 kit and P0568–75 payloads/remote manifests. Reviewed P0573/P0575 detail/provider contracts, existing noninteractive leader, P0546/P0548 line exception and native/quest render boundaries. Only central service collision policy superseded; live source fallback and optional service omission under saturation retained. Actual-source fixture and full candidate, syntax, ZIP guard/rollback and diff audits required; no client PASS.

## P0575 — Chart tracking completion (2026-12-04)

P0574 `451a4e9` verified; Forever71139 session339 #40677/80/84 at 0.0.431-dev: trainer/stable toggle scoped PASS (7/3/6 service labels); repair events only. P0575 completes requested menu with bounded historical mailboxes, flag-gated exact-title class/profession trainers, chart-only subtype preferences, atomic Uncheck All and native trivial classification of already-qualified opportunities. Shared seven service controls and compass policy preserved; Other Services toggle retains supplementary/unknown trainers. Native suppression, art and stock fallback unchanged; unsupported live tracking, incomplete source coverage and combat/taint OPEN; L-074 PARTIAL, L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0575_CHART_TRACKING.md.

Audit: verified exact P0574 tree; reviewed P0522/P0523 preference dispatch/schema3, P0543/P0544/P0546/P0548/P0550/P0553 density and source contracts, P0559 and P0573 details plus native suppression/restore. Use same bounded provider scan, new chart-only classification and menu preferences, no native mutation or art redesign. Initial canonical builder refused executable mode on new Python checker before candidate staging; corrected to ordinary tracked text mode 0644. First complete-suite attempt rejected six P0477–P0482 historical handoff headings after compaction; restore the exact P0480/P0481 headings and compact P0505/P0506 descriptive words only (full prior evidence unchanged). Require full rerun. Require full exact candidate static/Lua/diff/ZIP/rollback. Client UNVERIFIED.

## P0573 — Clean chart functional detail layer (2026-12-04)

P0572 `6836475` verified; Forever 71139 session336 #40364/66/#40429/31: clean/stock visual alternation and owned player cue PASS scoped in Westfall/Stormwind, no pending restore in captures. User reverses deferral: finish chart. P0573 adds passive same-map waypoint/corpse/party and bounded historical service detail, safe live-source readiness and stock fallback; raid, resource/tracked units, incomplete quest data and combat/taint remain OPEN, L-074 PARTIAL, L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0573_CHART_DETAILS.md.

Audit: reconstructed exact P0572 tree `067076b041285cebdb02502602e0ce63059280da` from prior audited candidate plus verified remote receipt. Reviewed P0524/P0535 historical source digests, P0544/49 source and cache contracts, P0559/60 territory, P0563/64 combat/OFF, P0569/70 and P0572 suppression/restoration. Add only independent owned detail rendering and bounded provider query; native lease retains exactly one write, no extra native hooks/ticker/tracking writes. First native fixture assertion expected 1.25 after previous normal-1 restore; initialize explicit scale1.25 before capture; actual implementation unchanged. Actual-source fixtures cover source refusal, chart-only data, edge projection, collision, dynamic update/cleanup and native transaction. First full candidate rejected P0546/P0548 global SetColorTexture exclusion at the new passive detail leader. Explicitly allow exactly the independent owned noninteractive Line call, retaining every density/atlas and full-overlay native/input restriction; rerun entire suite. No renderer change or digest rebase. Full candidate checker, Lua parse, diff, canonical ZIP guards and simulated rollback required. Client UNVERIFIED.

## P0572 — Clean chart native blips (2026-12-04)

P0571 `a51f9bc` verified, Forever 71139 session335 #40269–40284: X-hatch visual PASS per user, 52–324 lines when visible, two territories, two offscreen withdrawals; prior diamonds retained. User requests native quest-marker removal now, defers other work. P0572 tested-build chart-scoped global scale 0 via P0569/70 lease; minimal owned player cue and visible stock toggle, default eligible open, stock choice session-only; no tracking writes/reassertion, wheel unchanged, restore on loss/close/OFF, combat defers. All native blips affected, not selective; incomplete coverage and combat/taint OPEN, L-074 PARTIAL, L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0572_CLEAN_CHART_BLIPS.md.

Audit: reconstructed exact baseline tree `b3a78e6ccf125b4d7f2a0db6fa3dc2acde22d693` from P0567 author kit and P0568–71 payloads/remote manifests. Reviewed native lease, explicit source projection, fixed input layers, P0563/64 deferred close, P0569/70 ordering and P0571 rendering contracts. Same scale writer and guarded restore; historical P0569 checker updates only parameterized entry signature, no weakening of ownership/capture/input/restore assertions. Existing driver reports ordinary view/loss only, no reacquisition or periodic native mutation. Actual-source tests exercise one-write entry, scope, fallback, heading, loss, failure, combat/OFF, wheel, and separate renderer callback; initial handoff draft was exactly 8000 bytes (strict <8000), compacted without removing history. First full suite 421/422: P0535 historical controller digest rejected P0572 helper placement before P0538. Move only the additive helpers into the later live-shell section; unchanged historical digest/checker. Require fresh full candidate suite, Lua parse, diff, canonical ZIP/rollback before release. Client UNVERIFIED.

## P0571 R1 — Objective X-hatching (2026-12-04)

P0570 `ffe105d` verified; Forever session334 user reports suppression/zoom and close/reopen restoration PASS scoped. Diamond field and connected border accepted as final design. P0571 R1 replaces objective slashes with independent graded X marks on a world-phased lattice, focused priority, coarsening within existing 384 physical-line cap. Historical source/coverage, diamond/perimeter, native trial and fallback unchanged. R0 handoff WITHDRAWN unaudited; no apply reported. L-074 PARTIAL; combat/taint, L-075/076 OPEN; client UNVERIFIED. docs/memory/evidence/P0571_OBJECTIVE_X_HATCH.md.

Audit: R0 prior assistant package bypassed canonical builder/full suite, exceeded CURRENT and handoff budgets (9877/8013), omitted apply/stage/deploy and was withdrawn without user-reported application. R1 reconstructed exact remote P0570 tree 0f29ab2d05cf57556d776ef9d7fb4bb4faf41455. Reviewed P0546/48/59/60/63/67/68/69/70 contracts; supersede only old diagonal interval representation and strengthen actual-source geometry checks. Retain physical line cap, focus palette, source refusal, native fallback and input lifecycle. Require full exact candidate suite, Lua parse, canonical archive/readback/refusal/rollback before delivery. Client UNVERIFIED.

## P0570 — Restore trial zoom (2026-12-04)

P0569 `04b8b4a` verified, Forever 71139 session333 #39783–39797: scale suppression/terrain/overlay/normal-1 restoration scoped PASS; user reports wheel zoom FAIL during trial, PASS after restore. P0570 retains native click/motion gate and leaves original wheel state/handler untouched; explicit OOC trial only. L-074 PARTIAL, L-075/076 OPEN; client UNVERIFIED. docs/memory/evidence/P0570_NATIVE_BLIP_ZOOM.md.

Audit: remote tree a610daeb reconstructed exactly. P0525/P0531/P0532 native wheel and viewport ownership, P0563/64 combat lifecycle, P0569 scale and restore-before-input contracts preserved. Actual source fixture verifies unchanged wheel, both zoom directions in stock-route model, missing/disabled wheel API, restore and negative paths. No tracking writes, extra wheel plane, hooks, auto-suppression, or renderer changes. Full candidate checks required; client dispatch UNVERIFIED.

## P0569 — Native blip-scale trial (2026-12-03)

P0568 `f3bd1eb` verified, Forever 71139 session331 #39601/03/05/07/09/11 visual PASS per user; native yellow icons remain. User permits broad blip suppression with stock fallback. P0569 explicit OOC icon-scale trial (1/.1/.01/0, manual refresh, restore), no automatic suppression. Native input gated during trial; exact readable scale or explicitly normal-1 reset, no tracking writes. Client UNVERIFIED; L-074 PARTIAL, L-075/076 and combat/taint OPEN. docs/memory/evidence/P0569_NATIVE_BLIP_TRIAL.md.

Audit: exact remote tree reconstructed; P0551–58, P0562 and P0525/33/63/64 restoration/input contracts reviewed. Maintain 124 registrations through view-local H entries. No tracking mutation or automatic suppression. Actual-source fixture tests cycle, refresh, partial input/scale failure, failed restore retry, combat and lease close. Initial candidate handoff 8014 bytes REFUSED by fast preflight; compacted to preserve historical markers before final suite. Absent getter requires explicit normal-1 reset, not exact pretrial scale. Client UNVERIFIED.

## P0568 — Fill graded diamond interiors (2026-12-03)

P0567 `950fdd2` verified; user reports improved design, requests filled interior and clearer size gradient (incident #39521 referenced, raw capture unavailable). P0568 removes density thinning, enlarges high-density diamonds within lattice gap, preserves contour/native behavior and interactions. L-074 PARTIAL; native duplication, combat/taint and L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0568_MINIMAP_DIAMOND_FILL.md.

Audit: reconstruct exact tracked archive/tree and verify remote HEAD; review historical P0546/48/49/56/59/65/66/67 and actual fixture. Supersede only active thinning/size bounds; preserve all geometry, material, native/input and fallback contracts. Require complete candidate suite, Lua parse, diff hygiene, canonical payload/rollback gate before delivery. Raw incident and independent remote tree unavailable; client UNVERIFIED.

## P0567 — Graded diamond opportunity perimeter (2026-12-03)

P0566 `dce5996` verified, Forever 71139 session329 #39425/27/29/31/33: user readability PASS, gradient FAIL, native duplication OPEN. P0567 user-approved independent diamonds, bronze-to-gold size/opacity gradient and connected perimeter only; bounded world lattice, no interior links or native mutations. L-074 PARTIAL, combat freeze/closure/taint and L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0567_MINIMAP_DIAMOND_PERIMETER.md.

Audit: reconstruct exact P0566 from previous audited candidate and remote manifest. Verify 21 existing baseline blobs, read historical P0546/48/49/56/59/65/66 contracts and actual fixture; supersede only active material and add independently owned noninteractive perimeter line allowance. Preserve old textures, scalar model, native fallback, bounded mesh, clipping, driver, objective hatch and pennons. Require every exact-candidate checker, Lua parse, diff hygiene and canonical ZIP/rollback verification before release. Full remote tree unavailable; prior reconstructed tree plus verified changed files and receipt. Initial candidate 412/417 audit failed (P0381/P0408/P0443/P0448/P0449) because four roadmap files were prepended above the canonical P0486 heading; restored heading and inserted P0567 immediately before P0566, without weakening any checker. Initial package staging encountered a scratch Python bytecode cache; removed it and disabled bytecode generation for canonical staging. No runtime PASS claimed.

## P0566 R1 — Minimap opportunity droplets (2026-12-03)

P0565 `3b511621` verified; #39337/39/41/43/45 field rendered but user reports no visible change: visual FAIL. P0566 R0 was delivered without required full audit; user PREWRITE rejected CURRENT >9800 and interrupted, clean HEAD/no manifest confirmed. R1 replaces wash with sparse gold seeds, derived from unchanged merged Gaussian mesh and absolute staggered lattice; same projection, clipping, pool, cadence, native fallback, hatches and pennons. Combat freeze/closure/taint and native duplication remain OPEN, L-074 PARTIAL. Client UNVERIFIED. docs/memory/evidence/P0566_MINIMAP_OPPORTUNITY_DROPLETS.md.

Audit: reconstructed P0558 author kit with P0559–P0565 payloads and all seven exact remote receipts; 18 modified existing source/document blobs verified against main (remote full tree unavailable). Read P0546/P0548/P0549/P0556/P0559/P0565 contracts and actual fixture; retain scalar samples, stable world phase, clipping, ownership, bounded pool and failure behavior. Supersede only active material selection/reporting assertions. Initial fixture key formatting corrected (integer lattice keys). First complete run 414/416: compacted P0559/P0560 summary markers failed P0560/P0561; restored exact markers, no checker weakening. All 97 addon Lua files parsed, diff hygiene clean, canonical text staging and separately verified TGA, deterministic ZIP readback, wrong-HEAD/dirty/hash/tamper refusal and simulated postwrite rollback/manifest/cleanup passed on initial candidate. Final exact-candidate 416-check run and byte-bound archive/guard audit are mandatory before release; WSL PREWRITE/POSTWRITE remain separate. Client UNVERIFIED.

## P0565 — Translucent quest opportunity pigment (2026-12-03)

P0564 `7785476` verified, #39083–39099: aura contrast FAIL, combat retained but frozen/closed FAIL, protected-action warning owner unknown; native icons remain, P0554 displacement visible scoped. P0565 user-approved hatch-family gold/bronze pigment derivative, lower alpha; unchanged Gaussian, mesh, markers, native lease. Combat/suppression remain OPEN; client UNVERIFIED. docs/memory/evidence/P0565_MINIMAP_OPPORTUNITY_PIGMENT.md.

Audit: reconstruct exact P0564 candidate and verified remote manifest, compare modified original bytes against GitHub blob hashes. Review P0548/P0549/P0550/P0556/P0559 contracts; only active atlas selection superseded, original asset/geometry contracts retained. Full candidate audit, syntax, diff, ZIP and rollback required. Client UNVERIFIED.

## P0564 — Deferred map closure, player-menu alignment and pet recovery (2026-12-03)

P0563 `31da0d5` verified, 0.0.420-dev #38221 combat overlay FAIL (`close-requested`, lease true, requested false, closePending true); request origin unknown. #38997 Auberdine density scoped PASS (10 regions/1336 tiles), 1 accepted marker, no objective territories; q116 advanced to item-indirect-source. P0564 retains read-only projection for valid combat-deferred closes, logs source, aligns secure SELF menu to resource footprint, adds native PET_UI_UPDATE event and owned pet diagnostics. L-074 PARTIAL, L-075/076 OPEN; no native suppression, client UNVERIFIED. docs/memory/evidence/P0564_MAP_MENU_PET_CONTINUITY.md.

Audit: reconstructed P0558 tracked author kit with P0559–P0563 payloads and exact remote manifest bytes; verified baseline HEAD and modified existing GitHub blob hashes. Reviewed historical native lease, layout, secure unit interaction, HUD/diagnostic contracts; only obsolete deferred-close behavioral expectation superseded. Exact candidate checker suite, Lua syntax, diff hygiene, ZIP/readback and rollback gate required. Client UNVERIFIED.

## P0563 — Minimap combat continuity (2026-12-03)

P0562 `67026d79` verified; Forever session321 #37923 OOC 2 territories/128 strokes/4 markers PASS scoped; #37930 combat all withdrawn FAIL (`inactive-or-combat`); q92909/q116 g3-text-format; blob CVar unavailable. P0563 ordinary projection combat continuity, immediate marker input disable, cancel pending density and bounded non-batch refresh, leading-count parser. Native fallback/style unchanged; client UNVERIFIED. docs/memory/evidence/P0563_MINIMAP_COMBAT_CONTINUITY.md.

Audit: reconstructed complete tracked author-kit from P0558 plus P0559–P0562 payloads; verified remote P0562 HEAD, exact P0562 receipt and all 16 modified existing baseline blob hashes. Full remote tree hash not independently verified. Historical checks inspected; combat-visibility expectations intentionally superseded, input/setup, source-batch cancellation, invalidation, projection refusal and native fallback retained. Initial 412/413: P0549 contiguous field-reset literal mismatch, restored original sequence without weakening checker. New L-075/076 user reports recorded, no group/pet runtime edits. Actual-source Lua behavioral fixtures, full candidate checker suite, syntax, diff hygiene and ZIP readback; client UNVERIFIED.

## P0562 — Objective aliases and blob capability (2026-12-03)

P0561 `b4101d3` verified, 0.0.418-dev session320 #37815/17/19/23/27/29/31: scoped hatch PASS (max 2 regions/30 supports/137 strokes, zero projection rejection), coverage PARTIAL; q92 source admission PASS but local spawns insufficient; q92909/q116 identity FAIL. P0562 exact English tuple-text alias, bounded identity refusal codes, incident-only read-only blob CVar capability. No native mutation or style change; 0.0.419-dev client UNVERIFIED. See docs/memory/evidence/P0562_OBJECTIVE_ALIAS_AND_BLOB_CAPABILITY.md.

Audit: reconstructed P0558 author-kit baseline plus exact P0559/P0560/P0561 payloads and verified manifest bytes and every modified existing GitHub blob. Historical source/renderer and native-access contracts retained. Initial candidate breached the 9800-byte CURRENT budget and omitted the historical P0481 handoff marker; compacted older summary prose without deleting evidence and restored the marker. Second audit caught abbreviated P0358/P0359 tokens and incorrect roadmap leading-section placement; restored complete identifiers and retained the required P0486 leading heading, then reran checks against the final candidate. Complete checker suite, Lua syntax, diff hygiene and ZIP readback. No native mutation; runtime UNVERIFIED.

## P0561 — Objective identity and item sources (2026-12-03)

P0560 `6a73ee61` verified, Forever 71139 session319 #37733/35/37: hatch scoped PASS (28 checked, 27 withheld, 1 region q9, 26 projected/0 rejected, 15 visible supports, 75 strokes); coverage PARTIAL. q92909/q116 mixed progress, q92 item-source-limit-or-shape; 19 off/local-insufficient, 3 turn-in, q8372 no direct sources, q97919 progress unverified. P0561 validates exact live labels against unique provider names, excludes completed identities, expands bounded direct-drop sources; no native suppression, density or style change. Client UNVERIFIED. See docs/memory/evidence/P0561_OBJECTIVE_IDENTITY_AND_ITEM_SOURCES.md.

## P0560 — Local objective coverage (2026-12-03)

P0559 `2b4a4e2f` verified, Forever 71139 session318 #37649/51/53/55: visual FAIL, 7 checked/6 withheld/1 region/20 supports/0 strokes, zoom0–3; native fallback remains. P0560 0.0.417-dev supplements accepted-map IDs from ordinary quest log, matches live/DB kinds and counts, admits unambiguous unfinished multi-objective kinds, selects bounded local historical supports instead of rejecting >32 spawn rows. No guessed identities, new native suppression, density or artwork changes. Per-quest decisions and projection counts exported; client UNVERIFIED. P0557/58 selective suppression BLOCKED, P0554 natural test pending, L-030/072/074 PARTIAL. See docs/memory/evidence/P0560_MINIMAP_OBJECTIVE_LOCAL_COVERAGE.md.

## P0559 — Owned objective territory (2026-12-03)

P0558 `a18e4e5e` verified. User approved density / hatch / pennon, focused states and bounded overlap; current chart art authoritative. 0.0.416-dev adds independent historical single-objective territory from live accepted state and optional Forever QuestieDB creature/object/direct item spawn sources, exact map and finite budgets. Noninteractive clipped hatch union, focus emphasis, existing glyph halo. Preserve native quest layer and controls, density and P0554 placement; unsupported/unknown source retains native fallback. No suppression or new driver. L-030/072/074 PARTIAL; client UNVERIFIED. See docs/memory/evidence/P0559_MINIMAP_OBJECTIVE_TERRITORY.md.

Audit: exact exported baseline tree reconstructed, main commit verified; read P0558 and historical P0542–P0556 contracts, exact 71139 APIs and QuestieDB v1.1.9 typed source. Original draft incorrectly treated objective tuple slot 3 as count; source normalization identified icon metadata before release, corrected with live progress authority. Exact candidate full checker suite, Lua syntax, diff hygiene and canonical ZIP readback required; fixture runs include Lua 5.4 via system library runner. Client behavior UNVERIFIED.

## P0553 — Bounded minimap density continuation (2026-12-02)

P0552 main `d492cedf` verified. Forever 71139 #35845/#35847/#35855 overlay never stopped; failed private-namespace diagnostic. #35933 stock-map (navigation), lease/mask off, overlay hidden, markers0, yellow question mark persists; ownership isolation PASS scoped, no per-quest native visibility capability, duplicate remains OPEN. Cathedral map1453 repeated density query-partial at 64 NPC checks, 63 withheld/1 qualified/0 tiles. P0553 bounded live-only continuation: max four passes of 64 NPC checks, independent 32 object cap on final pass, complete-only field, generation guard, no new driver; accepted glyphs/focus/atlas/native untouched. 0.0.412-dev client UNVERIFIED; L-074/L-030 PARTIAL. See docs/memory/evidence/P0553_MINIMAP_DENSITY_BATCHES.md.

Historical P0542/43/44/46/48/49/50 contracts inspected, one-shot 64/32 limits retained; expanded existing actual-source fixtures and added P0553 contract. Baseline reconstructed from P0551 export, verified P0552 payload and all 13 remote changed blob hashes. Exact candidate audit: complete checker suite including actual Lua fixtures using system liblua5.4 runner and texlua where selected, Lua syntax, diff hygiene, memory budgets, canonical builder archive readback. Initial provider fixture retained a historical index-partial flag and correctly refused continuation; corrected fixture to explicitly simulate complete home-zone index before the new assertions, not production guard. Runtime UNVERIFIED. See evidence.

## P0552 — Minimap marker ownership isolation (2026-12-02)

P0551 main `aaa95f0c` verified. User reports QuestPOIs helper no visible change; IsFilteredOut false afterward; index22 active true before direct setter, duplicate persists, post-set active/restoration unconfirmed. Questie and QuestieDB initially loaded; after disabling Questie duplicate persists, load results false/false and true/true. Standalone Questie not necessary. Native QuestPOIs always-on; no documented per-blip suppression. Next isolate only Logres overlay via existing Stop and restore by close/reopen; no native mutation. L-074 PARTIAL, L-030 unchanged. See docs/memory/evidence/P0552_MINIMAP_MARKER_OWNERSHIP.md.

Docs-only audit: matched exported Git tree and remote HEAD; exact build API and owned overlay Stop/Start inspected. First scoped audit caught missing P0550 CURRENT reference; corrected before release. Scoped candidate checks and canonical ZIP readback; full WSL PREWRITE/POSTWRITE remain mandatory. No runtime or checker edits. Client ownership A/B pending.

## P0551 — Native minimap turn-in overlap intake (2026-12-02)

P0550 `bfe5f522` verified, Forever 71139 0.0.411-dev #34800/#35060/#35291. Alexston object-region visual scoped PASS and q79008 accepted. Sentinel Hill q102 native question mark overlaps owned turn-in marker (L-074 visual FAIL), actual turn-in PASS scoped. Exact 71139 API exposes QuestPOIs but no turn-in-only filter; no safe production suppression yet. Explicit temporary native filter test, restore original setting; preserve objective areas and fallback. Cathedral #35291 query-partial at 64 NPC checks: field withheld, accepted marker retained. L-074/L-030 PARTIAL. See docs/memory/evidence/P0551_MINIMAP_DUPLICATE.md.

Audit: documentation-only, exact P0550 Git root tree verified. Reviewed current overlay, source, historical native ownership contracts, incident screenshots and exact-build upstream APIs. No runtime changes or version bump. Scoped documentation consistency, exact candidate diff hygiene and canonical ZIP readback required; WSL applier runs complete suite pre/post. Client filter scope UNVERIFIED.

## P0550 — Object-started quest opportunity coverage (2026-12-01)

P0548 runtime #34515, Forever session288, Westfall Alexston Farmstead: three cells, one clipped region, peak .004696, zero tiles and no field/query failures; five accepted markers, five focus attempts, latest cycle-confirmed. Screenshot native yellow offer near likely Burned-Out Remains object415107, quest79008; QuestieDB v1.1.8 Forever corrections corroborate Westfall 37.41,50.7 and object-start relation. Exact live quest identity/eligibility unverified. P0550 optional bounded typed object-starter index via existing driver, actual area spawns, shared quest eligibility and independent object budget, native priority and NPC fallback. No renderer/atlas or NPC compass changes. P0549 main verified; motion still runtime UNVERIFIED. L-074/L-030 PARTIAL. See docs/memory/evidence/P0550_MINIMAP_QUEST_START_OBJECTS.md.

Audit: verified remote main and complete root tree `840bae0d8e48c46bf400fe11aafb00804e7cd271` including binary asset hashes/modes; actual-source object fixture with synthetic current-player metadata. Retain all historical checkers and palette/motion invariants. Exact canonical candidate full static suite, Lua syntax, diff hygiene and ZIP/refusal/rollback/staged verification required; no delivery without PASS. Client behavior and indexing performance UNVERIFIED.

## P0549 — Geographic minimap field motion (2026-12-01)

P0548 `03271612`, Forever session287 #34389–#34401, 0.0.409-dev: user accepts improved gold/bronze appearance, minor jitter while moving with map open. Seven captures, cells3, tiles768–1325, pool795–1356, render176–295, queries4–6, zero field/query failures, accepted markers0; scoped visual PASS, motion PARTIAL, focus/alignment unverified. P0549 preserves palette/model/eligibility and replaces moving screen lattice with cached 72x72 world-aligned padded mesh (64 visible cells per axis), exact parent translation, explicit clipped edge UVs; existing leased driver 30Hz, no added driver or extra source query triggers. Rebuild on coverage/heading/zoom/context changes. Client motion/performance UNVERIFIED; L-074 PARTIAL. See docs/memory/evidence/P0549_MINIMAP_FIELD_MOTION.md.

Audit: verified P0548 main and reconstructed candidate from exact P0548 payload and remote manifest over previously verified chained author tree; all 25 changed text/manifest Git blob hashes match (two binary assets remain unchanged, remote full tree and binary blob hashes not independently exposed). Read actual P0548 source, historical checks and evidence, retained approved atlas and concept bytes. Exact post-transform candidate full static suite, Lua syntax, diff hygiene, canonical package reconstruction and simulated transactional refusal/rollback/staged verification required; no delivery without PASS. P0549 expands only superseded cadence/cap/crop assertions; preserves earlier rendering/ownership and art byte invariants. Client UNVERIFIED. First exact candidate suite completed 403/403 PASS in batches (two execution timeouts interrupted batches, not checker failures; completed all missing checks), 97/97 Lua parse PASS, git diff --check clean. Focused test-fixture issues and the additional unresolved missing-giver report are recorded in P0549 evidence; no palette or eligibility changes. Revalidate this final audit text with the complete suite before release.

## P0548 — Approved merged gold/bronze minimap field (2026-12-01)

P0547 `df8ea065`, Forever session286 #34307: gold improved but weak on yellow terrain, user PARTIAL. Three supports, two clipped, peak requested alpha .70527748, zero query failures, accepted7/markers0/focus0. User approved gold interior with soft bronze outer falloff and merged field, including pale-terrain concept. P0548 sums unchanged 32yd/45yd/135yd geographic kernels before one palette; 64x64 bounded interpolated atlas mesh with pooled noninteractive textures and uniform spans, no independent rims. Native terrain/lease, accepted focus, cache and outdoor square gate unchanged. Client UNVERIFIED; L-074 PARTIAL. See docs/memory/evidence/P0548_MINIMAP_MERGED_FIELD.md.

Audit: P0547 baseline reconstructed from the P0540 author kit and seven guarded payload/manifests; all 20 changed P0547 Git blob hashes match remote. Remote full-tree hash not independently exposed. Read exact renderer, source/lease, P0544/P0545/P0546 contracts, original asset, approved concept and scoped incident. Preserve historical geographic/crop, native ownership, input, caching and analytic model; replace only superseded per-pin display assertions. Canonical text diff staging plus explicitly allowlisted binary art/reference additions using the canonical ZIP/applier template (same guarded binary path as P0546); both assets hashed and verified. Exact-candidate audit required before delivery: complete suite, Lua syntax, diff hygiene, deterministic package reconstruction, refusal/rollback/manifest/staged verification simulation. Initial complete run 393/402: nine failures were caused by draft CURRENT formatting (first bold historical checkpoint and P0485 marker). Restored exact markers, compacted only spacing, and reran all nine successfully; full final rerun remains the mandatory release gate. All 97 addon Lua sources parse via liblua5.4, diff hygiene passed. Additional dense-source and mid-draw UV refusal fixtures passed. WoW UNVERIFIED.

## P0547 — Gold minimap regions (2026-12-01)

P0546 `8059adee`, Forever session285 #34226: regions visible but too faint and red rejected; presentation FAIL, renderer visibility PARTIAL PASS. P0547 R0 refused stale P0545 baseline before writes. R1 changes only gold tint (1,.82,.12), composite cap .84 and gain ceiling 2; preserves P0546 geometry, texture, ownership, input, eligibility and analytic model. Client UNVERIFIED. L-074 PARTIAL; see docs/memory/evidence/P0547_MINIMAP_REGION_GOLD.md.

Audit: verified main, recovered all six chained manifests and 24 changed P0546 text blob hashes; original binary unchanged, remote tree unavailable. Read historical P0544/P0545/P0546 contracts and preserve all but superseded display constants, retain bounded overlap and add stronger isolated/low-weight/color assertions. R0 baseline refusal recorded. Canonical text-only builder. Initial complete checker coverage: 400/401 PASS; P0374 detected a malformed draft issue row, corrected from the original row with history and all columns retained; targeted rerun PASS. 97/97 Lua syntax PASS and diff hygiene clean. Memory-size fast gate required compact wording, no historical evidence removed. Require final exact-candidate 401/401, syntax, diff, archive reconstruction and simulated refusal/rollback/manifest checks before handoff; real WSL PREWRITE/POSTWRITE remain mandatory. Client appearance and interaction UNVERIFIED.

## P0546 — Questie-informed geographic Gaussian region pins (2026-12-01)

P0545 `524d9b9d`, Forever session284 #34144, 0.0.406-dev: second user visual FAIL. Outdoor Westfall1436, square zoom0/radius233.33, three cells/697 requested tiles/peak .1534536, owned HIGH level20 shown, one accepted marker (7 accepted rows), zero focus attempts and failures. P0544 FAIL retained. Questie source audit: eligible starter spawns -> owner-registered pooled native-relative frames -> explicit fixed levels and OVERLAY textures/glow. P0546 replaces grid with 128 pooled, original textured Gaussian geographic regions, 45yd sigma/135yd cutoff, clipped UVs, stable per-generation optical gain with .68 conservative composite bound; original P0543 analytic model unchanged. Accepted marker right-click passthrough required for input, visual fallback if unavailable. Same shared eligibility/focus, native lease and outdoor square gate. Client UNVERIFIED; no exact giver glyphs, no foreign pin writes. See docs/memory/evidence/P0546_MINIMAP_GEOGRAPHIC_REGIONS.md.

Author audit: inspected native lease, original preview digest, shared P0543 analytic model, P0544 cache/single focus writer, P0545 independent layering and foreign coexistence. Supersede only old grid/opacity presentation contracts with textured region/UV/cap checks and actual-source fixture, retain native/protected/secret/input/owner gates. Reconstructed P0545 from the prior exact author kit and verified all changed P0545 remote blobs plus manifest; remote tree unavailable through connector. New binary is an original deterministic asset. Canonical `stage_patch` is text-only: stage all text through its unmodified guards, add the one separately verified TGA to the exact shadow, use canonical `zip_bytes` and unchanged hash-guarded applier/verify-zip; no tracked workflow weakening. Require all 401 checkers, Lua syntax, diff hygiene, byte-identical candidate and archive, simulated wrong-HEAD/dirty/tamper/rollback/manifest tests before delivery. Client UNVERIFIED.

## P0545 — Explicit minimap overlay layers and coexistence (2026-12-01)

P0544 `9c3c35db`, Forever session282 #33985, 0.0.405-dev: user sees no Gaussian regions and no new markers. Running outdoor Westfall1436, zoom0/radius233.33, three cells/686 requested tiles/peak .1536868, accepted7/markers0, Questie state loaded-or-loading (not independently confirmed), four queries/25 draws/0 failures. L-074 visible FAIL; provider gate directly withholds markers. Missing explicit stacking is a source-supported hypothesis, not pixel proof. P0545 independent UIParent child anchored to native terrain, explicit HIGH strata/field20/marker21; remove foreign-load veto only for independently owned accepted markers, no foreign handlers or native mutations. Keep original Gaussian model/color/opacity, input, clipping and outdoor gate. Client UNVERIFIED; test visible field and owned focus, record duplicate/overlap if any.

Author release gate: inspected P0544 actual-source and prior native lease, preview digest, input/driver and shared focus invariants. P0544 checker supersedes only the full-Questie-loaded veto; all ordinary context, native-mutation, clipping and focus boundaries retained. P0545 adds explicit stacking/readback and actual-source loaded/unknown Questie, late load and stacking refusal fixtures. Reconstructed baseline from P0540 tracked author kit plus P0541–54 exact payloads/manifests. Require complete 400-check candidate suite, 97 Lua syntax, diff hygiene and deterministic ZIP readback/guard/rollback tests before delivery. Runtime unverified.

Initial memory condensation removed required historical P0455 and L-059 literals; restored the original historical summary verbatim except the active minimap action/reference. No historical checker bypass. Final complete suite required. Source and all 32 P0544 changed remote blob hashes including manifest match reconstructed baseline. Connector does not independently expose tree.

## P0544 — Live minimap quest presentation trial (2026-12-01)

P0543 `3ee73d3f` Forever session281 #33893–33903: six zooms 0–5, ordinary absent minimap ID, independent world/instance0 agreement, residual .032715 yd, 52 indexed rows, 5 qualified provider rows, 3 Gaussian cells, 7 accepted rows, no budget/failure. Basis PASS scoped; visual alignment/floor still UNVERIFIED (L-074 PARTIAL). P0544 outdoor ordinary zone trial: independent clipped Gaussian field and accepted native location markers, shared eligibility/cache and supertracking, native fallback retained. Runtime UNVERIFIED. See `docs/memory/evidence/P0544_LIVE_MINIMAP_QUESTS.md`.

Author audit: first 399-check run 390 PASS/9 FAIL (historical single-action focus footprint, roadmap leading heading, and blanket OnUpdate assumptions for isolated preview/shell). Corrected roadmap placement without historical loss; objective writer remains single and guarded, two accepted-log user actions; P0531/P0532/P0535/P0536 keep old scopes and P0544 independently constrains only leased driver, no foreign writes. All changed P0543 baseline source/manifest hashes verified against remote; connector omits independent tree identity. Exact final candidate full suite and 97 Lua parses required before delivery; archive/guard/rollback simulation, actual WSL PREWRITE/POSTWRITE mandatory. Client UNVERIFIED.

## P0543 — Optional minimap map ID and quest density model (2026-12-01)

P0542 `858a2047` Forever session279 #33704–#33719: map1436, square328, radius233.33/66.67 and 52 geographic rows PASS scoped; missing minimapMapID blocked world basis (L-074 PARTIAL). Last sample retained, not each screenshot zoom. P0543 distinguishes missing optional ID from mismatch/restriction; still requires world basis and UnitPosition corroboration. Manual fresh bounded shared eligibility, ordinary-false native offer fix, pure Gaussian cells/saturation; no renderer or focus action. L-072 Westfall terrain scoped PASS, original Trade District interior unverified. Client UNVERIFIED. See `docs/memory/evidence/P0543_MINIMAP_QUEST_DENSITY_MODEL.md`.

Author audit: verified remote HEAD, original tracked baseline archive hash, P0541/P0542 ZIP hashes and remote manifest/source blob identities; reconstructed tree locally (GitHub connector does not independently expose tree). Reviewed P0143/P0220–P0226 native source, P0230/P0337/P0484–P0486/P0504/P0509/P0510/P0522 eligibility and P0525–P0542 native/projection contracts, D-047/D-048 and approved Work audit. No historical checker weakened; actual-source P0542 fixture extended for explicit mismatch reason, absent/nil versus failed/restricted API, native-false offer qualification, scratch request latch, bounded fresh eligibility/cache isolation, pure density dedup/alternative weights/saturation and cutoff. Initial exact candidate 398/398 checker executions and 97/97 Lua syntax PASS, no failed/deferred Lua fixture; all P0542 changed remote blob identities match reconstructed baseline. Current summary initially exceeded 9800-byte preflight by one byte; condensed only active action before packaging. Canonical archive byte/diff audit, wrong-HEAD/dirty/tamper/source-mismatch refusals, real injected postwrite rollback and apply/manifest/cleanup simulation PASS (simulated Git identity/archive, no commits; actual WSL PREWRITE/POSTWRITE mandatory). Add recorded audit and final edge fixtures, rerun complete suite and exact archive audit before delivery. Lua runner linked to real system liblua5.4. Runtime remains UNVERIFIED; no visual density or input change.

## P0542 — Native minimap geographic capability (2026-12-01)

P0541 `bcf150e6` verified; user accepts terrain fix, #33388 Forever 71139 session277 Elwynn Forest map1429 renders; original Trade District interior not independently retested, L-072 PARTIAL. P0542 adds explicit Minimap Capability projection basis and provider geographic snapshot, cache-only diagnostic, no render/click or native mutation. Alignment/floor UNVERIFIED. Next qualify separate density query, then accepted quest markers/focus. Approved audit docs/design/navigation/P0542_MINIMAP_INTEGRATION_AUDIT.md; evidence docs/memory/evidence/P0542_MINIMAP_PROJECTION.md.

Author audit: verified remote HEAD and reconstructed the exact tracked baseline tree matching the approved Work audit. Reviewed historical P0143/P0220–P0226 source guards, P0230/P0337/P0484–P0486/P0509 provider/eligibility contracts, P0346 97-file inventory, P0473 focus, P0524–P0541 native map/preview/shape/opacity contracts before editing. No historical static checker changed, no native presentation, Compass, focus or eligibility admission writer changed. Existing actual-source lease fixture extended to prove the read-only owned geometry intent and reject a foreign shape provider. Initial exact candidate completed 397/397 checker executions in bounded batches after first container suite timed out at 137 passing checks (no failed checker); 97 Lua source parses and diff hygiene passed. Final candidate adds explicit ordinary map-argument preflight and fixture for secret rejection, then repeats full 397-check audit, exact archive/guard/rollback validation before delivery. Lua syntax uses a runner linked to system liblua5.4; existing fixtures choose their supported engine. Guard/rollback simulation uses the verified tracked archive and simulated Git identity, not a new remote commit; WSL applier must still perform actual PREWRITE and POSTWRITE. Client floor and landmark alignment UNVERIFIED; no overlay or focus capability PASS claimed. See P0542 evidence for runtime scope and validation.

## P0541 — Native minimap opacity isolation (2026-12-01)

P0540 `354e25df` Forever 71139 session275 #33175/#33177 Trade District indoor terrain brown, #33179 Canals terrain clear. Same map1453, zoom0, square/fit and edge-only intent. User accepts P0540 visual baseline; L-072 active, polish deferred. Prior released stock gap #33011 retained. Historical indoor opacity failure is a plausible mechanism: change only the leased native cluster from alpha0.75 to alpha1, retain parchment alpha0.75 and exact stock alpha restoration. Export owned requested/captured alpha. No polling or zoom/mask changes; client UNVERIFIED. See `docs/memory/evidence/P0541_NATIVE_MINIMAP_OPACITY.md`.

Exact tracked export tree reconstructed and matched; remote HEAD verified, connector omitted tree. Historical P0525 live lease and fixture alpha expectations superseded narrowly; stock restoration, P0524 shell opacity, P0526–P0540 geometry, input, mask and artwork contracts retained. Full exact candidate checker inventory, Lua syntax, diff hygiene and ZIP readback/guard/rollback tests required before handoff. See release verification; client unverified.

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

Exact P0518 baseline tree reconstructed; focused actual-source style and P0515 anchor fixture PASS. Full exact-candidate checker inventory, syntax, diff hygiene and archive/rollback verification are release gates; see receipt. Native typography reset and layout fit require client observation. Initial full audit 377/378: P0470 isolated native activation lacks the new styling capability. Corrected activation to tolerate an absent optional style method; historical checker unchanged. Complete rerun required.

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

Exact baseline reconstructed and verified by Git tree hash. Offline update and deployment fixture PASS; no live download or client PASS. Initial candidate hit the strict historical HANDOFF <8000-byte bound at exactly 8000 bytes. Removed redundant blank lines only; all historical checkers and evidence retained. Corrected full historical checker inventory, exact-candidate audit and archive rollback are release gates. See release receipt.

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

Initial full audit: 322/376; 54 historical failures from exceeding the
CURRENT/HANDOFF byte budgets. Condensed redundant archived reference
pointers (evidence files unchanged) and retained the exact P0486 heading.
No historical checker weakened. Corrected exact-byte full sweep required;
release receipt binds final suite, payload, and rollback checks.

## P0516 — L-062 trainer profession sidebar fit (2026-11-29)

Verified P0515 main `3b6b2546` tree `804b2c61`. Forever session221
0.0.379-dev incident #26312: Arnold Leland empty fishing trainer, five
owned professions; Cooking row overlaps status label. P0516 reserves
footer and fits 1–6 rows, compact only for 5–6; native transactions,
item detail, seven lesson slots and fallback untouched. Client UNVERIFIED;
L-062 OPEN, P0515 debuff gate pending (capture predates it).
Evidence: `docs/memory/evidence/P0516_TRAINER_PROFESSION_SIDEBAR_FIT.md`.
Author audit: exact baseline tree matched. Actual renderer fixture (14
models) and Lua syntax passed; initial historical audit detected two
heading checks (P0481/P0482) after shortening the handoff. Exact heading
restored without checker changes. Release receipt binds the corrected
375-check full suite, exact archive readback, hygiene and rollback.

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
Exact tree hash matches. Initial focused ledger check rejected a malformed
row delimiter; corrected before full audit. A candidate safety refinement
retains restoration tokens across deferred OFF/ON and avoids obsolete-root
mutation; full exact-final audit required after refinement. No historical
checker weakened. First sweep 373/374: P0470 actual-source fixture refused
a changed SetActive signature; retained the original three arguments
(event reason instead of Boolean for lifecycle caller). Audit receipt binds
final suite, syntax, ZIP and rollback.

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

## P0513 — exact-candidate incomplete progress audit (2026-11-23)

Verified P0512 main `0963499b0ce2ab7d7ce7af1dacf96321d0162d95`,
`10e9b733bce64b38d124df2903d8e4b59f663fa2`; reconstructed full tracked
baseline tree matches. L-005 incident #23224 corroborates intended
incomplete-progress stock fallback, not lost event. Existing historical
Continue/claim and protected/secret restoration contracts audited; no
historical checker weakened. Initial CURRENT size 9815 refused by P0374;
compacted within the historical 9799-byte bound before final suite. No
user files were written. New actual-source fixture exercises native
snapshot, item names/quantities/optional bag counts/money, read-only action,
restore-before-close, unknown/protected and changed source, and prior ready
Continue handoff. Candidate full static check suite and syntax, byte/diff
hygiene, ZIP payload readback, unexpected-HEAD and tamper refusal and
isolated rollback checks are release gates. First full sweep: 368/373; five historical checkpoint-order checks
refused a new leading STATUS heading. Restored P0486 active checkpoint
heading and retained P0513 history below it; no checker weakened.
Final results are bound to
the release receipt; Forever runtime UNVERIFIED. P0512 preview partial,
L-061 missing recipes OPEN and P0510/11 natural tests PENDING.

## P0512 — trainer item preview exact-source candidate (2026-11-23)

Verified GitHub main P0511 `80813b22ad90aa1c0c0e8f0add0161ef553eceac`,
tree `f0a4d36e4f6350eaa10ee0a2e0656b92917e189e`. User-supplied
author kit matched baseline; only explicit allowlist text paths are
patched. This candidate must pass all current historical checkers,
source-bound tooltip fixture, source Lua compilation and `git diff --check`
before ZIP release. The ZIP applier independently enforces expected
HEAD, clean tracked state, exact baseline per-file content, payload
hashes, full before/after checks and atomic restoration on postwrite
failure. Neither static checks nor this audit establish Forever PASS.
Initial candidate STATIC REFUSED on P0285/P0291/P0292 and historical
96-module inventory; corrected without altering those checkers. Final
full-suite verdict is bound to the release receipt, not a WoW claim.
Earlier natural-occurrence observation remains PENDING, camera frozen.

## P0506 — L-030 eligibility exception docs-only audit (2026-11-21)

Remote main P0505 `3bf5a2cb0bd085e9ebfb1909d07711f9633d5ad0`
verified. Reviewed the exact present `QuestieDBNearby` independent
eligibility model, P0485/P0486 negative and positive evidence,
P0504 observed-no-offer behavior and QuestieDB public quest metadata.
No generic pre-offer item/event/phase requirement is safely
available. User accepts exceptional quests; no runtime source,
checker, API, protected state or provider changes. No WoW PASS
claimed. Exact docs candidate and ZIP integrity/checker audit
recorded in the external build receipt; install-time full checks
are required.


## P0511 — tracker wrap and divider candidate (2026-11-23)

Verified GitHub main P0510 R1 `5b4077079f86f106df01cb02255d61533e4c0670`. Exact code/assets compared to baseline source. One new binary TGA changes only the center while the approved divider and its SHA remain unchanged. Existing L-022 and L-039 tracker issues and unconfirmed L-030 observations are retained. Initial and refined candidates each passed 371/371 static checks (bounded full sweeps); actual-source Lua layout fixture PASS; new checker uses stdlib TGA readback. First builder CURRENT-anchor and checker-string-escape refusals corrected before handoff. Exact-final 371/371 PASS in four bounded batches; Lua5.4 syntax and actual-source fixture PASS; baseline blob IDs, archive readback, tamper refusal, mock rollback and diff hygiene PASS. WoW runtime UNVERIFIED.

## P0509 Lunar quest event classification — candidate prehandoff (2026-11-21)

Baseline P0508 `6ce984feb07708352e1680efadaee1f21de62a27`
verified on GitHub; 12 edited source/memory files matched blob SHA-1.
Forever session200 incident22357 confirms DB-inferred quest8870 marker
without native offer. Scoped hypothesis: QuestieDB `zoneOrSort=-366`
identifies Lunar Festival, but the independent eligibility path does not
check a current realm holiday. P0509 tests only that category against
`C_DateAndTime` / read-only `C_Calendar` with explicit API/secret deferrals;
native-current offer always wins. Quest35 and all non-lunar categories
remain on the old eligibility model. Offline actual-source fixture and all
historical static checkers are mandatory. The first full candidate
encountered historic size limits (CURRENT 9866 >9799, handoff 8000 >7999),
not source regressions. Corrected summary 9787/7992 bytes passed the
complete 369/369 checker suite; Lua 5.4 fixture checks November inactive,
positive calendar event, secret/missing calendar, quest35, and native
override. Diff whitespace + exact ZIP final rerun remain mandatory.
No runtime client PASS claimed.

## P0508 — L-060 gold contrast recovery (2026-11-21)

Baseline remote P0507 `aacf09d2dfce60d842c879cf57f548d764c2af8a`
verified. Source/deployed/captured 0.0.372-dev session199 matches; user
reports P0507 visual FAIL. Quest2/service3 shown; timestamps are inferred.
Source art tinted over dark brown plus provider alpha=.55 explains weak
contrast. Pixel-identical original alpha and dimensions on the two new
RGB-only texture variants; render geometry, source/quest roles and
uncertainty alpha unchanged. Initial new focused asset checker FAILED
because it treated the 26-byte standard TGA footer as image pixels;
corrected it to check only the declared 36x36 RGBA region. An initial
git diff --check also refused one trailing space in P0508 evidence;
corrected it before the final suite. No runtime change in either fix.
No changes were made to source art or alpha. First complete 368/368 historical
checker sweep PASSED (Lua source fixtures enabled via liblua5.4 shim),
changed runtime Lua 5.4 syntax compilation PASS, and 13/13 modified
baseline source blob IDs matched verified GitHub main P0507. Final
exact audit-bearing candidate and ZIP parity must be rechecked.
Static checks are NOT a client visual PASS. See P0508 evidence.

## P0505 — L-004 flight map containment audit (2026-11-21)

GitHub main P0504 `6e4ea974c14c1bca94be26ecdf302faf1fc8b932`
verified before changes, with actual P0504-manifest and version0.0.370-dev
in reconstructed baseline. Forever `0.0.370-dev` flight screenshots
12:37:27/13:05:54 and incident21941 show map outside painted shell despite
`hostResult=centered` and `scaleMatched=true`. Source arithmetic: map ends
x859/y680, host width820/height660, sidebar ends y680. Narrow P0505
flight-only 900x720 shell leaves map inset41/40; native 580x580 map,
route lines, native pin adoption, click scripts and fare controls unchanged.
New ordinary UIParent viewport guard fails open to stock when insufficient.
First candidate static sweep FAILED 361/366: five legacy checker contracts
P0381/P0408/P0443/P0448/P0449 rejected the P0505 heading prepended above
the CURRENT P0486 active checkpoint. Kept failure; corrected documentation
section ordering without weakening any checker, then required complete rerun.
Historical P0404 input contract, P0399 route guard and P0398 scale guard
must remain PASS. Full exact-candidate static suite and ZIP prewrite/postwrite
safety audit required before release; static PASS is not Forever PASS.
In-game route clicks, Goodbye, protected/combat and unknown parent shape
remain UNVERIFIED; L-004 PARTIAL. No client success claimed.

## P0501 — L-002 Quest stage dynamic child rebase audit (2026-11-20)

Main P0500 `e3eb5a7887858e6146fef184e5018fb368dd4fb8`
(tree `d4fb5794b4f94d54178bc8f70672f7e73e229d04`) verified;
actual-source P0498 and P0501 focused fixtures initially passed.
Candidate adds a bounded, independently protection-checked union of native
mouse children while retaining original pre-suppression alpha/input tokens.
The preexisting exact-identity checker initially FAILED because its
syntactic guard required an `or #current.mouseFrames` fragment; the
source was corrected to preserve that guard without weakening policy.
Full corrected candidate **362/362 historical Python checkers PASS**
(including the Lua source tests), no failed contracts. Verified Lua parse of
changed runtime and source-bound fixture; version parity and memory health
PASS. First extracted-ZIP (2276 candidate files) independently passed **362/362**
with Lua fixtures enabled. 16/16 payload checksums and byte parity,
transactional rollback, tamper refusal, and wrong-P0500-HEAD refusal passed.
Rebundled exact-final ZIP with this audit result is independently required
to pass **362/362** before delivery; no WoW runtime claim. L-002 OPEN.

## P0500 — Corpse compass / bag-slot backlog (2026-11-20)

Baseline GitHub main P0499 `c5f0aad8bcac8d152b5fc2cc95dfe771cf8b06a3`
(tree `e44f21e1e3e63263fa9e1567e83a7e8f1559d1ca`) verified.
P0499 client user reports action bars working well, no repeated error in
current play; scoped positive only, L-055 remains under observation.
L-058 corpse-marker runtime **UNVERIFIED**, L-059 bag-slot deferred.

**First candidate audit FAILED 44/361 historical contracts**, all due to
CURRENT.md/HANDOFF.md over-budget summaries, invalid `OPEN / DEFERRED`
issue ledger status, and removal of the required `# P0478:` handoff
marker while compressing. None was a reported compass-source failure.
The canonical status is `OPEN`, with deferred implementation documented
separately. Corrected both memory budgets and restored exact historic
markers; affected targeted checks PASS. Preserve this failure record.

P0500 changes only compass ordinary death/map source, addon-owned marker,
read-only bug diagnostics, version parity, durable memory, source contract,
and Lua fixture. Preserve standing limitations: no native map pin/input
mutation, no player exact HP, no extra OnUpdate or external spell data.
Corrected candidate with valid budgets/status and restored historical
handoff markers then passed **361/361 historical Python checkers** with
Lua fixture execution enabled (first complete clean rerun). A subsequent
safety review tightened corpse values to require positive ordinary
classification. Focused Lua/contract tests passed after this tightening;
The packaging smoke test first failed because its synthetic baseline
omitted new-path parent directories; a second attempt used the staging
root rather than the applier's configured root for rollback. Both were
**assistant test-harness errors**, not runtime or P0500 applier defects.
The corrected harness confirmed 16/16 ZIP payload checksum/parity,
16/16 rollback, tamper refusal and wrong-HEAD refusal. Preserve these
negative results. Full exact-ZIP checker run is required before delivery.

Require full historical Python checker suite including Lua fixtures,
changed-source Lua parse, source blob parity, ZIP transactional guard,
rollback/tamper/wrong-head refusal, and diff hygiene; actual tests must
be recorded here only after execution. In-client ghost visibility is not
implied by source tests.

## P0499 — L-055 secure action-root combat isolation audit (2026-11-20)

**P0499 R0 user-applier PREWRITE refusals (2026-11-20):** The first run
completed 359/360 checks and refused at P0499's contract because the
user WSL lacked a Lua interpreter. After the user installed Lua 5.4,
the next attempt reached 358/360 and refused on
`check_p0463_regression_repair_contract.py` and
`check_p0470_target_policy_contract.py`. Both invoked the unchanged
`test_p0460_selected_removal_source.lua`, whose extracted P0460 HUD
fixture no longer supplied the `hideCastCue` local that P0496 added to
`RefreshLiveWorldEnemy()`. Exact failure: `HUD-selected:166: attempt to
call a nil value (global 'hideCastCue')`. These are real PREWRITE failures;
the prior 360/360 assistant-side result did not exercise this Lua 5.4
path. The transaction made no tracked writes. R1 repairs the fixture
with an asserted addon-owned target cast cue stub and verifies the
selected-world takeover hides that cue; runtime HUD code is unchanged.
Do not count this repaired source fixture as WoW runtime validation.

R1 full corrected candidate audit: **360/360 Python historical checkers
PASS** with Lua fixture execution enabled using the system
`liblua5.4` test runner. The explicit P0460 extracted-source fixture,
P0463 and P0470 checkers all PASS. The runner uses real Lua 5.4
engine semantics; no checker was disabled or changed. All modified
production bytes remain identical to the R0 package. The candidate
archive must still pass exact payload hashes, rollback and baseline
refusal, followed by a complete exact-ZIP rerun. Runtime WoW behavior
is UNVERIFIED.

Baseline authority: GitHub main P0498 `40b020100373d4782ed312b0eff2c12075b46dbb`, tree
`bf4938b4674b91dd341aec93982a88d61c1dc88f`; all 14 modified
baseline source blob IDs independently matched the remote tree via
`git hash-object` on the reconstructed P0498 baseline. The final
candidate version is `0.0.365-dev` (Bootstrap and TOC in agreement).
The user-provided P0498 Forever session184 `0.0.364-dev` #19127 and
#19139/#19143/#19149 screenshots show repeated missing combat bars;
central driver registered but restricted SetAlpha execution UNPROVEN;
shared action policy could remain world/zero after combat entry.
L-055 reopened as REPRODUCED and remains OPEN. P0498's claim/quest
bridge, stock fallbacks, action bindings and original hover are unchanged.

P0499 adds six independent out-of-combat precreated one-root
`SecureHandlerStateTemplate` drivers while preserving the original
`ActionButton.CreateCluster` constructor and existing central 70-feedback
driver. One existing regen-disabled callback immediately requests the
combat policy but skips protected root writes during lockdown. Direct
restricted root-driver combat SetAlpha and OOC-only addon-owned ack
sampling are covered by the expanded actual-source P0491 fixture and
P0499 new contract. No timers, OnUpdate, native state inspection, secret
comparison, binding changes, or periodic reassertion were introduced.

**Pre-release failures retained:** the initial secure-cluster-template
prototype changed the historical P0216 cluster constructor signature;
`check_h3_completion_resource_focus_contract.py` FAILED and the
interrupted initial 360-check run was NOT PASS. The corrected candidate
keeps the old constructor and moves six secure state handlers to
independent owner frames. A release-review follow-up also caught that named state drivers must
be cached across module disable/re-enable; P0499 now reuses all six
original named frames and resets their acknowledgement markers on
re-registration. Expanded actual-source fixture checks identity reuse.
A first compressed CURRENT summary also
dropped an older P0492 marker; the P0492 contract FAILED in a targeted
check. Restored the exact historical marker within the strict
CURRENT <9800 and HANDOFF <8000 byte limits. Neither checker was
weakened. Two interrupted parallel full runs produced no complete
result and were not counted as PASS. The final corrected candidate was
then independently checked in a four-worker bounded audit:
**360/360 HISTORICAL STATIC PASS** in 173.1 seconds, no failures,
assistant-local audit log (not committed).
P0499 isolated direct-driver fixture, historic P0489–P0493 action
fixtures, P0381, P0498, memory and P0216 checks passed. Real WoW
combat verification is NOT part of these results. P0499 user applier
must repeat the full 360-check PREWRITE and POSTWRITE audit plus diff,
rollback and tamper-refusal safeguards before it reports PASS.

WoW acceptance is **UNVERIFIED**: confirm alpha 1/.85/.75 combat
without hovering and OOC0 with hover; no protected/taint errors;
validate addon-owned root driver ack after combat, and keep L-055 OPEN
if the bars still disappear or driver acknowledgement is incomplete.

## P0498 — L-002 verified Progress→Completion bridge; L-055 combat event evidence (2026-11-20)

Authority: GitHub main P0497 `4a3437ce2716ce6f449e6299640034f565571cdc`, tree
`ed9809900238cdb6cbe19e9803a2b06179708d05`. All modified baseline
source blobs verified against that remote tree; unchanged stock claim
restore-first invariants P0251/P0377 and P0382, P0389/P0390, D-048,
action C.4 and memory budgets read before patch.

Observed: Forever P0497 session183 quest88 #18896–#18905 progress
Continue / QUEST_FINISHED / QUEST_COMPLETE native restore precedes
completion-owned within same second. User reports subsecond stock flash;
timestamp does not prove which pixel displayed. Claim #18917 restore-
before-handler and #18918 held confirmed; claim behavior deliberately
unchanged. Single unrepeatable combat bars absence: #18858/#18860
`ActionContext.policyName=combat`, snapshot `state.combat=false`; no
causal attribution. L-002 OPEN, L-055 OPEN/INTERMITTENT/UNREPRODUCED.

P0498 proposal: copy no protected state or secret values, transfer only
the exact ordinary pre-progress native restoration token over matching
same-quest same-child-subtree Progress→Completion. Existing native claim
handler gets restored native mouse+alpha before invocation; unsupported
or changed state fails open. One-shot 0.05s abandoned-transfer release;
no OnUpdate/polling or native root Hide. P0498 ActionContext adds only
regen transition counts/ordinary owner policy+driver diagnostics, and
DevPanel incident selects them and the quest bridge outcome counters.

Assistant test evidence: actual-source `tools/test_p0498_quest_bridge.lua`
PASS: successful token adoption without restore gap, full
`HandleQuestComplete()` event orchestration, native claim full restore,
quest mismatch, changed subtree refusal, unsupported completion,
abandoned transfer timer fallback. Changed Lua parsed with texlua; memory
health initially PASS. Negative checkers explicitly preserved:
(a) initial `check_checker_version_policy` failed a hard-coded runtime
version in new checker; replaced with Bootstrap/TOC parity, targeted PASS;
(b) initial `check_p0381_integrated_gameplay_contract.py` rejected new
P0498 heading ahead of required `P0486` in four roadmap files;
restored `P0486` top and inserted P0498 note behind it, targeted PASS;
(c) initial complete historical run 358/359 FAILED at
`check_p0459_hostile_plate_skin_contract.py` after over-trimming CURRENT
`P0459`; restored marker within byte budget, targeted PASS. (d) the first parallel complete corrected-candidate run was 356/359,
with P0491/P0492/P0493 actual-source fixtures failing because their
standalone Logres mock intentionally had no developer-panel `TraceEvent`.
P0498 now gates optional journal calls on the journal method being
available; the addon-owned regen counters and incident snapshot fields
remain active. All three named historical checks PASS on targeted rerun.
(e) review of the exact live session183 event order exposed a deeper
functional error in the initial candidate: it armed the progress
bridge inside QUEST_COMPLETE, but QUEST_FINISHED had already restored
native presentation. That unshipped candidate could not cover the
reported flash. Reworked to arm on QUEST_FINISHED and validate/transfer
only on QUEST_COMPLETE, with mismatch/unrelated-event/timeout fail-open;
actual-source fixture now tests the observed two-event sequence.
None of these failures was an in-game result; no contract was weakened.

Corrected full 359-check historical audit: **359/359 STATIC PASS**
(five-worker isolated subprocess audit, 2026-11-20). Changed-source Lua
syntax and the actual-source P0498 bridge/claim fixture PASS. No static
errors remain after the recorded failed candidates and corrections.
Exact ZIP payload integrity: **18/18 hashes and candidate bytes PASS**;
transactional rollback, payload tamper, wrong HEAD/tree baseline
refusal: **PASS**. These tests were independently repeated against the
final archive before handoff; the full historical checker suite was
also rerun on the extracted final payload. No Git commit or push.
WoW client runtime: **UNVERIFIED**. Do not mark L-002 or L-055 PASS.

## P0492 — L-055 post-combat fade and incident evidence audit (2026-11-18)

Verified P0491 GitHub main `3f579042972f`/tree `9c14b663b0`.
Recovered its exact committed source from P0490 archive + P0491 applied
payload; selected remote blob hashes agree. Local 0.0.357-dev session176
#18277 combat reveals, #18280 OOC faded, #18282 OOC bars reappear;
user directly reports intermittent non-fade. P0491 remains L-055 OPEN,
prior P0489 fade/P0490 hover scoped positives retained. P0492 changes
only Context one-shot PLAYER_REGEN_ENABLED recovery, guarded Logres-owned
mouse-state sampling at the recovery event, and read-only actionContext
Report Bug fields, plus 0.0.358-dev version and durable memory/checks.
Secure driver `rest` remains inert so the P0491 held-hover regression
is not reintroduced; state and pet/stock/routing owners untouched.

Historical source and API audit: C.4, D-028, P0416, P0489, P0490,
P0491, secure-driver and version policy read before implementation;
no Blizzard mouse-focus, native protected visuals, timers, OnUpdate,
additional hit regions, or action/pet binding writes. New P0492 actual
source Lua fixture covers missed state callback, combat-exit regen,
stale and held hover, secret/unavailable mouse, driver unavailable and
pending-disable fail-open. First exact candidate full audit 349/353
FAILED: P0436/P0437/P0438 and P0456 require literal CURRENT historical
markers `P0425 visual PASS` and `P0454/P0455 secondary 50/50 VISUAL
FAIL`; assistant summary compaction removed them. The corrected
CURRENT restores both markers; all four named checkers PASS on direct
rerun. This was an assistant audit/documentation failure, not WoW.

Corrected exact post-transform candidate: **353/353 STATIC PASS**,
including all historical checkers, P0489/P0490/P0491/P0492 actual-source
Lua fixtures, memory and checker-version policy. Local package dry run:
16/16 payload SHA-256 parity, baseline source-hash checks, exact shadow
transformation, `git diff --no-index --check`, rollback restoration and
tamper refusal PASS. The inherited P0491 applier transaction and
P0492 verified HEAD/tree guards are retained. Final ZIP integrity and
exact candidate audit are rechecked after this audit note. The user's
actual checkout must independently run packaged PREWRITE/POSTWRITE and
`git diff --check` before commit. No WoW runtime PASS is asserted;
P0491 failure and all historical L-055 results remain preserved.

## P0491 — L-055 secure combat alpha / all-zero rest audit (2026-11-18)

User refinement during package audit: secondary and pet alpha 0.85 on
hover/combat and 0 OOC. Bar4 remains 1 on hover/combat. Original
P0491 package PREWRITE/POSTWRITE was interrupted as SUPERSEDED when the
request arrived; new 352-check audit and package tests are required on
new exact bytes before delivery. The corrected 85% source candidate
passed 352/352 STATIC independently; packaged applier gates still required.
No runtime PASS asserted.


Verified P0490 `054056b` exact Git tree `cdbe9bc` in isolated
reconstruction. Actual-source P0489/P0490/P0491 Lua tests reproduce
protected-parent combat write refusal and verify secure-driver recovery,
hover, feedback and fail-open. No new clickable or native UI owners.
Historical contracts updated only for superseded primary OOC0 and
explicit secure-driver setup; C.4, D-028, P0416, P0489, P0490 remain.
Initial complete candidate audit 298/352 FAIL: 54 older checkers all
rejected CURRENT.md byte length 9871 >=9800. Trimmed the new active
summary to 9791 bytes without removing old markers; second full
suite 352/352 PASS. A new held-hover/late-driver test then FAILED:
secure `rest` clobbered OOC hover. Removed driver rest writes; combat
transition remains secure, OOC/hover remains ordinary. All suites must
be repeated against the corrected final bytes. Third complete candidate
source audit **352/352 PASS**, including actual-source simulated lockdown,
held hover across a late `rest` driver event, P0489/P0490 fixtures,
C.4/P0416/D-028/historical and version policies. No test failures on
the corrected runtime candidate. Complete packaged PREWRITE/POSTWRITE,
rollback and ZIP parity are still separate hard gates.
Complete candidate suite, packaged PREWRITE/POSTWRITE, refusal, rollback,
diff hygiene and ZIP parity are hard release gates. No
WoW runtime PASS is claimed; P0490 combat FAIL preserved in L-055.

## P0490 — L-055 primary rest alpha and existing-button hover audit (2026-11-18)

P0489 main `fc821c3`/tree `face80a` reconstructed exactly from the
P0481 author baseline plus P0482–P0489 verified checkpoint payloads
and manifests; clean isolated Git tree matches remote, including modes.
User reports P0489 OOC fade looks good, scoped visual PASS. P0490
alters only addon-owned action/pet opacity, with secure-button HookScript
OnEnter/OnLeave; no new mouse hit rectangles, timers, targeting,
secure attributes/bindings or Blizzard presentation queries.

P0489 actual-source fixture updated to the new 0.5 primary rest and
60 primary+side sibling feedback frames; dedicated P0490 fixture
simulates individual hover, pet independence, combat, disable/re-enable.
C.4, D-028, P0416 and P0489 alpha-history checkers updated only for
new per-cluster value derivation; all layout, protected, source role,
stock fallback, version and secure-action constraints remain.

The first full audit **316/351 FAILED**: 21 historic P0350-family
checkers required explicit P0350/51/52 markers in CURRENT and 14 later
checkers required the literal `# P0486:` leading handoff prefix. The
docs-only compaction was erroneous; restored both and reran targeted
memory/version/P0350/P0416/P0486 checker contracts successfully.
The corrected candidate passed **351/351 STATIC** on a complete
independent second run. P0489/P0490 actual-source Lua fixtures, version,
CURRENT/HANDOFF integrity and history passed; no checker failures in that
run. A first isolated packaged PREWRITE/POSTWRITE passed 351/351 and rollback;
canonical `verify-zip` then refused an extra SPEC key `baseline_tree`.
This packaging-only schema failure must be corrected by retaining the
tree guard as a standalone constant and rebuilding the release ZIP.
Corrected exact-byte PREWRITE/POSTWRITE and staged verification remain
mandatory. This is no runtime PASS.

Release requires complete checker candidate audit and packaged ZIP
PREWRITE/POSTWRITE, wrong-baseline/dirty/tamper/collision refusal,
rollback, manifest, exact SHA and client DEFERRED declaration.
No client P0490 PASS; L-055 OPEN pending actual mouseover result.

## P0489 — Action + pet opacity and protected target deferral (2026-11-18)

Verified P0488 main `56fd671`/tree `81491bf`. Context world/PvP/
instance OOC positive opacity from C.4/D-028 superseded by explicit
user request; historical secure ownership and paging preserved.
Targeting death event automation refused due protected APIs; manual
user hardware action only. L-054 buff intermittent unresolved.
P0489 actual-source Lua fixture PASS; world/PvP/instance/combat,
pet alpha, 48 side plus 10 pet feedback frames, disable recovery.
First candidate audit 333/350 FAIL: 17 historical failures from an
incorrect new checkpoint-first marker or noncanonical issue status;
none was an action/pet Lua check. Corrected the first marker and ledger
status without weakening protected/secure behavior. Repeated complete
candidate audit **350/350 STATIC PASS**, memory/version/diff hygiene PASS.
Final ZIP, transactional PREWRITE/POSTWRITE, baseline/refusal/rollback
and SHA are independent remaining release gates. WoW UNVERIFIED.
See `P0489_ACTION_BAR_ALPHA_POLICY.md`.

## P0486 — L-030 quest flags source/evidence boundary (2026-11-18)

Verified main P0485 `4de75674a7b32377c2b46e054c3486cda27654b3`
(tree `a7ce0a0a97de15e54a219471917ec3a57b07bba2`). Forever
#17365–#17371 0.0.352-dev P0485 FAIL: NPC240 quest35 rejected
`conditional-quest-flags`, no quest icon, native0. Classic source
reports quest35 SHAREABLE flag8. P0485 fixture used nil instead of
realistic nonzero flag, hiding the veto. P0486 allows only documented
non-gating bits; preserves all prior current-state, secret and source
boundaries. New fixture tests both allowed combinations and forbidden
DAILY/UNAVAILABLE/unknown bits against actual source. Existing P0476–
P0485 negative records, visual and fallback contracts remain.

PREWRITE/POSTWRITE all checkers, Lua actual-source, manifest, ZIP diff,
refusal/rollback and SHA are release gates. Do not declare WoW PASS.
Initial P0486 evidence-literal checker REFUSED, then version-policy
REFUSED on a hard-coded `0.0.353-dev` checker assertion; corrected both
without changing runtime behavior. Frozen source complete audit
348/348 PASS, actual-source P0486/P0485 fixture PASS, syntax parity PASS.
Await transactional package suite; Forever remains UNVERIFIED.

## P0488 — restriction-release buff recovery audit (2026-11-18)

Verified P0487 main `8d2c525b93bb2542591a5fe43a4e85b97231d6d5`,
tree `7739657ba0236c079790101da622a40a096c69b1`, reconstructed
byte-for-byte from verified P0481 baseline plus P0482–P0487 final
payloads and manifests; local `git write-tree` exactly matches remote.
Read ledger L-051/L-052 and created L-054, session172 #17676/#17678
screen captures and owned incident fields before change. Failure is
post-restriction no UNIT_AURA source refresh after 40 secret skips;
ordinary rebuff restores six icons. P0488 adds only an event-based
out-of-combat source refresh followed by existing stock BUFFS-owner
reconciliation. No silent forced stock hiding or coverage claim when
secret/incomplete; no timers or broad hooks. Actual-source secret-first
fixture includes held restricted, completed refresh, native event order,
manual stock access and no rebuff cases. Previous P0468 and
P0137 secret/native presentation contracts remain unchanged.

All historical static checkers plus P0488, Lua source fixture, syntax,
exact file diff, packaged candidate PREWRITE/POSTWRITE, SHA,
wrong baseline/dirty tree/tamper/collision refusal and injected-failure
rollback are release gates. No in-client validation yet: L-054 OPEN.

First full suite execution windows stopped at 50 and 75 checks due to
execution limits, not a checker failure. Resumable candidate audit
completed **349/349 STATIC PASS**. P0488/P0468 actual-source Lua
fixtures, memory-health, version policy and diff hygiene PASS. No
client claim; transactional ZIP tests remain a release gate.

## P0487 — P0486 Forever scoped PASS, docs-only pre-handoff audit (2026-11-18)

Confirmed GitHub `main` P0486 `2c425251821ea983a033eb6cbf2d4b399eace500`
(tree `2747284339458b651260389f1243023b37860133`) and exact
Git blob parity for all ten existing documentation paths being edited.
Read L-030 ledger first, P0486 evidence, client Report Bug ZIP and
incident diagnostics. Session170 #17450–#17482 establishes quest35
eligible1/rendered1/native0, screenshot inference and Logres offer
quest35; no comprehensive false-positive PASS. P0483–P0485 failures
retained. P0487 changes documents only; no Lua, TOC or checkers.
Initial full audit **291/348 FAIL** only on legacy CURRENT/HANDOFF
byte budgets and active-patch heading continuity: P0487 was put first
while existing historical contracts require P0486 active. Compacted
CURRENT to 9,794 bytes and HANDOFF to 7,989 bytes, retained P0486
as active/first in CURRENT and HANDOFF. Second audit **343/348 FAIL**:
roadmap/ACTIVE/STATUS/PATCH_INDEX P0487 heading appeared ahead of
P0486; moved docs-only P0487 below P0486. No Lua, TOC, historical
checker, or gameplay behavior changed to bypass tests.
Corrected full source audit **348/348 STATIC PASS** (historical
contracts preserved), `check_memory_health.py` PASS with no warnings,
version policy PASS, and updated roadmap-order/handoff contracts PASS.
Package tests on verified SHA-256 payload: guarded wrong HEAD, dirty
tracked state, tamper and collision refusal all PASS; injected POSTWRITE
failure restores ten patch-owned files and leaves no manifest; canonical
scoped docs applier PREWRITE **3/3**, POSTWRITE **3/3**, manifest,
byte parity and payload cleanup PASS. Final source bytes are re-audited
after recording this receipt. No runtime code, WoW redeploy or generic
quest/future false-positive validation performed; L-030 stays PARTIAL.

## P0485 — L-030 sparse record false-negative audit (2026-11-18)

Verified P0484 main `3277132`, session168 #17282–#17286 deployed
0.0.351-dev failure. P0484 tests manufactured default zero for omitted
numeric fields; no sparse QuestieDB record was tested. P0485 uses a
tri-state optional getter and adds incident eligibility diagnostics, retaining
secret/unknown vetoes. New actual-source sparse fixture covers nil/empty,
failed/secret optional value, current/complete, level/race/class/prereq,
native priority and finite candidate limit. First independent audit **344/347 FAIL**: P0482/P0483/P0484
historical checkers required bold markers in CURRENT, omitted during
compaction. Reinstated those markers; no runtime/test relaxation.
Full static and transactional PREWRITE/POSTWRITE validation must precede
release. No WoW PASS.


## P0484 — L-030 quest35 native-source gap; conservative eligibility audit (2026-11-18)

GitHub main P0483 verified `24245ce`/tree `1724dcb`; session167
0.0.350-dev #17170–#17198 quest35 visible in greeting but compass
native offers0, QuestieDB nearby6, historical excluded6. Reopened L-030.
Reviewed P0337 historical false positives, P0483 source, QuestieDB's
public API/questMeta schema, P0481/82 lock invariants, safe source/nonsecret
rules and existing marker pools before changing code. No new user quest
interaction requirement and no Blizzard UI suppression. Existing QuestieDB
questStart X/Y remains historical; only an independently satisfied current
player-state model can promote a row, still lower precedence than native.

Assistant R0: old `read()` helper loses an ordinary Boolean `false`;
quest status checks would silently reject all eligible quests. Replaced
with a dedicated `readBoolean` and retested both false/true/secret. The
first edit script stopped on a nonunique Compass anchor, leaving only
candidate-local partial changes; repaired before any release/checkpoint.
Initial source audit: **346/346 STATIC PASS**, P0484/P0483/P0481 actual-
source Lua fixtures PASS, Lua parse PASS, version policy PASS and
`git diff --check` PASS. The `texlua -e` CLI invocation was invalid;
a standalone parse fixture was used instead. Frozen-candidate ZIP and
transactional PREWRITE/POSTWRITE tests remain mandatory before handoff.
No user checkout or GitHub writes. Static is not WoW PASS. See P0484 evidence.

## P0483 — L-030/L-035 native-gated quest and fast-turn audit (2026-11-18)

GitHub main P0482 `3bc6d19b8e5254e208c212d6cb6e159ffebc66fb`
(tree `41258b21bcee6f4371a17a14bd427370102c0f31`),
local exact Compass, QuestieDBNearby, ledger, P0337 checker blob SHA checked.
Reviewed P0337 historical-only false positives and P0476–P0482 positive/
negative runtime evidence. Session165 Marshal Dughan quest marker missing,
quest greeting available; root cause not proved for this particular NPC.
Only native-correlated historical rows may be promoted, and no new passive
quest API or polling is introduced. P0482 estimate/native thresholds stay.
P0483 source fixtures and full 345-check exact-candidate audit, Lua syntax,
version-policy, diff hygiene, guarded ZIP/applier PREWRITE/POSTWRITE,
refusal/rollback, staged-byte parity and hash are release hard gates.
Static success is not client PASS; L-030 PARTIAL, L-035 OPEN.

**Assistant R0 source-audit failure:** 337/345 PASS, eight historical
contracts REFUSED. P0235 pinned the superseded service-only quest index;
P0476 fixture extracted `add()` without its normal full-module bindings,
so new `ipairs`/heading-offer locals were unavailable; P0482 CURRENT marker
was omitted. No user checkout files or Git refs changed. Corrected with a
numeric heading loop, scope-safe addon-owned native-offer snapshot, the
updated bounded-index historical assertion, and restored P0482 marker.
R1 independent 345/345 STATIC PASS on that revision. Subsequently the
P0483 candidate added native-confirmed quest priority *within* the original
eight-NPC cap; R2 independently passed all 345/345 static checkers on that final runtime
revision. The published archive and generated applier require independent
PREWRITE/POSTWRITE, refusal/rollback and byte-parity checks before delivery.


## P0482 — Estimate-only 2/3yd lock; release gate (2026-11-18)

Baseline GitHub main `51bf50dd2c6d6d0ab57dbf91db52d1af2440f106`, tree
`d1405fcfb348796455cc4684bab3b55600f0a8ff`; author-kit baseline
verified before editing. L-035 session163 #16826 estimated lock at3.70yd,
prior session162/P0476–P0480 failure history preserved. Reviewed P0476–
P0481 historical compass contracts and exact-source fixture, owner/fallback
and protected restrictions. Native 3/4yd and quest 3/4yd remain; only
compass-estimated 2/3yd lock and its back-facing continuation narrow.
No new API/hook/timer, source reads or appearance changes. Version bump
Bootstrap/TOC parity required; no static PASS equals client PASS.

**R0 assistant candidate failure:** first full 344-check run passed 342;
P0450/P0451 historic handoff source contracts REFUSED because an overly
aggressive handoff byte-budget reduction removed the literal `# P0451:`
marker. No tracked/user Git files were changed; restored the marker
without altering runtime behavior. R1 all-check rerun required.
 R1 independent exact-source
**344/344 STATIC PASS**, 12-checker parallel execution, 0 failures.
P0481/P0482 actual-source Lua fixture and legacy P0476–P0480 fixtures
PASS. Static version policy and memory health PASS.


Release must verify exact post-transform candidate all checkers, Lua
syntax/source fixture, diff hygiene, ZIP/hash, canonical PREWRITE/POSTWRITE,
wrong baseline/dirty/collision/tamper refusal, rollback and manifest.
Results recorded in the package receipt and user handoff; client UNVERIFIED.

## P0481 — Probable NPC arrival lock

P0480 `037de4b` verified. Twelve current images individually inspected;
zero native snaps. L-035/user accepts probable arrival: explicit new policy,
not proof that P0476 floor failure is solved. Existing source/secret/popup,
visual/provider/3-4yd contracts reviewed. Add pure lock selection, exact
spawn identity, sticky focus and owned diagnostics; no new runtime sampler.
Full candidate/source fixtures, syntax/diff and canonical refusal/rollback
mandatory; client UNVERIFIED. Fresh deterministic Chat kit after push.

## P0480 — Passive native NPC proximity (2026-11-18)

Verified GitHub P0479 `7f6f2a2` tree `9ea76d4`. User reports P0479 still
not centering untargeted NPCs within 3 yards. P0477 proof source list had
no softinteract/nameplate, so P0479 retained original 3/4yd threshold but
could not trigger it in this use case. Add bounded event-observed nameplate
and native softinteract to ordinary-range proof, while preserving no-tilde
visual rule. API cannot enumerate every NPC or prove exact Z; no CVar edits,
new OnUpdate, protected reads, secret inspections or native handoff changes.
R0 audit 263/342: CURRENT/HANDOFF over byte budgets; shortened R1.
Candidate requires historical full static suite, Lua actual-source tests,
installer refusal/rollback and exact PREWRITE/POSTWRITE, manifest, ZIP parity,
git diff hygiene. Client P0480 UNVERIFIED. Any candidate checker failures
must be appended here as negative results.

## P0479 — Compass user-rejected approximation captions (2026-11-17)

Baseline GitHub `main` P0478 `71c12ad` verified and exact tree
reconstructed. User screenshot bundle #16561–#16569 rejects P0478
approx tildes/floor captions/dimming; L-031/L-035 OPEN. Runtime scope
only compass labels, planar-bearing continuity and read-only Report Bug;
no stock UI mutation or native quest/auras changes. Candidate static,
source fixtures, exact ZIP installer PREWRITE/POSTWRITE, refusal guards,
rollback, manifest/staged bytes and `git diff --check` are release gates;
WoW runtime UNVERIFIED. R0 full audit 339/341: checker-version pin and
historical P0338 helper-count assertion refused; R1 only fixes checkers.

## P0478 — L-035 screenshot-film driven map-only focus recovery (2026-11-17)

Verified P0477 GitHub main `2c5de81351e59c33538e4246af2494a4ad9ce582`, tree `a71fdca26a1f047101d9fbd55f82f0dcadb60fcf`; local exact reconstructed commit/tree match. Follow-up Forever 0.0.344-dev session159 screenshots #16476–#16482 show P0477 progressive near-NPC withholding and blank last focus. P0476 #16399 false floor-2yd is independent preceding FAIL; both retained in L-035. Code removes only P0477 early return, adds qualified map-only candidate/label/fallback/owned diagnostics, no native UI, nameplate, combat, or quest action changes. Actual-source Lua fixture covers angle, live-only snap, secret, map-only labels. Legacy P0476/P0477 static contracts adjusted to require corrected policy instead of a known failed invariant. **R0 full audit 339/340 PASS:** P0376 historical checker hard-pinned the original unguarded `local centered = questLinked and (...)` line, despite unchanged native quest snap semantics. R1 checker requires `questLinked and not uncertainNearNPC` with the unchanged 3/4-yard threshold and scopes the historic no-tilde assertion to the original native quest label (new provider map estimates are intentionally approximate). This is an assistant-side candidate contract failure, not a WoW runtime result. Full R1 audit and ZIP PREWRITE/POSTWRITE/refusal/rollback/staged parity required; client P0478 UNVERIFIED.

## P0477 — Correct P0476 2D-near NPC floor false positives (2026-11-17)

Verified P0476 main `033fffd` / tree `4b4658c` against reconstructed
byte-exact Git index (matching GitHub). Reviewed L-035/L-002 ledger and
P0476 evidence. Real Forever session158 incident16399 disproves
unconditional provider NPC centering: three candidate snaps and named 2yd
focus with multi-floor NPC stacking. Provider has X/Y only, no Z.
Candidate preserves native quest/waypoint and all stock UI. Add conditional
live NPC template-ID/range proof for projected NPC at <4yd **only
outside combat**, else hide misleading near glyph/label and report
addon-owned counters. No new polling,
protected frame readback or native mutation. P0476 checker/fixture must be
updated to enforce corrected behavior instead of reasserting the failed
assumption. First full candidate suite **339/339 STATIC PASS** (six checker workers),
including both actual-source Lua fixtures and history/version/memory guards;
no failures observed in that run. Independent ZIP/installer/rollback and
final exact-candidate rerun still required before handoff. Runtime P0477
UNVERIFIED.

## P0476 — L-035 identified service NPC 3/4yd and L-002 handoff provenance (2026-11-17)

Verified P0475 main `6447b501ecfc6ca20a75f1655732e3bf3f7ca494`,
tree `2c21f42affb66d7e06f1f3122cdf109a992cd5e7` by byte-exact
reconstruction from the earlier verified handoff and sequential P0472–P0475
payloads plus committed manifests (Git tree SHA match). Inspected D-048,
ISSUE_LEDGER L-001/L-002/L-034/L-035/L-043, P0376 compass hysteresis,
P0389 quest handoff evidence, stock preservation and the P0376 checker.

Changed only source-identified service NPC centering at <=3yd with <4yd
hysteresis, original quest-linked rule untouched; add Logres-owned quest
handoff counters/outcomes and Report Bug snapshot. No native presentation
frame readback/hook/suppression, new polling, quest claim or stock API write.
The actual-source Lua fixture passes known service 2yd/3.5yd/4yd, unknown,
secret, generic POI and quest-linked cases. Changed Lua parse and all
337 prior historical checkers remain mandatory.

**Assistant negative R0:** preliminary full run 336/338 PASS, REFUSED
P0456 and P0473 contracts because the shortened CURRENT omitted their
exact historical markers. R1 restores literal `P0454/P0455 secondary
50/50 VISUAL FAIL`, `P0456` and `P0473` without changing runtime source.
Historical targeted checks subsequently PASS. **R1 full audit 335/338**:
P0436/P0437/P0438 REFUSED because condensed CURRENT also lost exact
`P0425 visual PASS` marker. R2 restores that historic acceptance string.
No runtime changes from these audit corrections. Independent R2 full
candidate audit **338/338 STATIC PASS** (six checker processes; no failures).
The exact Compass source Lua 3/4yd fixture PASS; changed Lua syntax parses
under texlua. Source and Bootstrap/TOC version parity pass. Wrong HEAD,
dirty checkout, tampered ZIP payload and new-file collision REFUSED with
unchanged patch-owned bytes. Injected POSTWRITE failure rolled all owned
files back and left no manifest. Final ZIP applier PREWRITE/POSTWRITE,
full staged byte parity and SHA remain release gates. WoW runtime UNVERIFIED.

## P0475 — Docs-only backlog sync (2026-11-17)

Verified P0474 `e476b90`/tree `e50c3e0` using the exact Git index
source match. Reviewed AGENTS, CURRENT, D-048, settings/preferences and
issues L-014/L-018/L-027/L-037/L-038. Memory-only scope. The P0473
Forever FAIL remains distinct from P0474 scoped user acceptance; no
individual control acceptance or new runtime test implied. Initial independent R0 run: **320/337 PASS, 17 REFUSED** because the
condensed CURRENT removed historical P0425/P0442/P0454/P0461 markers and
the handoff no longer started `# P0474:` / contained P0473. This was a
documentation regression in the assistant candidate only, never applied.
R1 restored the historical anchors but yielded 335/337 PASS: older
P0448/P0449 contracts correctly require handoff to start with the active
CURRENT patch ID, while the P0474 checker still hard-pinned `# P0474:`.
R2 updates only the P0474 **static** checker to follow the active
CURRENT phase, retain `# P0474:` history and advance `# P0475:` handoff.
Historical quest source/binding assertions remain. Independent exact
R2 source audit: **337/337 STATIC PASS** (12 concurrent checker processes),
13 text paths staged byte-for-byte by the canonical guarded diff validator.
ZIP/applier PREWRITE/POSTWRITE acceptance remains a delivery gate; its
results are in the generated P0475 manifest. No WoW redeploy.

## P0474 — L-037 quest cycle header correction (2026-11-17)

P0473 `0679b09`/tree `ab73a726` verified; #16018 Forever 0.0.341-dev
user FAIL. Read historical F.6, P0473, P0126/P0343 and version policy
before change; P0473 actual-source fixture converted header0 to nil.
Corrected fixture reproduces refusal on unmodified source. P0474 skips
numeric0/nil only, keeps secret/invalid/cap safety and no unsolicited
supertrack mutation; adds category ADDONS to existing binding, leaves
unassigned. New checker and source fixtures required. Complete exact
candidate static suite, Lua parse, canonical ZIP PREWRITE/POSTWRITE,
refusal/rollback/manifest/hash/staged parity REQUIRED before handoff;
no WoW PASS. Initial R0 independent audit REFUSED 335/337: P0448/P0449
require handoff opening exactly `# P0474:`; R0 used `# P0474 L-037:`.
Corrected handoff; no runtime code changed. R1 independent full exact
candidate 337/337 STATIC PASS (12 workers, all real checkers). The
P0473 actual-source fixture using numeric0 fails against original P0473
and passes P0474; nil/negative/secret/refusal/preview/OFF variants PASS.
Changed runtime Lua syntax parse under texlua Lua5.3 PASS; no client
runtime or Lua5.1 result claimed. Release canonical builder plus
installer PREWRITE/POSTWRITE, refusal, rollback, manifest/diff and staged
ZIP parity are a hard handoff gate; final release only after PASS.

## P0473 — Focused quest cycling candidate (2026-11-17)

Exact GitHub P0472 main `79bfc5a` and tree `96712192` verified against local staged author candidate. Historical P0126/P0343 Active Quest and F.6 objective source contracts reviewed before changes; native quest mutation was previously prohibited. Only explicit focus mutation now permitted within one named Progress method; existing safety gates retained. Initial 336/336 checker pass and actual-source focus fixture PASS. Then added read-only Report Bug cycle counters, reset count when hidden, and source-enabled guard. Corrected exact candidate passed 336/336 checkers independently (10 parallel workers), 15 actual-source Lua fixtures, all three changed Lua parses under texlua (Lua 5.3), XML and runtime-version policy. Full canonical ZIP PREWRITE/POSTWRITE/rollback/refusal/manifest checks still required. No Lua 5.1 interpreter or WoW Forever execution; no gameplay PASS. Client UNVERIFIED.

## P0472 — Chat visible by default

P0471 `d35bb85` verified, tracked-only handoff hashes passed. Reviewed D-025,
P0469 checker/fixture, context and quiet-check contracts. Change only
initial manualOpen=true, retain session-only AUTO/SHOW, outbound entry and
native snapshot restore. Entire exact candidate static suite, actual-source
Lua fixture, version parity, ZIP PREWRITE/POSTWRITE, wrong-baseline/dirty/
tamper/collision refusal, rollback and diff hygiene are mandatory.
R0 334/335: new checker pinned version and was REFUSED; corrected to
dynamic parity, retaining legacy version policy. Final audit must rerun.
Runtime visual and Lua/taint recovery UNVERIFIED. See P0472 evidence.

## P0471 — Exact native target faction crest

P0470 `68a9ad3` verified; raw screenshot/fstack identifies target contextual
PvpBackgroundIcon. Read D-026, target transaction/P0360 diagnostic contracts.
Extend exact allowlist9->10, preserve all original entries/four child systems,
opaque restoration and OOC deferral. Complete candidate suite, actual-source
rollback/restore, syntax, canonical ZIP refusal/rollback mandatory before
delivery; client UNVERIFIED. No player/contextual-parent suppression.

## P0470 — Target decorations and neutral plate eligibility

P0469 `11458a0` verified. Read D-049/P0466, P0447, P0459, L-049/L-011,
P0334/P0345/P0447/P0466 and native aura owner contracts. No native payload,
secret inspection, anchor/owner churn or blanket suppression. Full exact
candidate, behavioral fixtures, syntax/diff and canonical refusal/rollback
mandatory before ZIP; client UNVERIFIED. See P0470 evidence.

## P0469 — Chat panel toggle

P0468 main `24790ed` verified. Read D-025, quiet/context/restoration,
P0358/P0361/P0409 contracts before edits. Preserve original nine mappings;
append Chat session override, reconcile Quiet Mode only. New actual-source
fixture covers policy matrix, failed restore, queued reconciliation and disabled
owners. Full exact-candidate suite/syntax/refusal/rollback required before ZIP;
source/static PASS does not establish client behavior, WoW UNVERIFIED.

## P0468 — Compatible aura grid candidate (2026-11-16)

Verified P0467 `d14a25a`/tree `3157407e` handoff and baseline; reviewed
historical P0137, P0175, P0183, P0195, P0196, P0218, P0332, P0364,
P0464/P0465 contracts and owner-safe fallback. Candidate expands only
compatible player/target/world aura capacity and four-column geometry;
keeps approved world appearance, 50/50 and name defaults. Exact candidate
full static suite, source fixtures and transactional ZIP refusal/rollback
are mandatory; WoW visual/combat/taint/restoration UNVERIFIED.

## P0467 — Chat procedure audit and discussion handoff (2026-11-16)

Verified P0466 main `d1b1cdd`; source0.0.335-dev unchanged. User reports
"works just as I wanted": defaults/names PASS scoped, L-049/L-050
RESOLVED-SCOPE; full combat/restoration variants unverified. Tooling-only:
cheap memory/parity preflight, deterministic tracked-only Chat bundle and
discussion-first prompt. Real329-check JSON author/apply roundtrip PASS;
new330-check candidate/package audit required. No WoW redeploy.
Evidence: `docs/memory/evidence/P0467_CHAT_WORKFLOW_AUDIT.md`.

No runtime files changed. Historical author/JSON/staging contracts reviewed.
New fast preflight preserves every real checker; one-command handoff has
deterministic archive/hash, privacy and refusal fixtures. Real baseline JSON
author/apply/receipt mismatch audit PASS; final330-check package/refusal/rollback
audit required. User Git remains read-only; no WoW redeploy.

## P0466 — Immersive names and saved world defaults (2026-11-16)

Verified P0465 main `c0ed39a`; user aura/HP appearance PASS scoped, keep it.
Session138 #14065 0.0.334-dev; new request: World Enemy ON by default,
screen enemy OFF, ambient names/titles hidden, selected names and current
combat Logres plates retained. Saved preference and reversible supported
client CVar policy; defaults honor explicit choices. No nameplate drawing,
aura or 50/50 changes. L-049/L-050 OPEN; P0466 client UNVERIFIED.
Evidence: `docs/memory/evidence/P0466_IMMERSIVE_NAME_DEFAULTS.md`.

Controller/native settings and target secure input/history contracts inspected.
329 exact-candidate and ten actual-source fixtures required, canonical
PREWRITE/POSTWRITE, syntax/diff hygiene, manifest/refusal/rollback audit before
handoff. Static/source PASS is separate from client UNVERIFIED.

## P0465 — Shared Logres world aura styling (2026-11-16)

Verified P0464 main `048eaed`, session137 #13986 0.0.333-dev.
User accepts positioning, rejects aura styling (L-028 OPEN). Latest image
is post-combat without active enemy; do not claim it proves the icon defect.
24 binds/releases,0 refusals; source used stock cooldown sweep and tinted
border, contrary to approved Sheet04. Share Logres passive frame/inset with
StatusAuras; native text duration/stacks replace cooldown widget. Accepted
HP,50/50,positions and ownership transaction unchanged. Client UNVERIFIED.
Evidence: `docs/memory/evidence/P0465_WORLD_AURA_STYLE.md`.

Full exact-candidate328 and transactional package audit required. Previous
eight source fixtures plus new style source fixture; client UNVERIFIED.
Historical source/API/safety gates reviewed before implementation. Only
P0464 cooldown consumer assertion evolves to approved duration text.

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

New source fixture and all historical tests must execute; full exact candidate
and applier PREWRITE/POSTWRITE checked before delivery. Candidate source PASS
does not establish runtime aura appearance. Historical failed experiments below
remain unchanged. Private fixture indexes protect user Git state.

### Measured release validation

327/327 full canonical exact-candidate checks and 8/8 relevant actual-source
fixtures PASS. New P0464 source fixture fails against unmodified P0463 (missing
PrepareWorldAuraOwner), confirming the test distinguishes this repair. Initial
author candidates refused on CURRENT/HANDOFF byte budgets; concise summaries
were repaired without weakening limits. No user-source writes occurred.
Final archive requires repeated canonical PREWRITE/POSTWRITE327/327, payload
parity, manifest, cleanup/diff hygiene, Lua5.1 runtime syntax, actual wrong-HEAD
simulation/tamper/dirty/new-path refusal and injected POSTWRITE exact rollback.
Final mouse-safety correction uses whole-list shown restoration, never alpha0.
Client UNVERIFIED; source tests do not establish visible icons or combat trust.

## P0463 — Aura/activation/tracker exact-candidate audit (2026-11-16)

Baseline main `b849955`; session 134 0.0.331-dev user regression FAIL.
Inspected historical P0441/P0442/P0447/P0450, P0459/P0460, P0461/P0462,
native refold and memory-size contracts before release. Reuse native aura
engine, move only positively unprotected lists with opaque point restoration.
Preserve accepted HP and fail-open stock fallback; no protected readback.
R0 author audit REFUSED 324/326: CURRENT lost the historical exact
P0454/P0455 visual-failure phrase and P0461 prohibited even a secondary
aura-list reference. Restored the failure phrase; revised only that obsolete
reference prohibition for the independently capability-gated layout helper.
Native alpha/data/unit suppression restrictions remain. P0462 visual status
assertion accepts the new client-unverified label. R1 audit also refused 324/326: restored P0456 historical CURRENT marker
and completed removal of all three obsolete list-reference prohibitions.
No user checkout writes.
Seven relevant actual-source fixtures PASS. Full candidate suite, Lua syntax,
canonical applier PREWRITE/POSTWRITE, refusal and rollback must pass before
delivery; measured results recorded below. Client visuals remain UNVERIFIED.

### Release audit results

Seven relevant actual-source fixtures PASS; all three new fixture files FAIL
against unmodified P0462, detecting the missing behavior. Protected tracker
post-handler is modeled from the public native wrapper contract; the model
does not prove client trust/taint execution. Lua 5.1 syntax covers all runtime
Lua. Full exact-candidate checker inventory is 326. Canonical applier audit
requires PREWRITE/POSTWRITE 326/326, exact payload/manifest/cleanup/diff hygiene,
simulated wrong-HEAD refusal and real dirty-source/hash/collision refusals.
Injected POSTWRITE rejection restores all fixture bytes and leaves no manifest.
All applier writes use isolated scratch trees/private fixture indexes. Actual
user HEAD, refs, index bytes and tracked status are checked unchanged.
Final package is rebuilt and this complete audit repeated before delivery.
Client visuals, protected aura-list availability and secure execution remain
UNVERIFIED. No commit/push or runtime deployment by assistant.

## P0462 guarded author audit (2026-11-16)

Authority: GitHub `main` `56861f56919f45f43499a6726f31f074d6c2a744`,
verified tree `af9acb51f6c910694f6fa2d988543c6c643fbc26`.
Exact user-supplied `LOGRES_AUTHOR_KIT.zip` archive SHA-256
`7ea36ae1bd0474c9e240996ef7ac3695e38fd8aa331417d276ab54141d3524d2`
reconstructed all 324 original checkers and sources, with metadata
and Git tree parity. Report Bug session 133 #13659/#13661/#13663 and
each of three screenshots inspected independently; visual aura FAIL
retained, selected/secondary HP PASS scoped. Issue L-011 PARTIAL and
L-028 OPEN.

R0 author-preflight **REFUSED 307/325**: 17 historical/current memory
and contract assumptions plus one pinned runtime version. R0 omitted
P0425, P0442 and P0454-P0459 markers from CURRENT; violated P0381's
active **P0462** heading and P0456's old pre-request build slicing.
The P0462 checker pinned a literal runtime version, contrary to policy.
These negative checks were not delivered to the user. R1 preserves the
historical source invariants and CURRENT markers, updates P0456's
contract to gate both builds behind ordinary OOC, uses dynamic version
parity, and adjusts the P0460 source mock to load the new helper while
retaining exact selected owner/removal coverage. The immutable selected/
secondary geometry, ordinary removal identity and native aura owner
remain unchanged.

Release gate: complete 325/325 exact-candidate checker suite and source
Lua syntax/behavior; verify the canonical ZIP against the same tested
candidate and test wrong HEAD, source/payload drift refusal, PREWRITE,
POSTWRITE, rollback and manifest. The user-side applier repeats both
325-checker passes. The author receipt binds exact package, ZIP and
baseline. No static or mocked PASS implies WoW combat, aura visual,
click or cast PASS; those remain client UNVERIFIED. Do not claim aura
crowding repaired merely because Blizzard lists remain visible.

## P0461 native aura fallback audit (2026-11-16)

Verified GitHub P0460 `edf37197` / tree `fe8063ed` and exact local
P0460 indexed tree match. Latest Forever #13580 reports HP/nameplate
PASS scoped, aura OPEN; 40 restricted index skips are not aura counts.
Reviewed P0449 native OOC engine, P0450 screen/nameplate competing
ownership, P0457 selected continuity and P0458/P0459 secondary safety.
P0461 retracts P0450 list-alpha suppression based only on native
container readiness. Historical checkers P0449/P0450 must retain their
secure/secret/API invariants while asserting stock aura preservation;
selected and secondary native health/cast/click remain unchanged.
Full exact-source checker, Lua behavioral test, syntax, diff, refusal,
rollback, manifest/ZIP parity, author receipt required before release.
Native icon appearance UNVERIFIED until Forever screenshot with aura.

## P0460 selected-removal identity audit (2026-11-16)

Verified GitHub P0459 `0cbc8cc7a9f9db14a308f9e24a556a66023e30ab`,
tree `64af7ead1f4ce638b3779c719a38d952edb310af`; local reconstructed
checkout has the same exact Git tree. Forever session 131 #13499
0.0.328-dev was VISUAL FAIL after brief success: selected 4/4,
secondary 3/3, no restoration errors, `unknown-attached-unit` removal.
P0459 selected target-query anchor stores no token, and every REMOVE
then detaches it; this is a verified source mechanism consistent with
capture, not client-attested per-unit event provenance. Reviewed
P0440/P0441/P0442/P0447/P0457/P0458/P0459 protected-state and historical
contracts. P0459 and P0456 roadmap-first static assertions were corrected to
require retained history rather than a frozen active phase; the P0456
check still insists on both historical visual failures and native
restoration contracts. No runtime safety assertion was weakened. P0460 adds ordinary HUD ADD epoch bookkeeping and fresh
ordinary target role matching. Native anchors, secret values, protected
click/auras/casts untouched; no timer/polling or blanket suppression.
P0459 multi-secondary owner remains unchanged. P0454/P0455/P0458 and
P0459 visual failures retained. Exact-candidate 323-checker suite,
behavioral mock, Lua compilation, refusal/rollback, ZIP byte-parity,
author receipt, diff hygiene are release gates, not runtime acceptance.
P0460 client UNVERIFIED, L-011/L-028 OPEN.

## P0459 appearance/aggro separation audit (2026-11-16)

Verified GitHub P0458 main `6739cf2e5033fc445f258648525b12b0297a0ae1`,
tree `fa02a20c1710e5c69d6b2d220434a3b3fb9e1d1f`; exact clean
repo reconstructed from committed P0458 manifest/tree. Forever session
128 incident #13250 0.0.327-dev source=deployed=capture: screenshot
shows Forest Spider Blizzard red bar next to selected Mangy Wolf Logres;
secondary 1 attachment/1 restore/0 active, 6 ordinary nonprimary
threat readings. Prior P0458 threshold equated threat loss to visual
teardown. The earlier source tests verified that wrong policy, not the
user-requested no-native visual behavior. P0459 separates read-only
threat from independently validated hostile/attackable appearance,
retains reversible native safe artwork suppression and preserves
native aura/cast/click controls, selected 100%. Historical checks
corrected where they demanded threat→visual detach/combat-end restore.
Native fallback remains for secret/unsafe/refused owner and pool
exhaustion: absolute no-native cannot be promised under capability loss.
P0454/P0455 visual FAIL retained. Full suite/behavioral/refusal gates
must PASS before distribution; WoW acceptance UNVERIFIED.

## P0458 secondary ownership lifecycle candidate audit (2026-11-15)

Verified GitHub main P0457 `ff860151de8c95dab99d177e2d4180011fd6da55`,
tree `ddfca65ddf835b8451aaf5b1772c0206daa22064`. Exact prior
indexed checkout and remote tree agree. Scoped source diagnosis: P0455
on the matching unit withdraws on any decision !=eligible; unknown/no
threat table causes repeated native alpha transfer, and the single slot
rejects another otherwise eligible unit. These are source faults, not
proof of future runtime PASS. The P0454/P0455 static tests asserted the
faults; P0456/P0457 asserted suspension as forever-invariant. P0458
rewrites those historical checks to preserve negative evidence and real
safety/opaque restoration contracts while allowing an independently
checked multi-owner implementation. Do not weaken secret/secure gates.

R0 isolated full suite REFUSED 265/321: CURRENT 9800 bytes (historic
strict <9800), HANDOFF >8000, and stale P0451/P0453 read-only
"50% DISABLED" assertions. R1 REFUSED 320/321: compacting the old
handoff lost the exact `P0379 R1` refusal marker. Both attempts were
scratch candidate only, with no writes to user/remote; historical
checkers were corrected narrowly, required markers and budgets restored.

Candidate: no selected rendering/refresh changes; read-only probe source
and independent role/GUID identity checks; 40 OOC-precreated noninteractive
50%/50% frames, per-unit native claim, separate decisions, ADD epoch reuse,
three bounded inconclusive events only with revalidated role+anchor+identity,
restoration quarantine, explicit pool/identity fallback. Report Bug adds
scalar counters; no polling/CVars/protected owner comparisons. Behavioral
source tests, syntax, full historical checkers, exact-package author receipt,
PREWRITE/POSTWRITE, refusal/rollback/diff/manifest and ZIP checksum must
all PASS before release. WoW Forever is NOT tested by this audit.

## P0457 selected continuity candidate audit (2026-11-15)

Verified P0456 GitHub main `267bb947` / tree `394d43b`. User's
P0456 Forever #12792 (0.0.325-dev) reports 0 secondary attachments,
selected 4 attach/3 detach, 7 target changes, 2 plate removals;
selected visual PASS scoped but no same-unit event provenance. Exact
source has Hide/ClearAllPoints/reanchor/native restore-and-claim on EVERY
successful selected refresh. New change only retains existing selected
ownership when an ordinary current-target eligibility/anchor query is
valid and no identity transition is established. Nameplate-added token
is reanchored if unknown/different; target change/removal, refusal,
combat uncertainty and OFF still restore. It does not compare any native
frame/secret, inspect opaque alpha, poll, or arm secondary. Historical
P0454–P0456 threat/native contracts and 50% suspension are retained.
R0 complete isolated source preflight was REFUSED 315/320: 5 older
roadmap validators require the P0457 CURRENT checkpoint to lead the
roadmap files, while the P0456 checker pinned its older first heading.
R1 moves the P0457 section first and updates the P0456 checker to
retain P0456/P0455 history while enforcing P0457 as active in
roadmaps and handoff. R0 never
modified any user checkout or produced a release receipt. Final exact
candidate full author-check, guarded PREWRITE/POSTWRITE, ZIP hash and
Lua syntax are required before handoff; WoW remains UNVERIFIED.
P0454/P0455 failures remain in ledger.

## P0456 fail-open secondary suspension (2026-11-12)

Verified main P0455 `9317229`/tree `364684e`. Forever #12628/#12630
current 0.0.324-dev, standalone Lua SHA `41a726d2e555f9999d742135db64eba4ad5a1b1fb99f5e92b12e20d4614b870b`.
P0455 runtime VISUAL FAIL; 22 unrelated updates ignored but 2 secondary
attach/detach and 8 selected attach/detach still observed. P0456 R0
AUTHOR REFUSED 318/319 due to lost literal `P0379 R1` handoff marker;
no user tracked writes or release receipt. R1 restores marker.
P0456 disarms
only secondary visual takeover while preserving selected UI and read-only
threat evidence. Static author-check and guarded apply separate from WoW.

## P0455 reported flicker investigation (2026-11-12)
P0454 pushed `1424fd740ad5be8d8ba32c2d09a7c967ec24ea2a` tree
`302f0a6b2ff77d305c5ea53716445dd2efdb7929`. Forever Report Bug
bundle `736787cb5ce5cccc89bfb304f7e09a2a441f286b18a42b63e244bb525c273600`
with standalone Lua `e78f11e15bd48ffcd4eb4ffb09170e92d676bbd7da120e11922376f718429f24`,
version/source/deployed `0.0.323-dev`. Session 119 incidents
#12547/#12549 show 5→9 attachments, 4→9 detaches, 4→9 restores,
0 failures, last `secondary-event-token-unknown`; visual flicker FAIL.
P0455 R0 author-check REFUSED 266/318 on historical CURRENT.md
9800-byte ceiling; no release receipt or user repo writes. R1 compresses
only active CURRENT summary; full exact-candidate recheck required.
Static and WoW outcomes must be recorded separately. Historical P0454 static PASS does
not override runtime VISUAL FAIL.

## P0454 author preflight (2026-11-11)
Initial R0 offline `author-check` REFUSED at 309/317: lost CURRENT
historical markers P0368/P0369/P0426/P0427 caused 7 checker failures;
new P0454 checker accidentally pinned a literal runtime version (1
failure). R0 emitted no release receipt and made no user repo writes.
R1 restores the markers and replaces the version pin with dynamic TOC/
Bootstrap equality. Retest the exact R1 package from fresh checked kit;
never credit R0 as PASS.


Verified main P0453 `7050f9c` tree `5fc10c8`, reconstructed
exact tree from P0452 author kit + checked P0453 payload and manifest.
P0453 Forever #12307 proves ordinary basic primary 2/3 even with
secret detailed values. P0454 one-secondary DEV-only 50/50 opt-in;
selected and stock fallback retained. Static preflight must run after
final edit and before releasing; no client PASS is claimed here.

## P0453 — Same-event basic threat source classification (2026-11-11)

Reviewed the P0452 exact main tree and P0451 #12124 negative evidence;
P0451 combined status/detailed source deferral cannot identify which API
is secret. Reviewed original P0432/P0440/P0451 source scopes, P0447–P0450
selected HP/aura/restore contracts, P0381 active-heading and memory-byte
limits, and P0452 evidence/ZIP integrity checks. The candidate modifies
only the event-time observer and scalar Report Bug diagnostic plus matched
runtime versions. No 50% renderer, Blizzard UI alteration, polling, secret
value inspection, lost fallback or change to accepted selected presentation.

R0 exact author-check REFUSED 313/316: P0436/P0437/P0438 historical
checks require `P0425 visual PASS` as one contiguous CURRENT.md marker;
line wrapping split it. R1 restores the historical marker. This refusal
occurred entirely in the scratch author candidate; no user/remote writes.

Final release gate: author-check exact R1 JSON against P0452 kit, verify
matching author receipt, complete static suite, syntax/diff, PREWRITE/
POSTWRITE and rollback/refusal tests. Tests executed/results are reported
separately in the handoff; no Forever PASS from static checks.

## P0452 — Recent Chat workflow reinforcement (2026-11-11)

Verified P0451 main 8a6732b088ffaf53431cd33d93cabbabeb61d0eb.
Audit ZIP bytes against their parents and pushed commits. Preserve scoped
P0450 acceptance and fresh P0451 negative threat evidence. Run provenance,
identity and index regression checks, full exact author preflight, guarded
pre/post checks, refusal/rollback and diff hygiene. No runtime-code change.
The manifest records actual checker results. See P0452 evidence.

## P0451 — Secondary threat source and historical-contract audit (2026-11-11)

- Verified P0450 `main` `55af0b9d18e0d93b146a8a4a1647daf21bd09d03` and source blobs (P0450 manifest exact SHA; P0440 probe checker remains in force). Forever session 113 #12040/#12042/#12044 shows selected visual PASS scoped, not aggro proof.
- P0140/P0432 historical global no-threat assertions apply unchanged in meaning to every original probe path; their P0451 exceptions are scoped to exactly one separately checked `ObserveSecondaryThreat` function. No source/content safety check is removed. The source retains exactly 96 loaded Lua entries.
- New separate `ObserveSecondaryThreat` reads **only** same-event ordinary nameplate unit tokens after P0440 access qualification. Threat status 2/3 and independent detailed tanking Boolean must agree, plus ordinary anchor/hostile/combat/player targeting. Secret, absent, contradictory or failed results never qualify; no token/frame is saved.
- No secondary frame creation, native mutation, aura/selected HP changes, hidden nameplates or periodic polling. Historical P0440 lifecycle checker still forbids threat APIs *within* its original observer; P0451 is a distinct evidence seam and uses the same event channel.
- R0 full author-check REFUSED **313/314** at the historical P0450 active-heading assertion, with no release or user checkout writes. R1 retains the original P0450/P0449 chronology while making P0451 the active heading; runtime P0450 assertions unchanged. No user/remote writes.
- Release requires exact candidate author-check with matching receipt, full static tests, rollback/diff, syntax and saved ZIP hash. Forever threat result remains **UNVERIFIED**; an event-level positive is not proof of stable aggro gain/loss or a 50%-scale renderer.

## P0450 — Native aura list and screen target ownership audit (2026-11-11)

- Verified P0449 pushed main `19050699cd474be0deb235777b678b3feec290dc` and tracked source. Forever #11961 shows world-native icons; two other aura copies remain. L-011 PARTIAL/L-028 OPEN. P0449 world visual PASS, duplication FAIL.
- Review: P0183 original renderer signature retained; P0443 matte ban, P0446 cast child, P0447 alpha restore, P0448 source, P0449 world AuraContainer and secondary gate preserved. P0450 adds alpha-only addon-owned screen/native *list* capability transfer and exact restore tokens, guarded refusal, no protected/secret inspection, native frame/cast/CC/input edits, CVar or polling.
- Release gate: exact JSON/kit full author-check and matching receipt, ZIP SHA/rollback/drift refusal and syntax/diff. No P0450 in-game PASS is claimed; all prior negative evidence retained.

## P0449 — Native aura world delegation audit (2026-11-11)

- P0449 R0 author-check **278/312 REFUSED**: historic P0183 exact native renderer source signature broken by refactor, and handoff exceeded the 8 KB bound. No user checkout or GitHub writes. R1 restores P0183 code verbatim, creates a dedicated native world container and compresses the handoff without deleting historical markers.
- Verified P0448 GitHub main `55f7cb7652c60e070dcf76a4d240fde22a60c76f`. User says icons unchanged; deployed session 111 #11882 records 40 rejected secret index probes, 0 ordinary helpful/harmful rows, 0 icons and 1 working world attach. P0448 runtime aura FAIL, not a request for more proof of that failure.
- New world child AuraContainer HARMFUL/HELPFUL setup is capability-gated before combat, within addon-owned parent at +/-25px; delegates restricted aura processing to native Blizzard engine. It never introspects native icon children or secret values. Native target aura fallback remains if unavailable. No changes to P0447 successful HP bar, decor restoration, target click/cast or secondary aggro.
- Native renderer READY alone is not a visual PASS. Exact full author-check and receipt, ZIP, rollback, static contracts and Forever run required before closure. Do not remove historical failure records or claim live safe operation from static checks.

## P0448 — World aura attachment refresh release audit (2026-11-11)

- R0 full author-check **309/311 REFUSED**, isolated candidate, no user apply: P0442 CURRENT marker lost and P0444 legacy aura renderer call absent. R1 restores marker and actual capability-gated legacy fallback. Preserve refusal; fresh full gate and receipt required.

- Verified GitHub P0447 main `dca2b0a971a3f91f2e9ee528783b38407e7667de`; P0447 source reconstructed from author-checked P0446 and P0447 patch payload; key blob hashes checked against GitHub. L-011 PARTIAL, L-028 OPEN.
- Forever 0.0.317-dev user's selected world HP visually PASS, native decoration handoff works; buff/debuff icons absent. Session 110: 3 attachments/2 restores, zero reported owner failures; last aura evidence target-absent, not a negative combat-source scan. Preserve uncertainty.
- P0448 only adds addon-owned event-time ordinary target source scan, HUD attach invocation, status/Report Bug counters, version parity and durable docs. No polling, secret reads, native aura/UI manipulation, alpha changes, cast/click/nameplate geometry modifications or 50% aggro promotion.
- Exact P0448 author-check and receipt, ZIP hash, apply/reverse, drift refusal and checker count are release gates. Forever icon population remains UNVERIFIED until user exercises natural target with ordinary aura.

## P0447 — Hostile eligibility and selective native-decor owner release audit (2026-11-11)

- Verified P0446 pushed GitHub main `4ad16a694f54cce96db2b72a59f500445b077a4d`. User says P0446 attackable-hostile test FAILED; screenshot `/logres worldenemy on` returns `not-hostile`. No claim of successful P0446 runtime acceptance; L-011 remains PARTIAL with native duplication OPEN.
- P0447 attacks two connected defects in one opt-in corrective experiment: strict reaction-hostile OR verified attackable/nonfriend/engaged target in combat; exact selected native name/health/level decorative alpha transfer (not native UnitFrame, input/cast/aura), full rollback tokens. Only safe ordinary/unprotected regions are eligible; any refusal returns to stock nameplate and existing screen-space target. 50% secondary disabled. No live taint or click safety claim from static checks.
- Required author-check of exact package and ZIP with rollback, drift refusal, all historical checkers and diff hygiene; user performs commit/push and Forever capture. P0443 rejected matte and P0446 runtime FAIL remain durable evidence.

## P0446 — World/screen target handoff audit (2026-11-11)

- Verified GitHub main P0445 `53d74f95d4665a8ac9f01e4ef2b437849c17c1f0`, source kit reconstructed from identical P0444 tracked Git tree plus matching published P0445 JSON and manifest. P0444 Forever session 108 incident #11645 screenshot: no black matte, target world attach 1, failures 0, duplicate native visuals and redundant screen target. User confirms black absent; P0444 other scenarios still untested.
- P0446 confines suppression to the **addon-owned screen-space target** after successful world Show (not its cast cue); on detach and failure, re-evaluates the ordinary target to restore the canonical fallback. Native plate, child, input, cast and aura state are not read/mutated. Remains an opt-in trial; no secondary aggro promotion. New bounded Report Bug handoff/fallback counters.
- Full exact candidate author-check and receipt mandatory; 309 static checkers expected after adding focused contract. No WoW behavior is claimed from a static check. Native visual duplication L-011 stays OPEN.

## P0445 — Native visual ownership investigation author audit (docs only; 2026-11-11)

- GitHub `main` exactly `2281af2b8480c8aef7443006ce115dcdeec5f7bd`; P0444 kit SHA-256 `3b140e365bca4489d80980359aa0e00b4efb2aed98023d0db376fb108d46eeab`; 308 source checkers. L-011 PARTIAL, P0444 Forever UNVERIFIED. P0442 positive attachment counts and native duplication, P0443 rejected black backing retained.
- `Logres/HUD/HUD.lua`, `Logres/HUD/WorldTargetProbe.lua`, D-042 and historical P0441–P0444 checkers reviewed. No new native mutation, owner inspection, alpha/reparent/CVar/hook, source, version, data schema or renderer changes. Keep all four P0444-first roadmap headings because P0443 history enforces this invariant. Only text/evidence/roadmap references and canonical L-011 PARTIAL row are changed.
- R0 **REFUSED 278/308** after the handoff heading both exceeded the historical <8000-byte budget and removed the exact `docs/memory/investigations/ISSUE_LEDGER.md` first-lookup marker. Thirty historical checks failed from these two documentation contracts, not runtime source. R1 targeted checkers then REFUSED 32/34 because CURRENT called P0445 the active checkpoint while four historical roadmap files still begin with P0444. R2 retains **P0444** as active until Forever runtime proof, with P0445 docs-only supporting evidence. No user/remote writes. Full exact rerun required.
- Release gate: run the kit's full `author-check` on exact P0445 JSON and deliver its matching author receipt. This is a docs-only checkpoint; checks do not establish Forever behavior. No client redeploy or new gameplay PASS should be attributed to P0445.

## P0444 — Transparent world enemy rollback audit (2026-11-11)

- Baseline: verified P0443 GitHub main `2bc9afc5cee537cc5d77be996da418d55c96a934`, tree `58a664d9100ab8f65bc82f8cfde72e1acffd8a1a`; clean, exact Git archive and 307 checkers.
- L-011 negative runtime: P0443 introduced a black 208x44 opaque backing; user reports black rectangle AND visible Blizzard native plate. VISUAL FAIL; no successful native visual replacement demonstrated. Historical P0443 outcome retained in evidence, do not hide or repeat it.
- Corrective scope: remove owned matte and failure gate; preserve unprotected owned frame, existing name/health and +/-25px aura positioning, ON/OFF/Status buttons, 122 registered actions, protected/native controls, default-OFF screen-space preference and target fallback. Native duplicate remains OPEN.
- Checker reconciliation: historical P0443 contract must preserve its evidence but no longer demand retaining a rejected visual; new P0444 contract requires transparent display. Four roadmap headings synchronized; original P0442 anchor/removal and previous P0425/P0426/P0427 markers retained. Canonical L-011 status PARTIAL.
- R0 exact candidate checker run REFUSED 305/308; the P0436/P0437/P0438 historical contracts required the verbatim `P0425 visual PASS` marker, which R0 split across lines in CURRENT.md. No runtime-source checker failed, and there were no user/GitHub writes. R1 restores that literal marker rather than weakening the three historical assertions.
- Full R1 exact-candidate author-check, Lua syntax/mock, diff hygiene and receipt binding required before release. P0444 Forever runtime UNVERIFIED.

## P0443 — Owned world enemy backing author audit (2026-11-11)

- Authority: verified P0442 GitHub main `32da2ec7547a77e07b6284d97366bb3f83412a48`, exact tree `5d3b18f377df02db971a37dc048114eb76ca21a7`; verified archive-derived baseline.
- L-011: Forever 0.0.313-dev session 106 #11479–11485: 2 combat attaches, 2 detaches, failures=0, overlapping Blizzard/Logres name and HP VISUAL FAIL; no proven taint or successful native replacement. Keep this negative result.
- D-042: never read or mutate native children, click surfaces or CVars. P0443 creates only one mouse-disabled owned opaque backing in the existing frame outside combat, shows/hides with that frame, preserving percent, cast cue, +/-25px aura lanes, screen fallback and original World Enemy ON/OFF/Status controls. If texture creation fails, refuse trial and retain fallback.
- Historical checker audit: preserve P0441/P0442 CENTER anchor, removal behavior, 122 registered actions, default OFF, all four synchronized roadmap headings, old historical markers in CURRENT, canonical L-011 PARTIAL status, dynamic version checker parity.
- Author R0 preflight (same runtime bytes): 307/307 unchanged static checker scripts PASS in the portable exact archive-derived candidate, zero checker refusals; all five runtime Lua syntax tests PASS; focused OOC/owned-matte/fail-open Lua execution mock PASS; scratch `git apply --check`, `git diff --check`, and clean baseline restoration PASS. R1 only adds this audited outcome and is rechecked in full before handoff. No user apply or WoW runtime result is inferred.
- Full final exact-candidate author receipt, SHA-256 and bundle integrity are required. P0443 Forever visual/cast/interaction remains UNVERIFIED; no native child mutation or production suppression authorized.

## P0442 — World enemy combat integration author audit (2026-11-11)

- Verified main P0441 `a300d229`, exact tree `03c9d8cd9986c6c9553082617299d8b1b7beefeb`.
- Forever #11396–11400: red Forest Spider, one successful addon-owned combat attach, zero attachment failures; screenshots show two vertically separated bars. P0441 is a PARTIAL live visual success; P0442 runtime unknown.
- D-042/L-011: retain native UI/interaction and screen-space fallback. No native child/CVar mutations, no guessed aggro, no polling, no secret inspection.
- New layout center + conservative event lifecycle + Report Bug/Phase H owned status; preserve historical P0441 source contract, developer panel controls, aura lanes and saved OFF setting.
- R0 exact-candidate author check REFUSED 298/306: L-011 status included illegal compound PARTIAL/OPEN and CURRENT compaction dropped P0425/P0426/P0427 historical markers, cascading into 8 old checkers. No tracked user or remote writes. R1 restores the legal PARTIAL status and historical markers; full rerun required.
- Full exact-candidate author checks, Lua syntax and git diff --check required before release. No GitHub writes; user stages/pushes.

## P0441 — Combat world enemy opt-in author audit (2026-11-10)

- Authority: P0440 `bec4038ebcf9faf7fb8534091e5cfd6075126aef` verified GitHub tree `4f27a68d41c94e9b51038cc89067798c95c69bcb`, exact reconstructed Git archive.
- L-011/D-042: #11161 target=12, secondary=17, combat anchor=29; no production attachment, secure mutation or aggro ownership proof. P0438/P0439 negative OOC path retained.
- Historical checkers: P0440 event-time read-only method and target-only P0432 payload-discard path unchanged. Existing P0438 World Trial and 122 panel action registrations unchanged. P0440 checker updated to retain historical section without pinning active roadmap heading.
- Runtime scope: independent opt-in World Enemy Phase H controls; precreated addon-only unprotected frame, target hostility/nameplate safety gates, guarded combat SetPoint attempt, real ordinary target aura lanes, scalar Report Bug. No Blizzard child or CVar mutation, no fallback suppression, no automatic startup. Secondary 50% disabled until confirmed threat.
- R0 rejected: full independent 305-checker candidate run returned 291 PASS / 14 FAIL. Every refusal was historical CURRENT/HANDOFF continuity for P0357, P0358 or P0359 after an overbroad CURRENT summary compaction. No remote/user tracked writes. R1 restores explicit markers and retains historical contract semantics; full exact-candidate rerun required.
- Release gate: exact post-transform complete checker suite, syntax, diff, matching author receipt required. Static success is NOT Forever protected or gameplay proof; do not advance on untested combat behaviors.

## P0440 — Event-time nameplate lifecycle author audit (2026-11-10)

- Authority: verified P0439 main `572c55826f86c2183b94497bb52cea5ee547474a`, tree `9b8f13883aa33b7929a104f24175c44cac4e7718`. Reconstructed its exact tracked tree from verified P0438 author kit + P0439 guarded package and generated P0439 manifest; no remote write.
- L-011/L-047 ledger-first triage: P0439 Forever negative OOC anchor with selected neutral/attackable wolf; P0432 combat anchor is read-only observation. D-042 prohibits unsafe combat mutation and requires fallback.
- Historical contracts: P0432 exact `eventFrame:SetScript("OnEvent", function(_, event)` and target-only payload-discard path preserved. P0367 WorldTargetProbe wrapper and 122 developer-panel registrations unchanged. P0438/P0439 old roadmap checks retain historical P0439 section without pinning active patch. No Lua/TOC entry inventory change.
- P0440 adds **separate** event-time read-only unit-token probe, guarded `includeForbidden=false` nameplate reads, conservative hostile player-targeting observation, Phase H view-local status and incident scalar fields. No production frame or verified aggro inference.
- Exact-candidate full author-check and checksum required; static success must not be represented as Forever combat proof. Capture failure/secret/unknown states and retain all negative evidence and screen/native fallback.

## P0439 — World trial via Report Bug developer panel (2026-11-10)

P0438 verified main `4fc6e8257e5597f4a91dbf88a44415eb1edd916f`,
tree `6dc2544fda892ec6745fb992bd48930c2467eb50`.
User could not read chat for slash-only trial input/result. L-047 OPEN:
this was a developer workflow failure, not a negative protected-anchor test.
P0439 keeps all 122 registered actions intact and places owned ON/OFF/Status
controls directly into the Phase H page-one action list. RunCommand already
routes output to saved scrolling developer-panel results. Right-click Report
Bug opens panel, left-click captures incident and scalar worldTargetTrial.
No nameplate mutation, release of fallback, live aggro or saved preference
change. Static checker PASS is not a client attachment result; test in Forever.

## P0438 — OOC world target trial gate (2026-11-10)

Baseline verified main `5437e810869459a472c7576c064d511060412037`,
tree `aa418e69b55d8238b14702f8ed03930d2f3387c5`. User screenshot
accepts P0437 100/50 fixture without gold line; normal fallback and P0438
live attachment are not yet visually accepted. The earlier P0432 runtime
proved *accessible combat anchor only*, with mutation deferred in lockdown.
No safe attachment PASS is invented from that observation.

P0438 adds a developer-only slash `worldtrial` trial (not saved, default OFF),
using the same owned enemy renderer and safe ordinary target aura lanes;
only a current hostile, ordinary, non-forbidden nameplate with a successful
hidden addon-owned attachment attempt can be used outside combat. Secure
state driver auto-hides the owned parent in combat, without Lua combat frame
mutation. It never alters Blizzard nameplates or suppresses screen/native
fallback; 50% secondary remains synthetic until separately confirmed. Report
Bug records reason, counts and trial visibility. If no OOC anchor exists,
DEFERRED is an expected result, not an addon failure. Explicit client runtime
validation is required for actual attachment, state driver and aura spacing.

## P0437 — Remove enemy HP underline (2026-11-10)

Verified P0436 main `2982b30745828267f54a3ecaf3ba06800bc72f10`,
tree `fdcc650671839b1c90e3adcae8689256b887f3be`. User Forever screenshot
confirms P0436 fixture alignment and live vignette are now visually accepted.
User rejects only the narrow gold rule beneath HP bars. The shared 100/50
fixture and existing screen-space target fallback each created a separate
46x1 decorative accent below the health bar. Remove both without changing
percent, cast cue, auras, frame positioning or any Blizzard-owned surface.
L-046 OPEN pending actual Forever retest. P0435/P0436 visual acceptances and
historical negative findings retained. D-042/L-011 remain DEFERRED for
unproven world attachment and secondary confirmed aggro. This source change
is not a runtime PASS; full exact-candidate author check and guarded apply
must be independently verified before committing.

## P0436 — Enemy fixture preview repair (2026-11-10)

Verified P0435 main `9df287e50925d41989e2d62dad0f7f51ca1e428c`
(tree `8ba29774830af11592029a8258c5228c311ce0df`). The user screenshot
shows 100/50 enemy preview graphics and V8 aura spacing visually acceptable,
but HUD Preview unintentionally simulates 30% player HP and the 50% aggro unit
sits above its combat row. The saved preference is visibly OFF. P0436 keeps
HUD Preview fixture-only and retains separate explicit healthpreview controls,
anchors the scaled aggro fixture to an unscaled combat-row slot, and shortens
an overflowing settings hint. No production nameplate attachment or live
aggro selection; D-042/L-011 remain gated and target fallback remains usable.

Static/Python mocked preview checks are not proof of in-client geometry. The
complete author-check exact-candidate receipt and WSL guarded apply remain
separate gates; Forever visual and preference persistence test UNVERIFIED.
No bug is silently closed on this source-only correction.

## P0435 — Shared enemy display author audit (2026-11-10)

Authoritative baseline P0434 main `d3ca9cce3ae404949c692ea7f1e1e23dda2d54e4`
verified against portable kit tree `1579d7635aa074cdd60926df7b98d999397c626a`.
D-042/L-011 prohibit production relocation until safe attachment is proven;
P0432 combat-only anchor availability is positive but relative mutation was
combat-deferred. P0435 constructs owned synthetic OOC selected-only and
combat selected/aggro fixtures, reuses the actual percentage bar and status
icon grid, and leaves screen fallback/native interaction untouched. The
new saved preference defaults false for both new and legacy schema-3 saves,
but its requested state does not suppress an un-replaced information surface.

Negative author evidence: R0 exact author-check REFUSED 298/299 when
P0425 historical visual-acceptance marker was accidentally omitted from
CURRENT.md. No tracked writes were made. R1 restores that marker and
requires the complete exact-candidate author-check to pass again.

Historical contract review: P0426/P0427 roadmap first-heading assertions
updated to preserve their historical formatting and prior heading, and P0238
preserves exactly two original option mutators plus the new third. P0347 keeps
schema=3, 96-file Lua inventory and short CURRENT. P0332/P0342 target status
still owns independent real harmful/helpful lanes and native fallback.

Exact-candidate Python checker suite, git diff hygiene, portable kit receipt,
transactional guarded apply and Forever runtime are independent validation
gates. Author-check result must be inserted here only if actually run; no
client test can be inferred from static validation. Test preview via Report
Bug right-click → P → HUD Preview ON/OFF; target/auras unchanged outside
preview. Real secondary identity/aggro remains unproven, no world attachment.

## P0434 — Portable exact-candidate Chat author preflight (2026-11-10)

Verified P0432 main `8a3815754a68d54a3e161675cb25cc08cbcf848e`.
P0433 title rejection and two further check failures reproduced without
tracked writes. P0434 validates portable and WSL candidate parity, refusal,
receipt binding and transactional apply. Preserve P0427's historical
compass evidence, the existing active roadmap relationship and the
developer panel's UIParent ownership. No WoW runtime code change. See
[evidence](evidence/P0434_CHAT_AUTHOR_PREFLIGHT.md) and the generated manifest.

## P0432 — Author preflight draft; NOT RELEASED (2026-11-10)

Pinned GitHub main P0431 `ee923bf172bafb1803cf8a5d3d53a7d9559edf8c`.
User established target-only nameplate out of combat and combat-only confirmed
aggro secondary policy. P0431 incident 10283 correctly captured no accessible
anchor at the one-shot capture time. P0432 retains event-time observed target
anchor evidence in bounded addon-owned scalar state, with combat/ordinary
source guards and no event payload inspection. No actual world attachment or
secondary aggro is asserted. All before-anchor occurrences must be unique and
candidate must pass ALL repository checkers in WSL before applying. This JSON
is a DRAFT, not an audited code ZIP. Local static checks / client P0432 tests
not run; never claim checker PASS or runtime PASS from this note.

## P0431 R1 — Debug and World Target capture (2026-11-10)

Verified P0429 main `d949f7db03ccc58bd8886fe4fbace98e659e30c6`.
Exact Chat draft passed review and refused 295/296 in an isolated checkout.
H.3 pinned the old click registration and handler signature. R1 keeps
native panel routing, the themed button and the left-click capture path,
and admits right-click panel access. P0427 stays active. The release
gate is the exact-candidate static suite, Lua syntax, simulated click
routing, guarded apply/refusal/rollback and diff hygiene. The generated
manifest records the actual checker results. Forever remains UNVERIFIED.

## P0428 — Chat workflow replication (2026-11-10)

Verified P0427 main `aef719b582c98ca60502734723287f64beaca0e6`.
Docs-only process checkpoint. Compare delivery files with their Git parents
and final commits, and check that CURRENT and the handoff remain within
their byte limits. Preserve the P0427 gameplay checkpoint and legacy issue
statuses. The guarded applier's manifest records the actual candidate check
results. See [P0428 evidence](evidence/P0428_CHAT_WORKFLOW_REPLICATION.md).

## P0427 — focused compass labels (2026-11-09)

P0426 verified main `32451c20b2a76bc6b689459251900c5e04b1fd6c`.
L-043 text is currently `Possible repair: <Name> · yards`; nearby source,
collision and current quest offer guards are independently correct and
must remain unchanged. Implement presentation-only service/quest labels and
update the historical format contracts. Test unknown names and distances,
real source-backed focused roles, preview path and exact protected/secret
behavior. WoW remains UNVERIFIED, and P0428 QuestieDB remains separate.

## P0426 — docs-only author audit (2026-11-09)

Verified P0425 `main` at `5af8d14b496f4d96cedc3e09fc3f4dc51a2d64b5`.
The P0425 scoped visual PASS and compass complaints are documented without
claiming merchant transactions, unknown quest-giver root cause, or installed
QuestieDB version. Official upstream v1.0.13 Forever asset digest was
independently verified. P0426 is docs-only; runtime files unchanged.
Historical issue statuses, P0381 roadmap headings, CURRENT/HANDOFF budgets,
full checker suite, diff hygiene and exact baseline hashes must pass before
handoff. No WoW redeploy needed. P0427 source change follows only after P0426
user push verified.

## P0425 R1 — prewrite repair after R0 refused

R0 user preflight returned 248/293 static PASS and REFUSED with zero tracked
writes: version-pin checker, three obsolete P0281 geometry tokens, and
CURRENT.md 9800-byte budget gates (plus P0425 design marker). The R1 archive
corrects these in the same exact P0424 baseline before any runtime change.
Never treat the R0 refusal as a deployed or runtime result.

## P0425 — pre-handoff diagnosis and scope (2026-11-09)

Verified remote P0424 main `80b46f49dd71feb3a499b1885499b82ce744a2dd`.
Attached Forever incident bundle contains screenshots 9547/9549 (merchant
stock/Buyback) and 9565 (trainer), client `0.0.301-dev`. Diagnostics show
merchant active with native tab/pager styling; trainer `shown=true` and
`last=live-native-parking-requested`, so the report is layout rather than an
observed training transaction failure. Only merchant tab and native buyback
item location plus addon-owned trainer geometry may change. Native controls,
scripts, transaction owner, restorations and HUD V8 must remain intact.
Full static suite and gameplay runtime remain distinct; recorded negative
check results are not silently erased.

## P0424 — Compact merchant layout pre-handoff (2026-11-09)

Author baseline: GitHub `main` P0423 `f283202db47ddee9e9c3c2d7ba2c95e5d6e68d00`.
The user accepted V8 HUD and requests less blank space in the live vendor.
Native MerchantFrame remains the transaction/input owner. A merchant-specific
profile in the shared trainer configuration compresses the merchant shell to
800×625; trainer preview and live seven-row catalogue stay 896×712. This
avoidance of blanket NPC window shrinking is deliberate. No protected or
secret reads, native transaction scripts, polling or camera APIs are added.
Static and in-game tests must be recorded separately. P0424 client pending.
Author negative: a P0422 marker lost during CURRENT compression caused a
291/292 static refusal; restored before full 292/292 PASS. A pre-handoff
applier Python string-quoting error was caught and fixed by `py_compile`; the
archive was rebuilt before any user delivery. See P0424 evidence.

## P0423 — pet/party frame versus pet-action bar correction (2026-11-09)

The user observed the P0422 pet action bar had been moved right, contrary to
intention. The approved correction restores that bar to P0421 X=9% while
retaining the allies/status frame at X=24% (+1% from P0421). This is a concrete
P0422 interpretation failure, not a new pet suppression regression. Historical
V7 and negative evidence remain. V8 alters only addon-owned `classPet` anchor;
pet controls, stock fallback, and secure routing must remain unchanged.

## P0422 pre-handoff audit (2026-11-09)

- GitHub `main` verified at P0421 commit `ac373444999aabc8309b212e746f213de9fb6384` before authoring.
- User accepted P0421 visually except for a final 1% right shift for the party/allies and pet-actions regions.
- Planned scope: change only V7 runtime centers for `allies` and `petActions`; preserve all action slots/bindings, P0417 pet suppression, and the P0420 read-only H.2 overlay.
- WoW Forever runtime validation is still REQUIRED after deployment.

## P0421 — approved whole-screen V6 refinement (2026-11-09)

Author-side candidate R0 checker attempt **280/289 REFUSED** because a
CURRENT.md compression lost nine historical marker contracts; no checkout
patch was issued. The restored continuity markers yielded 289/289 static PASS.
Do not treat the initial negative static attempt as a runtime failure or as
successful patch application.

User-uploaded 15-row P0421 map was checked against remote P0420 `bd55e34`
and source P0420 `Layout.lua`. The request's `from` coordinates are visual
center estimates: translate non-center semantic bindings via delta, not by
setting runtime anchor equal to `to`. Keep V5 as history and V6 as current
runtime authored map. Preserve all existing native and secure fallbacks, no
resize, no combat-time mutation or polling. Preflight must run every repo
checker including P0381/P0408 continuity and version checks; do not mark WoW
PASS from static reasoning. L-008 edge cases OPEN, L-009 live editing DEFERRED.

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

## P0418 — approved whole-screen map translation (2026-11-09)

Verified remote P0417 `bc91448`; read the new approved upload
`LOGRES_SCREEN_MAP_APPROVED.json` and the latest diagnostics before editing. The
pet regression is user-reported improved, but the only code scope here is the
approved H.2 whole-screen map: translate center-based coordinates into the
existing addon-owned anchor system, keep secure bar ownership and out-of-combat
repositioning, and extend the H.2 panel/overlay to the full approved set.
Report Bug may move to its own anchor, but native-access fallback remains. No
new secure state drivers, no Blizzard frame suppression broadening, and no live
action editing are introduced. Full static proof belongs in the author receipt;
WoW runtime proof remains separate.

**P0418 R0 PREWRITE REFUSED, no tracked changes applied.** The user ran the
exact SHA-verified archive `468d87a2...` and `tools/chat_change.py check`
refused 283/286 before mutation: P0381 required the active P0418 heading in
`docs/memory/roadmap/PHASE_H_INTEGRATION_POLISH.md`, P0389 still expected
Report Bug bound to nativeAccess instead of the now-authorized standalone
reportBug anchor, and P0408 transitively failed through P0381. R1 repairs
both independent causes: synchronize the active heading in the phase roadmap
(and `docs/ROADMAP.md`) and migrate the P0389 checker narrowly while retaining
LOW strata and stock native-access independence. Full exact post-transform
validation must pass before handoff. No P0418 gameplay was run on R0.

**R1 sandbox contract audit:** the exact reconstructed P0417 source edits passed
all 286 candidate `check_*.py` contracts (parallel per-checker audit), Python
checker compilation, `git diff --check`, and staged package-byte/manifest
verification against an isolated P0417-content test checkout. The test-only
checkout uses a synthetic local commit SHA; the distributed JSON remains
pinned to the verified remote P0417 SHA. Sequential `chat_change.py check`
and a separately attempted guarded apply exceeded this sandbox's execution
time limit, so those *complete wrapper runs* are NOT recorded as PASS. The
user-side guarded P0418 R1 applier must run the full suite before changing
tracked files, then verify the manifest and staged bytes. WoW UNVERIFIED.

## P0417 — P0416 pet native-access guard source diagnosis (2026-11-09)

Remote P0416 `d11b76a` verified; uploaded Forever incident 8609 read before
source changes. P0409 eliminated the native HUD PET dock button but retained
NativeSurfaceReplacement.Toggle("pet") and panel N. PetBarVisibilityTrial.Ready
still requires `native.buttons.pet`, which the referenced module does not
construct. Candidate removes only that obsolete condition and checks the live
pet-unit secure interaction plus the stock-toggle capability. The constant
secure visibility driver, combat/Edit Mode gates, PET STOCK restoration,
pet actions, keybinds and P0416 geometry are unchanged. Full static check and
WoW runtime acceptance are separate; L-008 stays OPEN.

## P0416 — Authored five-bar profile candidate audit (2026-11-09)

Pinned remote baseline `43efc89b8651d278630d48517fb6101ca4d14a74`
P0415 source; all user-requested coordinates and roles preserved in
`ACTION_BARS_V1.json`. Pre-read historical H.2 P0195 and ActionContext C.4
contracts before implementation, inspected `Primary`, `SecondaryUtility`,
`Context`, `Button`, `StockReplacement`, `MainReplacement`, and
`Integration/Layout` protected/ownership boundaries. Changed only the
geometry and role consumer paths, retained original 96 Lua entries and 12
slots per source, no saved bindings, no Blizzard target/pet modifications.
The two exact historical test assumptions superseded by user-approved layout
were migrated narrowly, with original constraints retained. No P0416 runtime
client proof is claimed. The full-candidate checker and exact applier/manifest
results will be recorded in the author receipt, not fabricated here.

## P0415 — Replace registrar collage with existing Quest/NPC option pipeline (2026-11-09)

Pushed P0414 main `ae151e6` installed Forever 0.0.291; session 70 incident 8350 showed the native parchment/name still inside the stretched service canvas. This is VISUAL FAIL under L-042, not a successful UI integration. P0413 and P0414 created a second surface instead of the existing QuestDialogue/OptionSession/OptionList path. User explicitly rejected that design. P0415 removes the live native-geometry skin and routes registrar service labels through the accepted NPC option view with source revalidation, existing service lifecycle and specifically authorized reversible whole-root parking. Blizzard keeps the original purchase and registration scripts. Native purchase/edit/cost form remains stock as safe fallback; full form replacement is still unverified. No transaction is tested or asserted. WSL static checks and Forever behavior remain UNVERIFIED pending test. P0415 R1 author-preflight REFUSED 278/283 (historical version policy, canonical ledger status, P0317 visual contract and new P0415 proof marker); R2 repairs these and gates shared Dialogue dismissal on registrar stock restoration. A passing independent author receipt is STATIC only. See `docs/memory/evidence/P0415_REGISTRAR_OPTION_ADAPTER.md`.

## P0414 — Guild registrar visual failure candidate (2026-11-09)

Verified P0413 main 478752d and source, P0413 XML/native boundary, screenshot incident 8259, issue L-042 and historical retained P0413/P0393/P0394 merchant controls. P0414 edits are restricted to reversible native-presentational capture (button positions, native label RGBA, specific cosmetic chrome); old transaction scripts unchanged. This ordinary Chat JSON undergoes user-side complete `chat_change.py check` shadow testing and rollback before apply; assistant-side full checkout suite unavailable and **not claimed PASS**. Synthetic source anchor and local syntax checks only. Runtime currently P0413 **VISUAL FAIL**, P0414 UNVERIFIED. No code ZIP is delivered.

## P0413 — Native-backed guild registrar handoff (2026-11-09)

Verified GitHub main P0412 `2032904`; P0411 R0/R1 failures retained in P0413 evidence. P0412 runner accepts exact line-start fragments and retains resulting LF. Candidate keeps the original 96 Lua and 122 developer-panel action inventory, 40 P fixtures; merchant preview builder remains isolated with the original three handlers. The new registrar fixture uses the same painter as live source. GuildRegistrarFrame/classic named children are from upstream Classic source; their presence/protection in Forever is UNVERIFIED. All guild operations stay in native handlers, with source/parent ordinary gates, out-of-combat reversible anchors, alpha and button styling. Fallback is stock on unavailable/secret/unsafe shapes, never a blanket UI hide. New checker is dynamic-version parity only and covers these boundaries. Full `check_*.py` suite, Lua compilation, real WSL runner and WoW runtime are pending WSL/client; no assistant-side full-suite or in-game PASS claimed. If the preflight refuses, no apply or deployment is authorized.

## P0412 — Accept exact Chat fragments and prevent stale author checks (2026-11-09)

Exact P0411 and R1 replay isolate a fragment-format failure and four candidate failures. P0412 repairs the authoring and checker boundaries. Release gates cover R0/R1 byte parity, revised diagnostics, historical scope, version-policy refusal, actual isolated package application, rollback and deterministic ZIP. No runtime changes.

## P0410 — Verify exact Chat package staging (2026-11-08)

Verified P0409 R0/R1 replay and exact final main payload parity. The original 276/278 refusal and two-file first-commit omission are separate failures. P0410 gates cover checker reference hints, exact staged paths and bytes, manifest parity, the historical incomplete commit, guarded apply, rollback and deterministic ZIP. No runtime changes.

## P0409 — Ordinary Chat JSON candidate preflight (2026-11-08)

Verified exact P0408 GitHub main and read P0408 Chat workflow and original source handlers. Native/pet/Report Bug static safety contracts were inspected; P0409 revises historical requirements only where HUD buttons were intentionally retired. The package's new focused checker covers exactly nine actions, HUD hit regions, panel routing, fallback and screenshot. **Full exact-candidate suite, Lua compilation, transaction/rollback and ZIP SHA cannot run against the full GitHub checkout in this Chat container; no full audit or WoW PASS is claimed.** The first executable gate is `tools/chat_change.py check P0409.logres.json` in WSL. If it refuses, no apply, deploy or commit is authorized. This is a JSON change package, not an assistant-side code ZIP handoff.

R0 WSL preflight **REFUSED 276/278**: `check_h3_visual_fidelity_contract.py` assumed HUD dock styles/clicks and `check_interaction_native_contract.py` assumed the `"CAST"` label remained in NativeAccess. This was an incomplete historical audit; the check stopped before any apply. R1 scopes these two checker requirements to panel routing, existing Theme art and original cast-source/refold invariants. Full R1 checker/runner/rollback/WoW status remains **UNVERIFIED** until WSL runs them.

## P0408 — Prevent stale Chat patch checks and enforce runtime opt-in (2026-11-08)

Verified P0406 main and replayed the exact rejected P0407 package. The original prewrite stopped at 276/277 with zero tracked writes. P0408 removes the frozen current-checkpoint requirement, preserves historical guards, reports full local check results and requires runtime opt-in. Validation includes the original candidate with only the repaired checker, a future-heading regression, runtime refusal, exact P0408 suites, ZIP parity, rollback and Git whitespace. No runtime changes.

## P0406 — Logres checkout context and one-command Chat changes (2026-11-08)

Verified P0405 main. The ordinary Chat handoff failed before any diff reached the builder. P0406 replaces manual diff assembly with a strict text-change package and a scoped local receipt. The new runner reuses the existing builder, checkers, prewrite shadow, rollback and manifest. The first candidate was refused by the checker version policy because a new fixture used the live TOC version. The fixture now uses a synthetic version. The local pilot exercises the real runner, exact ZIP parity and refusal cases. The user runs ordinary Chat. No runtime changes.

## P0405 — Deterministic Chat-to-ZIP builder (2026-11-08)

Exact P0404 main verified. P0405 covers text diff staging on the baseline archive, explicit allowlists, deterministic ZIP bytes and a self-contained guarded applier. The pilot uses the builder's own reviewed tools-and-memory diff. Gates cover unsafe input refusal, two identical builds, full checker runs, checkout guards, rollback and exact manifest. No runtime changes.

## P0404 — Centered flight master with native pins (2026-11-08)

P0403 main verified. Incident 7173 anchors the native child shape. Guard all known native input before mutations, preserve anchor tokens and original click scripts, and fail open to the readable flight layout. The initial 97-entry TOC caused historical source inventory checks to fail. The native host adapter now stays scoped within the existing flight load entry. Exact source checks, all Lua compilation, flight replay, guarded ZIP apply, rollback, manifest and Git whitespace are the local gates. Client centering and paid travel remain unverified.

## P0403 — Late acceptance during quest progress and rewards (2026-11-08)

Baseline P0402 e8be49d786e0468de8acc49de9996765ba46b294. Session 60 establishes that the preceding acceptance removes a different, already-owned stage. The existing guarded acceptance dispatch retains only that stage, with no new native calls, capture, timing or presentation owner. Pre-handoff gates cover the event replay, exact suite, Lua compilation, applier baseline and payload refusal, rollback, manifest and Git whitespace. Forever runtime remains unverified.

## P0402 flight child inventory audit (2026-11-08)

P0401 bcb7353b9c254f68387a63cc5d80b242a147411b verified. Incident 6641 confirms live recovery and the retired host's first refusal at 20 versus eight children. Inventory uses the same captured child list, checks ordinary and unprotected status before any additional reads, copies only selected scalar metadata to Report Bug, skips the exact cached addon art and leaves descendants unchecked. The recovered presentation and native actions retain their previous behavior. Exact gates cover Lua compilation, all static checks, simulated 20 child shapes and bounded refusal, isolated actual apply, rollback and Git whitespace. Client inventory and centering remain unverified.

## P0401 flight recovery audit (2026-11-08)

Verified P0400 fc6c352f63782accbc3ef91fc488996aae2eb12e. Incident 6551 proves capture refusal before writes, with oversized stock fallback. Recovery uses the existing flight controller, shared merchant presentation and catalogue, and original route input guards. Removed speculative reparenting and failed reposition hook. The read-only diagnostic replays named capture capability checks with opaque throwaway tokens and keeps the diagnostic separate from presentation policy. Final gates cover exact static suite, TOC Lua compile, mock probe refusal with recovered map and list still usable, guarded isolated apply/rollback, manifest and Git whitespace. Centering and client acceptance remain open.

## P0400 flight host audit (2026-11-08)

P0399 706e7c13333b3c1cfcb53df9b19cc474b4d6cad0 verified. User screenshot confirms route list/fare and failed centering. P0400 replaces the unsuccessful live SetPoint hook with a separate UIParent-owned host. Exact unprotected map texture and route-map container are adopted with reversible parent, anchors, size, frame strata and level. The stock frame stays in its manager, with its own and close-button mouse regions disabled during the presentation. Extra interactive child shapes refuse. Exit hides the host even if native restoration must wait. Guarded native farewell and route click retained. Final gates cover static suite, compilation, mocked native root relocation, native clicks, restoration and isolated ZIP rollback/real prewrite/postwrite. Client verification pending.

## P0399 route-list audit (2026-11-08)

Verified P0398 bc560a5953d117d668eccfb484808720cd376f37. User screenshot shows readable normal scale and stock top-left anchor. Source-proven native left placement gets a scoped secure posthook on TaxiFrame SetPoint only. Original geometry restoration is reentrancy-guarded. User-initiated sidebar route dispatch revalidates the ordinary offer and its original native pin. No direct taxi transaction API or synthetic route ID. Exact candidate gates cover historical checks, Lua compilation, mock reanchor/selection/fare refusal and native handler, rollback, actual isolated PREWRITE/POSTWRITE and whitespace. The initial suite caught a historic name-read checker still requiring the old hover-local variable; it now checks the actual catalogue read. Client unverified.

## P0398 flight scale audit (2026-11-08)

Published P0397 8d9588aae6cad9a6a620e7b66ccdf1603fd6fdc2 verified. The user screenshot shows live taxi integration but oversize clipping and dim text. Original scale was not measured. P0398 normalizes only a guarded UIParent-owned TaxiFrame and verifies effective scale before showing Logres art. Original stock scale and anchors are restored in reverse mutation order, including on refusal and rollback. Readable header and sidebar art uses a mouse-inert foreground away from the original map input. No loaded module, preview registry, route transaction or camera change. Exact checks include full historical suite, Lua syntax, simulated 1.9x inherited scale with original token restore, rejected effective-scale match, isolated real apply, refusal/rollback and Git whitespace. Forever remains unverified.

## P0397 flight window audit (2026-11-08)

Verified published P0396 959795568e24aaa2108d16dc25bf28feaeab4180. User approved end-to-end flight presentation within Logres. P0272 establishes observed Classic TaxiFrame metadata. P0397 uses named stock map, click and lifecycle with the shared merchant anchor and Goodbye styling. One module and one inert P action bring source inventory to 96 Lua and 40 previews; historical exact counts updated without dropping existing actions. No camera or travel API dispatch. Gate release on actual historical check suite, TOC syntax, simulated layout/route hover and native click identity, fallback and rollback, exact guarded apply and whitespace. Client visuals and travel UNVERIFIED.

## P0396 merchant chevron audit (2026-11-08)

Verified published P0395 fabc155f09b30e4d790214b8cab217e2a2f5d807. Screenshot and user report confirm one tab label. Scope is the existing quest chevron painter plus the merchant page controls and inert preview. Original button scripts and page count text are retained. Native enabled/disabled hooks update addon-owned texture colors. Optional art is captured for the pair before writes and restored on all existing merchant exits. The exact candidate gates include all static checks, Lua compilation, mock native paging and boundary state/fallback, isolated real PREWRITE/POSTWRITE, guarded source/ZIP refusal, rollback, manifest and Git whitespace. Forever runtime is UNVERIFIED.

## P0395 single-label merchant tabs audit (2026-11-08)

Verified P0394 main cc25d7db22d38eab1fe390f8b6dc2b5eafd478bc. Incident 5829 session 50 shows duplicate Merchant and Buyback labels in the real merchant, with P0394's styling active. User-reported scoped sale and buyback PASS recorded separately. P0395 removes live duplicate text construction and native label fades. Fixture labels remain. Layout preserves native tabs, stock transaction handlers and their safe fallback. It renders only the selected accent beneath native tab text. Exact audit gates cover historical and new static suite, Lua compilation, simulated native text identity/alpha, preview labels, native clicks and stock fallback, and an isolated real apply with refusal, rollback, payload/manifest and Git whitespace checks. Client validation pending.

## P0394 merchant Goodbye audit (2026-11-08)

Published P0393 eb940936ec1edee237da023da2c967bc02b85d19 verified. User screenshot captures merchant layout and native split picker, not completed transactions. P0394 retains native button scripts and applies reversible artwork and geometry to the named close, tabs and page controls only. Preview shares Goodbye and tab art. Unknown native region, protected state, or capture failure preserves the stock surface. The original quantity dialog remains native. The exact-candidate audit covers full static suite, Lua syntax, lifecycle simulation with original click handlers and token restoration, isolated real PREWRITE/POSTWRITE apply, dirty/incorrect source and payload refusals, rollback, manifest, whitespace and checksum. Client acceptance remains UNVERIFIED.

## P0393 trainer-style merchant audit (2026-11-08)

P0392 e431643adcd640fd1239a771f500b5c3888e813c verified on GitHub main and clean WSL tracked checkout. The user's P0392 screenshot rejects style and placement. This revision directly reuses the trainer shell configuration and handles the original merchant frame and children as native layout targets. The native merchant XML/Lua shows the same item button for normal and modified clicks, including quantity split and confirmation. The NativeServicePlacement trial and P0393 frame layout are mutually exclusive. No new Lua entries, gallery actions or transaction APIs. P0392 transaction boundaries remain enforced by the historical checker. Restore captures original native anchors, size and decorative alpha only as opaque tokens. Full preview is inert. This audit excludes visual correctness and feature availability in the Forever client.

Assistant exact candidate gates: every repository checker, all TOC Lua compilation, merchant lifecycle simulation, a clean-head apply in isolation with real prewrite and postwrite suites, Git whitespace checks for tracked and new files, exact payload hashes, ZIP integrity, wrong-head/source/payload refusal and byte-preserving rollback on injected failure. The Lua simulation checks the trainer anchor, stock controls' original input scripts, modified anchor restoration including opaque tokens, native hide, manual stock toggle, preference changes, protection refusal, combat, resize and fallback. The initial refusal harness matched lowercase text against the real uppercase dirty-checkout refusal. The harness was corrected and rerun; the applier itself refused before writes. See the P0393 manifest for the applier's measured outcomes. L-003 remains deferred pending client acceptance, with NPC flash L-002 separately open.

## P0392 merchant catalogue candidate audit (2026-11-08)

Baseline is verified GitHub P0390 main 6e1495913edd7434a8c3134e219f28fa32e61628 and exact, originally applied P0391 source and receipt. P0391 observed results and deferred NPC flash are recorded in the P0392 evidence. Scope is one independently loaded merchant catalogue module, one P preview action and one explicit per-visit command. The release adds one Lua module and one gallery entry, bringing totals to 95 Lua files, 39 previews and 121 actions. Existing exact inventory guards were updated to those totals and historical gallery checks retain the named original actions. D-046/P0256 preview routing and D-047 native vendor ownership are release gates. Existing frame placement and parked quest/trainer controllers are outside this scope.

Initial static pass found old gallery and inventory totals. The first Windows check also hit scratch-directory permission failures. WSL then found an architecture test's synthetic extra-preview count was now valid. It was corrected to derive an excess of one from the current inventory. The complete candidate was retested using the WSL repository suite. The Lua simulation is limited to the shared renderer, two source shapes, paging, fail-open handling and event lifecycle. The final WSL audit also compiles all TOC Lua files. The isolated applier test verifies the original P0391 receipt and content guard, real prewrite and postwrite checker runs, refusal and rollback, Git whitespace and exact payload hashes. WoW client remains UNVERIFIED and the merchant/flight ledger gates remain open.

## P0387 assistant exact-candidate audit (2026-11-07)

P0386 remote baseline `68232a43ac497690f6dad8d41f251f66b899fc88` verified. All 14 patch-owned old Git blobs matched GitHub main. Session36 0.0.270-dev: Logres first quest3903 Accept, QUEST_FINISHED -> new Logres quest6 detail -> late QUEST_ACCEPTED restores stock and hides Logres; screenshot 3639 confirms Blizzard-only quest6. L-001 remains OPEN, L-002 transient native popup OPEN. New guard shares addon-owned previous Accept identity and secret-first ordinary event questID checks across Dialogue and OfferStockSuppression; retains new Logres offer only on exact prior-ID match and distinct currently shown Logres detail. Missing/secret/unsupported cases preserve stock recovery. Native QuestFrame selection, reward claims and protected-state policy unchanged.

Assistant source audit: 257/257 historical static checkers PASS in bounded exact-candidate batches 1–64, 65–128, 129–192, 193–257. `check_memory_health.py` and `check_checker_version_policy.py` PASS, 94 Lua load inventory unchanged, independent texlua predicate run PASS for 8 cases (one/two ordinary event args, mismatches, missing/secret identity, hidden current panel, same-quest). Negative evidence: initial P0387 checker text contained incorrect literal Python newline escaping and refused syntax; fixed before full suite, not an addon runtime defect. Earlier parallel last-batch command timed out; rerun independently 65/65 PASS. `git diff --no-index --check`, Lua compilation, full source checks and ZIP/payload validation required for final archive.

Isolated transaction test using exact P0386 baseline files: bad HEAD REFUSED before writes; modified Dialogue.lua blob REFUSED before writes; injected POSTWRITE failure restored 14 original files and removed 3 new files, with no manifest; successful installation wrote all 17 payload bytes exactly and generated `P0387_MANIFEST.txt`. The transaction harness replaced only `suite()` with a stub to test rollback/atomicity quickly, so it does not claim another 257-check PRE/POST applier execution. The real 257-check suite ran independently against the candidate and is rerun after this audit entry; actual WSL applier executes all checkers both before and after writes. WoW 0.0.271-dev UNVERIFIED; do not infer runtime PASS from static gates.

## P0386 assistant pre-handoff audit (2026-11-07)

Authority: P0385 `6722e2829fd8df38c5b29fc11a556e1a2df4fa16` verified on GitHub main; all **17/17** patch-owned baseline blobs matched the published tree. Forever 0.0.269-dev session 34 incident 3384: `QUEST_GREETING` 2 available/0 active, ordinary source READY; screenshot shows native Deputy Willem quest list, Logres absent (L-001 OPEN). Incident 3406 displays Logres quest21 reward page; latest session has NO reward claim or `claim-stock-restore-requested`, so L-002 flash remains OPEN and no claim inference is justified. P0385 existing event capture and P0251/P0377 native reward restore-before-handler unchanged.

Scope: only guarded QuestFrame greeting selection and stock parking. Full ordinary list and native `SelectAvailableQuest`/`SelectActiveQuest` must be available, same list revalidated at user click, noncombat and shown/nonprotected `QuestFrame` gate checked, opaque native point tokens captured solely for restoration, moved entirely offscreen only after complete Logres option UI exists. Restore native anchors BEFORE native selector/Goodbye, quest completion/lifecycle end and frame hide; restored Blizzard stock remains usable on refusal. Gossip-only `GOSSIP_CLOSED` may not dismiss an unrelated quest-greeting owner. No polling, no secret value inspection, no direct accept/claim and no native click-only invisibility. The separate turn-in flash L-002 remains OPEN.

Negative evidence retained: initial source layout introduced a 95th TOC Lua file; 27 legacy P0323–P0355 static inventory checks correctly FAILED and the candidate was REJECTED. Correction co-located the QuestFrame controller in existing native quest-choice source, keeping the original 94-file TOC inventory and distinct `QuestGreetingControl` capability. One P0381 historic roadmap assertion initially FAILED because it demanded P0385 be the first heading; changed only its active-heading expectation to P0386 while retaining explicit P0385/P0384/P0383/P0382/P0381 history. No remote or user worktree changed during these refusals.

Final assistant exact-candidate audit: historical suite **256/256 STATIC PASS** in four bounded parallel batches (1–64, 65–128, 129–192, 193–256). Lua syntax compile via `texlua` (4 touched Lua files) PASS; runtime-version policy and memory-health PASS; CURRENT and HANDOFF remain within byte ceilings. Exact file comparison 17 GitHub baseline blobs PASS. Isolated applier: wrong HEAD REFUSED before writes, mutated source blob REFUSED before writes, injected POSTWRITE failure restored 17 originals and removed 3 newly added files, success wrote 20/20 exact payload files and generated a manifest. Transaction test replaced only `suite()` with a stub to exercise rollback quickly; this is NOT a second real 256-check applier PRE/POST run. ZIP CRC/path/syntax/checksum and exact final-candidate checker rerun follow this audit entry before delivery. WoW runtime and native QuestFrame parking/selection UNVERIFIED; keep L-001 OPEN and test the full fallback in Forever.

## P0385 candidate pre-handoff audit (2026-11-07)

P0384 pushed `c1c77e288fa295d2001256129096ce7bb57795b1` verified; exact baseline reconstructed from P0381 user archive and P0382/P0383/P0384 historical patches, checked against current GitHub blobs. Scope L-001, L-002: user-visible fast native quest popups and missing Logres multi-quest greeting. Existing client incident 2963 confirms quest18 native turn-in; 2967/2971/2975 show stock two-quest greeting. P0384 incident 3196 aligns Logres button and text hitbox. P0385 does not claim a behavioral fix: it adds only an explicit QUEST_GREETING read-only source gate and native-claim restore-request provenance. P0251/P0377 reward restore-before-handler remains intact. No native frame mutation, quest selection, inferred screenshot, OnUpdate or polling. Native stock stays usable on unsupported paths. Assistant pre-handoff audit results: 15/15 modified baseline blobs matched the verified GitHub P0384 tree. The exact full post-transform candidate passed 255/255 static checkers in ordered bounded batches (1–125, 126–155, 156–210, 211–255), with no failures. Version policy and memory-health checks PASS. ZIP integrity/CRC and applier Python syntax PASS. Isolated applier tests: wrong HEAD REFUSED before writes, wrong source blob REFUSED before writes, injected POSTWRITE failure rolled back 15 changed and 3 added files, success wrote 18/18 exact payload bytes and manifest. The isolated transaction used a stub suite (255) solely to test atomicity; the real 255/255 suite was run separately on the candidate, not misrepresented as full applier PRE/POST execution. Lua compiler and live WoW session unavailable; WoW client/runtime UNVERIFIED, L-001/L-002 remain OPEN.

## P0384 assistant-side exact-candidate audit (2026-11-06)

Baseline: verified GitHub `main` P0383 `cc783a0da70a02d2b8aafd13ad7f51d8b96e4ca5`; reconstructed full source from user-provided P0381 Git archive plus exact P0382/P0383 payloads (crosschecked Git blobs). Changes: quest Dialogue addon-owned geometry on enter/down, Panel Report Bug retained maps, TOC/Bootstrap version, historical issue ledger, active memory/roadmaps, checker #254, evidence and this audit. P0383 action button ancestry/native claim, P0382 Continue, stock and secret-state restrictions untouched. Screen map/HUD index are not native quest action hitboxes. No claimed WoW geometry/overlap or stock greeting resolution. Evidence incident 2939-2963, reported post-turnin stock greeting and unconfirmed cursor offset. Source guards classify cursor values before accessing; no native presentation-state query or protected mutation, no OnUpdate, no new UI frame, no fabricated claim. Historical contracts inspected: P0241, P0379, P0381, P0382, P0383 and all full-suite results. Initial P0384 candidate exact suite 252/254 PASS, 2 FAIL: historical P0382 handoff assertion lost the P0382 marker from the compact handoff heading; historical P0381 roadmap checker required P0383 first, contrary to the new P0384 top entry. Both source/policy conflicts corrected narrowly: restore the P0382 marker and extend the older first-entry assertion to require P0384 first while still requiring P0383/P0382/P0381 history. P0382 R1 transform reconstruction initially omitted by the assistant; that mixed source produced 248/254 PASS and six FAIL, invalid as a baseline; discarded with no repo edits. The first transactional trial also refused before writes when P0384 handoff compacted away L-040. This was a packaging/history-guard refusal, not a rollback test; L-040 restored to handoff. Final P0384 audit on the corrected reconstruction: 254/254 parallel historical static checkers PASS; check_memory_health.py, check_checker_version_policy.py, changed Python syntax and changed/new-file git diff --no-index --check PASS. All 14 guarded baseline blob hashes independently match GitHub main P0383 `cc783a0` exactly. The isolated *actual applier* was exercised with a test-only Git metadata wrapper and a stubbed suite (full checker run already performed independently): unexpected HEAD REFUSED before writes, source-blob tamper REFUSED before writes, injected POSTWRITE failure restored all 14 originals and removed all 3 new files, and success installed 17/17 exact payload bytes and generated the manifest. The stubbed-suite transaction test is NOT a claim that the applier separately executed 254 PREWRITE and 254 POSTWRITE checks in the harness; the real user applier performs those unmodified sequential suites. No WoW runtime PASS for P0384 is claimed. Final audit-record-only update triggers one more whole-candidate 254-check run and ZIP verification before release.

# Mandatory assistant-side pre-handoff audit

## P0383 exact-candidate handoff — 2026-11-06

- Authority: P0382 verified pushed `79fb963` on main. User Forever 0.0.266-dev session 29 incident 2797, L-005 FAIL; no native claim attempted despite selected reward and mouse-enabled addon action. L-002 no-flash PASS only within tested Continue flow. Evidence screenshot bundled, Eastern time correlation inferred from filename/mtime.
- Hypothesis, not confirmed root cause: the original action's parent is the dialogue's mouse-disabled panel. Change only the addon-owned action root parent to UIParent, keep existing control, explicit gating, panel-relative anchor, HIGH strata, guarded relative frame level, and panel OnHide cleanup. Native reward handling and stock snapshot unchanged.
- Boundary: no reading or altering protected/secret native state, no direct reward transactions, no polling, no cloned action. Off, dismissal, Goodbye, failure restoration and menus require client testing.
- Assistant-side candidate: **253/253 historical static checkers PASS**, executed in four bounded batches on the exact 16-file payload; syntax/version/contract checks included. The isolated P0382-baseline transaction tested source guards, injected POSTWRITE rollback (0 tracked files altered afterward), 16/16 installed payload bytes, and git diff --check; its suite invocation was stubbed only for the transaction test because sequential prewrite exceeded the command limit. The packaged applier itself runs the real 253-checker PREWRITE and POSTWRITE suites. WoW UNVERIFIED, L-005 PARTIAL/FAIL.

Authority: `AGENTS.md`. Effective starting with the P0380 R4 documentation checkpoint (2026-11-06). This is a **hard release gate for every future code ZIP**, not a task delegated to the user's patch applier. It applies to a repaired ZIP as fully as to a first attempt. A passing in-user PREWRITE guard is defense in depth; it is **not** a replacement for the audit described here.

## 1. Establish authority and scope

1. Read the actual current `main` commit and the project startup chain: `AGENTS.md`, `CURRENT.md`, its references, `handoffs/CURRENT_HANDOFF.md`, `investigations/ACTIVE.md`, `roadmap/STATUS.md`, active phase roadmap, and `docs/ROADMAP.md`. Consult `investigations/ISSUE_LEDGER.md` first for every bug.
2. Name the exact intended behavior, affected L-ID(s), touched source owners, API/protected/secret constraints, fallback, regression risks, and runtime proof required. Do not assume an intended behavior is a permitted implementation.
3. Inventory **all** planned changes: Lua, TOC, Python, contract checkers, commands, memory, and generated applier behavior. Verify that unchanged files are not incorrectly subjected to raw-byte mutation guards.

## 2. Audit historical invariants *before writing implementation*

1. Examine the exact source and applicable historical `tools/check_*.py` contracts. A new checker does **not** supersede older ones. Search every touched file and API/action for historical prohibitions, expected call paths, owners, sequence requirements, and source-location assertions. Review the full checker inventory, not just the newest test.
2. Make an explicit **constraint matrix**: proposed action -> existing source/API and protected-state rules -> historical checker requirements -> compatible implementation or unresolved conflict. Document conflicts before generation.
3. Do not bypass a checker by moving a prohibited action into another function, weakening/removing the assertion, or obscuring source text. If a historical contract is obsolete, justify the revision with source/runtime evidence, record the accepted change, and check every dependent contract. Otherwise preserve the invariant and choose a supported native handler/fail-open route or defer the behavior.
4. Preserve existing Blizzard information, interaction, and recovery surfaces until Logres has a capability-gated replacement. Avoid polling, secret-value inspection, speculative protected mutation, and unproven runtime claims.

## 3. Validate the **exact prepared candidate** before the handoff

1. Build the final candidate in a complete local **read-only baseline mirror / shadow tree** matching the GitHub commit that the ZIP will require. Include the actual candidate contents of new contract checkers, changed source, memory, and all generated files. Verify source anchors, expected Git blobs, LF text, newlines, and current/handoff memory budgets.
2. Run `python3 tools/check_checker_version_policy.py`, `python3 tools/check_memory_health.py`, and **every** `tools/check_*.py` against that prepared candidate, not just the changed/new checkers. Check each exit code and preserve any failure output. A new checker must pass against the same candidate as all historical checkers.
3. Validate syntax and applicable compilation/tests for changed Lua/Python/tooling when available. Run whitespace/conflict-marker checks equivalent to `git diff --check` on the full candidate. Inspect the diff for unintended removals, version changes, dependency drift, native/protected safety regressions, or erased negative history.
4. Validate the **actual distributable ZIP**, not only the script used to make it: archive listing, path safety, payload hashes, one-time applier syntax, expected baseline/branch, prewrite refusal before tracked writes, rollback on postwrite failure, manifest and cleanup behavior. Verify its SHA-256.
5. Record the complete pre-handoff result: baseline SHA, touched files, checker inventory count and PASS count, candidate syntax/diff/ZIP results, known uncertainties, and WoW cases requiring actual client validation. **Never claim tests were executed unless they were actually run.**

## 4. Hard stop and handoff

- **Any failure, unverified essential gate, or missing complete candidate environment blocks a code ZIP handoff.** Resolve and re-run the full suite before delivery. Do not expect the user to discover an assistant-authored contract conflict or perform the assistant's initial static verification.
- The eventual user-side applier **still** verifies exact baseline/clean state and runs the full static suite PREWRITE and POSTWRITE, then `git diff --check` and emits the one-time manifest. It must not write tracked files on a PREWRITE refusal and must restore patch-owned writes after POSTWRITE failure.
- A code ZIP handoff includes actual evidence of the pre-handoff audit, a sandbox ZIP, SHA-256, exact WSL apply and Git stage/commit/push commands, and—in a runtime-code patch—the required Forever deployment and client validation steps. The user alone commits/pushes; verify new remote `main` before advancement. Static PASS is not WoW PASS.
- **Documentation-only checkpoints** are not code ZIPs. Audit their exact documentation changes and applicable memory/source-contract invariants, and explicitly report any unavailable full-suite testing; do not state that the full suite passed without its execution. No WoW redeployment is required for a docs-only checkpoint.

## P0381 R0 negative precedent (2026-11-06)

An assistant-authored candidate added `pcall(CompleteQuest)` to `Logres/Quest/Dialogue.lua`, while historical `tools/check_p0241_quest_progress_contract.py` forbids that direct mutation. The candidate's *new* P0381 checker demanded the prohibited call. The user ran the ZIP; the applier **REFUSED PREWRITE at 77/251** on P0241, with **no tracked writes**. This was a failure of the assistant's historical-contract and cross-checker audit, not a WoW or WSL error. The P0381 implementation remains uncommitted, gameplay issues L-002 and L-005 remain open/partial, and the existing native-action safety contract remains authoritative. P0381 correction must resolve the semantic conflict and pass every historical checker **before** another code handoff.

## P0380 R3 docs applier refusal (2026-11-06)

The original R3 gate ZIP verified and extracted, but its applier REFUSED before
static tests with `audit policy absent not a replacement`. The policy used the
Markdown text `not **a** replacement`; the literal assertion did not strip
Markdown emphasis. No tracked writes or manifest were produced. R4 validates
normalized policy text and independently exercises the packaged assertion.
This is an assistant-side patch validation failure; preserve it as negative
evidence and do not describe R3 as applied or verified.

## P0382 R1 exact-candidate pre-handoff audit (2026-11-06)

- **Authority:** verified `main` and uploaded Git archive of P0381 `b672104a2d11492334cf56e9e52e8f8d1a4f56c0`. All guarded source blobs matched. The previous P0382 R0 ZIP was assistant-audit REFUSED, never installed or pushed. The R1 candidate touches quest Dialogue and CompletionControl, reporter tool, two predecessor quest contracts plus ledger/plan contracts, version TOC/Bootstrap, active memory/roadmap/index, this audit, and scoped new contract/evidence.
- **Constraint matrix:** P0241 disallows direct `CompleteQuest` and native reward bypass (unchanged); P0379 requires safe native progress and completion input provenance; P0381 requires a known ordinary quest, visible/enabled stock control, native-handler ownership, restoration and unresolved issue tracking. R1 retains those guards and preserves original P0381 history while migrating its event-held Continue ordering/header checks to P0382. Shared Accept/Decline, eligible Continue, Complete Quest and explicit fallback each enable the same addon-owned action root before showing it; non-owned/intermediate/dismissed views release mouse capture. Native stock is restored on event or once-only 1.5-second timeout; absent API and failed handler restore stock. No protected/secret reads or direct claim transaction were added. L-002 OPEN; L-005 PARTIAL/FAIL; L-040 OPEN.
- **Negative audit evidence:** R0 shared-root mouse reactivation missing (source-audit REFUSED before install). R1 initial exact candidate preflight: 250/252 PASS, 2 FAIL (false quoted `time_eastern` assertion; P0381 issue list incorrectly extended to L-040). Second preflight: 251/252 PASS, 1 FAIL (historical P0381 first-header pin). Each corrected narrowly without removing original issue/history requirements; no user repository was modified. Final full 252/252 historical check suite was executed against the prepared R1 candidate (including new P0382 checker) and passed before handoff, with rerun following this audit entry. P0382 PREWRITE/POSTWRITE applier checks and test archive verification are separate gates; record their results in the generated manifest, not as client proof.
- **Audit scope/limits:** Python AST and syntax on changed Python; all P0381 blob hashes; time-zone EST/EDT fixture; source diff/whitespace and final ZIP SHA integrity; negative HEAD/blob refusal; applier rollback scenario. No Lua runtime compiler or WoW client is available in this sandbox. A passing static check or successful handler `pcall` is not proof of quest completion. Client must verify Continue without stock flash, click Down/Up/dispatch and a confirmed claim or usable native fallback, and fresh report metadata. Do not close L-002/L-005/L-040 without this evidence.

## P0388 exact-candidate pre-handoff audit (2026-11-07)

Authority: GitHub P0387 main `2ad6f3a`; full tree reconstructed from uploaded P0381 Git archive plus audited P0382–P0387 exact distributable payloads; verified current file blob hashes. P0388 changes preexisting `Logres/Quest/Progress.lua` and `Logres/Dev/Panel.lua` (no new Lua file) plus Bootstrap/TOC runtime version, adds the scoped checker and L-027 issue/evidence/patch memory, updates current/handoff/roadmaps/index and existing Report Bug snapshot. First-party Forever `Blizzard_UIErrorsFrame` source confirms yellow UI_INFO_MESSAGE path, but no client attribution of its overridable instance method or type IDs: runtime still UNVERIFIED. Distinct quest claim/gossip flashes L-002 remain OPEN.

Pre-implementation constraints: no stock frame hiding, all-errors suppression, polling, protected/secret inspection, or elimination of unrelated quest/system information. Original Blizzard policy always runs before any possible narrow suppression; only an exact changed addon-owned objective row during visible Logres pulse is eligible. No suppression for identity-free generic Objective Complete. Missing type/format, nonfocused/unmatched quest, module OFF/Immersion OFF and native method failure stay stock. Scoped predicate method overriding still carries taint/addon conflict risk and requires runtime scrutiny; if failure, revert.

Executed audit (exact candidate, before this final record): **258/258** historical Python static checkers PASS, divided into 64/64, 64/64, 64/64, 66/66 batches; checked process exit codes. `tools/check_memory_health.py` and `tools/check_checker_version_policy.py` PASS. Baseline **14/14** patch-owned Git blobs matched P0387 remote, not just the reconstructed local tree. 12/12 mocked Lua `texlua` behavior assertions PASS: normal matched info suppresses, unmatched/global/generic info and user Immersion OFF remain native, module disabled and source exception fail open, target completion only if finished, install/restore/lockdown gates. This isolated mock is NOT a WoW client test. Changed/added 17/17 candidate bytes pass LF, newline, trailing-whitespace, and `git diff --no-index --check`; Python source syntax PASS. New checker count 258 and Lua inventory 94 retained. ZIP CRC/payload-byte integrity and SHA-256 verified separately after packaging.

Negative candidate tests retained: initial source revision refused historical `check_context_visual_contract.py` because it changed the exact two-value objective-diff binding; the function's original return and consumer assignment were restored while the third data was retained as internal module state. The first roadmap revision refused `check_p0381_integrated_gameplay_contract.py` because it pinned P0387 as the first active section; the revised checker requires P0388 first and **preserves P0387, P0386, P0385, P0384, P0383, P0382, P0381** historical sections. An early new checker refused `check_checker_version_policy.py` by hardcoding 0.0.272-dev; it now checks dynamic TOC/Bootstrap equality. All three failures were fixed and the full exact candidate suite rerun successfully before release.

Isolated exact-applier transaction source tests **4/4 PASS**: wrong HEAD refusal, tampered tracked source-blob refusal, injected POSTWRITE exception with all 14 original tracked files byte-restored and all 3 new files removed and no manifest, then successful installation with all 17 payload bytes equal and `P0388_MANIFEST.txt` generated. Transaction harness intentionally stubbed the checker runner while exercising the original applier's guards/writes/rollback; the **258 real checkers were run independently against the exact final candidate**. The normal WSL applier executes the full suite in PREWRITE and POSTWRITE. No user repository mutation, Git commit, or Git push by the assistant. Native Forever runtime gate remains **UNVERIFIED**, including objective message type availability, possible taint, generic completion notifications, unrelated warnings, module disable and Immersion OFF. L-027 and L-002 remain OPEN.

## P0389 exact-candidate pre-handoff audit (2026-11-07)

Authority is verified P0388 main at `4b03024eb1d00a98618a39b51049c84b4042cca4`. The session 41 P0387 files and twelve images were checked separately from the installed P0388 runtime. Evidence and unresolved issues are in `docs/memory/evidence/P0389_SESSION_41_REGRESSIONS.md`.

Historical constraints reviewed before changing each owner. P0241 and P0251 retain native progress and restore-before-claim. P0386 and P0387 retain verified greeting selection and late offer guards. P0165 restores the same stock snapshot. A single accept fallback runs only for the current already-owned nonprotected presentation. P0296 and P0309 retain explicit single-service requests and independent live identity revalidation. Their old labels and misidentified cost fields were replaced with assertions on real affordability and preserved native confirmation. Historical ledger checks preserve the original ordered IDs and the canonical checker adds L-041. P0388 native objective-message policy is unchanged. No aura membership inspection or stock aura mutation is added.

Initial preflight failed source-token checks in P0252/P0253/P0291/P0299 and the historical CURRENT continuity checks. Restored the compact milestone pointers and updated the affected source assertions to require the same behavior through the new paths. These candidate-only failures made no changes to the user checkout.

Release execution on the exact candidate: 259/259 real Python checkers in WSL before and after application, Lua 5.1 syntax on all 94 addon files and 28 isolated Lua assertions. The isolated suite covered synchronous Accept handoff, generation-scoped fallback, protected/opaque guards, late greeting ownership, pending Continue, reward copy, readiness flags, wallet updates and purchase refusal or a single request. It used mocked Blizzard inputs and is not gameplay evidence. The ZIP applier was exercised in separate temporary WSL trees with the verified baseline Git data read-only. The tests covered HEAD, tracked-change, source-byte, payload and file-collision refusal, injected postwrite rollback, clean application, manifest and complete payload cleanup. No commit, branch or ref write.

Forever runtime remains UNVERIFIED. The historic native restore-before-claim path can still expose a flash. P0388 notification suppression and the exact Boosted Rest widget owner remain live checks. The evidence record distinguishes safe native fallback, the reported funded-trainer concern and the observed insufficient-funds case.

## P0390 exact-candidate pre-handoff audit

Authority is verified P0388 main and the published P0389 payload. L-001/L-002/L-005/L-020/L-027/L-033/L-039/L-041 were checked against session 44 before changes. Review P0251/P0386 restore ordering, P0294 explicit row selection, P0309 single native purchase, P0389 timing and affordability, and the aura secret/target contracts. The follow-up keeps a physical Train click and stock primary confirmation. The default applies only to one sampled ordinary available lesson. The quest scope is a one-shot bridge on the already proven stock subtree and keeps native restore-before-claim. Aura exclusion is declarative and scoped to one player spell.

The first preflight found four historical checkers pinned to P0389's Train label, explicit row selection text and trainer footnote. The revised checks verify the same physical action and the stricter default selection rule. The candidate was assembled from the verified Git archive and the exact P0389 ZIP. The actual user checkout and P0389 receipt matched their hashes.

The exact package passed 260/260 real checkers on PREWRITE and POSTWRITE in WSL, Lua 5.1 syntax on all 94 addon files, and 22 isolated Lua assertions for trainer confirmation, budget and slot guards, prior-identity checks, quest restoration and timer scoping, and the player-only aura filter. Tested wrong HEAD, changed source and changed payload refusal, injected POSTWRITE rollback to exact P0389 bytes, successful application, both manifests, all payload hashes and git diff hygiene. No Git commit, ref, or push was written.

WoW runtime UNVERIFIED. In particular, live popup authorization, the exact flash stage and the exclusion when Blizzard restricts aura identity are client checks. The original timed icon can still overlap the tracker. The source changes preserve the stock debuff and quest fallback.

## P0391 exact-candidate audit

Verified P0390 main and session 45. Preserved native transaction guards and the stock fallback, removed the observed post-purchase dismissal, and retained one player harmful renderer without filtering restricted aura identities. Native positioning is optional, nonprotected, reversible and independent of the target lane. Read P0296/P0309 purchase checks, P0312 trainer refresh, and P0390 aura/quest contracts before changes. Runtime remains UNVERIFIED.

The initial static preflight found historical literal checks for the old close-on-success action, trainer signature and both aura renderers. Updated those contracts to enforce the new ownership gates. The first isolated aura test used a mock that returned a function for a missing numeric field. Corrected that mock and reran the Lua tests.

Exact release execution passed 261/261 real static checkers in both WSL phases, syntax for all 94 Lua files and 15 isolated Lua checks. Tested trainer update reentrancy, confirmation waiting, failed refresh fallback, single aura ownership, one-time movement, combat/protection gates and exact or externally changed anchor restoration. Wrong HEAD, source and payload refusal, injected POSTWRITE rollback, clean install, manifest and payload hashes passed. Git diff hygiene passed. Client layout, continued trainer operation and the timed icon remain WoW UNVERIFIED.

Source inventory audit refused an initial new loaded helper file (96-source
ownership contract). Kept the independent Logres.AuraPresentation namespace
inside existing NativeDebuffs.lua, loaded before StatusAuras, so the complete
96-source TOC inventory remains unchanged. No historical inventory gate relaxed.

Release validation: 328/328 exact-candidate STATIC PASS; 9/9 relevant actual-source fixtures PASS. New style fixture fails on unmodified P0464. Canonical PREWRITE/POSTWRITE328/328, refusal/rollback, manifest, payload parity, Lua5.1 syntax and Git-preservation audit are repeated on final ZIP before delivery. Client appearance/taint UNVERIFIED.

Initial author candidate refused298/329: compact handoff exceeded8000 bytes,
P0360 expected unconditional screen unit-watch ownership and P0446 expected
unconditional screen fallback. Shortened handoff without changing its budget;
preserved P0360 true/false diagnostics under explicit screen-opt-in branches.
Only P0446 name/HP assertions evolve to require the stronger preference gate,
backed by actual source tests. Native input/combat/secret checks unchanged.
New source fixture fails on unmodified P0465, confirming behavioral coverage.

Release validation: 329/329 complete exact-candidate STATIC PASS and ten
actual-source fixtures PASS, including new default/name/secure-input tests.
New fixture fails on unmodified P0465. Canonical final ZIP audit repeats
PREWRITE/POSTWRITE329/329, payload/manifest/cleanup/diff hygiene, Lua5.1
syntax, HEAD/source/hash/dirty/collision refusal and injected POSTWRITE
byte-for-byte rollback, preserving actual user HEAD/refs/index/tracked bytes.
Client defaults, selection/mouseover and CVar restoration remain UNVERIFIED.

Final safety review: when an explicit screen ON is turned OFF during combat,
its secure input may remain until regen. Keep the name/HP visible while that
owned deferred input exists; refresh immediately after safe completion. New
actual-source test prevents an invisible pending screen click area. Default
OFF never enables it. This correction requires final full audit repetition.

P0467 author construction also caught an oversized handoff (300/330); shortened only the new prologue, preserving historical markers and byte limits. Python import bytecode in the author scratch tree was excluded from the text payload inventory; no generated bytecode or user source was packaged. The new fast gate prevents repeating full-suite budget diagnostics on later releases.

During rollover user reported player buffs capped at4. L-051 records the
verified MAX_ICONS4/MAX_SCAN6/HELPFUL-player filter and historical source gate.
New Chat starts by discussing complete player-buff coverage/layout; this
tooling checkpoint does not change runtime or accepted enemy auras.

Additional user steering: L-052 player helpful rows grow UP (positive stride),
first row and four-column/40-slot/source safety unchanged. Native BuffFrame
fallback unchanged. L-053 Status Aura Preview respects explicit screen enemy
OFF: synthetic target rows become empty with reason preview-target-frame-disabled;
player harmful preview remains at its own anchor. No live/native/world aura gate
changed. Supplied screenshots inspected individually in conversation. Client
UNVERIFIED. P0468 capacity request stays OPEN pending client coverage evidence.

Construction negative results: first isolated transform refused an ambiguous
two-status anchor (no real checkout writes); both status snapshots now explicitly
gain manualOpen. P0468 checker pinned0.0.336-dev contrary to version policy;
migrated to dynamic TOC/Bootstrap parity, preserving all aura/source gates.

P0469 exact candidate332/332 STATIC PASS; actual-source chat policy/lifecycle
and aura grid/preview tests PASS. R0/R1 memory budgets and P0175 shape refusal
retained in P0469 evidence. Canonical ZIP refusal/rollback/syntax audit is
required on the final bytes; client UNVERIFIED.

P0470 first candidate333/333 STATIC PASS; source review added target-only
combat pending ownership preservation, covered by actual-source fixture.
Final full suite/package audit repeated on delivered bytes; WoW UNVERIFIED.

Corrected candidate343/343 STATIC PASS, actual complete-refresh arrival and
four historical source fixtures PASS, version-policy PASS. Final bytes receive
canonical PREWRITE/POSTWRITE, refusal/rollback, Lua5.1 syntax and diff audit;
delivered receipt records those results. WoW runtime remains UNVERIFIED.

## P0493 initial candidate audit (2026-11-19)

Verified main P0492 `478cac8` / tree `cfdf7ee`; imported P0492 full
shadow candidate and validated current Blob IDs against main. Historical
contracts P0489/P0490/P0491/P0492 and protected UI rules consulted before
implementation. No new click/stock surface, no polling and no keybind
routing change. Source hypothesis: 70 UIParent sibling key plates absent
from secure action-alpha state driver. The new fixture intentionally models
an omitted ordinary state callback and a stale lockdown callback.
All final checker, syntax, ZIP/manifest and transactional audits must be
run on this exact candidate before delivering the ZIP. Client key-label
runtime failure remains intermittent and unverified in captured combat.

## P0493 final corrected candidate audit (2026-11-19)

Authority: GitHub P0492 main `478cac8a945fb09b66e1fc903aef433fff0a30dd`,
tree `cfdf7ee7eb5fdfee3e2e9cef38d3b09b1c15de2d`, verified read-only.
The complete P0492 source shadow was retained from the previous exact-candidate
audit. All 13 changed preexisting file Git blob SHAs were rechecked against
remote P0492; all match. 16 payload files comprise Context, Bootstrap,
Panel, TOC, five roadmap/active records, CURRENT/handoff/ledger/patch index,
this audit, one new evidence record and one new checker/actual-source Lua fixture.
No source files were added to the WoW TOC. Existing 96 Lua addon source files,
all settings, action execution, pet clicks and stock fallback remain unchanged
except the scoped ActionContext secure state handler and its owned diagnostic.

Negative candidate preflight retained: first full suite 298/354 passed,
56/354 refused due 9800-byte CURRENT.md maintenance cap. Trimming redundant
archival CURRENT references restored the bound. Second full suite 344/354
passed; ten older P0477–P0486 contracts pinned P0486 as the first active
heading/handoff line. Rather than relaxing these old contracts or modifying
unrelated historical checkers, the final candidate preserves that P0486
heading/order and records P0493 in the active next action, evidence, ledger
and patch index. Result: third full-source suite 354/354 PASS on
corrected candidate. The final audit doc update is followed by another
full exact-candidate suite before ZIP release.

Actual-source fixture passes 70/70 precreated feedback frame refs, a secure
combat transition with a deliberately missing normal state callback, a
stale locked `world` callback that must not re-dim plates, and postcombat
rest0 recovery. Historical P0489, P0490, P0491, P0492 behavior fixtures
pass. New fixture intentionally FAILS on unmodified P0492 at the expected
missing `secureFeedbackRefs` assertion. This is evidence of scoped test
sensitivity, not WoW runtime acceptance.

Changed source files Context.lua, Bootstrap.lua, Dev/Panel.lua and the new
Lua fixture parse successfully with local `texlua`. A broader unmodified
96-file Lua sweep refuses the existing `TrainerLiveTrial.lua:620` escape
`\B` under this Lua parser; the file has identical bytes in the verified
P0492 baseline and was NOT changed. Do not claim all-addon Lua syntax PASS
from that sweep. Python applier/checker compile passes. All 16 candidate
payloads pass LF/trailing-space/newline and exact diff hygiene.

Actual ZIP preview tests (before release): all 16 payload SHA-256 values,
archive safety/CRC and exact-file parity PASS; original-source snapshot
validation PASS; tampered payload REFUSED; 16/16 staged bytes exactly equal
the audited candidate; transactional rollback restores all 16 source bytes
or removes newly added files; wrong simulated HEAD REFUSED before writes.
No full WSL Git checkout with the real remote HEAD was available in this
sandbox; the canonical user applier will independently run complete
PREWRITE and POSTWRITE checkers and `git diff --check`. The ZIP must be
reconstructed and rechecked after this audit update. No remote mutation,
commit, ref movement or push was performed by the assistant.

Forever client verification remains required. Session177 snapshots show
combat labels present #18363/#18365 and OOC labels absent #18360; they
DO NOT reproduce a missing-label combat frame. L-055 remains
OPEN/INTERMITTENT/UNREPRODUCED for that specific symptom; source-supported
secure feedback alpha is the narrow hypothesis under test. No native
presentation, protected/secret query, polling, broad hooks, or binding
routing change. If the issue persists, use in-combat Report Bug capture.

## P0494 candidate ownership audit (2026-11-19)

Verified GitHub main P0493 `d3c6578` tree `757cf11`; issue L-055
OPEN/INTERMITTENT. P0118 R4 alpha-isolation is deliberate historical
risk, not quietly suppressed. P0494 intentionally revises only the
metadata parent at combat/hover 1/.85/.75 while retaining the isolated
activation sibling and button geometry. P0118 checker is migrated to
assert button parentage and retain black fill, bronze edge, compact
modifiers and draw-order. P0331/P0493 old scopes retain feedback and
secure refs. Exact-candidate full checker results to be appended after
execution; static PASS is not WoW runtime PASS.

### P0494 completed assistant-side exact-candidate checks

- Verified remote P0493 main `d3c65789d6b02058e1b1d7ac97a0d8381d01d137`,
  tree `757cf11a8e6ac1bd9e4970d3995055b5c4b86b23`. Local P0493
  source hashes for Button, Context, version, plate checker and CURRENT
  matched remote GitHub blobs. P0494 applier checks HEAD, tree, source
  hashes and clean tracked state before preparing writes.
- Candidate actual-source Lua fixture PASS: button owns metadata border,
  fill and font; UIParent sibling still owns flash/pressed; P0118 0/1/2
  draw levels, compact `c-Q`, empty-label hiding retained. Historical
  P0491/P0492/P0493 actual-source fixtures PASS, including secure refs70.
  Negative control: the new fixture run against unmodified P0493 fails
  at `plate border must inherit action alpha` as expected.
- Complete first candidate checker suite PASS **355/355** (94.6 s),
  with **zero observed static failures** in that run; historical P0118
  checker deliberately updated, P0331 layering and P0493 driver retained.
  Three changed production Lua files parsed via `texlua`/`loadfile`.
  Earlier script construction had a stale handoff-memory text anchor:
  it REFUSED before package creation; exact current P0493 text was read
  and the builder corrected. This was a candidate preparation error,
  not a game runtime result.
- Preliminary 19-file ZIP self-integrity PASS; independent inspection
  reproduced 19/19 staged bytes, then rolled back 19/19 without residue.
  Deliberate payload tamper, wrong HEAD and wrong Git tree all REFUSED.
  Exact prepared diff whitespace/conflict hygiene checked. No GitHub
  write, commit, branch or push was attempted. A final recheck of the
  completed audit-bearing ZIP is required before user handoff.
- Client result **UNVERIFIED**. In particular, utility .75 tag legibility,
  pet/click execution, P0118-equivalent visual quality and the generic
  addon action warning source have no new runtime proof. L-055 OPEN.

## P0495 candidate audit (2026-11-19)

P0494 main `fd0e467` tree `d603863` verified. #18521/#18524
show combat player buffs missing and P0488 recovery working. P0196
native contract forbids RegisterStateDriver in Native module; preserved
by an explicit addon-owned secure helper in PlayerHelpfulAuras, not a
Blizzard frame visibility driver. Secret preflight and native opaque
restore path kept. Full static suite, exact-candidate rollback/tamper,
manifest, diff audit and new actual-source fixture must PASS before handoff.
Client behavior and taint/protected actions UNVERIFIED; L-054 OPEN.

P0495 candidate pre-release R0 changed the TOC inventory from 96 to 97 and
exceeded CURRENT/HANDOFF summary budgets. Existing historical checkers
REFUSED; not a runtime failure. R1 keeps the secure helper in the already
loaded PlayerHelpfulAuras owner, leaves NativeSurfaceReplacement free of
the forbidden RegisterStateDriver call, and shortens only active-memory
summaries. R1 preserves 96/96 loaded Lua sources and 356/356 STATIC PASS
(95 seconds, 0 errors). The P0488/P0495 actual-source test checks native
combat visibility with guarded secure dispatch, restriction recovery,
manual BUFFS disarm and missing-driver fail-open. No in-client PASS is
claimed. ZIP parity/rollback and SHA are separately audited before handoff.

P0495 finalized audit: 17 changed payload files, P0494 exact baseline
matching verified remote source blobs. 356/356 historical static checks
PASS on full candidate (first complete 95s, audit-bearing candidate 101s),
including P0488/P0495 actual-source secure combat + missing-driver
fixture. Four changed production Lua files parse; no candidate diff
whitespace issues. ZIP 17/17 payload parity, rollback restoration,
payload-tamper refusal, wrong-HEAD and wrong-tree refusal PASS.
A final 356-checker run on this complete audit-bearing package is
required and is distinct from WoW acceptance. L-054 remains OPEN.

## P0496 candidate pre-handoff (2026-11-19)

P0495 main `768bb54`/tree `8fd3e84` verified. Session180 #18605
confirms P0495 secure helper *armed* did not guarantee buff visibility;
#18610/#18614 recovery. Cast bar observed by user; screenshot does not
prove active native cast-bar extent. P0488/P0495 prior secure-mirror
fixture was an insufficient contract for native client visibility. New
source candidate uses native AuraContainer render owner and status gate;
world cast cue is routed on existing target-cast events with strictly
optional native strip alpha gate and opaque restore. No protected stock
mutation without positive evidence. Initial focused source tests pass;
complete checker suite, Lua syntax, diff hygiene, exact candidate ZIP
parity/rollback and negative controls must pass before handoff.
Runtime remains UNVERIFIED; L-054/L-057 OPEN.

P0496 corrected-candidate audit receipt: verified all 17 modified baseline
blobs against the P0495 GitHub tree (`8fd3e84`) by `git hash-object`;
new files have no baseline blobs. Targeted P0137/P0331/P0374/P0342/
P0446/P0481/P0488/P0495/P0496 invariants pass. Full suite of **357/357**
`tools/check_*.py` contracts passed in seven bounded audit batches of
50/50/50/50/50/50/57 (zero failures). P0496 actual-source Lua mirror
fixture and P0488/P0495 source recovery fixture PASS. Initial audit
failed P0331 (duplicate stratum token), CURRENT 9800-byte contract,
malformed L-054 table row, P0446 literal cue child comment and P0481
handoff marker. All were corrected without weakening historical checks.
The single long unbounded checker run timed out partway through; it
was not counted PASS. ZIP-integrity, rollback/refusal, diff hygiene and
full exact-final checker recheck are distinct handoff gates. WoW combat
visibility/cast suppression **UNVERIFIED**.

P0496 independent ZIP receipt: preliminary `P0496_NATIVE_BUFF_WORLD_CAST.zip`
contained 20 exact post-transform files and 357 historical checkers.
20/20 payload SHA/parity, 20/20 shadow-write and rollback restoration,
wrong HEAD/tree refusal, deliberate payload tamper refusal, and diff
whitespace hygiene PASS. The inherited transactional applier checks clean
tracked checkout, complete source hash baseline, PREWRITE and POSTWRITE
full suites and writes P0496_MANIFEST.txt only on success. User applier
and WoW client were not executed. Final audit-bearing payload is rebuilt
and checker revalidation required before delivery.

## P0497 — Correct native player-buff placement and selected-world cast overlap (2026-11-19)

GitHub main P0496 `df6bae8`, tree `c36b823` verified; screenshot/diagnostic
#18691/#18694 v0.0.362-dev show native aura owner works while 10-row
container's LEFT center anchor shifts first icons toward bottom action
bar; user rejects overlap and below-NPC cast icon. P0497 only changes
native mirror layout point ownership, world fixture cue position, focused
fixture/static checker, version and durable memory. Historical P0496
checker is revised to *strengthen* the first-row geometry test while
preserving all native safety/cast assertions. Changed existing production
code and 96 loaded file inventory unchanged apart from those two points.
No combat-time Blizzard frame mutation, polling, secret-aura inspection,
protected cast-state changes, or native action controls added.

Final exact-candidate checks, archive parity, rollback and SHA receipt
must be recorded only after they pass. Client runtime still UNVERIFIED.

P0497 pre-final candidate audit receipt: GitHub P0496 baseline
`df6bae8e`, tree `c36b823` verified; 16 existing changed source
blobs checked against GitHub and P0496 shipped payload; two new files
have no prior baseline. All **358/358 historical Python static contracts**
PASS sequentially with zero failures (first full source audit).
P0496 actual-source native aura and P0488 recovery fixtures PASS.
Native HELPFUL first-row anchor fixture now also asserts missing-anchor
fail-open, native OOC/combat continuity, and independent preview.
`check_memory_health.py` PASS 0 errors/0 warnings.
`git diff --no-index --check` on reconstructed P0496 baseline and
P0497 candidate PASS (only expected path differences, no whitespace
errors). Preliminary guarded ZIP payload parity (18/18), stage/rollback,
wrong HEAD and tampered-source/payload refusal PASS. New native frame
is still a Blizzard-managed data consumer: no Lua secret reads or new
protected native writes. All client visual behavior UNVERIFIED pending
WoW test; L-054 and L-057 remain OPEN. Exact-final payload recheck
will follow archive rebuild with this receipt.

## P0504 — Exact-candidate quest handoff / false quest giver / flight intake (2026-11-21)

Repo authority: GitHub `main` P0503 `325f4dc14c440b18cf27cfddabd97d00c18a06c9`
verified before candidate construction; P0503 pushed while a P0502-targeted
P0503 R2 draft was running, so that old-baseline draft was **not released**.
Candidate rebuilt on P0503 tracked baseline including P0503_MANIFEST.txt,
with cross-checked Git blob SHA for actual changed owners, documentation and
inherited P0503 fixture. Version 0.0.370-dev; P0502 camera and P0503 trainer
service handoff unchanged.

Narrow evidence: P0502 Forever #20865 12:05:37 had a reported brief Blizzard
quest popup after #20852 gossip restore before quest link; #20897 12:06:11
shows Sergeant De Vries NPC955 as quest-giver with no native offer per user.
Quest remedy holds already parked gossip across directly validated quest-link
native dispatch until next authoritative stage or one-shot fallback; compass
remedy gates DB-inferred candidates only after same NPC native no-offer
observation, never native-confirmed quest offers. No polling/protected
inspection/foreign frame suppression. New second quest popup has no distinct
report; L-002 still OPEN. New flight path UI concern L-004 is not supported by
a live flight activation in supplied diagnostics (`hostResult=not-attempted`):
recorded for targeted evidence, with no speculative flight code mutation.

Initial P0504 working candidate (without flight-intake ledger and this audit)
completed 365/365 historical STATIC contracts; ZIP was not handed off. The
final audit-bearing candidate MUST pass the entire 365 checker suite afresh,
changed Lua parse, diff hygiene, changed-byte ZIP readback, and baseline/payload
guards before release. WoW quest, compass, service and flight behavior remains
UNVERIFIED beyond the user's explicitly scoped P0502 gameplay feedback.

P0504 R1 preflight refusal (not released): new flight-intake handoff summary
was 8016 bytes, exceeding 8000 byte guard. The source/debug candidate
never ran the full checks in that attempt; no Git/worktree user edits.
Summary compressed without altering runtime logic; rerun final gate.

## P0507 — Compass marker color-only pre-handoff audit (2026-11-21)

Authority: verified GitHub `main` P0506 `d7266456ddca93693589c944985366cbeb6310b0`; reconstructed tracked P0506 candidate plus Git-verified `P0506_MANIFEST.txt`. Incident: user requests unchanged POI shape/size, more distinct golden quest givers and less saturated nonquest/service icons. Source: 8 quest/POI and 32 service glyphs share authored `compass_local_poi.tga`; all must preserve their existing dimensions/alpha/focus/one-tape bearing. Quest-linked POI is a visual attribute, not a new eligibility or current NPC proof. The P0427/P0336/P0337/P0236 contracts pin ownership/source and geometry; preserving original service `SetVertexColor` is mandatory. No image/assets modified.

Candidate: RGB-only palette and a derived quest-linked POI flag, version parity, distinct L-060 and evidence. No `C_Map` or QuestieDB gating edits, no protected or secret accesses, no extra tickers. New checker validates exact tint separation, category palette, unchanged dimensions, source/focus contracts. The full historical checker suite, Lua syntax, checker-version policy, memory-health, exact candidate readback/ZIP hash and transactional apply refusal are required before release. Client visual approval remains UNVERIFIED.

P0507 preflight receipts: 11 changed preexisting source/document blob SHAs were independently compared with remote `main` and matched; `P0506_MANIFEST.txt` SHA `a54fc208cfc9c47381f983c32fa8cfcc4894f7d8` matched remote. The first local editor pass refused a nonexistent mid-file L-060 ledger anchor (the ledger is an append-only table after its narrative); no final file was released. The first palette checker overconstrained a luminance delta (`0.13`) and rejected the intended muted flight hue; numerical threshold corrected to `0.10`, with all 16 hues still checked. The first handoff recap was 8005 bytes versus the 8000-byte hard guard; compacted to 7992 bytes before full testing. No historical checker was weakened. The first exact-candidate suite then passed **367/367 STATIC**, `check_checker_version_policy.py` PASS, `check_memory_health.py` PASS with zero warnings, `git apply --check --whitespace=error-all` PASS, and ZIP byte readback 15/15 PASS. The final audit-bearing archive must re-run the same full suite; P0507 client visual quality remains UNVERIFIED.

## P0510 — L-030 all-distinct holiday quest gate audit (2026-11-22)

P0509 `b7552e8` verified on GitHub `main` before rebuilding the source.
QuestieDB/Trinity QuestSort sources confirm ten distinct holiday sorts,
while generic Seasonal -22 lacks a particular holiday identity. Published
numeric calendar IDs conflict (P0509's 327 Lunar vs Brewfest), so numeric
ID-only admission is removed. Runtime gates use read-only current-day
HOLIDAY title matching, with cached day rollover invalidation and native
current-offer precedence; no timers, calendar writes, or blanket suppression
of normal categories. Existing P0509 historical checker and fixture are
strengthened to retain Lunar regression coverage under the generalized
logic. Unknown/localized/generic classification remains an explicit
conservative limitation rather than a claim of full realm knowledge.

First local focused P0510 checker refused missing evidence file during
source-only construction; corrected before release, no repository user edits.
Complete 370-checker suite, Lua syntax/version checks, exact payload archive
hashing, git diff whitespace, guarded transactional applier and remote
baseline verification are required. Record verified results after running.

P0510 historical audit negative and corrective: initial full source
candidate yielded **365/370**, five documentation-heading failures because
the new P0510 section was prepended ahead of the active P0486 checkpoint.
Affected P0381/P0408/P0443/P0448/P0449 contracts remained unchanged; move
the new section under P0486 rather than weakening those checks. All five
then passed individually. Corrected full **370/370 static PASS** using
existing Python checkers (including the two Lua source fixtures via
`texlua`), version-policy PASS and memory-health zero warnings. Changed
file whitespace 17/17 clean. GitHub baseline P0509 `b7552e8` verified;
14 changed original blobs matched remote Git SHA. No in-game behavior
was inferred from static checks. Final receipt-bearing candidate must
still be rerun and archived with exact SHA/readback.

A following 370/370 check run overlapped a final tightening of Darkmoon
Faire title matching (explicit location variants only, not open prefixes),
so that result is not treated as an exact-final byte audit. A final stable
source/checker/document candidate is reaudited separately before ZIP handoff.

## P0510 R1 — Correct exact checker inventory after user refusal (2026-11-22)

The user's signed P0510 ZIP extracted cleanly, then refused PREWRITE with
`checker list differs from the packaged candidate`. GitHub `main` remained
at P0509 `b7552e8`; no tracked writes occurred. The original helper's
370-name list incorrectly substituted the untracked, synthetic
`check_p0503_r2_quest_compass_contract.py` for real tracked
`check_p0502_camera_visit_pace_contract.py`. Thus the original assistant
370/370 declaration was not the complete authoritative historical suite.
P0510_R1 replaces that item and retains the explicit exact-list assertion;
P0502 camera behavior remains untouched. See P0510 evidence for root cause.
The original P0510 refusal remains FAILED (packaging); R1 candidate requires
full exact-byte static, Lua, git-diff and archive readback checks before
release. WoW client testing remains UNVERIFIED.

Corrected-source suite: 370/370 historical checks PASS after replacing
the synthetic P0503_R2 checker with the GitHub-tracked P0502 camera
checker. The check-name inventory matches GitHub P0509 + P0510 exactly
(370 entries; FNV64 cd72d828cd7145a3). Corrected candidate has no
observed static test failures; exact-final archive/payload revalidation
remains the release gate. Client remains UNVERIFIED.

## P0522 — Ambient NPC policy (2026-11-30)

Exact P0521 tree reconstructed from the verified P0511 author snapshot, guarded P0512–P0520 payloads and verified P0521 documentation diff. Four deliberate historical policy migrations (P0230/P0235/P0427 radius/cache and P0347 shared registrar) retain the underlying invariants and are covered by actual-source regression fixtures. Initial sweep exposed prior-field snapshot literals, dispatcher capture budget and the P0476 extracted fixture dependency. Restored explicit prior fields and dispatcher capture budget; provided the default ambient policy in the existing fixture harness without altering its assertions. No other historical checkers altered. The 8192-row dense single-role offline fixture led to replacing full sorting with bounded nearest-per-role selection (33.725 to 6.942 ms mean, synthetic only). Release gate: exact candidate 380/380 static checks, 97 Lua 5.4 parses, diff hygiene, verified payload and transactional refusal/rollback. Exact results are recorded in the P0522 release receipt. Client UNVERIFIED.

## P0523 — Navigation settings (2026-11-30)

Exact P0522 tree `138b9f747652df99b3bfb73e09ff0af4241ad10d` verified against GitHub. Relevant P0238, P0435/36/37, P0347 and P0522 contracts inspected. Initial widget fixture lacked the module TraceEvent stub; added a diagnostic-only stub, no production change. Focused fixture then passed. First full sweep caught P0477/78/79 historical handoff heading loss during byte-budget compaction; restored individual headings and kept the strict <8000-byte handoff budget, preserving prior failure evidence and all existing checkers. No historical checkers changed. Full exact candidate suite, Lua syntax, actual-source widget/policy fixture, version parity, diff hygiene, archive readback, unexpected HEAD and tamper refusal, simulated transactional rollback are release gates. Client UNVERIFIED. See release receipt for actual results.

## P0524 — Parchment minimap preview (2026-11-30)

Exact P0523 tree `5e3aaaabfb812d91ba4630953f4a1c7eb626e5cf` verified. Inspected D-046, P0521 and D-030/037/043, P0142 source limits, NativeAccess and existing visual/gallery/architecture inventory contracts. Explicit additive source and two actions migrate historical count checks; P0323 original audit stays immutable and P0524 checker preserves exact original inventory plus named addition. No native ownership or gameplay source mutation. Exact candidate full suite, actual-source Lua fixture, syntax, version parity, archive hashes, baseline/tamper refusal and rollback gates. Client UNVERIFIED; see release receipt for actual test results.

## P0525 — Live native-backed minimap trial (2026-11-30)

Exact P0524 tree `7e24c0f20d3ef9c4f279a705178450858e71beab` reconstructed and verified. Inspected NativeAccess/refold/cast/interaction contracts, P0524 fixture/gallery inventory, P0473/74 binding contracts, D-046/030/037/043/048 and P0521. Only NativeAccess owns native mutation. Preliminary implementation exposed inherited Preview.root risk after fixture build; isolated method-only live instance and exercised both in actual-source fixture. Injected setup/restore errors test rollback and retained lease. No native child/mask/shader mutation or overlay coordinate assumption. Two historical checkers expand binding count from one to two, preserving first exact mapping and behavior. Initial full sweep failed historical CURRENT byte cap and STATUS leading-heading contracts; compacted summary wording only, retained old evidence and restored required leading heading without changing checkers. Exact candidate full suite, Lua parsing, diff hygiene, archive SHA/readback, baseline/tamper refusal and transactional rollback gates. See release receipt for actual results. Forever UNVERIFIED.

## P0526 — Fixed native minimap ring removal (2026-11-30)

Exact P0525 tree `0158514293ccf264cebe593a1054499e9029bfcc` verified. Inspected P0525 lease and binding contracts, upstream fixed/rotated minimap atlas source and ScriptRegion/TextureBase API documentation. Historical P0525 actual-source fixture extended without replacing prior assertions; new checker requires narrow texture capture, restoration before lease removal, no child/terrain/mask changes, safe rotation withdrawal and L-063 OPEN. Initial CURRENT byte cap failed; compacted latest summary only, retained evidence. Client shape and visual result remain UNVERIFIED; no native child-frame control or mask mutation. Exact candidate suite, syntax, archive/refusal/rollback and diff gates required; actual results in release receipt.

## P0527 — Larger live minimap viewport (2026-11-30)

Verified P0526 tree `fbbfd04a396953d974851898006326c7655215dc` and handoff hashes. Inspected P0524–26 contracts, NativeAccess ownership and P0521 capability audit before edits. Existing native whole-cluster capture/restore unchanged; no unsupported child geometry/mask. User #29670 ring absence scoped PASS; latest screenshot not present, older capture not substituted. Existing fixture extended, new contract covers separate live dimensions, non-square fit, screen/secret/scale rejection and existing restoration. Source fixture passed. Full exact-candidate checker inventory, syntax, diff and canonical archive/refusal/rollback gates mandatory; actual results in release receipt. Client UNVERIFIED.

## P0528 — Rectangular minimap capability and launcher isolation (2026-11-30)

Verified P0527 main `c1ce23dec5a9c4d95e5d3faee78e9e8f071e0250` and tree `21237e659e6b27c244ab98a2c6fd26a0135b99c3` from GitHub Git commit endpoint and independently reconstructed archive blob/tree hashes, exact 385-checker baseline. Inspected P0524–27, D-030/043, P0521 source boundaries, native ownership and pinned upstream setter/rotation/zone/compartment source; LibDBIcon public registry. No documented native mask getter: no guessed stock mask, explicitly scoped one native setter observation/guarded writer, only with prior token; old P0525–27 prohibitions on direct mask calls and all other mutations preserved and strengthened with exact allowed references. Original and extended actual-source fixtures passed on genuine Lua 5.4 shared library runner, including secret/absent token, external mask override, failure rollback and untouched native controls. No client screenshot/journal substitution, no client PASS. Exact final full candidate checks, Lua syntax, diff hygiene and canonical transactional archive gates required; release reports actual results.

First full candidate sweep: 385/386 PASS; P0172 `check_native_access_contract.py` correctly rejected the newly introduced `hooksecurefunc` token. Explicit contract migration permits exactly the capability-tested read-only native mask setter observer (two references inside its single function, exact guarded installation, no presentation mutation); all other hook prohibitions and historical invariants remain. Re-run the complete candidate inventory; no runtime claims.

## P0529 — Independent minimap terrain and header layout (2026-11-30)

Verified P0528 `25de9eceae5d494ad3d8330e39ee93593587068c` and exact reconstructed tree `adc2635d7c43cffdfe70b4e0f70b77e86dcd6db5`; inspected AGENTS/CURRENT, P0528 record, L-063–066, roadmap, historical P0172/P0524–28 and other NativeAccess/ownership contracts, pinned upstream minimap layout/texture/hierarchy APIs. Actual #29912 square PASS scoped; fit/header FAIL, launchers PARTIAL; exact source/deployed/capture versions verified, mtime screenshot correlation. No automatic stock-mask guess. P0529 narrowly extends native geometry capture/restore and explicit Report Bug-only bounded direct-child inventory. P0525–28 old no-enumeration checkers permit exactly the one read-only audit; P0526 capture extraction scoped to actual ring capture. Existing protections and no mutation of unknown surfaces preserved. P0525–29 actual-source fixture passes including independent geometry, unknown/secret fallback and fault injection; P0524 fixture unchanged and passed. Exact candidate full static checkers, syntax, hygiene, canonical archive readback/refusal/rollback mandatory. No client PASS.

Initial canonical fast preflight REFUSED before full suite: CURRENT_HANDOFF 8024 bytes exceeded 8000-byte threshold. Compacted the top summary only, preserving milestones and detailed evidence; rerun complete exact candidate.

## P0530 — Automatic stock square mask and native minimap footer (2026-11-30)

Verified P0529 `378d5b6e812aa0b4915296b57e5a251055d5e4ad`, exact tree `5d4a7eccc021d3a7440cdfd973ef73f84a328d8a`, AGENTS/CURRENT and linked P0529 evidence, ledger, handoff, active and roadmaps, pinned Camelot mask/Diel and native coordinate XML. New session254 screenshots and exact diagnostics hash establish repeat first-open FAIL, square fill/header PASS scoped, fixed icons also present with map closed. P0530 intentionally replaces exact-only initial policy with narrowly bounded stock restoration on known build/layout, not a proof of unobserved custom mask; no CVar mutation or reset. Existing observed/restricted and external supersession preserved. Footer Diel/coords exact scale/anchor restore, center owned zoom only if coords captured. Unknown HUD icons, tint and untested runtime remain open. P0529 checker migrated the specific exact-only literal, previous P0524–29 actual source and P0530 fixtures PASS, 97 source files parse. Full canonical suite and archive refusal/rollback required, no client PASS.

## P0531 — Minimap drag coverage and parchment treatment (2026-11-30)

P0530 `cafcd4c` verified. Forever #30256 square first-open policy, fill, full header and footer scoped visual PASS; user reports limited drag FAIL and incomplete Logres style. P0531 exposed parchment drag plus visible Alt-drag mode, six native zoom stops, gold close, existing panel artwork and mouse-disabled warm wash. L-067/068 OPEN; full illustrated terrain/marker renderer not established. Client UNVERIFIED. Evidence `docs/memory/evidence/P0531_MINIMAP_DRAG_AND_STYLE.md`. Verified exact baseline tree and current startup memory, latest diagnostic hashes and screenshot. Initial optional footer painter recipe rejected in fixture; replaced with root background art and reran focused tests. Full candidate checker suite and archive audit required. No client PASS for P0531.

## P0532 — Minimap interaction and reversible control isolation (2026-11-30)

P0531 `15557db` verified. Forever #30338/session258 0.0.394-dev: square/fit/ring scoped visual PASS, user confirms footer zoom PASS; native +/- visible, native header style/drag FAIL, Alt-left FAIL despite prompt. P0532 adds explicit higher-strata mouse handling, owned header/territory tooltip, exact button parking and square shape provider. L-066–069 OPEN; full renderer deferred. Forever UNVERIFIED. Evidence `docs/memory/evidence/P0532_MINIMAP_INTERACTION.md`. Exact baseline tree, startup memory, P0531 incident and source audit. Initial focused checker rejected leftover P0172 SetParent ban; explicit bounded writer exception corrected, prior checks rerun. New fixture and syntax pass; full canonical candidate suite and archive audit required. Native mouse arbitration, wheel and restoration client UNVERIFIED.

## P0533 — Direct terrain drag and restrained minimap palette (2026-11-30)

P0532 `8f5aa6f` verified. Forever #30420/session259 0.0.395-dev: user reports functionality good; 10 starts/stops/saves, 5 Alt down/up, 0 failures; square fit, no duplicate zoom visual PASS scoped, owned header/shape provider active. User prefers ordinary left-drag. P0533 exact three-slot native mouse binding lease (no drag registration writes), stationary native clicks, optional Alt over pins/fallback, known native artwork palette and compact title. L-066–069 OPEN; full renderer deferred. Client UNVERIFIED. Evidence `docs/memory/evidence/P0533_MINIMAP_DIRECT_DRAG.md`. Verified exact baseline tree; P0532 capture + source audit, actual-source fixture and 97 Lua parse checks pass, old native/minimap contracts and version policy pass. Initial author transform refused duplicate close/stock anchor before writes, fixed explicitly scoped both paths. Complete candidate suite and ZIP/rollback audit required. Runtime native arbitration, click synthesis, tint persistence, stock restoration and full visual fidelity UNVERIFIED.

## P0534 — Adventurer's Chart design (2026-11-30)

P0533 `0986ccd` #31016 direct gate FAIL, 0 direct events; palette visual FAIL. P0534 chart design approved; real tiles/transform/XP/waypoint/density/campfire gates; P0535 owned prototype; no runtime change. Exact tree, docs-only scope, reference SHA, complete candidate static suite and archive rollback checks required. Canonical text-diff builder refuses binary PNG; use its byte-payload zip packer with unchanged guarded applier and explicit byte/hash/allowlist audit. No runtime changes.

Initial candidate audit: 387/391. Four historical handoff contracts (P0477-P0480) refused condensed P0477-P0479 headings. Restored exact headings and shortened only the current navigation summary to preserve the size limit. No checker or runtime changes; rerun complete candidate audit before release.

## P0535 — Independent chart prototype (2026-11-30)

P0534 `a3ab0c7` verified. P0535 isolated chart prototype: real zone-map tiles, north-up yard-scaled snapshot, owned left drag, six local zooms, passive XP/rested sample, explicit aura identity probe. Native minimap unchanged; no density or waypoint writes. Client UNVERIFIED; L-067/068 OPEN. See `docs/memory/evidence/P0535_CHART_PROTOTYPE.md`. Complete static suite, exact candidate, syntax, archive/refusal and rollback audit required; runtime UNVERIFIED.

## P0536 — Chart refresh and progression refinement (2026-11-30)

P0535 `4e46229` #31796/session266 0.0.397-dev: owned drag 3/3 PASS scoped; level15 XP/rest ordinary PASS; blank map `Map changed - refresh` FAIL, L-070 OPEN. P0536 event revalidation, identical sample reuse, failure/history diagnostics, 72-tick XP ring; native unchanged. Client UNVERIFIED. See `docs/memory/evidence/P0536_CHART_REFRESH.md`. Full static, syntax, archive/refusal and rollback audit required; runtime UNVERIFIED.

## P0537 — Reject world-map quick-map renderer; return to native minimap (2026-11-30)

P0536 `80aa6e5` #32050/#32127/#32129: regional tiles render, XP/rest ordinary, Camp Benefits 1229741 observed; user rejects lack of local detail. P0535/36 renderer REJECTED (L-071); P0534 artwork retained, renderer plan superseded. Resume P0532/33 native-backed map; L-067/068 OPEN, L-070 unclosed/inactive prototype. See `docs/memory/evidence/P0537_NATIVE_MINIMAP_REBASE.md`. Exact baseline tree verified; documentation only, no runtime or checker changes. Scope: original approved image unchanged, prior failures retained, current/ledger/handoff/roadmap synchronized, exact guarded archive and rollback audit. No new Forever PASS.

Initial exact-candidate audit: 388/393 passed; five historical roadmap-heading contracts failed because the new P0537 entry displaced the required P0486 heading in the active phase and top-level roadmaps. Preserve the original heading and insert P0537 after that section; no checker changes. Rerun the complete suite before handoff.

## P0538 — Native minimap progression and positive Camp Benefits (2026-11-30)

P0537 `74fc681` verified; native live shell only: 68-unit progression row, passive XP/rested medallion and positive Camp Benefits 1229741; unknown never absence. Native local terrain, controls and drag fallback retained. L-067/068/069/071 OPEN; L-070 inactive prototype. Client UNVERIFIED. See `docs/memory/evidence/P0538_LIVE_PROGRESSION.md`.

Exact remote tree/author kit verified. Actual-source P0525–P0533 native regressions and new P0538 passive XP, aura/unknown/event/cleanup/fail-open tests; P0535 separate prototype fixture passes. Historical P0535 hash retains exact original digest after removing only additive P0538 block and reverting two exact owned-shell lifecycle/height edits. Original runtime XP and native routing hashes preserved (two exact owned lifecycle calls only). New contract, 97 Lua syntax, complete historical suite, exact guarded byte payload including two TGA assets, baseline/refusal/rollback audit required. Client UNVERIFIED.

## P0539 — Compact native minimap and brown-terrain isolation (2026-11-30)

P0538 `f414ad7` #32330/session271: XP/rest ordinary, Camp Benefits direct positive PASS scoped; user reports intermittent brown terrain and header/layout FAIL. L-072 OPEN. P0539 447-height compact footer, gold centered owned title, remove decorative dots and terrain wash; no renderer/drag change. Same-location stock comparison on recurrence. L-073 guarded complete-list hearth absence/cold art candidate. Client UNVERIFIED. See `docs/memory/evidence/P0539_MINIMAP_CLEANUP.md`.

Initial current-memory length guard refused the expanded summary; condensed current action without removing historical evidence. Exact native delta limited to footer y14 and owned render intent; approved artwork, XP, rejected chart retained. Prior contracts scoped only to explicitly superseded presentation; P0535 digest reverse hunks retained. Actual-source fixture and complete audit, guarded archive/refusal/rollback required. Client UNVERIFIED.

## P0540 — Landscape native chart and utility emblems (2026-12-01)

P0539 `e83a4e3` #32989/#33009/#33011 session273: compact header/interaction user PASS, XP/rest and ordinary camp absence PASS; terrain missing in live and released stock comparison, L-072 OPEN native/context cause unproven. User requests landscape, tracking/time/calendar/mail art. P0540 460x405 folio, unchanged 328 square native terrain, right progression margin, widened title, captured utility art leases. True rectangular terrain deferred; L-066/068/073 scoped progress; L-067 OPEN, L-071 REJECT. Client UNVERIFIED. See `docs/memory/evidence/P0540_LANDSCAPE_MINIMAP.md`.

Exact reconstructed P0539 tree verified. Inspected historical live minimap fit, capture/write/restore, input and chart digest contracts. New actual-source utility fixtures PASS; earlier incorrect diagnostic anchor and stale fixture geometry/OFF precondition recorded in evidence. Prior checkers changed only for intentional live presentation and exact historical digest reverse hunks. Candidate release gate: 396/396 historical/static checks, 97 Lua source parses, exact allowlist/whitespace, complete payload reconstruction and baseline/tamper/rollback simulation must PASS before ZIP delivery. Runtime remains UNVERIFIED; do not infer native rectangle or pixel proof.

## P0551 R1 — PREWRITE refusal and correction

P0551 original ZIP (SHA-256 `97260cb4f92131a63c194cb8ec53cd7903bd69eca9288ba9275eff1ff074aa09`) refused in PREWRITE on user WSL. P0381/P0408/P0443/P0448/P0449 require the four active roadmap files to start with the checkpoint designated by the first bold P-ID in CURRENT.md (P0486). Original payload incorrectly prepended P0551 ahead of that retained marker. User interrupted remaining checks; no full PASS or additional failure count inferred. PREWRITE runs only in a shadow tree, before tracked writes; local tracked status and baseline bytes must be verified before retry. R1 retains P0486 as the historical contract anchor and inserts the P0551 section immediately after it in all four files. No checker or runtime changes; original evidence and next action retained. Exact candidate full suite, Lua syntax and ZIP integrity checked before handoff.

R1 first assistant-side full audit additionally caught P0481/P0482 historical handoff-marker failures: the original payload removed the colon from `# P0481:` when compacting memory. Restored the exact marker and compacted two spaces in the new checkpoint line; preserved byte budget and every prior historical marker. Rebuild exact archive and rerun complete suite; no source/checker edits.

## P0555 — Local quest history completeness (2026-12-02)

P0554 main `a06aa77e` verified; reconstructed P0553 author archive plus exact P0554 payload and remote manifest; compare confirms one commit and matching path list, source blob hashes checked. Incident #36612, L-030/L-074 recurrence. Inspected historical P0483/P0542/P0543/P0550/P0553/P0554 contracts; no native/protected or driver changes. Actual-source history fixture PASS; complete historical suite 407/407 PASS (including checker-version policy and P0550/P0553/P0554 fixtures), 155/155 Lua 5.3 loadfile syntax PASS, exact candidate diff hygiene PASS. Canonical builder reconstructed candidate bytes; deterministic ZIP, payload hashes, wrong-HEAD and tamper refusal, simulated POSTWRITE failure with complete rollback and no manifest PASS. Real WSL PREWRITE/POSTWRITE remain user-side gates. Client UNVERIFIED. See docs/memory/evidence/P0555_MINIMAP_LOCAL_HISTORY.md.

## P0556 — Dense-city minimap presentation (2026-12-02)

P0555 main `177f562f` verified; 19 changed remote Git blob IDs match reconstructed candidate baseline from P0553 author kit + P0554/P0555 exact payloads and manifests. Reviewed L-030/072/074, P0545/46/48/49/53/54/55 contracts and source. Scoped historical migrations only for explicitly superseded width, transfer, terminal budget policy; no native mutation/driver/cache extension. First candidate fast preflight REFUSED CURRENT 9879 bytes (limit <9800); aborted incomplete author suite, compacted active summary, no tracked user writes. Targeted actual-source tests, all 155 Lua syntax loads (texlua/Lua5.3), diff hygiene passed. First completed author audit REFUSED 364/408: compacted P0317–P0320 range omitted literal P0318/P0319 required by 44 historical contracts. Restored each explicit ID; CURRENT 9768 bytes; no checker weakened. Final author release acceptance requires 408/408 on the exact corrected candidate, Lua syntax/diff PASS, canonical ZIP reconstruction, hashes, wrong-baseline/tamper refusal and injected postwrite rollback PASS; applier receipt records PRE/POST separately. Client UNVERIFIED. See docs/memory/evidence/P0556_MINIMAP_DENSE_PRESENTATION.md.

## P0557 — Native quest-giver suppression investigation (2026-12-02)

P0556 `4eaa5352` verified, Forever 71139 session307 #36776/78/80/82/84: all five density fields rendered, three terminal budget subsets; scoped PASS, contrast FAIL #36784 DEFERRED by user. Native terrain dropout recurs (L-072); no accepted markers, P0554 UNVERIFIED. P0557 read-only MiniQuestFilter v1.0.1 source audit negative: no verified selective available-giver control. #35933 stock isolation was turn-in question mark only. No import, broad mutation or retry; reopen only with exact-build dedicated API or confirmed available-only owner. Preserve native fallback, current density, all controls. L-030/072/074 PARTIAL. Docs-only; runtime 0.0.415-dev unchanged. See docs/memory/evidence/P0557_MINIQUESTFILTER_SOURCE_AUDIT.md.

Author: supplied tracked baseline tar, original audit and nested handoff hashes verified; reconstructed exact Git tree `3a07a3c8eaf3a9c1c1f45c106e210fa2abaa688d`; remote HEAD matched. Documentation-only, no runtime or checker edits. Preserve original source audit as prefix plus scoped diagnostic intake; historical P0486 anchor and literal IDs retained. Full exact-candidate static suite, diff check, canonical ZIP readback/tamper/wrong-baseline and rollback simulation gate release. WSL pre/post remain separate. No new client PASS.

## P0605 — Quest Journal and zone proximity focus

Exact P0604 verified main/tree as above. Reviewed P0473/74 accepted cycle, P0544 single focus writer, P0559–63 objective geography/identity, P0597 journal lifecycle, P0603/04 waypoint input/readback. New scope explicitly extends user-approved native focus policy with one shared setter; preserve no extra driver, native fallback and all unrelated restrictions. Initial targeted checker rejected added QUEST_TURNED_IN (removed; historical exclusion preserved). Actual-source targeted fixtures pass; full exact candidate audit, 99 Lua syntax, version/diff, deterministic ZIP, wrong-head/tamper and rollback gates required before handoff. Client UNVERIFIED. docs/memory/evidence/P0605_QUEST_JOURNAL_PROXIMITY.md.

## P0606 — Quest Journal lifecycle and compact scrolling (2026-12-07)

P0605 `9a3d170e` verified; Forever71309 session398 #48471/73/75/77 runtime FAIL, focus inactive/processed0, 36 accepted/0 local, overlapping parchment. L-089/090 OPEN. Correct preference initialization in ApplyPreferences (not PresentLines), consume owned changedRows; actual enable/pref/progress event tests. Shared Craft width/height (5 professions 460x296), fixed Auto, bounded wheel/slider scroll, no upward clamp into footer; minimum/cap/above fallback, better title contrast. Existing single setter/geography/waypoint/X contracts unchanged; client UNVERIFIED. L-025 deferred. Evidence: docs/memory/evidence/P0606_QUEST_SCROLL.md.

Author verified exact Git tree and diagnostic/ZIP hashes. Reviewed P0473/74/P0544 single accepted focus writer, P0605 geography and focus constraints, P0597 Craft and P0524 chart contracts, objective/context and module ownership. Intentional migration only P0605 pagination assertion to scroll and lifecycle fixture; original geography/single writer/guard/close coverage retained. P0605 old-source fixture fails real startup assertion; targeted new source and Craft/preview/context/objective contracts pass. All exact-candidate 445 historical checks, 99 runtime Lua parses, version/diff, deterministic payload, baseline/tamper refusal and injected rollback hard-gate delivery. Client UNVERIFIED. No native API, stock frame mutation, new driver or waypoint policy change.

First draft fast preflight REFUSED CURRENT_HANDOFF 8002 bytes (limit <8000); compacted handoff whitespace and shortened new evidence filename, restoring historical scoped qualifiers in CURRENT. No full suite run or tracked user writes on first draft.

First complete suite rejected P0535 archived controller digest after adding owned Quest Journal close on successful chart drag. Preserve original digest and reverse only the exact three-line P0606 callback before comparison, matching prior P0544/P0538/P0540 presentation reversals; no old source assertion removed. Rebuild and rerun all checks.

## P0607 — Shared journal opacity (2026-12-07)

P0606 `7b72a8f` verified; user approves journal except opacity. L-090 PARTIAL, L-089 OPEN (no separate functional proof). Remove only Quest Journal parent-alpha bypass, match Craft inherited opacity; same dimensions/scroll/focus/waypoint/X. Client UNVERIFIED. L-025 deferred. Evidence: docs/memory/evidence/P0607_JOURNAL_ALPHA.md.

Exact baseline tree verified. Reviewed P0597/P0524 Craft and chart ownership, P0605/P0606 source/scroll/lifecycle contracts, P0535 archived controller, restoration/alpha exclusions. Only superseded independent-alpha assertion migrated to parity; all historical focus/scroll/input invariants retained. Actual-source fixture compares both real journal builders under changing shared root opacity; baseline rejection required. Full exact-candidate 445 checker suite, 99 Lua parse, version/diff and deterministic ZIP/baseline/tamper/rollback audit before handoff. No claim of client PASS.

Initial author draft exceeded compact CURRENT/handoff byte budgets, with final first preflight refusal at 8000-byte handoff. Compact redundant prose/separators only; retain historical evidence, references and contract headings. No tracked writes.

## P0608 — Automatic focus checkbox (2026-12-07)

P0607 `44f184e5` verified; screenshot translucent journal, 1 local/34 accepted, Auto Selected, focused Explosive Consultation 694yd. L-089/090 PARTIAL; no comparative opacity or movement/manual/cycle proof. Match tracker [x]/[ ] in right-side Auto status, preserve Waiting/Unavailable, selected diamond, scroll, focus and waypoint. Client UNVERIFIED. L-025 deferred. Evidence: docs/memory/evidence/P0608_AUTO_FOCUS_CHECK.md.

Exact baseline tree verified. Reviewed Craft ownership, chart tracking preference label, P0605/P0606 focus/scroll and P0607 shared alpha contracts. Only status literals changed; no historical assertion weakened. Expanded actual-source test covers manual/auto/pending/combat, and baseline must fail new expectation. Full 445 checker suite, 99 Lua parse, version/diff hygiene and deterministic ZIP/baseline/tamper/rollback audit required before delivery. No client PASS claim.

Author audit R0: compact CURRENT draft exceeded byte budget; attempted compaction shortened P0571 reference and full candidate returned 444/445, failing check_p0571_objective_x_hatch_contract.py on missing literal P0571 only. Restore exact P0571 and P0570 references, trim redundant punctuation only; no checker relaxation or runtime changes. Repeat full exact-candidate suite. No tracked writes.

## P0609 — Selected player menu and group-anchor capability (2026-12-07)
P0608 `ad7daf0c` verified; user approves checkbox. User requests group-only green world plates and player invite/whisper/inspect access; L-075 OPEN, L-091 BLOCKED on group-only anchor proof. Selected-player visible secure menu uses native togglemenu, OOC only, restore stock on refusal; no friendly CVar change, no group/raid frame suppression. Existing Phase H Nameplate Lifecycle now samples bounded roster anchors and group ADD evidence. Green renderer deferred, client UNVERIFIED. L-025 deferred. Evidence: docs/memory/evidence/P0609_PLAYER_MENU_GROUP_ANCHORS.md.

Exact reconstructed baseline tree verified. Reviewed D-042, P0440/45/59/60/65 world lifecycle, P0466 CVar policy, P0471/P0360 target stock restoration and P0564 SELF menu. P0609 adds safe native menu and read-only roster capability; no green plate suppression. Full actual-source regression including restricted input and restoration, historical P0466/P0471 test seam parity, complete exact candidate suite, Lua syntax and guarded ZIP audit required. Client UNVERIFIED.

## P0610 — Instance navigation and group exit (2026-12-08)
P0609 `6689afa6` verified; #50474/50751 instance chart FAIL, no currentMapID; #50806 outdoor/indoor-zone recovery. Duplicate native/Logres group UI and missing leave reported. P0610 ordinary local map/instance basis gates instead of blanket instance rejection, native blips retained; existing compass/focus cadence in instances, explicit native Leave party/raid and SELF fallback OOC. Report Bug samples bounded group anchors. L-075/092/093 OPEN, L-091 BLOCKED; no stock group suppression or green world plates without proof. Client UNVERIFIED; L-025 deferred. Evidence: docs/memory/evidence/P0610_INSTANCE_GROUP.md.
Exact P0609 reconstructed tree matched remote. Reviewed map basis/floor/cache, native clean lease, compass/corpse cadence, proximity and group/menu contracts; preserve ordinary-only reads and stock fallback. Expand actual-source regressions for local instance map admission, cross-floor refusal, native markers, focus, leave action routing and hidden compass driver; full exact-candidate checker, Lua syntax, diff, canonical ZIP and baseline/tamper/rollback audit gate. No client PASS claim.

## P0611 — Group and incident provenance (2026-12-08)
P0610 `c8b06204` verified. Session415 #51813 shows stock party and Logres roster, combat-deferred exit; #51844 ungrouped, one native leave request unconfirmed. Both screenshot requests succeeded; reported missing capture and death not established by journal. L-020/075/093 OPEN; L-091 BLOCKED; L-092 OPEN. P0611 logs input, early capture entry, snapshot assembly outcome, group/life events and owned leave transitions; no ownership or native action changes. Client UNVERIFIED. Evidence: docs/memory/evidence/P0611_GROUP_CAPTURE.md.
Exact baseline tree matched handoff; remote main SHA verified. Reviewed P0372/P0431 capture contracts, P0609/P0610 native fallback, P0564/P0610 actual-source fixtures. No historical assertion weakened; fixture supplies addon namespace for trace calls. Client UNVERIFIED.

## P0612 — Shared ready-quest destinations (2026-12-08)
P0611 `9c059abc` verified. Forever 71309/0.0.467-dev session417 #52530/52535/52542: q92750 ready, native NPC question mark, no compass/chart turn-in, 29 accepted/29 processed/0 local/0 points, map1453, indoor and outdoor, manual focus also fails. All three incident captures succeeded; L-020 scoped capture PASS, prior missing click still OPEN. P0612 fixes missing required UnitFactionGroup("player") argument; publishes same complete bounded proximity generation to both renderers for ready quests missing native accepted rows. Existing native exact-map POIs first, qualified historical finisher, exact-map waypoint fallbacks; no new polling or native mutations. L-010 OPEN, L-089/L-074 PARTIAL; L-072 independent. Client UNVERIFIED. Evidence: docs/memory/evidence/P0612_TURN_IN_DESTINATIONS.md.

Author preflight: verified P0611 changed blobs, P0610 tar/tree; inspected P0222/P0336/P0337 compass, P0543/44/46/48/49/54 chart and P0560–63 historical objective, P0605/0610 proximity/instance contracts. New fixture strict required player argument, native precedence, map-scoped refusal, ready publication/invalidation, no repeated DB reads, marker-only chart publication/withdrawal and unchanged density. Initial fixture authoring anchor matched both initialization and reset; corrected to scoped replacements before packaging (no tracked writes). Full exact candidate suite, Lua syntax, diff hygiene and guarded deterministic ZIP/rollback release gate. Client UNVERIFIED.

First exact-candidate suite rejected the active-reference compaction because P0375 and P0380 historical contracts require the P0375/P0377 patch identifiers in CURRENT. Retain both identifiers in the historical index; original evidence files remain unchanged. No historical checker relaxed or tracked write performed. Strict faction mock against original P0611 fails at missing turn-in points, corrected candidate passes. Actual compass and chart consumers pass targeted Lua fixtures; all 99 addon Lua files parse in Lua 5.4. Canonical builder replays the final diff into a byte-identical shadow, guard/rollback simulation uses mocked HEAD/status and checker outcomes (full checker suite executed separately); no actual Git commit or user checkout apply performed.
P0478 exact historical source assertion also rejected the combined mapOnly initializer. Keep its existing providerNPC initializer intact and apply the historical-ready-row map-only classification separately. Original NPC range/arrival and label contracts remain unchanged; no historical checker edited.

## P0613 — Quest information hover (2026-12-08)
P0612 `3f4ab5b4` verified; user reports worked, screenshot q92750 ready in Old Town, focused 483 yd/1 local of 29 and compass pennon visible. Scoped destination PASS; chart point outside view may not render, no post-claim/combat verification. L-010 OPEN, L-089/L-074 PARTIAL. User approves shared quest summary/rewards hover. P0613 on-demand QuestieDB objectives/base reputation plus accepted-ID native XP/coin/guaranteed/choice items/live progress; ordinary-only bounded reads, no writes or new driver, title fallback, existing input/geometry. Client UNVERIFIED. Evidence: docs/memory/evidence/P0613_QUEST_INFORMATION_HOVER.md.

Author audit: verified remote P0612 changed blobs and exact local candidate/manifest, reviewed P0597/P0605/P0601/P0612 and P0544 chart and P0244/45 reward contracts. Preserve existing 99-file TOC, one native focus setter, tooltip ownership, no timer/update/selection writes. Actual-source fixtures cover provider/source refusal, explicit IDs, icons/quantity/quality, partial rewards and row/pin reuse. Require full exact candidate suite, syntax/diff and deterministic package/guard audit before delivery; no client PASS for P0613.

First candidate diff-hygiene preflight refused one trailing space in the new evidence record; removed before packaging. No runtime change or historical checker relaxation.

## P0614 — Controller foundation (2026-12-08)
P0613 `6ef4cc95` verified; user approves quest hover, scoped visual PASS, native special reward coverage unverified. User resumes controller audit. Native Forever71309 gamepad mode, core context and secure SmartNavigation boundaries confirmed. P0614 read-only OOC capability/binding-context and glyph availability report, pure generation-gated focus model and H inert preview controls; no controller input capture, native focus calls, secure route or CVar changes. CT.1 client UNVERIFIED. Next CT.2 secure action layer/glyph proof, CT.3 native-compatible focus seam, CT.4–8 gameplay UI coverage. Evidence: docs/memory/evidence/P0614_CONTROLLER_FOUNDATION.md.

Author audit: exact P0613 changed remote blobs and P0610–P0613 package hashes checked; reconstructed receipts match remote hashes. Reviewed P0173/P0186 native special-mode gates, P0493/P0494 secure opacity/label boundaries, P0439/P0440 H view-local controls, fixed 124-action registration and 99-entry Lua contracts, P0611 incident provenance. No historical checker altered. Actual-source fixture covers ordinary and secret/overflow/call refusal, binding index/text, context, disabled and invalid nodes, stale generation, preview controls and all exit/cleanup edges. Lua 5.4 parses all 99 addon files. Exact full candidate static suite, diff hygiene, canonical ZIP replay and simulated baseline/tamper/rollback required before delivery; client UNVERIFIED. Native hardware input preview deliberately deferred, not a claimed native focus PASS.

First exact candidate 451/451 PASS. Author review found that clicking a diagnostic button with MKB could itself obscure native controller-mode evidence. Add explicit one-shot read-only INPUT_DEVICE_INTERFACE_TRANSITION observation and separate saved run, cancel on unsafe/closed context, no hardware input capture. First augmented fixture failed because its generic mock frame fabricated a method for absent `run` state; corrected mock only, actual subsequent event is ignored after unregister. Augmented actual-source binding call refusal, event setup failure, native-mode event and cancellation fixtures PASS. Full exact final candidate suite and canonical ZIP/transaction simulation revalidated before handoff; final machine receipt records apply-time results.

## P0615 — Controller observation roundtrip (2026-12-09)
P0614 `02dabbf3` verified. Forever71309/0.0.470-dev session421 Controller Check: enabled, 2 device IDs, native addon/manager and binding-text/mapped-state API present, ConsolePort not loaded; MKB mode/core false, all 72 commands readable with zero pad bindings. Observer armed then cancelled by panel-hidden; preview opened only. CT.1 PARTIAL, no controller execution proof. P0615 decouples explicit observation from panel visibility, captures at most entry/return edges with one deferred context read per edge and stale-ticket refusal, saves inert preview steps/counts. Cancel on combat, disconnect, logout, world transition, Immersion OFF or rearm. No binding/ownership writes. Client UNVERIFIED. Evidence: docs/memory/evidence/P0615_CONTROLLER_ROUNDTRIP.md.

Author audit: P0614 reconstructed exact candidate plus manifest; all 15 changed remote blobs match. Reviewed P0614 source/fixture and H.2 on-demand overlay checker. Explicit narrow revision to former blanket timer ban: only one C_Timer.After(0,deferred) call site in controller observation, at most two calls per armed roundtrip; no OnUpdate, repeating timer, native mutation or overlay timer. H.2 contract still forbids all other panel timers. Actual-source fixture extends all former capability/focus/cancellation tests, replaces obsolete panel-hidden cancellation expectation with survival and covers mismatch, duplicate edges, stale callback, rapid reversal, already-active return, logout and saved preview steps. Exact-candidate full suite, syntax/diff/package/rollback gate required. Client UNVERIFIED.

## P0616 — Native controller action handoff (2026-12-09)
P0615 `206530f3` verified; Forever71309 session422 mock focus Down skipped unavailable to map, Confirm/Back saved (scoped model PASS), native roundtrip absent. Session424 active native interface/core true, native manager/addon present, 2 IDs, normal page1 routing true; old 72 ordinary commands readable, zero pad keys, observer ended PLAYER_LOGOUT. Nine new incidents captured, native crossbar/radials visible. CT.1 sufficient evidence for scoped CT.2, not execution proof. P0616 gates five keyboard clusters on ordinary OOC native action owner/core readiness; restores existing Main/Bar2–5 ownership before hiding owned roots/feedback, retains manual routes/fails open, restores roots before normal reacquisition. Native crossbar/target/possess/radials/glyphs untouched, pet unchanged. Adds 8 native action and 7 core command diagnostic rows. Native visual skin and hardware action/roundtrip tests deferred. Evidence: docs/memory/evidence/P0616_CONTROLLER_ACTION_HANDOFF.md.

Author audit: P0615 all 16 changed remote blobs, including manifest, match reconstruction; six modified action/policy sources and contextual contract also match remote. Native exact build source supports independent action owner and storage, not safe third-party mutation of protected layout. P0616 only changes existing keyboard ownership and presentation; historical C.4 and P0416 contextual hide/show prohibitions are explicitly scoped to exclude the named OOC controller lease, with no literal zero-alpha exception. P0614 fixture retains ordinary-command checks and adds actual native family fixtures. New fixture exercises actual handoff/owner guards and simulated failure/rollback, manual routing, capability refusal and combat deferral. Runtime UNVERIFIED; exact full checker suite, syntax, diff and deterministic archive gates required.

Initial author regression detected handoff heading punctuation drift and the P0416 legacy blanket context visibility rule. Historical headings restored; P0416 scope mirrors C.4 and retains full-file zero-alpha/action/binding bans. P0170 extra-bar startup conditional retained verbatim with nested controller lease guard. Recheck exact final bytes.

## P0617 — Native controller decorative palette (2026-12-09)
P0616 `2ae84cd3` verified; Forever71309 session425 #53549 assembled/screenshot-succeeded, native crossbar visible (screenshot timestamp correlation inferred), two Controller Checks native interface/core true, ordinary route false, keyboard yielded=true/native-controller-owned; all 8 native action and 7 core commands mapped/labeled/active. Scoped ownership/binding PASS, no combat or return proof. P0617 exact-build OOC decorative palette on 28 bindable normal borders and 56 passive shadows, all-or-none preflight, restore tokens, no reserved controls/glyphs/layout/secure state changes. Native physical compact layout remains user-owned Edit Mode; whole-bar opacity/scale and actual replacement artwork deferred. Client UNVERIFIED. Evidence: docs/memory/evidence/P0617_CONTROLLER_PALETTE.md.

Author audit: P0616 all 24 changed remote blobs including manifest match reconstructed baseline. P0533 ordinary decorative palette precedent and P0614–16 capability/ownership contracts reviewed. Exact build71309 native source shows per-shape normal atlas, separately owned passive shadow textures, state-specific feedback, reserved slots and Edit Mode layout. No native root mutation, native glyph replacement, secure action dispatch, polling or historical checker relaxation. Targeted actual-source fixtures verify exact build, preflight, secret/parent/atlas refusal, reserved exclusion, opaque-reference ownership, one attempt per owner/activation, setter error after mutation, failed restore retry, combat deferral, native owner replacement and module disable. Full exact candidate suite, all addon Lua syntax, diff hygiene and guarded canonical ZIP/transaction simulation required. Client UNVERIFIED.

## P0618 — Forever 71346 compatibility (2026-12-09)
P0617 `8c92684d` verified. Forever71346/0.0.473-dev session428 #53798/803/808/813/818/823/828: native ownership true, palette build-unverified, 0 captured/leased. Gate refusal PASS, appearance UNVERIFIED. Exact Gethe source 71309→71346 one commit, six changes limited to raid-size Edit Mode/version metadata; 17 controller files identical. Chart shared policy also blocks canonical mask, clean/indoor projection, waypoint, prepared visibility, bag and shared foreground eligibility. P0618 adds exact 71346 to existing two allowlists, no other admission/restore changes; Controller Check distinguishes ordinary unset owned state from unreadable values. L-082 compatibility revalidation OPEN (no map-open proof in latest captures); CT.2 client UNVERIFIED. Evidence: docs/memory/evidence/P0618_BUILD_COMPATIBILITY.md.

## P0619 — Controller presentation separation (2026-12-09)
P0618 `e53799f8` verified; Forever71346/0.0.474-dev sessions429–430 #53913/53997/54002: native-controller-owned, palette-requested 84/84, no combat/roundtrip. Indoor square/fit and 12 services visible, prepared open/close, zero field/query failures; L-082 scoped PASS/PARTIAL. L-094 OPEN: resource (not XP) overlaps crossbar, native persistent legend overlaps chat, selected-player secure cue over chart. P0619 alternate shared resource lane only after OOC native handoff, exact-build ordinary nonprotected legend anchor lease, selected-player LOW and controller-chart native Inspect fallback with restored right-click on close. Preserve native action storage/routing, glyphs, layout and P0617 palette. Native compact/scale and actual artwork replacement deferred. Client UNVERIFIED. Evidence: docs/memory/evidence/P0619_CONTROLLER_LAYOUT.md.

Author gate: exact reconstructed P0618 with 27 remote blobs verified, P0619 native source and ownership boundary recorded. Existing P0617 decorative lease and P0618 compatibility allowlists unchanged; P0421–23 owned layout and P0609/P0589 native menu/visibility fixtures extended. Actual-source resource lane, legend and selected-player fallback tests, full exact candidate suite, 99 Lua parse, diff hygiene and canonical ZIP/rollback required. No runtime claim.

## P0620 — Controller proportional presentation (2026-12-09)
P0619 `90c469bb` verified; user screenshot shows resource below native crossbar, scoped visual evidence only. L-094 remains OPEN for legend/menu/combat/return. User requests 125% controller-only Logres presentation and Quest & Maps radial replacement. P0620 owned-root scale groups, shared factor and viewport envelopes, OOC exact base restore, chart shell/terrain/overlay proportional lease and explicit reopen on mode change; native crossbar and global scale untouched. Mixed native merchant/flight/aura/tooltip roots deferred. Native radial replacement BLOCKED: 71346 private segmentOptions/map/page table and stick binding teardown, no verified public addon insertion seam; retain native Quest & Maps and existing Logres map binding (hardware mapping unverified). Client UNVERIFIED. Evidence: docs/memory/evidence/P0620_CONTROLLER_SCALE.md.

## P0621 — Opt-in radial map dispatch trial (2026-12-09)
P0620 `16c0a3bc` verified; Forever71346 session433 #54282, controller scale requested 1.25, 61 roots, zero refusals, chart acquisition 1.239215766059028; native palette84/84, resource and legend requests; chart visual/keyboard/combat unverified. L-095 BLOCKED direct radial replacement: exact source native segment trigger and world-map close tear down protected binding groups, no documented addon insertion API. P0621 explicitly armed one-shot secure post-observer of ordinary Segment5, exact center-page QuestLogMicroButton provenance, native show/close events; after user closes stock map normally, one deferred check of existing chart readiness/native core, then existing chart command. No native handler/label/page/binding mutation, no automatic native map close, no persistent redirection. Other wedges and failed provenance cancel. Controller trial UNVERIFIED; direct replacement still BLOCKED. Evidence: docs/memory/evidence/P0621_RADIAL_DISPATCH.md.
Author gate: initial fixture missing module event stub corrected; initial packaging refusal on generated bytecode removed. Initial NativeAccess placement failed 11 historical guards; relocated observer to Dev/Panel and restored all historical native checkers unchanged. H.2 panel timer contract allows only the exact existing P0615 sample and P0621 explicitly armed post-close callback; no other timers or OnUpdate. Exact candidate full rerun, 99 Lua parse, canonical deterministic archive and simulated rollback required.

## P0622 — Opt-in one-selection native radial trial (2026-12-09)
P0621 `f5f9c0b2` verified; Forever71346 session434 #54365/#54371, exact center-west dispatch, radial close and user-driven native map close, chart-open-requested/visible; scoped PASS. L-095 direct replacement remains OPEN/BLOCKED pending native close proof. Exact 71346 public HideUIPanel permits OOC addon use and delegates registered panel closure to native code; WorldMapMixin registers its panel. P0622 opt-in Radial Direct Trial, existing provenance and one deferred callback AFTER radial dismissal; require ordinary nonprotected current native WorldMapFrame managed by GetUIPanel and no edit-mode manual show, existing prepared chart and native core; one public HideUIPanel call, require matching native close event, synchronous return and cleared priority before chart request. Cancel on blocked/forbidden, context/identity/owner failure; no retries or native handler/page/binding writes. P0621 manual trial retained. No label/icon change or permanent dispatch until live direct PASS. Transient stock map may render. Client UNVERIFIED. L-094 chart/tracker overlap observed; separate. Evidence: docs/memory/evidence/P0622_RADIAL_DIRECT.md.
Author gate: P0621 exact reconstructed baseline and 18 changed remote blobs incl manifest verified. P0622 public registered-panel qualification and same post-close owner, no extra hook/timer. Initial direct and prior manual source fixtures PASS. Historical P0621 checker narrow public closure allowance; all other guards retained. Full exact candidate suite, Lua parse, canonical deterministic ZIP and rollback required; no native runtime claim.

## P0623 — Opt-in repeatable native radial dispatch (2026-12-09)
P0622 `7eb6dcc5` verified; Forever71346/0.0.478-dev session435 #54458, one direct arm, center-west dispatch, native panel close returned, direct-chart-open-requested, arm false. User observed brief stock map then Logres; next unarmed selection did not open Logres, stock screenshot timestamp-inferred; scoped direct PASS, flash visual FAIL, no second rearmed dispatch evidence. L-095 remains BLOCKED for permanent replacement. P0623 separately toggled session-only repeat trial resets owned stage after each successful existing direct handoff; requires closed prepared chart on next radial open; one consumed deferred callback per selection, no new hook/timer site, fail-open on any unrelated sequence/context/blocked/owner error, explicit stop; counts and journal transitions. P0621/22 one-shots preserved, no native label/binding/handler mutation. Repeat runtime UNVERIFIED. L-094 unchanged. Evidence: docs/memory/evidence/P0623_RADIAL_REPEAT.md.

Author gate: exact exported tree 09b6207711c57e46edc55f0f943eae7d5f462873 reconstructed and main comparison identical. P0621/22 and H.2 guards retained unchanged. P0623 actual-source fixture covers repeat, consumed stale callback, cancellation, explicit stop, one-shot regressions. Full suite and syntax/diff/ZIP verification required; runtime UNVERIFIED.

Initial candidate audit: 458/459 checkers passed; P0618 historical CURRENT marker was inadvertently compressed. No tracked checkout writes or handoff. Restore exact P0618 marker and earlier scoped PASS language, remove redundant older crest reference from active memory (historical evidence unchanged). Sequential suite execution timed out locally; equivalent exact-candidate checker invocation in bounded parallel batches completed. Reconstruct corrected candidate; full 459-checker suite, all 99 addon Lua parses, deterministic ZIP replay, exact payload comparison and simulated baseline/dirty/blob/payload refusal and rollback. Five changed baseline runtime/fixture blobs verified directly on GitHub; tree reconstructed from hash-verified kit. Actual client repeat/flash/combat unverified.

## P0624 — Controller chart Back lease (2026-12-09)
P0623 `846b92f` verified; Forever71346/0.0.479-dev session439 #54779/#54788: one arm, two successful repeat handoffs, logout disarm; repeat scoped PASS, flash and controller-only close FAIL per user, explicit stop/stock/combat UNVERIFIED. P0624 independent chart Back override after successful repeat handoff only, exact native face-right, owned secure combat clear and explicit lifecycle release, existing chart close request; no native binding stack or handler writes, no flash workaround. Hardware priority/combat/taint UNVERIFIED; L-095 BLOCKED permanent replacement, L-094 separate. Evidence: docs/memory/evidence/P0624_CONTROLLER_CHART_BACK.md.

Author gate: reconstructed P0622 exported baseline plus exact P0623 archive payload and verified all 17 P0623 changed GitHub blobs including manifest. P0621–P0623 historical radial, native-access and controller contracts retained; isolated owner in existing Actions/Context.lua, no native handler or shared binding mutation. Actual-source P0624 fixture exercises three Back closes, mouse/shell/native release, stale callbacks, exact context, secure snippet model, combat cleanup, failed close/bind/clear and synchronous cancellation. Full exact candidate static/syntax/diff/ZIP replay/rollback release gate; actual hardware remains UNVERIFIED.

Initial candidate audit: new dedicated TOC file violated historical 99-source inventory and dependent architecture checks. No tracked writes. Relocated exact isolated owner to existing controller action-context source; shared the existing exact-build radial qualification rather than duplicating it. Preserved every historical checker and TOC inventory. Rerun the entire exact candidate.
The next audit found the historical P0535 prototype digest cannot accept a direct shared-preview OnHide edit. Restored the preview file byte-for-byte; observe only the accepted addon-owned live shell with a single exact OnHide hook, inert without the matching lease. Historical digest unchanged.

## P0625 — Qualified automatic controller chart route (2026-12-09)
Verified P0624 main and all 18 changed blobs against the reconstructed author tree including manifest. Historical P0621–P0624 and H2/native access/99 Lua constraints inspected: no new timer, native handler or binding writes, or new TOC files. Existing Back owner unchanged. Extended actual-source fixture covers first auto, repeat, combat refusal/recovery, unrelated selection/cancel, manual override, stock fallback and protected failure latch. Exact candidate full static/syntax/diff and deterministic ZIP/applier rollback release gate; runtime remains UNVERIFIED.
Initial CURRENT/HANDOFF budget rejected draft (9824/7995 after first compression); compact duplicated old status lines without removing canonical evidence, then rerun complete suite.

## P0626 — Qualified automatic chart toggle (2026-12-09)
Verified main and tracked author baseline; historical P0621–P0625 guards and test expectations inspected. Existing manual repeat refusal preserved; auto-only coherent chart intent. No new native handler, binding, timer or TOC ownership. Source reproduction outside repo established P0625 refusal. Initial local generator used wrong diagnostic capture file anchor (Panel rather than Bootstrap), corrected before packaging. New fixture initially used stale mock lifecycle owner after switching manual/automatic; corrected to actual automatic event owner; no checker weakened. Actual native request/priority functions exercised with prepared visibility/native panel/Back stand-ins, both callback orders, close/reopen, cancel retention and Back reacquisition, modal/invalid owner/combat/protected-action refusal and explicit stock route. Existing Back owner actual-source fixture retained. Full static/syntax/diff and exact deterministic bundle/applier replay/rollback required before handoff; client UNVERIFIED.

## P0627 — Scoped automatic bag Back recovery (2026-12-09)
Verified P0626 main changed blobs including manifest, unchanged Back owner, reconstructed author baseline. Reviewed P0621–P0626 exact radial/Back/ownership and H2/no-timer Context/99-file contracts. No historical checker changed. Exact bag close event and native focus-manager teardown verified against build71346. New bag lifecycle reuses sole existing deferred callback site, no native handler/binding mutation. Initial local generator used Bootstrap instead of actual Panel incident capture anchor, refused before writing that file; corrected in candidate only. Integrated actual Panel radial/Context Back and NativeAccess request/priority fixture exercises both callback orders, bag already open, native-only bag open, partial close/reopen/duplicate/stale callbacks, focus/core/secret refusal, chart close/shell hide/stock/OFF/combat/blocked cancellation, radial toggle regression. Existing P0621–P0626 actual-source checks pass. Exact full static/Lua syntax/diff, deterministic ZIP reconstruction and transactional applier simulation required before delivery. Flash path audited but no safe native pre-action seam; explicitly not fixed. Client runtime unverified.
Initial memory draft exceeded historical CURRENT/HANDOFF byte ceilings (9810/8008); compacted duplicate status summaries to 9794/7999, preserving canonical evidence and checker contracts.
First full audit: P0566/P0567 historical contracts correctly refused a compacted literal P0566 R0 REFUSED marker. Restored exact marker, retained scoped statuses, preserved 9794/7999 budgets; both targeted checks pass. Rerun full exact candidate without weakening any checker.

## P0628 — Shared controller panel focus (2026-12-10)
Verified P0627 main and exact source blobs; reconstructed P0625 author baseline with P0626/P0627 guarded payloads and generated manifests. Read D-047 and relevant historical P0265/P0317–P0321/P0503/P0614/P0616/P0624–27, 99-file inventory and contextual ownership constraints. Exact native 71346 source shows FrameControlsManager and SmartNavigation native ownership plus GossipFrame smart-navigation update and footer behavior. Native registration or replacing native selection internals not attempted; use independent secure-clear owner and an exact exclusive native focus gate instead. Existing merchant/native map, source parking and native actions unchanged. Controller action adapter calls existing validated session only on explicit focus input; stale row cannot confirm another. Initial fixture used nonexistent GAMEPAD_DPAD_DOWN constant and incorrect expected geometry from left column; corrected to exact GAMEPAD_DPAD_BOTTOM and right-column navigation to Next, no source assertion weakened. Integrated actual-source view/session/presenter/parking/choice/quest choice and new owner fixture PASS; mocked frame/native hardware semantics only. Full checker/syntax/diff and canonical archive/applier transactional replay required before delivery. Client UNVERIFIED; native focus/taint and visuals not measured.
Initial handoff draft 8012 bytes exceeded hard <8000 limit; compact duplicate historical summary prose, retain canonical records and all negative-result markers.
First complete audit P0381 and dependent P0408 refused the separated historical active/opens ownership commit anchor. Restored contiguous post-parking commit and kept focus admission afterward; targeted regression and full exact-candidate rerun required, no historical checker weakened.
Final rerun caught P0618 exact palette-build literal inventory: moved the new exact build capability into the live gossip adapter; generic focus consumes the adapter predicate, preserving the historical palette guard. Source audit also identified competing native priority overrides; require ordinary GetBindingAction effective ownership before marking bound and on dispatch/UPDATE_BINDINGS, fail open on refusal. Fixture tests priority loss and acquisition conflict; API availability and actual native routing remain unverified. Complete final-tree rerun required.

## P0629 — 71427 compatibility (2026-12-14)
Verified P0628 main/tree and author-kit hashes. Source compare 71346→71427 only version.txt. Audited all exact runtime gates and P0588/P0617/P0618/P0621/P0628 assertions; retain old allowed builds and all safety contracts. Added 71427 fixture runs using same actual source and modeled native API. No changed owner or new runtime write. Full candidate suite 464/464 STATIC PASS (resumed after assistant-side execution timeouts; no checker failures); 99/99 addon Lua syntax PASS using system liblua5.4 runner. Version-policy and 71427 actual-source fixtures PASS. Only this audit-result annotation was added after the full suite; audit-dependent and memory checks rerun. Candidate diff hygiene and canonical ZIP/payload/rollback checks required before delivery. Client UNVERIFIED. No fresh gameplay evidence.

## P0630 — Chart controller focus (2026-12-14)
Verified P0629 main and exact changed blob hashes from remote; reconstruct previous author kit plus P0629 payload and manifest. Audited P0624/P0627/P0628 focus/Back contracts, P0620 scaling, P0605 quest journal and exact native 71427 modal source. Existing secure combat clears and effective binding checks retained; no native binding writes outside the two existing owners. Complete candidate 465/465 STATIC PASS; 99/99 addon Lua syntax PASS (system liblua5.4 runner); actual-source chart and historical gossip/Back fixtures PASS. Only audit-result annotation changed afterward; direct audit consumers and memory checks rerun. Diff and canonical ZIP transaction/rollback verification required before handoff. Client UNVERIFIED.

## P0631 — Visible chart selector (2026-12-14)
Verified P0630 main and all changed blob hashes against reconstructed P0628 kit plus P0629/P0630 exact payloads and manifests. Audited P0624/P0627/P0628/P0630 shared focus, native Back and modal contracts, P0620 scale, minimap overlay and clear paths. Only chart visual regions and default/recovery selection policy changed; effective bindings, NPC, protected ownership, event/timer/driver inventory unchanged. First fixture draft failed at calendar selection because programmatic select bypassed stale-confirm consumption; tested explicit refused confirm before subsequent action. Retains historical tests plus new actual-source visibility/identity/boundary/default/cleanup checks. Complete candidate 466/466 STATIC PASS (three execution timeouts resumed from recorded successful check statuses, no checker failures); 99/99 addon Lua syntax PASS (system liblua5.4 runner); extended actual-source chart and historical gossip/Back fixtures PASS. Only audit-result annotation changed afterward; direct audit consumers and memory checks rerun. Diff and canonical ZIP transaction/rollback verification required before handoff. Client UNVERIFIED.

## P0632 — Radial pre-dispatch audit (2026-12-14)
Reconstructed tracked baseline tree matches verified remote `25769fcc6ca67a27ba1987d8cc2edf4091235c24`. Read exact Forever71427 native radial, axis binding and generated API files; inspected P0621/P0622/P0627 and P0630/P0631 ownership contracts. No supported pre-dispatch insertion established; no native mutation attempted. Docs-only checkpoint; runtime and checkers unchanged. Memory health (0 errors/warnings), P0621–P0628 and P0630–P0631 contract checks (11/11 including memory), with their actual-source Lua fixtures, PASS. Initial author-only CURRENT draft was 9800 bytes and refused before handoff; compacted only the active reference and status, final CURRENT 9795/HANDOFF 7991 bytes. Exact payload/diff/transaction validation required; no new client proof. Full historical suite not rerun assistant-side for this documentation-only update; guarded applier still runs the complete suite.

## P0633 — Same-dispatch radial closure (2026-12-14)
Verified reconstructed P0632 tree `98e9aeb62c344c9e42adf01647b9792e10faf045` against remote. Audited P0621–27 exact native owner, timer, manual/auto and bag lifecycle contracts and P0628–31 focus/selector preservation. Exact 71427 radial ProcessInput/OnHide/EndSelection and manager SetUIFocusState source support new post-teardown edge; no supported pre-action seam. Existing single public close and deferred fallback unchanged, generation guard strengthened, one optional native secure posthook. Actual-source fixture adds native teardown ordering, successful same-dispatch close, stale callback, no-edge/deferred fallback, hook refusal, blocked/combat and stock behavior. Complete 467/467 static checker suite PASS, 99/99 addon Lua syntax PASS using system liblua5.4; actual-source native same-dispatch and historical fallback/focus fixtures PASS. Author draft memory cap refusal and fixture stale-queue assertion preserved in P0633 evidence. Final documentation compaction and audit annotation rechecks required before handoff; candidate diff, canonical ZIP readback, baseline hash refusal and isolated write/rollback verified by packaging. Client UNVERIFIED.

## P0634 — Controller HUD layout preview (2026-12-14)
Verified reconstructed complete P0633 tree against remote. Reviewed P0416/P0418/P0421/V8 anchors, P0614 inert focus, P0616 native ownership, P0617/19/20 geometry/palette/scale and P0621–P0633 radial/selector boundaries. No native/runtime action changes except new explicit inert preview surface. Actual-source mocked preview geometry/lifecycle PASS (six accepted viewports, undersized/secret refusal, mocked states, cleanup and reopening). Complete 468/468 historical static checker suite PASS; 99/99 addon Lua syntax PASS using system liblua5.4 runner; exact candidate diff hygiene PASS. Initial author-only memory draft exceeded CURRENT/HANDOFF caps (9812/8001 bytes); compacted to 9796/7998 before full audit, preserving prior negative evidence. Only this audit-result annotation changed after suite; direct audit consumers and memory checks rerun. Canonical ZIP readback, guarded payload equality, baseline refusal and isolated write/rollback required before handoff. Client UNVERIFIED. Scoped P0633 user PASS retained.

## P0635 — Controller preview anchor correction and pet radial (2026-12-14)
Verified reconstructed P0634 tree `c9f739e3a3de5788ba9c4e30a46a4dcdc9a4b845`. Reviewed P0634 inert preview, P0620 owned scale, P0416/P0421/V8 layout, existing pet 5x2 footprint and exact 71427 PetClassFlyouts/FlyoutRadial sectors. Source-supported inherited-scale displacement; screenshot visual FAIL. Corrected only preview parent/anchor projection, explicit owned hide lifecycle and mock pet radial; actual gameplay owners unchanged. Extended actual-source fixture passes (six viewports, root-relative geometry, isolated 1.25x panel scale, actual anchor movement, six pet sectors and close lifecycle). Complete 469/469 static checker suite PASS; 99/99 addon Lua syntax PASS using system liblua5.4. Author-only handoff cap warning, first-suite P0570 literal refusal and subsequent doc-consumer bold-marker refusals corrected before delivery; exact historical markers restored, evidence retained. All direct consumers of final CURRENT/HANDOFF/evidence/audit text rechecked. Exact-candidate diff hygiene and canonical ZIP/payload/baseline refusal/isolated rollback required before delivery. Client UNVERIFIED.

## P0636 — Controller preview size refinement (2026-12-14)
Verified reconstructed P0635 tree `6baa26a2e2b39970641375d33ecf4d665ee7256d`. Reviewed P0634/P0635 preview geometry, P0620 scale isolation, exact anchors, pet sectors, no native write constraints. Base plan retained; growth-only constrained refinement. Actual-source comparative geometry and lifecycle fixture PASS; constrained small-view growth explicitly recorded. Complete 470/470 static checker suite PASS (including actual-source six-viewport comparative fixture); 99/99 addon Lua syntax PASS using system liblua5.4. Initial CURRENT budget refusal corrected; evidence retained. Final document consumers rechecked following audit annotation. Exact-candidate diff hygiene and canonical ZIP/payload/baseline refusal/isolated rollback required before delivery. Client visual UNVERIFIED.

## P0637 — Full controller preview growth (2026-12-14)
Verified reconstructed P0636 tree `42f21076f2d99ccc40c7aa35993037d1b5cca91d`. Reviewed P0634–36 preview and P0620 scale contracts. Full proportional growth and local offsets explicitly supersede fixed-centre growth clamp; same base plan and guides, no native state/input changes. Actual-source fixture passes seven viewports including 1536x960 and 1917x1198, all six groups +15%, bounds/clearance/lifecycle and offset projection; initial 1280x720 order refusal corrected, recorded. Complete 471/471 static checker suite PASS, 99/99 addon Lua syntax PASS using system liblua5.4. Final audit consumers rechecked following this annotation. Exact-candidate diff hygiene, canonical ZIP readback, baseline refusal and isolated write/rollback required before delivery. Client UNVERIFIED.

## P0638 — Uniform controller HUD tile size (2026-12-14)
Verified reconstructed P0637 tree `67b70f5ad44da17597a7f0efeea1a2942cc6ba98`. Reviewed P0634–37 preview and scale contracts. Utility strip reference replaces relative per-group growth; original base plan, guides and native-write/lifecycle constraints preserved. All rendered tiles use same size; local packing and original guide identity verified in actual-source fixture. All 472 historical/candidate static checks PASS (including actual-source eight viewport fixture, rendered tile parity and lifecycle), 99 addon Lua syntax PASS; initial edit script syntax failure and first placement priority adjustment recorded in P0638 evidence. Final doc-consumer rechecks, diff and canonical packaging gate; client UNVERIFIED.

## P0639 — Uniform controller preview size refinement (2026-12-15)
Verified reconstructed P0638 tree `c7594a976e120a9562cc5e0dabaac2dd56b7fe28`. Reviewed P0634–38 preview contracts and actual geometry; unchanged uniform packing plus exact .95 common linear reduction. Original guides, centres, local anchor offsets, native-write and lifecycle invariants retained. Actual-source comparative fixture PASS at eight viewports, all six exact .95 and unchanged centres. Complete 473/473 static checker suite PASS, 99/99 addon Lua syntax PASS using system liblua5.4. Initial author-only CURRENT draft 9803 bytes compacted to 9796 before checks; no tracked writes or user-side failure. Final audit consumers rechecked after annotation; exact-candidate diff hygiene, canonical ZIP readback, baseline refusal and isolated write/rollback required before delivery. Client UNVERIFIED.

## P0640 — Live controller HUD source integration (2026-12-15)
Verified reconstructed P0639 tree `8ec78563cbbccbac9997a4d40f3624029db407ba`. Reviewed D-046, P0616–20 ownership and native style boundaries, P0634–39 geometry/preview contracts, exact 71427 native page/slot/active-layer/pet sources and duration API. No native suppression or input writes. Shared renderer and actual-source model/lifecycle/refusal fixture PASS; all 474/474 historical and candidate static checks PASS against the final code (including actual-source eight-viewport preview/renderer and live storage/layer/pet/secret/lifecycle fixtures); 99/99 loaded Lua syntax PASS. Initial handoff budget and six historical timer-contract refusals corrected, no timers added; separate 71427 read-only source gate explicitly accounted for without changing existing palette/chart admission. Audit-dependent consumers rechecked after annotation. Exact-candidate diff hygiene, canonical ZIP readback, baseline refusal and isolated write/rollback required before delivery. Native stock retained; compiled-client behavior UNVERIFIED.

## P0641 — Controller glyphs, active layer and pet handoff (2026-12-15)
Verified reconstructed P0640 tree `a161ce8433663cab2cdf8cf56554dad957a6ca53`. Reviewed P0616/17 native ownership, P0209/211 pet restore, P0499 combat opacity, P0634–40 shared geometry/source contracts, exact 71427 icon utility, native active layer, pet command/spell source and legacy stock restore. Complete 475/475 historical and candidate static checker suite PASS (actual-source glyph/renderer/layer/pet and OOC restoration/cancellation/refusal fixtures); 99/99 addon Lua syntax PASS using system liblua5.4. Initial author-only pet fixture missing readiness counter corrected, evidence retained. Legacy stock action driver restored before owned keyboard pet yield, no new native suppression, independently qualified pet unit driver retained. Final audit-dependent consumers rechecked after this annotation; exact-candidate diff hygiene, canonical ZIP readback, baseline refusal and isolated write/rollback required before delivery. Client UNVERIFIED; native controller crossbar still retained for comparison.

## P0642 — Subtle controller layer aura and independent pet command evidence (2026-12-15)
Verified reconstructed P0641 tree `5df774c44dafaa0c8775f5176f785ad47863d0c0`. Reviewed P0640/41 exact native action/renderer/pet coverage contracts, P0209/211 secure stock restore, historical keyboard fade, secret value and geometry invariants. Narrow shared painter aura and independent command vs coverage classification; actual-source fixtures for restricted auxiliary data, exact tokens, unknown class, unchanged fallback and layer separation. Complete 476/476 historical and candidate static checks PASS, including actual-source restricted auxiliary pet fields, native coverage fallback, OOC restoration, independent feedback and eight-viewport renderer fixtures; 99/99 addon Lua syntax PASS using system liblua5.4. No checker or syntax failures in this candidate run. Final audit-dependent consumers rechecked after annotation; exact-candidate diff hygiene, canonical ZIP readback, baseline refusal and isolated write/rollback required before delivery. Client UNVERIFIED.

## P0643 — Native pressed-button feedback and larger controller glyphs (2026-12-15)
Verified reconstructed P0642 tree `57bfd582b65cc7a48704e1d57faf4adbbe5106f9`. Reviewed P0640–42 shared renderer, source gates, prior pet restore/fallback and secret/protected-state contracts; exact 71427 native PressActionButton, ApplyPressedStyle, TriggerSecureClick and reserved button dispatch. Bounded native-owner post-hook only; no native mutation/polling; P0642 visual aura superseded explicitly by user, independent pet contract retained. Actual-source native owner down/up, clear/refusal/rearm and renderer glyph/press/layer separation fixtures. Complete 477/477 historical and candidate static checks PASS, including actual-source press/owner/renderer and pet fallback fixtures; 99/99 addon Lua syntax PASS. No candidate checker failures observed. Full-suite runner exceeded per-call author tool limit twice; resumed remaining checker list and all completed with zero exit status. Final audit-dependent consumers rechecked after annotation; exact-candidate diff hygiene, canonical ZIP readback, baseline refusal and isolated write/rollback required before delivery. Client UNVERIFIED.

## P0644 — Controller combat block isolation (2026-12-15)
Verified reconstructed P0643 tree `7daaad8e86b49092ab1b7beea0941f065e817632`. P0643 client combat FAIL: #57752/#57757/#57763, blocked action with exact operation unavailable. Withdraw unqualified native style hooks, preserve native execution and comparison, guard duration-object acquisition/render to verified OOC, retain pet fallback and record ordinary blocked event identifiers/stages. Actual-source live and renderer fixtures enforce no hook install, no combat duration query/setter, blocked latch/cancellation, retained geometry/glyph/highlight/pet policies. Complete 478/478 historical and candidate static checks PASS, 99/99 addon Lua syntax PASS using system liblua5.4. Initial active handoff size refusal corrected and recorded; no checker failures observed. Final audit consumers rechecked after annotation. Exact-candidate diff hygiene, canonical ZIP readback, source hash refusal and isolated write/rollback required before delivery. Client combat UNVERIFIED; no exact taint attribution or native suppression claim.

## P0646 — Controller helpful-aura clearance (2026-12-15)
Verified P0645 main and reconstructed tree `1a491b99f76104bc226ded0b24fa1009d0f9c9d2`; exact Layout blob matches GitHub. Reviewed P0418/P0420/P0421 semantic layout, P0468/P0497 native-first-row, P0619/P0620 controller ownership/scale, P0634–P0644 renderer and P0645 withdrawal. Only shared owned anchor transaction and version change; no old source contract removed. Actual-source layout fixture exercises both anchors, OOC/combat deferral, viewport reflow, rollback on second anchor, keyboard restoration; shared plan fixture checks first-row clearance across eight viewports. Client UNVERIFIED, screenshots/diagnostics session471 not supplied in kit. Final exact candidate 478/478 STATIC PASS, 99/99 Lua syntax PASS (system liblua5.4), diff hygiene PASS; canonical ZIP exact-payload readback and isolated baseline/hash/rollback checks PASS. Initial author-only memory compression dropped literal P0644 and P0424 markers (targeted P0644 and full-suite P0424 refusals); restored both and all historical handoff markers within budgets. No tracked writes.

## P0647 — Player aura controller size parity (2026-12-15)
P0646 `6ca388e` verified; reconstructed exact tracked baseline from prior audited author tree, P0646 payload and verified remote manifest. Reviewed P0391/P0515/P0519 stock aura ownership, P0418 keyboard anchors, P0465/P0496 player renderer contracts, P0619/P0620 scale, P0634–P0639 plan, P0644 failure/P0645 withdrawal and P0646 clearance. Existing ordinary capability and OOC boundaries retained. Actual-source fixtures cover size plan, four-column clearance, grouped scale/restoration, stock structural qualification, rollback, combat deferral and external scale. Client UNVERIFIED. Exact candidate full checker, syntax, diff and ZIP/applier gates before handoff.

## P0648 — Independent blocked-action attribution (2026-12-15)
Verified P0647 `9073a6a`; reconstructed prior exact candidate plus verified P0647 manifest and compared remote source blobs. Reviewed P0372 journal, P0491/92/93/99 drivers and feedback, P0616/17/19/20 controller handoff/palette/legend, P0644/45 isolation and P0647 aura contract. Incident #58354 confirms combat withdrawal with failure; preserve approved aura geometry. New lifetime passive observer and owned stage fields only; source fixture exercises independent event lifetime, registration refusal, secret classifier and attribution. Full exact-candidate checker, syntax, diff and canonical ZIP/applier gates required before handoff; no client PASS asserted.
Author candidate: 480/480 checker exit statuses PASS, 99/99 Lua syntax PASS, diff hygiene PASS; actual-source P0648 fixture and isolated generated-applier wrong-HEAD, tamper, source-hash refusal, postwrite rollback and manifest/cleanup simulations PASS. Initial ZIP preparation refused executable mode on the new checker (canonical builder requires regular 0644); corrected mode before rebuilding; no tracked writes. Audit-only final annotation followed by audit-dependent checker reruns and exact ZIP/payload/applier verification. Runtime remains UNVERIFIED; recorder registration reflects a request through the existing event bus, not independent proof the client delivers every event.

## P0649 — Pet row secure visibility (2026-12-15)
P0648 `b1700fd` verified; reconstructed P0645 archive + P0646/47/48 audited payloads and exact remote receipt blobs. All touched baseline blob IDs compared to GitHub (full remote tree ID not exposed by current read). Reviewed P0196/P0211/P0417 stock and unit readiness contracts, P0564 pet lifecycle and native opaque-value forwarding, P0620 grouped scale/rollback, P0645 withdrawal and P0648 evidence. Runtime defect directly evidenced by taint log, no speculative controller changes. Extended historical P0564 fixture extraction boundary to include the new local helpers without removing prior assertions; P0620 fixture now includes pet/group paired scale, keyboard restoration and rollback. New actual-source fixture covers driver/geometry refusal, protected visibility errors if attempted, health/secret/consumer behavior, secure predicate simulation, OFF/ON/regen, stock-first refusal and partial setup. First author fixture load used separate Lua chunks without secureReadiness helper in second scope; fixed fixture extraction, not runtime code. Full exact candidate static/syntax/diff and canonical applier gates required before handoff. Client UNVERIFIED.
Author checks: initial full run time-limited after 50 successful checkers under slow environment Python startup (no tracked writes). System Python rerun reached 478/481: P0466 extracted HUD preference seam lacked new helper, P0495/P0496 standalone aura fixtures did not register HUD. Added actual helper/edge assertions to P0466 fixture, corrected its mock receiver; made Native release tolerate absent HUD only if no pet interaction handle exists. No historical feature assertion removed. Full exact candidate 481/481 PASS; 99/99 Logres Lua load syntax PASS via system liblua5.4; diff hygiene PASS. Canonical ZIP generated deterministically; exact payload/spec readback PASS; actual generated applier simulated wrong HEAD, tampered ZIP payload, source hash refusal, exact shadow candidate, forced postwrite rollback and successful receipt/cleanup (checker exits mocked for rollback simulation only; full suite run separately). Final audit-only annotation followed by full suite and final artifact readback. No WoW runtime PASS; no Git writes/commits/push.

## P0650 — Controller combat continuity (2026-12-15)
Verified P0649 `316653d`; reconstructed audited P0645 archive plus P0646–49 payloads and exact P0649 receipt, compared all touched existing file Git blob IDs to remote (full remote tree ID not returned by connector). Reviewed P0640–44 source/geometry/pet/cooldown contracts, P0645 withdrawal, P0647 auras, P0648 lifetime observer and P0649 separate pet row. Explicitly supersede P0645 withdrawal assertion in historical P0648 checker only, preserve observer lifetime, teardown, secret classifier and its historical fixture. Actual P0640 adapter fixture extends prior cases with admitted combat, page/layer/state refresh, restricted and modal fallback, unknown lockdown, binding invalidation, scale deferral and postcombat restoration, blocked-event stop in OOC and combat, no rearm, no combat duration/binding or native press-hook operations. No protected native owner changes. Client UNVERIFIED; full author static/syntax/diff and archive/applier gates required.
Author checks: initial memory edit exceeded the 9800-byte CURRENT historical preflight budget; compressed only active wording, retained historical markers and exact evidence link (CURRENT 9796 bytes, handoff 7995). Complete suite 482/482 PASS; actual-source fixture PASS including combat refusal and stop; all 99 Logres Lua files syntax-load PASS using system liblua5.4. Diff hygiene PASS. Canonical builder archive deterministic, exact payload/spec verified, generated applier wrong-HEAD, tamper and source-hash refusal, shadow candidate, forced postwrite rollback, successful manifest and payload cleanup simulations PASS (checker exits mocked only for transactional simulation). Final audit annotation and CURRENT wording followed by exact final suite and ZIP verification. No full remote tree hash comparison possible with current read connector, and no WoW runtime execution in author environment. No Git writes/commits/push.

## P0651 — Controller pet handoff (2026-12-15)
Verified P0650 main `c4daef6`; reconstruct prior exact candidate plus remote P0650 receipt, verify modified baseline blob IDs. Reopened P0150/P0151 numeric-token runtime evidence and exact 71427 PetActionFlyout/PetSpellFlyout/PetClassFlyouts source. Reviewed P0640–42 exact native model and stock-first pet handoff, P0644 exclusions, P0648 observer, P0649 secure pet row and P0650 combat continuity. Explicitly supersede historical strict boolean token assertion and isolation-only lease expectation; preserve all exact name-map, incomplete/secret refusal, stock-first, locked no-mutation, combat continuity and blocked-stop invariants. Actual-source fixtures cover numeric mapped tokens, unknown/zero slot refusal, secret token, classified audit, admitted lease retained through combat, loss deferral and keyboard restoration. No native mutation beyond existing OOC stock restoration. Full exact-candidate audit, syntax, diff, ZIP and rollback checks required before handoff. Client UNVERIFIED.
Author checks: all touched existing baseline Git blob IDs match verified main; remote full tree ID unavailable through the connector. Complete exact-candidate suite 483/483 PASS, all 99 Logres Lua files syntax-load PASS using system liblua5.4; diff hygiene and exact 21-path allowlist PASS. Initial syntax invocation used an unsupported `--` separator with the local Lua wrapper; corrected to syntax-only `-p` for all files. No candidate checker failure. Canonical builder archive deterministic and exact payload/spec readback PASS. Generated applier wrong HEAD, tampered payload, source hash mismatch, exact shadow candidate, forced postwrite rollback, success receipt/cleanup simulation PASS (checker exits mocked for transactional simulation only; full suite independently executed). Final audit annotation followed by final full suite and archive verification. No commits/push or WoW execution. Slot4 current raw identity and complete native pet access remain unverified; this patch does not guarantee duplicate disappearance for partial coverage.

## P0652 — Touching controller layout (2026-12-15)
Verified P0650 main `c4daef6`, reuse exact reconstructed P0650 and prepared P0651 candidate. P0651 is included cumulatively; not represented as a verified commit. Read P0634–39 geometry/anchor/refinement checks and actual fixtures, P0647 aura clearance, P0650 combat continuity, P0651 stock-first pet gate. Keep historical refined plan assertions; supersede only final position/spacing/overscan/empty-centre rules by explicit user sketch. Add actual shared live/preview lattice, corner contact and all rendered-tile nonoverlap tests over eight viewports, preserve input indices and reference tile size. Initial lua5.4 PATH lookup failed before tests; use available local Lua 5.4 runner. Full candidate, syntax, hygiene, archive and rollback checks required. Client UNVERIFIED. Initial full suite 430/484: 54 historical CURRENT/HANDOFF byte-budget assertions; compacted wording without removing status markers and reran. No runtime defect indicated by those failures.

## P0653 — Controller corner placement (2026-12-15)
Verified P0652 main 5adc6113 and clean tracked checkout. Reviewed actual P0652 lattice and P0639 size contracts; retain historical tests and add exact left/bottom edge assertions in shared eight-viewport fixture. Only the solver preference changes; no native/protected operations. Full candidate checker suite and diff hygiene enforced by canonical builder; client UNVERIFIED.

## P0654 — Controller modifier labels (2026-12-15)
Verified P0653 main fc5b2a94 and clean tracked checkout. Reviewed P0652 checker and P0634 shared actual-source test; only empty modifier centre assertion superseded. Retain primary blank, geometry, size and contacts. Actual-source label fixtures cover preview and live shared ApplyPlan. Exact 71427 native XML/Lua, P0640/P0644/P0650 owner and fallback limits reviewed; no stock mutation admitted. Canonical full candidate suite and diff hygiene required; client UNVERIFIED.

## P0655 — Secure pet radial (2026-12-15)
Verified P0654 e4ece197 and clean tracked checkout. Fresh #59596 and exact native command/spell flyout source reviewed; slot4 missing route blocks whole-grid yield. Preserve P0641 stock-first full release, P0644 combat exclusions, P0650 continuity, P0651 classified admission, P0652/53 geometry, P0654 labels. Alternate radial moves only existing addon-owned secure buttons OOC, never modifies slot bindings/attributes or native owners, preserves all ten. Actual geometry fixture extends eight viewports; new actual secure geometry fixture tests missing slot, refusal/rollback and lockdown. Canonical full candidate suite and diff hygiene required; client UNVERIFIED.

## P0656 — Controller ally alignment (2026-12-15)
Verified P0655 cbe0e7d1 with clean tracked checkout. Inspect P0422/23 keyboard semantic anchors, P0619/20 controller scale/viewport and P0649 separate secure pet lane contracts. Preserve all; move shared owned semantic anchor only at OOC admitted pet plan/scale reflow, not rows or execution. Actual source fixture covers eight sizes, shifted scale, idempotence, refusal and deferred restore. First candidate 485/486: prior P0655 CURRENT marker missing after compact update; retained it and reran unchanged historical checker. No tracked writes. Canonical full candidate suite and diff hygiene required; client UNVERIFIED.

## P0657 — Native crossbar presentation (2026-12-15)
Verified P0656 7f98090c clean checkout; exact native secure button/base frame, page unit/flyout, edit settings and restricted SetAlpha/EnableMouse source examined. P0640/44/50/55/56 safeguards preserved; new opt-in live normal-only OOC lease and secure stock restoration, no native execution mutation. First candidate 434/487: separate TOC file violated 99-source inventory. Isolated owner in existing Actions/Context.lua bounded block; retain all historical inventory checks. Second 486/487: duplicate exact-build gate conflicted with P0618; use existing P0640 nativeBuild callback and exact unit identity, no duplicated version literal or weakened historical checker. Expanded classified refusal evidence. Actual source fixture tests admitted and refused mouse shapes, secure combat handler, idempotence and rollback; full candidate suite/diff required. No combat presentation claim.

## P0658 — Native auxiliary preference (2026-12-15)
Verified P0657 b68c68ff and clean tracked checkout; user screenshot accepts concealed normal bars and prefers native class flyouts. Reviewed P0651 stock-first release, P0655 missing-slot evidence and secure radial fallback, P0656 alignment, P0657 normal-bar/secure combat restoration. Explicitly supersede default pet presentation preference only; retain stock fallback and native unqualified slot evidence. Exact six PageUnit texture owners verified in 71427; no targeting execution changes. Actual fixtures test stock-first native partial preference, combat continuity, restore and six-region refusal/rollback. Canonical complete suite/diff and ZIP checks required. Client UNVERIFIED.

## P0659 — Pet targeting continuity (2026-12-16)
Verified P0658 4dbf89de clean checkout; latest #60022 and actual live taint pin native PetActionBar SetShown stack, not inferred from generic event. Explicitly supersede P0209 synthetic native bar.OnEvent requirement with native event authority; preserve secure show/unregister, unit state driver and fallback. P0641 fixture cancellation now injected at secure release and asserts no direct native event call. Exact two source-supported target override refs only, unknown override still fails open. No native targeting mutation, no new hooks/polling. Complete candidate suite, syntax, diff and ZIP verification required. Client UNVERIFIED.

## P0660 — Targeting fade ownership (2026-12-16)
Verified P0659 8c262f18 clean checkout; inspect both #60145/#60150 images and native TargetActionBars/Shared.lua fade/restore mechanism. Explicitly supersede P0657 root alpha lease, not secure mouse/restore safeguards; stable exact eight child frame refs and known decorative textures, native root alpha never captured/written, no native targeting mutation. Actual source fixture simulates native root alpha changes and restores, combat fallback and rollback. Canonical full suite/diff/ZIP required; client UNVERIFIED.

## P0661 — Controller pet and modifier prompts (2026-12-16)
Verified P0660 27cf8d3b clean checkout; inspect #60233/#60239 images and actual lease reason. P0659 combat scoped PASS, transient pet ownership release FAIL, three standalone native prompts outside normal bars. Native-only admitted lease retained over temporary HUD refusal, explicit stop still releases; no combat acquisition. Exact source PageUnit modifier prompt owner and template passive structure; separate bounded decorative lease, no native input or class prompt change. Actual source fixtures cover refusal immediately before combat, deferred restoration, passive tree refusal and rollback. Full candidate checks required; client UNVERIFIED.

## P0662 — Refusal attribution
P0661 `a3c854ac` verified; session515 #60323/#60331 combat and #60337 OOC: pet grid absent, petYielded true, 0 failures; standalone trigger prompts FAIL (modifier-owner-unadmitted), stock normal bars deliberately restored in combat under P0657. P0662 narrows existing refusal reason without relaxing checks. L-098 OPEN; docs/memory/evidence/P0662.md. Existing P0657 and P0661 contracts preserved. Fixture exercises interactive child and unavailable method with reason classification. Initial candidate refused 487/491 because fixture child had no GetObjectType; corrected fixture to check both missing type and interactive frame explicitly. Static full candidate gate required; no runtime claim.

## P0663 — Modifier parent correction
P0662 `0148fd9c` verified; #60424/#60430 0.0.517-dev modifier-owner-unadmitted:LeftIcon:parent. Exact native PageUnit.lua:112-128 reparents the three prompts to normal bars and assigns modifierIcon backrefs. P0663 corrects exact owner admission and restoration, retains passive safety and native combat fallback. L-098 OPEN; docs/memory/evidence/P0663.md. Historical P0657/P0658/P0660/P0661 checks retained; fixture now models actual native parent and reverse ownership, rejects old XML-only parent and mismatched backref. Existing combat restoration unchanged. Exact candidate validation mandatory.

## P0664 — Combat cooldown qualification
P0663 `4b1e1e9f` verified; #60513/#60520 0.0.518-dev modifier PASS OOC/combat, pet PASS, normal combat stock duplicates remain (P0657 fallback). P0664 direct owned combat cooldown transfer qualification, no native hooks or concealment expansion. L-098 OPEN; docs/memory/evidence/P0664.md. P0644 historical isolation source assertions preserved, explicit narrow branch added and fixture proves token forwarded without inspection. P0657 normal secure combat fallback unchanged. Exact candidate gate mandatory.

## P0665 — Native corner fallback
P0664 `0ccfcefa` verified; #60611 combat transfer 238, #60618 postcombat 1442, no failures, modifier/pet PASS; central combat stock duplicates FAIL. P0665 co-locates exact native normal controls with approved Logres corner tiles OOC; combat restores input/visual at corner, not center. L-098 OPEN; docs/memory/evidence/P0665.md. Historical secure combat restoration retained, native protected geometry only OOC with exact restoration tokens. Coordinate mapping mocked with original and corner geometry assertions; full candidate gate required.

## P0666 — Independent corner lease
P0665 `a942ab49` verified; #60713 OOC clean; #60719/#60724 combat center duplicates FAIL, stock lease absent (reason stock, pending=false); 924/966 cooldown transfers, no failures. P0666 separates geometry session lifetime from transient visual lease; retain stock input at corner on OOC release/combat, return original geometry on explicit stop or reflow. L-098 OPEN; docs/memory/evidence/P0666.md. Historical secure fallback and OOC-only geometry intact; explicit lifecycle test, no new combat mutation. Exact candidate gate mandatory.

## P0667 — Single combat owner
P0666 `63cabc86` verified; #60812/#60817/#60823 combat retained cornerGeometry=true but native/Logres overlap, visual FAIL. Native ActionBarStyles.lua rewrites per-button geometry on pressing/expansion/collapse. P0667 root-only transport and a single normal presentation owner: Logres mirrors only with admitted OOC concealment; native controls with Logres ornamental border during combat or refusal. L-098 OPEN; docs/memory/evidence/P0667.md. Initial candidate refused 480/491 due to extra mock theme brace and non-returning glyph mock; corrected fixture syntax and positive glyph evidence. Historical combat restoration remains intact; exact source setter authority traced, fixture asserts native individual style reanchor is not overwritten and renderer exclusive owner. Native combat art/client UNVERIFIED.

## P0668 — Exact controller presentation continuity
P0667 `adb27b48` verified; #60909/#60914 native small combat visuals rejected, 266/1092 cooldown transfers, failures=0, pet/modifier PASS. User HARD requirement exact Logres normal bars OOC/combat. P0668 retire native geometry/skin, retain previously admitted mouse+alpha lease through combat; actual refusal restores native art and deferred OOC pointer. L-098 OPEN; docs/memory/evidence/P0668.md. Exact generated API metadata, native physical click and root fade reviewed; P0657 automatic combat restore explicitly superseded by user design and P0664 client evidence, retaining OOC structural mouse guards and actual fallback. Initial full candidate 490/492 refused: cleanup called the owned HUD Hide method (historical generic Hide guard), and the new checker expected the wrong local setter spelling. Cleanup now calls explicit owned FinishHidden without recursing into stock release, and checker targets the exact captured-setter call. New fixtures reproduce early combat event, healthy zero-write retention, immediate actual alpha fallback and later mouse return, no native geometry/skin; full candidate validation and rollback required. Client UNVERIFIED.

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
