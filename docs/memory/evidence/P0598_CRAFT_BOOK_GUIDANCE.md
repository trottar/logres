# P0598 — Craft Journal book guidance (2026-12-06)

Verified GitHub main P0597 `2e018272cc3102e99c3980fe3fa4bc4bdcb4df22`, tree `b3da2950d7a8795e33a59ea3a53d7ac9ae6035c3`. Exact tracked baseline reconstructed from the P0597 candidate plus remote P0597 manifest. Remote receipt records 442/442 PREWRITE and POSTWRITE. See [P0597](P0597_CRAFT_JOURNAL.md).

## Observed scope and hypothesis

User-supplied Sentinel Hill screenshot: three medallions, attached unfolded journal, Tailoring 78/150, Enchanting 89/150, First Aid 1/75, Fishing 150/150, Cooking 146/150. Four advancement sentences visible; user approves layout except Cooking: “Seek further guidance; your book ownership is unverified.” Scoped visual PASS and Cooking advice FAIL. No new incident/session ID or diagnostics; no inference of live possession, vendor existence, API failure mechanism, or full lifecycle PASS. L-085 OPEN. L-025 remains deferred.

The current resolver returned early when guarded GetItemCount was unavailable/restricted/malformed. That conflated two independent facts: ownership and verified source. The screenshot establishes the early-return branch, not which underlying API failure caused it. Do not bypass the guard, broaden item APIs or inspect secret values to force a count.

## Decision and implementation

Retain item identity/level, trained cap, skill, character, faction and provider gates. If count is an ordinary positive integer, Study from bags (no vendor needed). If zero, Purchase from the current corroborated vendor. If unavailable, Obtain from the current corroborated vendor without asserting absence; the route's boolean denotes corroborated action/destination, not proof of book possession, stock, travel or server eligibility. If vendor relationship/identity/area/faction/flag/spawn cannot be verified, retain uncertainty. No fallback to stale catalog vendor, no native stock changes, no new event, no chart or presentation geometry change. Same rule for Cooking, Fishing and First Aid. Alliance Cooking example, conditional on live provider corroboration: “Obtain Expert Cookbook from Shandrina in Silverwind Refuge.”

## Validation

Actual-source fixture keeps all 72 rank/faction transitions and existing lifecycle tests; expands all six book/faction routes with positive/zero/unknown nil/secret/malformed/error/missing-function counts, missing vendor, missing provider, missing book identity and restricted level. Cooking 146/150 has explicit expected locality fixture. Mock NPC/item names are not live verification. Mandatory exact-candidate full historical suite, syntax, diff hygiene and canonical ZIP/refusal/rollback gates before release; applier separately runs PREWRITE and POSTWRITE. Client validation remains UNVERIFIED. On same character, reload, open chart and journal, inspect Cooking and capture Report Bug diagnostics. Do not manufacture travel or buy a book just to exercise the unknown branch. Close/reopen and hover smoke test. If the route is still uncertain, inspect provider/item/vendor evidence instead of weakening source gates. Do not close L-085 until verified push and scoped runtime PASS.

## Subsequent client report

P0598 `a3a142ed611024ddedd1505e9f91285cb37e7c4f` verified on main. User reports “Awesome looks great” following P0598 and requests only a Logres-style profession symbol. Cooking correction user-reported PASS scoped; no new screenshot, exact route string, session/incident ID or diagnostics. L-085 RESOLVED-SCOPE, not proof of every profession route or ownership/API condition. See P0599.
