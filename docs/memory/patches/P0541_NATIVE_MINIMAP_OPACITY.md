## P0541 — Native minimap opacity isolation (2026-12-01)

P0540 `354e25df` Forever 71139 session275 #33175/#33177 Trade District indoor terrain brown, #33179 Canals terrain clear. Same map1453, zoom0, square/fit and edge-only intent. User accepts P0540 visual baseline; L-072 active, polish deferred. Prior released stock gap #33011 retained. Historical indoor opacity failure is a plausible mechanism: change only the leased native cluster from alpha0.75 to alpha1, retain parchment alpha0.75 and exact stock alpha restoration. Export owned requested/captured alpha. No polling or zoom/mask changes; client UNVERIFIED. See `docs/memory/evidence/P0541_NATIVE_MINIMAP_OPACITY.md`.

Runtime 0.0.402-dev. One existing native lease alpha writer changed, owned diagnostics and historical contract/fixture synchronized; no other renderer change. Full author checks and client validation separate.
