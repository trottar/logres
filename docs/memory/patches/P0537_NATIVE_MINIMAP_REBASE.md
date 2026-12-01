## P0537 — Reject world-map quick-map renderer; return to native minimap (2026-11-30)

P0536 `80aa6e5` #32050/#32127/#32129: regional tiles render, XP/rest ordinary, Camp Benefits 1229741 observed; user rejects lack of local detail. P0535/36 renderer REJECTED (L-071); P0534 artwork retained, renderer plan superseded. Resume P0532/33 native-backed map; L-067/068 OPEN, L-070 unclosed/inactive prototype. See `docs/memory/evidence/P0537_NATIVE_MINIMAP_REBASE.md`.

Docs-only checkpoint; version 0.0.398-dev unchanged. Explicitly supersedes P0534 renderer selection/implementation order, retains artwork and P0535/P0536 evidence. No runtime modifications or new runtime PASS. User requested memory first; stop after handoff.
