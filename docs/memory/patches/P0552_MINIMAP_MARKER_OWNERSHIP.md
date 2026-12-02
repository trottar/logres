# P0552 — Minimap marker ownership isolation

Baseline `aaa95f0c55b356aeb0c3b244ce02f477d35108be`. Runtime unchanged 0.0.411-dev.

P0551 main `aaa95f0c` verified. User reports QuestPOIs helper no visible change; IsFilteredOut false afterward; index22 active true before direct setter, duplicate persists, post-set active/restoration unconfirmed. Questie and QuestieDB initially loaded; after disabling Questie duplicate persists, load results false/false and true/true. Standalone Questie not necessary. Native QuestPOIs always-on; no documented per-blip suppression. Next isolate only Logres overlay via existing Stop and restore by close/reopen; no native mutation. L-074 PARTIAL, L-030 unchanged. See docs/memory/evidence/P0552_MINIMAP_MARKER_OWNERSHIP.md.

Documentation-only checkpoint; user-owned commit/push. No WoW redeploy.
