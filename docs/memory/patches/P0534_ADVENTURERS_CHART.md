# P0534 — Adventurer's Chart design

P0533 `0986ccd` #31016 direct gate FAIL, 0 direct events; palette visual FAIL. P0534 chart design approved; real tiles/transform/XP/waypoint/density/campfire gates; P0535 owned prototype; no runtime change.

Baseline `0986ccd2b99bf3ab7564df2a46db58349ec905e2`. Design/evidence: `docs/memory/evidence/P0534_ADVENTURERS_CHART.md`, `docs/design/navigation/P0534_ADVENTURERS_CHART_ARCHITECTURE.md`, `docs/design/navigation/P0534_APPROVED_ADVENTURERS_CHART.png`. No runtime version bump, no redeploy. Preserve all existing historical checkers, no changes to runtime, no Git writes. Exact image included in guarded byte payload; standard applier runs full pre/postwrite suite, manifest and rollback.
