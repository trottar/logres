---
memory_schema: 1
as_of: 2026-11-30
project: logres
---

# Current State

## Active Objective
Alpha blocked: D-046/047/048.

## Current Work Item

**P0486** q35 PASS;P0487 PASS.
P0489 PASS;P0490 hover PASS/combat FAIL.
P0491 P0492 P0493 P0494;P0499 L-055 PASS scoped.
P0500 backlog;P0502 camera PASS;P0504 L-002/030 trial.
P0505 flight visual PASS;P0506 L-030 exceptions PARTIAL.
P0510/11 PENDING;P0512 PARTIAL;P0513 PASS;P0514 q579 intermittent;P0515 L-041;P0516 L-062.
P0517/18 L-030 PASS scoped;P0519 style PASS;P0520 L-001/005. L-056 BLOCKED.
**P0488** L-054 P0497 PASS;L-057 cast-above PASS;L-030 q37 PASS.
**P0485** FAIL retained.
**P0484** FAIL; **P0483** turn PARTIAL; **P0482** est2/3/native3/4.
P0476–P0478 FAIL,P0479 FAIL.
L-002 P0501 bridge OPEN.
P0473 FAIL;P0474 PASS scoped; L-037 PARTIAL.
HP/aura/50-50,chat SHOW,stock fallback.
P0460 HP PASS;P0461 aura FAIL;P0457 PASS;
P0454/P0455 secondary 50/50 VISUAL FAIL;P0456 held.
P0458/P0459 FAIL.
P0425 visual PASS;P0442/P0443 FAIL;P0449 aura PASS;
P0450 duplicate FAIL;P0463/64 FAIL.
L-011 PARTIAL; L-028/L-048 OPEN; L-019 BLOCKED;P0471 UNVERIFIED.

## Verified State
- P0440 `bec4038` PASS scoped.
- P0422 FAIL;P0423 PASS.
- P0420 `bd55e34` H.2;P0421 V6 15 owned regions.
P0416/P0418/P0419 native retained.
- P0417 `bc91448` pet PASS; L-008 OPEN.
- P0381 OPEN;P0383 quest18 TURNED_IN;L-005 PARTIAL;L-001/L-002 OPEN;P0384;P0385;P0386 UNVERIFIED.
- P0379 `285be528` 249 STATIC;L-002 native/L-005 FAIL;R0/R1 refused;P0378 inferred.
- P0370 240 STATIC PASS;P0367, P0357 P0358 P0359; L-001/L-002/L-005 FAIL.
- P0352 223,P0351 222,P0350 221, P0349 R1 220/R0 REFUSED;P0348 219 D-048 OFFLINE;P0347 R1 `b94beb47` 218,
P0346 `26370095` 217, P0345 `626b220` 216 STATIC; UNVERIFIED.
- P0344 `e44f66ba` 215 STATIC; L-027 UNVERIFIED.
- P0343 R1 `ef4d9604` 214/214 STATIC; R0 PREWRITE REFUSED; L-022 OPEN.
- P0342 R2 213 STATIC; R0/R1 PREWRITE REFUSED; L-028 OPEN.
- P0341 R1 `fb3b2658` 212/212 STATIC; R0 version PREWRITE REFUSED; UNVERIFIED.
- P0338 R1 `342cab97` 209/209;P0337 R1 `cfdc07af` 208/208;PREWRITE FAIL;L-031 deferred.
- P0340;P0336/P0335/P0334 R3/P0333/P0332/P0331/P0330/P0329: 207–200 STATIC.
- P0328;P0317/P0318/P0319/P0320 gossip;P0321 `9a180c8` UNVERIFIED;P0322/P0323/P0324/P0325 D-048 inert;P0326/P0327;stock quest237 retained.
- D-048 absent: schema3 `immersionEnabled`/`activeQuestEnabled`. D-046 preview-first; D-047 Camera frozen. Protected/secret fallback.
- L-020–032;L-028 OPEN;L-022 screenshot;L-027 `/fstack`;L-019 BLOCKED.
- PATCH_INDEX/ISSUE_LEDGER: P0368,P0369,P0426,P0427,L-004,L-021,L-025,L-029,L-033,L-034,L-035,L-037,L-038,L-039,L-040,P0241,P0373,P0374,P0376,P0380,P0382,P0387,P0388,P0389,P0390,P0391–P0397,P0402,P0405–P0408,P0410,P0411,P0413–P0415.

