# P0541 — L-072 native minimap opacity isolation (2026-12-01)

Baseline main verified at `354e25df50147fadc8765fbb9ff3e3d10e91798c` (P0540). Reconstructed tracked author-kit Git tree `e8022ad8501e522a053f54024709a56f1383ede7` matches the export; GitHub commit connector did not expose its tree. Forever 1.60.1 build71139, session275, source/deployed/captured 0.0.401-dev. Bundle and standalone diagnostics SHA-256 `01931bcb674d715668a32a8877060d782d68854612556c4d343c9989e290b477`.

## Evidence

Individually reviewed timestamp-correlated captures (association inferred, not client filename proof):

- #33175 `WoWScrnShot_120126_010858.jpg`, SHA-256 `c8cb619790f65d9c37c9c9ec8348ccb20ef4bd5b1a9a097b6ee537d22effa121`: indoor Trade District, coordinates 68.5,74.9, brown viewport, native blips and arrow visible.
- #33177 `WoWScrnShot_120126_010906.jpg`, SHA-256 `07662bd5c146082943598e7442ef2182a62cdff126277fb422aa0008180a646c`: same interior and coordinates; failure persists.
- #33179 `WoWScrnShot_120126_010935.jpg`, SHA-256 `9441632834d1d7c42dc1e03ea0543ab03beb4f8119be33dd2925ef18ab1b73c9`: Canals 66.2,64.0, detailed buildings, waterways and roads rendered, same session. All three map1453, owned zoom0, active lease, projected terrain 327.99997 square, independent fit, square mask and edge-only overlay intent; no new layout request between incidents. Tracking authored art false, calendar/mail true in diagnostics; not an exhaustive utility interaction PASS. User explicitly accepts P0540 composition and requests fixing brown terrain, with further aesthetic polish deferred. This is location-specific evidence, not an overall terrain PASS.

Preserve P0539 #33009 indoor and #33011 released stock missing terrain with native blips (not a fresh stock client), #32989 outdoor visible, and failed overlay hypothesis. See `P0539_MINIMAP_CLEANUP.md`, `P0540_LANDSCAPE_MINIMAP.md`, and `P0537_NATIVE_MINIMAP_REBASE.md` for rejected regional renderer.

## Narrow candidate

P0525 introduced `frame:SetAlpha(0.75)` on the native MinimapCluster in `NativeAccess:OpenLiveMinimap`, despite the addon parchment shell being separately alpha0.75 and the cluster still parented to UIParent. Same map/zoom/shape on both observations makes simple map-ID/zoom-level mismatch unsupported. Historical community reports of indoor minimap terrain becoming blank with alpha below 1, while POIs remain, supply a concrete compatible hypothesis, not Forever proof: https://www.wowinterface.com/forums/showthread.php?t=33331 ; https://www.wowinterface.com/forums/archive/index.php/index.php/t-36206.html ; https://www.wowinterface.com/forums/archive/index.php/index.php/t-30755.html . Native minimap changes to an interior view indoors (https://warcraft.wiki.gg/wiki/Minimap). Missing interior assets or retained client renderer state remain possible. No claim that the source engine is fixed.

Candidate 0.0.402-dev changes only the existing native cluster alpha setter to 1, using existing captured ordinary alpha, safe-owner and combat gates. The root remains UIParent-owned, anchored as before, never reparented. Parchment shell alpha0.75, P0540 layout, terrain geometry, zoom, shape, mask, blips, input, palette, utility art and progression unchanged. This makes native controls/terrain fully opaque while leased, an intentional side effect for correct terrain. Original stock alpha is restored by existing transaction on close/native access/OFF/failure, no forced stock alpha. Record requested alpha after successful setter, plus already captured stock alpha, via owned incident diagnostics; no new native readback or source event. Never reset zoom, mutate CVars, poll, periodically reassert or reopen the independent map renderer. Runtime remains UNVERIFIED and L-072 OPEN.

## Validation gate

After fresh client UI reload with P0541, open the chart in Trade District where the gap occurs and capture Report Bug. Compare Canals at same zoom and another natural indoor transition; close/reopen and confirm stock restoration. No need to travel solely to force further variants. If brown persists, compare fresh stock presentation after immersion OFF and reload before ever opening the chart; then one deliberate native zoom step if useful. Record native terrain source uncertainty. Static mock checks verify exactly one alpha write per acquisition and exact restoration (including a non-1 baseline), no zone-event alpha reassertion, shell alpha unchanged, fallback and combat gates retained. They cannot render actual WoW terrain. Do not close L-072 without scoped client PASS and verified pushed fix.
