## P0528 — Rectangular minimap capability and launcher isolation (2026-11-30)

P0527 `c1ce23d` verified; user rejects circle and addon launchers, wants Logres location text. L-064/065/066 OPEN. P0528 observes exact mask setter token, trials square only when reversible, hides named addon launchers and restyles native zone font. Preserve ring, controls, PvP colors and stock restoration. Forever UNVERIFIED; evidence `docs/memory/evidence/P0528_MINIMAP_SHAPE_AND_LAUNCHERS.md`.

Runtime 0.0.391-dev; exact baseline, historical contract and full candidate audit required. No Git writes by assistant.

First full candidate sweep: 385/386 PASS; P0172 `check_native_access_contract.py` correctly rejected the newly introduced `hooksecurefunc` token. Explicit contract migration permits exactly the capability-tested read-only native mask setter observer (two references inside its single function, exact guarded installation, no presentation mutation); all other hook prohibitions and historical invariants remain. Re-run the complete candidate inventory; no runtime claims.