## Next Action
L-075/076 OPEN;P0571;P0570 PASS;P0569 PARTIAL;P0568 PASS;P0567 PARTIAL;P0566 PARTIAL;P0565 FAIL;P0566 R0 REFUSED;P0564/63 combat FAIL;P0562 combat FAIL/OOC PASS;P0561 PARTIAL;P0560 hatch scoped PASS/PARTIAL;P0559 runtime FAIL;P0558 BLOCKED;P0556 PASS/contrast open;P0555 local PASS/city FAIL;P0554 pending;P0553 FAIL;P0552 PASS;P0550/P0551;P0549;P0548 PASS;P0547 PARTIAL;P0546 FAIL;L-074 PARTIAL. P0545/P0544 FAIL;P0543 PASS;P0542/L-072 PARTIAL;L-066/073 PASS;L-067 OPEN;L-071 REJECT.
P0520 L-001/005; L-030 PARTIAL.
P0516;P0515/L-061 pending.
P0510/11 PENDING;L-055 monitor;L-056 blocked;L-058 gate;L-059 deferred.
P0497 PASS;P0501 L-002 OPEN.

## Success Criteria
P0409 R1/P0404 PASS;P0403 UNVERIFIED.

## Do Not Reopen Without New Evidence
P0321/P0329,camera,secure actions,q237. No polling/secret reads.

