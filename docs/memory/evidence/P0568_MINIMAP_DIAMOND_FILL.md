# P0568 — Fill graded diamond interiors

## Evidence and decision

P0567 `950fdd2` verified; user reports improved design, requests filled interior and clearer size gradient (incident #39521 referenced, raw capture unavailable). P0568 removes density thinning, enlarges high-density diamonds within lattice gap, preserves contour/native behavior and interactions. L-074 PARTIAL; native duplication, combat/taint and L-075/076 OPEN. Client UNVERIFIED. docs/memory/evidence/P0568_MINIMAP_DIAMOND_FILL.md.

P0567 handoff manifest and tracked baseline tar SHA-256 verified; reconstructed Git tree `05c1929843040a643f43c0de3bce6d44d259fe5a` matches export. GitHub main commit verified; connector did not expose remote tree independently. The uploaded kit contains no new incident screenshot or diagnostics; #39521 could not be retrieved. The user description is scoped visual feedback, not raw client proof. Previous evidence: `P0567_MINIMAP_DIAMOND_PERIMETER.md`.

## Source-supported hypothesis and implementation

P0567 independently thins non-boundary nodes with q^1.35; only 15% of q=.25 samples survive and 39% at q=.5. This removes the small diamonds that should make the field falloff visible. P0568 retains every admitted node on the same world lattice (threshold .15, pitch two cells, 72x72 padded mesh, maximum 1296 marks), no extra giver or random placement. Scale changes from .35+.65*q to .20+.80*q. Max footprint increases from min(7.5,1.35 cell widths) x min(9.5,1.60 cell heights) to min(8.5,1.60 cell widths) x min(10.5,1.70 cell heights), leaving minimum axis gaps .40/.30 cells at full scale. At threshold scale .32 and peak 1; actual visual response depends on local field range, terrain and zoom. Preserve color, opacity, connected outer-edge algorithm/line style, clipping, model, native lease, input, focus, objective territory and accepted markers. Boundary diamonds remain centered on their accepted contour, no interior lines. Multiple givers use the same merged density, not exact giver locations. Native duplication and previously observed combat issues unchanged.

## Validation

Actual-source mixed-density fixture checks full occupancy, increasing sizes, positive gaps, no added outside nodes, unchanged perimeter edges and existing recenter/input/failure tests. Historical P0567 active size/thinning literals intentionally superseded; all asset, ownership, perimeter and clipping contracts retained. Runtime 0.0.425-dev UNVERIFIED; inspect open minimap at two zoom levels and while moving, verify native controls and quest interaction remain usable; Report Bug then export diagnostics. No new client PASS or issue closure.
