# P0516 — Trainer profession sidebar fit

## Observed evidence

GitHub main P0515 `3b6b25463cee06562318df9c3e909562effa8aed`, tree `804b2c61facc2d8907b67fe5b67932f928b61d65` verified; reconstructed local baseline tree matches exactly. User crop and timestamp-correlated full screenshot `WoWScrnShot_112926_151137.jpg`, incident #26312, Forever session221 build71139 source `0.0.379-dev`: Arnold Leland, empty fishing trainer, five owned professions (Tailoring, Enchanting, First Aid, Fishing, Cooking). Cooking 99/150 (Journeyman) intersects the 0 native services status label. Snapshot trainer `shown=true`, `last=empty-profession-native-parked`, Train disabled/Select a service. No purchase failure shown. Screenshot association inferred from zero-second timestamps, not exact client correlation. Capture predates P0515, so L-041 recovery remains UNVERIFIED.

## Cause and change

P0425 compact sidebar y102..454; P0312/P0313 owned skill rows start at y326, pitch19, height17. Fifth starts y402 and ends y419, overlapping status y405..422; sixth starts y421. P0516 keeps existing geometry when <=4 rows; for 5–6, move status bar from y422 to y435, label to y418. Compute pitch against reserved label with at least 2px clearance, cap at 19, height at 17. With five rows pitch18, sixth-row case pitch15; all text boxes fit and all owned skills are retained. No change to native source, catalogue or item-preview detail, transaction, fallback or shared geometry config. Only Logres-owned rendering changes. No polling or native mutation.

## Acceptance

Actual renderer fixture with mocked addon-owned geometry checks 1–6 rows and no-context, empty/normal live models, all text rows, status region, baseline geometry for <=4, and unchanged catalogue/detail. Historical checker inventory and exact-candidate audit required before release. No in-client font/visual PASS inferred. Check natural five-profession trainer, all labels readable, no overlap, correct Train and fallback. L-062 OPEN; L-061 recipe coverage OPEN; P0510/11 pending.