## Relevant References
- docs/memory/evidence/P0571_OBJECTIVE_X_HATCH.md
- docs/memory/evidence/P0565_MINIMAP_OPPORTUNITY_PIGMENT.md
- docs/memory/evidence/P0564_MAP_MENU_PET_CONTINUITY.md
- docs/memory/evidence/P0563_MINIMAP_COMBAT_CONTINUITY.md
- docs/memory/evidence/P0562_OBJECTIVE_ALIAS_AND_BLOB_CAPABILITY.md
- docs/memory/evidence/P0558_OPENMAP_MINIMAP_SOURCE_AUDIT.md
- docs/memory/evidence/P0554_MINIMAP_TURN_IN_PLACEMENT.md
- docs/design/navigation/P0534_ADVENTURERS_CHART_ARCHITECTURE.md
- docs/memory/evidence/P0520_NPC_STAGE_AND_ITEM_READINESS.md
- docs/memory/evidence/P0498_QUEST_STAGE_BRIDGE_AND_ACTION_EVENTS.md
- docs/memory/evidence/P0497_AURA_ANCHOR_WORLD_CAST_PLACEMENT.md
- docs/memory/evidence/P0496_NATIVE_BUFF_AND_WORLD_CAST.md
- docs/memory/evidence/P0494_KEYBIND_BUTTON_OWNER.md
- docs/memory/evidence/P0493_SECURE_KEYBIND_ALPHA.md
- docs/memory/evidence/P0500_CORPSE_COMPASS_AND_BAG_BACKLOG.md
- docs/memory/evidence/P0499_COMBAT_BAR_DIRECT_ROOT_DRIVERS.md
- docs/memory/evidence/P0491_SECURE_ACTION_COMBAT_REVEAL.md
- docs/memory/evidence/P0490_ACTION_MOUSEOVER_OPACITY.md
- docs/memory/evidence/P0489_ACTION_BAR_ALPHA_POLICY.md
- docs/memory/evidence/P0487_QUEST_MARKER_RUNTIME_PASS.md
- docs/memory/evidence/P0488_PLAYER_BUFF_RESTRICTION_RECOVERY.md
- docs/memory/evidence/P0486_INFORMATIONAL_QUEST_FLAGS.md
- docs/memory/evidence/P0485_SPARSE_QUEST_ELIGIBILITY.md
- docs/memory/evidence/P0484_QUEST_ELIGIBILITY_FALLBACK.md
- docs/memory/roadmap/POST_P0474_WORKSTREAMS.md
- docs/memory/evidence/P0471_TARGET_FACTION_CREST.md
- docs/memory/evidence/P0467_CHAT_WORKFLOW_AUDIT.md
- docs/memory/evidence/P0466_IMMERSIVE_NAME_DEFAULTS.md
- docs/memory/decisions/D-049_IMMERSIVE_NAMES_AND_DEFAULTS.md
- docs/memory/evidence/P0465_WORLD_AURA_STYLE.md
- docs/memory/evidence/P0464_PER_UNIT_NATIVE_WORLD_AURAS.md
- docs/memory/evidence/P0463_AURA_ACTIVATION_TRACKER_REPAIR.md
- docs/memory/evidence/P0453_SECONDARY_THREAT_SOURCE_ISOLATION.md
- docs/memory/evidence/P0451_SECONDARY_THREAT_QUALIFICATION.md
- docs/memory/evidence/P0450_WORLD_AURA_OWNERSHIP_HANDOFF.md
- docs/memory/evidence/P0449_NATIVE_WORLD_AURA_CONTAINER.md
- docs/memory/evidence/P0448_WORLD_AURA_ATTACH_REFRESH.md
- docs/memory/patches/CHAT_TO_ZIP_WORKFLOW.md
- docs/memory/evidence/P0426_NPC_VISUAL_AND_COMPASS_INTAKE.md
- docs/design/navigation/COMPASS_IDENTITY_AND_PROVIDER_FRESHNESS.md
- docs/DEPENDENCIES.md
- docs/memory/evidence/P0424_COMPACT_MERCHANT_PROFILE.md
- docs/design/layout/NPC_MERCHANT_COMPACT_V1.md
- docs/memory/evidence/P0421_V6_SCREEN_REFINEMENTS.md
- docs/design/layout/SCREEN_MAP_V6.json
- docs/design/layout/SCREEN_MAP_V6.md
- docs/memory/evidence/P0420_H2_INTRINSIC_ANCHOR_PROJECTION.md
- docs/memory/evidence/P0419_H2_ACTION_FOOTPRINT_CALIBRATION.md
- docs/memory/evidence/P0418_APPROVED_SCREEN_MAP_TRANSLATION.md
- docs/design/layout/SCREEN_MAP_V5.md
- docs/design/layout/SCREEN_MAP_V5.json
- docs/memory/evidence/P0417_PET_STOCK_GATE_REPAIR.md
- docs/memory/evidence/P0416_FIVE_BAR_AUTHORED_LAYOUT.md
- docs/design/layout/ACTION_BARS_V1.json
- docs/memory/evidence/P0403_QUEST_STAGE_HANDOFF.md
- docs/memory/evidence/P0408_CHAT_PREFLIGHT.md
- docs/memory/evidence/P0404_CENTERED_FLIGHT_MASTER.md
- docs/memory/evidence/P0406_CHAT_CHANGE_RUNNER.md
- docs/memory/evidence/P0410_CHAT_STAGING_AUDIT.md
- docs/memory/evidence/P0412_CHAT_AUTHOR_PREFLIGHT.md
- docs/memory/evidence/P0413_GUILD_REGISTRAR.md
- `docs/memory/PRE_HANDOFF_AUDIT.md`
- `docs/memory/evidence/P0380_INTEGRATED_GAMEPLAY_REPAIR.md`
- `docs/memory/evidence/P0379_COMPLETION_INPUT_PROVENANCE.md`
- `docs/memory/evidence/P0375_QUEST_PRESENTATION_PROVENANCE.md`
- `docs/memory/investigations/ISSUE_LEDGER.md`
- `docs/memory/evidence/P0377_LIVE_REWARD_SELECTION.md`
- `docs/memory/evidence/P0372_PASSIVE_JOURNAL_BUG_MARKER.md`
- `docs/memory/evidence/P0371_NPC_DIAGNOSTIC_BATCH.md` and `docs/memory/patches/P0371_NPC_DIAGNOSTIC_BATCH.md`
- `docs/memory/evidence/P0366_QUEST_INTERACTION_PROBE_DIAGNOSTIC_SEAM.md` and `docs/memory/patches/P0366_QUEST_INTERACTION_PROBE_DIAGNOSTIC_SEAM.md`
- `docs/memory/evidence/P0365_AURA_STATUS_PROBE_DIAGNOSTIC_SEAM.md` and `docs/memory/patches/P0365_AURA_STATUS_PROBE_DIAGNOSTIC_SEAM.md`
- `docs/memory/evidence/P0364_PLAYER_HELPFUL_AURA_DIAGNOSTIC_SEAM.md` and `docs/memory/patches/P0364_PLAYER_HELPFUL_AURA_DIAGNOSTIC_SEAM.md`
- `docs/memory/evidence/P0363_QUEST_OFFER_DIAGNOSTIC_SEAM.md` and `docs/memory/patches/P0363_QUEST_OFFER_DIAGNOSTIC_SEAM.md`
- `docs/memory/evidence/P0362_STOCK_DIAGNOSTIC_SEAM.md` and `docs/memory/patches/P0362_STOCK_DIAGNOSTIC_SEAM.md`
- `docs/memory/evidence/P0361_IMMERSION_DIAGNOSTIC_SEAM.md` and `docs/memory/patches/P0361_IMMERSION_DIAGNOSTIC_SEAM.md`
- `docs/memory/evidence/P0360_TARGET_FRAME_DIAGNOSTIC_SEAM.md` and `docs/memory/patches/P0360_TARGET_FRAME_DIAGNOSTIC_SEAM.md`
- `docs/memory/evidence/P0356_XP_DIAGNOSTIC_SEAM.md` and `docs/memory/patches/P0356_XP_DIAGNOSTIC_SEAM.md`
- `docs/memory/evidence/P0355_PRIMARY_OWNERSHIP_SEAM.md` and `docs/memory/patches/P0355_PRIMARY_OWNERSHIP_SEAM.md`
- `docs/memory/evidence/P0354_HUD_DIAGNOSTIC_SEAM.md` and `docs/memory/patches/P0354_HUD_DIAGNOSTIC_SEAM.md`
- `docs/memory/evidence/P0353_LAYOUT_SEAM.md` and `docs/memory/patches/P0353_LAYOUT_SEAM.md`
- `docs/memory/roadmap/NOV04_GAMEPLAY_REGRESSION_MATRIX.md` and `docs/memory/evidence/P0339_GAMEPLAY_RUNTIME_MATRIX.md`
- `docs/memory/evidence/P0334_PVP_BADGES.md` and `docs/memory/patches/P0334_PVP_BADGES.md`
- `docs/memory/investigations/ISSUE_REGISTER.md` (L-020–L-032); `docs/memory/evidence/P0329_GAMEPLAY_SNAPSHOT.md`; `docs/memory/patches/P0329_GAMEPLAY_SNAPSHOT.md`
- `docs/memory/roadmap/NOV04_VALIDATION_RUNBOOK.md`; `docs/memory/roadmap/LAUNCH_READINESS.md`
- `docs/memory/architecture/P0328_ALPHA_STAGE_READINESS.md`; `docs/memory/evidence/P0321_GOSSIP_SINGLE_WINDOW.md`
- `docs/memory/decisions/D-046_PREVIEW_FIRST_UI_PIPELINE.md`; `docs/memory/decisions/D-047_SELECTIVE_NPC_PRESENTATION_AND_MODULARITY.md`; `docs/memory/decisions/D-048_FIVE_INDEPENDENT_SYSTEMS.md`
- `docs/memory/handoffs/CURRENT_HANDOFF.md`; `docs/memory/investigations/ACTIVE.md`; `docs/memory/roadmap/STATUS.md`; `docs/memory/roadmap/PHASE_H_INTEGRATION_POLISH.md`; `docs/ROADMAP.md`
