# P0547 — Gold minimap regions (R1)

## Evidence

P0546 main `8059adee4f546ef733ac6615f4a4153433a417dd` verified. Forever 71139 session285 incident #34226, version 0.0.407-dev; map1436, instance0, zoom0/radius233.3333. Three cells/three regions, two cropped, peak requested pin alpha .5321571618859415, gain .7596228554589101, conservative bound .68, one marker from seven accepted rows, markerClickReady true, zero focus attempts and query failures. User: region present but difficult to see; red rejected, use gold. Scoped visibility PARTIAL PASS, presentation FAIL. Actual landmark alignment and marker input remain UNVERIFIED. Diagnostics standalone/bundle SHA-256 `bb499315070c7faf0647050620a570f3de730c094603929849657e420a57d165` match. Report screenshot `WoWScrnShot_120126_160742.jpg` associated by mtime, not exact client correlation.

## Failed packaging attempt

P0547 R0 used P0545 `524d9b9d` as baseline, inherited stale input hashes and skipped mandatory exact-candidate audit. User's baseline guard refused at P0546 `8059adee`; no tracked source writes. Do not change the guard or reset checkout. R1 reconstructs P0546 from the P0540 author archive and six verified chained payloads/manifests, compares the current remote changed text blobs, and uses the canonical text-diff builder. Preserve P0546 and prior failure records. Remote full tree and binary blob not independently exposed; TGA matches the original deterministic generator and payload digest, remains unchanged.

## Presentation-only change

Gold RGB (1.00,.82,.12). Increase visual composite cap from .68 to .84 and gain ceiling from 1 to 2 so isolated weak regions also strengthen. For the captured ordinary model, B=1.5 inferred from old gain and cap; new gain about 1.222, unit-weight alpha about .705 versus .532. For an isolated unit-weight region, alpha increases from about .632 to .84. Composite source-over remains bounded by .84; the analytic P0543 density, 32yd cells, 45yd sigma, 135yd cutoff, original texture, projection, input and all native/foreign ownership remain unchanged. Color and opacity are presentation choices; not claims of measured client contrast. No new geometry or source queries.

## Validation gate

Retain original region, UV, projection, capability, cache, focus, input and overlap tests; revise only display constants and assert actual owned gold vertex color and improved isolated/observed-weight alpha. Full historical suite and exact candidate/ZIP audit required before delivery. WoW UNVERIFIED. Test same outdoor location, visible gold wash, native icon readability and existing focus if naturally available. Report Bug; no diagnostic-only repeat. L-074 PARTIAL.

## P0548 runtime review

P0547 `df8ea065`, Forever session286 #34307: gold improved but weak on yellow terrain, user PARTIAL. Three supports, two clipped, peak requested alpha .70527748, zero query failures, accepted7/markers0/focus0. User approved gold interior with soft bronze outer falloff and merged field, including pale-terrain concept. P0548 sums unchanged 32yd/45yd/135yd geographic kernels before one palette; 64x64 bounded interpolated atlas mesh with pooled noninteractive textures and uniform spans, no independent rims. Native terrain/lease, accepted focus, cache and outdoor square gate unchanged. Client UNVERIFIED; L-074 PARTIAL. See docs/memory/evidence/P0548_MINIMAP_MERGED_FIELD.md.
