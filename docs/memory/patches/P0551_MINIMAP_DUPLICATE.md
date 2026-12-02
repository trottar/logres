# P0551 — Native minimap turn-in overlap intake

Baseline `bfe5f5223fb737a50503be5b123423d960597fdd`. Runtime unchanged 0.0.411-dev. P0550 `bfe5f522` verified, Forever 71139 0.0.411-dev #34800/#35060/#35291. Alexston object-region visual scoped PASS and q79008 accepted. Sentinel Hill q102 native question mark overlaps owned turn-in marker (L-074 visual FAIL), actual turn-in PASS scoped. Exact 71139 API exposes QuestPOIs but no turn-in-only filter; no safe production suppression yet. Explicit temporary native filter test, restore original setting; preserve objective areas and fallback. Cathedral #35291 query-partial at 64 NPC checks: field withheld, accepted marker retained. L-074/L-030 PARTIAL. See docs/memory/evidence/P0551_MINIMAP_DUPLICATE.md.

Docs-only evidence and next action; no native state or runtime source mutation. No WoW redeploy. User owns commit/push.

## P0551 R1 — PREWRITE refusal and correction

P0551 original ZIP (SHA-256 `97260cb4f92131a63c194cb8ec53cd7903bd69eca9288ba9275eff1ff074aa09`) refused in PREWRITE on user WSL. P0381/P0408/P0443/P0448/P0449 require the four active roadmap files to start with the checkpoint designated by the first bold P-ID in CURRENT.md (P0486). Original payload incorrectly prepended P0551 ahead of that retained marker. User interrupted remaining checks; no full PASS or additional failure count inferred. PREWRITE runs only in a shadow tree, before tracked writes; local tracked status and baseline bytes must be verified before retry. R1 retains P0486 as the historical contract anchor and inserts the P0551 section immediately after it in all four files. No checker or runtime changes; original evidence and next action retained. Exact candidate full suite, Lua syntax and ZIP integrity checked before handoff.
