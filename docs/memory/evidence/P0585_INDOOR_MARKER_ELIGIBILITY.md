# P0585 — Indoor marker eligibility

P0584 `2fb717e` Forever71139 session357 #42466/70/73/76: indoor projection/zoom/outdoor recovery scoped PASS; native retained indoors, historical services18/5/18/16; floor coverage unverified, trial OFF not sampled. P0585 withholds zone density/objectives/quest anchors and unqualified services indoors; only fresh native nearby NPC proof plus <=3yd historical X/Y admits passive candidate art. Stock retained; L-081 OPEN; client UNVERIFIED.

## Runtime intake

Verified GitHub main `2fb717edec45940a48b23c542caa744a01da7f52`, exact reconstructed tree `051974079a42a841b4165604dd34b441723f0a5a`. Forever 1.60.1 build71139 session357 source/deployed/capture 0.0.441-dev match. Archive CRC and standalone/embedded diagnostic identity PASS; SHA-256 `0a81cc96b654d7812a4550aa092e829910b34aa51d6b5e72c5a9d55cdd71e15f`. Screenshot association inferred by mtime, not exact filename proof.

| Incident | Scope | Zoom/radius yd | Services | Quest diamonds / hatch strokes / anchors | Clean / tracking | Recovery attempts |
| --- | --- | --- | --- | --- | --- | --- |
|42466|indoor|0 / 150|18|78 / 200 / 0|0 / 0|0|
|42470|indoor|5 / 25|5|120 / 0 / 0|0 / 0|1|
|42473|outdoor|0 / 233.333|18|32 / 316 / 2|1 / 1|2|
|42476|indoor|2 / 90|16|194 / 0 / 0|0 / 0|2|

All four have zero sampled query/field/perimeter failures. Indoor cue active in three indoor captures; outdoor clean reacquired and tracking replaced; final indoor suspension pending. Max-zoom screenshot shows floor plan and apparent close alignment of inn/anvil art; historical geographical hints extend beyond floor plan. Alignment PARTIAL, not a floor qualification. Trial OFF and combat not sampled. Indoor terrain visibility varies with zoom; L-072 separate.

## Source boundary and policy

P0480 `docs/memory/evidence/P0480_PASSIVE_NPC_PROXIMITY.md`: ordinary Creature template ID and CheckInteractDistance(unit,3) are broad native interaction range, not exact 3D or floor. Arbitrary NPC Z unavailable; ClosestUnitPosition secret-capable. P0573 exact-build map position API documents player and party only; no floor-qualified NPC, resource or mailbox position. P0551/P0569 exact build audit found no individual blip hide/texture API; SetIconScale affects all native blips. Prior filter experiments were negative. No selective replacement path established. Do not infer floor from nearest X/Y, visual overlap, zone map identity, resting or range. Do not suppress stock indoors.

P0585 geometry-only indoor generation skips parent-zone quest density, objective territories and accepted quest markers; same-zone live waypoint/party/corpse remain native only. Keep P0584 opt-in cue, projection/radius, existing artwork/hover, native terrain, tracking and P0583 recovery. Filter cached bounded historical service query afresh on existing detail cadence: candidate NPC template ID, ordinary coordinates <=3 planar yards, matching ordinary live Creature GUID from softinteract/npc/mouseover/target, ordinary true CheckInteractDistance index3. Strict ordinary guard; no arbitrary unit sweeps, raw GUID storage, new timer, map-position guessing, targeting, or native writes. Mailbox/object rows and unsupported/unproven/far services remain stock; if no tokens available no owned service hints. Movement beyond 3yd withdraws on next detail draw even between proof samples; token loss withdraws on next existing sample (~0.2s). These are conservative proximity-corroborated historical hints only, not certified same-floor positions. Role and position still historical. No new tooltip claim. Native marks remain for comparison, so duplicates expected for qualified hints. Debug reason indoor-geography-withheld / indoor-proximity-candidates / indoor-service-proof-unavailable / indoor-no-near-service-candidates. No modifications to Compass policy or native leases. Keep stock and OFF cancellation unchanged.

## Validation

0.0.442-dev; actual-source tests exercise near matching, far matching, wrong/missing/secret GUID, false/secret range, mailbox refusal, movement withdrawal, cache and overlay transition, no indoor geography queries, native lease regression. Full historical audit required; client UNVERIFIED. Open ordinary inn chart OOC, toggle Indoor Chart Trial ON, verify no diamonds/hatches/quest pins indoors, near live NPC hints only if corroborated; native services still present. Move toward/away from an innkeeper during normal gameplay, capture zoom and outdoor return with map open, then toggle OFF on re-entry. No forced travel or nameplate configuration. Floor-specific source or selective native owner remains required for final replacement; L-081 OPEN.
