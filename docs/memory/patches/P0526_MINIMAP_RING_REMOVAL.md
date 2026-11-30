# P0526 — Fixed native minimap ring removal (2026-11-30)

P0525 `fe03015c` scoped functional PASS / visual PARTIAL; Forever session249 #29591, user clarifies redundant Blizzard frame only. P0526 L-063 leases the named fixed-ring decorative texture and restores it with native layout; preserve live terrain, circular mask, stock controls, compass, zoom, saved position, binding, combat deferral. Unknown/rotating atlas remains native. Terrain recoloring and NPC overlay deferred. Client UNVERIFIED; P0520 pending. Evidence `docs/memory/evidence/P0526_MINIMAP_RING_REMOVAL.md`.

Runtime 0.0.389-dev; exact baseline and release audit required.
