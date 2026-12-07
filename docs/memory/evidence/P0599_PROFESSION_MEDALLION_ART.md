# P0599 — Shared profession medallion art (2026-12-06)

Verified P0598 main `a3a142ed611024ddedd1505e9f91285cb37e7c4f`, tree `f172a8818ce6c769df3b66d2c973793fffa35716`; reconstructed exact tracked tree from P0596 handoff, P0597/P0598 payloads and verified manifests. P0598 user-reported scoped PASS for Cooking correction; see L-085 and P0598 evidence. No new screenshot or exported incident/session evidence. L-025 remains deferred.

User explicitly requests the same profession symbol as the existing Logres minimap marker; separate hammer/quill concept not selected. P0577/P0578 approved engraved ink atlas already owns the profession-trainer crossed-tools glyph: Theme.minimapServiceArt.texture and coords.Pt, 100x80 UV rectangle. Reuse that exact policy, no new art asset or copied UV constants. Replace only the stock blacksmithing icon inside the existing 48x48 ring with centered 30x24 art preserving the atlas aspect ratio. If optional art creation/binding/crop fails, hide partial art and retain the matching Pt abbreviation and functional journal. No new events, polling, native mutation, input or resolver changes. Artwork size is an author-selected fit, pending client inspection.

Actual-source fixture loads Theme.lua and checks exact texture, UVs, ring, size, plus missing-policy, refused-texture and UV-error fallback including opening/closing journal. Existing P0597 72-transition and P0598 six-book/faction behavior retained. Static atlas bytes and minimap geometry unchanged. Full exact-candidate static suite, Lua syntax, whitespace, ZIP canonical readback and refusal/rollback gates before delivery; no static PASS is a client art PASS. Validate natural chart appearance, hover and journal toggle after deployment. No requirement to seek out a trainer solely for comparison.

Author-side negative evidence: initial handoff compaction exceeded 8000 bytes; first full candidate rejected at 431/442 because historical active-checkpoint and bold-heading contracts require the original headings. Restored all original heading formats, retained byte limits, and reran the complete suite. No tracked writes or live failure.

## Subsequent client report

P0599 `8859a1072dc02bf8e79fde403691c7fda8fe849c` verified. User reports “Looks really good” and requests zone names in location-specific guidance. Scoped user-reported artwork PASS; no new screenshot, diagnostics, session/incident, combat or fallback proof. See P0600.
