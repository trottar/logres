# P0520 — L-001/L-005 NPC stage and required-item readiness (2026-11-30)

P0519 main `27aff5b66439564a0c0aa1ea7d202f507beb2cce` verified, exact tree
`6735bd1336ce0a2340ca6d8b35495e13076bc7d4`, Forever 71139, runtime 0.0.383-dev.
P0519 native debuff styling user scoped PASS; placement recovery, combat and OFF not independently validated.

L-005 session238 incident #28443 quest7807, Bubulo Acerbus, A Donation of Wool:
#28438–28442 presented QUEST_PROGRESS then dismissed with incomplete-item-row-unavailable.
Screenshot native 60 Wool Cloth. Recurs after P0514 q579 incident; exact rejected field unknown.
Quest6661 #28385–28406 owned Continue/claim and QUEST_TURNED_IN scoped PASS.
L-001 session240 #28677 quest96392 accepted; #28667–28672 new mixed gossip shown/parked,
#28673–28675 restored and dismissed for QUEST_ACCEPTED; #28676 acceptance confirmed.
Snapshot: interacting true, type3, gossip active false, parking false, last reason QUEST_ACCEPTED.
Screenshot stock gossip. P0403 covered new quest stages, P0389 greeting, not ordinary gossip.
Both OPEN; neither is a provider failure. Preserve L-002 bridge/fallback policy unchanged.

Candidate 0.0.384-dev: matching ordinary pending acceptance preserves a newer active,
shown, parked, non-greeting gossip stage with no pending restoration. Existing offer,
greeting, progress/completion guards remain. Unknown identity/unowned stage fails open.
Classify missing ordinary item name/quantity separately from API failures, malformed or
restricted inputs. Only missing ordinary row can arm same-generation native-progress
retry after stock restoration; native frame and progress panel identity, title/body/questID,
readiness, combat, lifecycle cancellation and full existing ownership gate required.
QUEST_ITEM_UPDATE or matching successful item-data event only; at most three attempts;
request known item ID once through supported API. No polling or direct quest action.
Unrelated, restricted, ready, closed, moved or stale stages never claim stock. No fabricated
items, no active-state change until valid data. Native UI stays available while pending.
Exact Forever event timing and recovery remain UNVERIFIED; if no event arrives, stock stays usable.
New source fixture executes production item path and actual accepted event branch.
See release audit for exact checker/syntax/archive results; no historical checkers modified.
