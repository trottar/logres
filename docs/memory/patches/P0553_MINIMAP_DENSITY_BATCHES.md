# P0553 — Bounded minimap density continuation

Baseline `d492cedf108f029467f695bddc8512a01d06adb2`; candidate 0.0.412-dev.

P0552 main `d492cedf` verified. Forever 71139 #35845/#35847/#35855 overlay never stopped; failed private-namespace diagnostic. #35933 stock-map (navigation), lease/mask off, overlay hidden, markers0, yellow question mark persists; ownership isolation PASS scoped, no per-quest native visibility capability, duplicate remains OPEN. Cathedral map1453 repeated density query-partial at 64 NPC checks, 63 withheld/1 qualified/0 tiles. P0553 bounded live-only continuation: max four passes of 64 NPC checks, independent 32 object cap on final pass, complete-only field, generation guard, no new driver; accepted glyphs/focus/atlas/native untouched. 0.0.412-dev client UNVERIFIED; L-074/L-030 PARTIAL. See docs/memory/evidence/P0553_MINIMAP_DENSITY_BATCHES.md.

Runtime change; deploy and reload after verified applier PASS. No native suppression or quest marker artwork/input changes.
