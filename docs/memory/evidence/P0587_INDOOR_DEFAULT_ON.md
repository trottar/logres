# P0587 — Default-on indoor clean chart

P0586 `35be3f4` Forever71139 session361 #42805/08/11/14/17/19/21/24 scoped PASS with indoor enabled: clean, shared player art and tracking active in all eight; indoor/outdoor transitions and zoom PASS, recovery attempts0. Initial session default OFF caused reported no change; user confirms works when ON. P0587 defaults indoor chart ON once per UI load, explicit OFF/Keep stock retained; all capability gates and rendering unchanged. L-081 PARTIAL; floor/live coverage, combat and manual fallback runtime unverified.

## Runtime evidence

Verified GitHub main `35be3f4c60f908487bbf77772fb5650707e456dd`, exact tree `1e4ec89d557decade8bc1b7f3fa9d14049ff5efe`. Forever 1.60.1 build71139 session361 capture 0.0.443-dev. Archive CRC and standalone/embedded byte identity PASS; archive SHA-256 `b0527e3056ba8dff79a716e75d51446e0993ab4a1f59fec5a4559efac3bfdd62`. Screenshot association inferred by timestamps. User confirms visually working after `/logres indoorchart` ON, after reporting no change at default OFF. P0585 coverage failure retained in P0586 evidence.

| Incident | Scope | Zoom / radius yd | Services | Quest anchors |
| --- | --- | --- | --- | --- |
|42805|indoor|2 / 90|17|0|
|42808|outdoor|0 / 233.333|18|2|
|42811|indoor|2 / 90|16|0|
|42814|outdoor|0 / 233.333|18|2|
|42817|indoor|2 / 90|16|0|
|42819|indoor|5 / 25|5|0|
|42821|indoor|1 / 120|18|0|
|42824|outdoor|0 / 233.333|18|2|

All eight OOC, clean true, playerCueArt true, trackingReplacement true, overlayShown true, query/field failures0, recovery attempts0/pending false. Indoor cue status true on all five indoor captures. Historical service location/floor identity and full native coverage are not certified. Manual Keep stock and combat restoration were not sampled in this session. P0586 scoped presentation PASS, L-081 PARTIAL.

## P0587 policy

Set `Overlay.indoorTrialWanted=true` at module construction only; no setting/schema change, no reset on Start/Stop, no new acquisition or periodic writes. Existing synchronous Start draws the qualified indoor view before native map-open TryCleanBlips. Existing P0586 same-lease recovery and explicit toggle paths remain. Preserve exact build, projection, ordinary OOC, readiness, owner, protected and native restore gates, explicit Keep stock (session clean preference), OFF developer toggle until next UI load. Outdoor, artwork, native terrain, zoom, tracking, details, collision policy, density, and passive indoor focus unchanged. User-approved default ON does not prove floor-specific coverage. Keep stock remains available if coverage or native behavior is unsuitable.

## Validation

Candidate 0.0.444-dev; actual renderer fixture proves fresh default ON and indoor projection, OFF survives close/reopen, explicit ON attempts once; native owner fixture models ready indoor initial view and verifies one scale write, shared cue/tracking, no retry, Keep stock persists reopen, OFF and outdoor regression. Full suite and Lua syntax required. Runtime UNVERIFIED. Reload indoors, open map without command, verify single arrow, Logres services and tracking; walk out/back with map open. Keep stock and reopen to verify restoration; reload to return to default. L-081 PARTIAL; floor and live coverage remain open.
