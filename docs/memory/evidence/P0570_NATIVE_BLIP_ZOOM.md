# P0570 — Native blip trial zoom continuity

P0569 `04b8b4a` verified, Forever 71139 session333 #39783–39797: scale suppression/terrain/overlay/normal-1 restoration scoped PASS; user reports wheel zoom FAIL during trial, PASS after restore. P0570 retains native click/motion gate and leaves original wheel state/handler untouched; explicit OOC trial only. L-074 PARTIAL, L-075/076 OPEN; client UNVERIFIED. docs/memory/evidence/P0570_NATIVE_BLIP_ZOOM.md.

## P0569 runtime intake

Main `04b8b4a6d4d70ce92d3cc7ea9c407135099459d8`, remote tree `a610daeb698ea1d8ebb0d822e2a07d89e3f3b735` reconstructed exactly. Forever 1.60.1 (71139), 0.0.426-dev, session333. Export diagnostics SHA-256 `c720b01cb47bac802b4ba5b496a516b817e74c3e6cf22e94e4a4e1656ff89f69`; report ZIP SHA-256 `5b899deb76d7df01001a212d59f78b69d278b47433a86e5c141c742effbbb2eb`. See original P0569 record for earlier negative tests and normal-1 reset limitation. Eight new captures associated by screenshot mtime and incident time, not exact client filename proof:

| Incident | Screenshot suffix | Trial state |
|---|---|---|
|39783|002159|inactive baseline|
|39785|002227|step 1, scale 1|
|39787|002233|step 2, .1|
|39789|002244|step 3, .01|
|39791|002302|step 4, 0|
|39793|002310|explicit refresh at 0|
|39795|002318|restored-manual, 1|
|39797|002325|new step 1, 1|

User: “Worked but once Blip Trial was clicked zoomed stopped working on mini-map until restoration”. Screenshots establish scoped suppression/terrain/overlay and visible restoration PASS; ordinary scale request records plus visible result, no getter readback. Zoom FAIL user-observed (not all individual zoom controls distinguished). Zoom after restoration scoped PASS per user. No proof of all icon types, all input, dynamic resource coverage, combat, logout or taint; P0569 PARTIAL. Do not repeat failed tracking experiments. Last incident has trial active at scale 1, not a second completed restoration. Keep L-074 PARTIAL; native suppression capability now demonstrated, permanent replacement still incomplete.

## Narrow correction

P0569 gates native click, motion AND wheel by capturing and writing three input flags. Exact Forever 71139 mirror Gethe/wow-ui-source `d9c22e32cb240afb82bb2ecefbb78ef935333f59`, Blizzard_Minimap/Mainline/Minimap.xml:278–285 binds OnMouseWheel independently; Minimap.lua:146–152 dispatches Minimap_ZoomIn/Out; no icon selection in that handler. P0532 fixture already models the stock programmatic zoom buttons. Remove only the wheel pair from BLIP_INPUT; leave the original native wheel flag and handler untouched through trial, setup failures, scale restoration, close/OFF and combat. Neither force wheel on nor capture/read/write the wheel state. The click and motion gate is unchanged and scale restoration precedes releasing it; no additional input surface or hidden clickable region. Incident-only owned wheelPolicy reports requested policy, not native state. Keep all renderer, terrain, focus, stock fallback, scale steps, manual refresh and existing combat gating unchanged. Do not infer that the independent flags guarantee actual client wheel event delivery: this is the narrow source-supported correction; if wheel still fails, investigate an owned wheel-only route, not re-enable native click or motion during suppressed presentation.

## Validation

P0570 runtime 0.0.427-dev. Actual-source fixture exercises all four scale steps with prior wheel enabled, simulated native zoom in/out and existing footer refresh, no wheel reads/writes, preservation of previously disabled wheel with missing APIs, restore/failure/combat/close paths. Real client wheel dispatch UNVERIFIED. Outside combat open chart with native quest icons, right-click Report Bug > H. Click Blip Trial (reset 1), verify mouse-wheel up/down over terrain with panel closed; then cycle to 0, verify icons absent, wheel up/down, Logres footer zoom and accepted-marker click when naturally available. Capture both changed zoom levels and scale 0. Restore Blips, verify stock icons and zoom return; close/reopen; export. Avoid combat during trial. No production auto-suppression yet; normal-1 reset remains explicitly nonexact for external icon preferences.
