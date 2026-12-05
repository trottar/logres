# P0584 — Passive indoor chart comparison

P0583 `410db87` Forever71139 session353 #42103/06/09/14/17 clean 1/0/1/0/1, attempts 1/1/2/2/3; L-079 RESOLVED-SCOPE. Session354 #42197 indoor probe ordinary zone1433, radius150 zoom0, residual0.044yd, 11 accepted rows; alignment/floors UNVERIFIED. P0584 opt-in passive indoor comparison, stock retained, no native writes or indoor clean acquisition. L-081 OPEN; client UNVERIFIED.

## Evidence

Capture SHA-256 `46a13a63f979b36f31ae97c7152defeb76b6bfc6ed44f4d850c5364d65cae0e7`; standalone and archive diagnostics identical; archive CRC PASS. #42197 only new probe; no paired new outdoor probe (session353 #42117 is prior outdoor renderer evidence). Player position/map dimensions 2170.834 × 1447.916 yd, square terrain ~328, ordinary world basis, absent minimap map ID, instance token0. Projection is internally consistent, not landmark or floor proof. Stock markers indoors remain intentional until coverage proven. Terrain black in prior Lakeshire screenshot is separate L-072; no new terrain mutation. P0583 scoped PASS; Keep stock cancellation and combat restoration not retested by user.

## Implementation and gates

Developer Panel Indoor Chart Trial (or `/logres indoorchart`) toggles a session-only comparison, default OFF. Ordinary non-instanced indoor, exact build71139, OOC, live lease, clean preference not explicitly stock and existing world-basis/square/zone gate. Draw existing geographic field/quest/service art at native radius; separate owned player arrow, optional passive hover. No quest click/focus; stock tracking, arrow, blips and terrain remain. Historical rows are geographical candidates, not certified same-floor NPCs. No instance/floor claims. Distinct cache key forces new projection on entry/exit. Notify existing clean owner of indoor loss before drawing, refuse while any native blip lease remains; native acquisition rejects ordinaryIndoor. Never consume recovery token with comparison view. Keep stock, trial OFF, combat, closure, OFF and unknown/instance/build mismatch withdraw preview. No new driver, native setter or filter writes. No suppression expansion until visual proof and deliberate floor/coverage policy.

## Validation

Actual-source fixtures exercise opt-in/out, stock cancellation, pending restore, noninteractive markers, combat, unknown build, source failure, instance rejection, scope invalidation, cue and close; historical recovery tests retained. Client UNVERIFIED. In ordinary inn toggle trial ON, report bug, compare stock and owned anchor locations at two zoom levels and after walking a few steps; note duplicates expected and which disagree; step outside with map open and report bug. Toggle OFF while indoors and verify stock; no required travel or dungeon test.
