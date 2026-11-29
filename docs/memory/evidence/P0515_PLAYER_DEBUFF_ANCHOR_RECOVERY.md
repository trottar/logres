# P0515 — L-041 player debuff anchor continuity; L-005 intermittent fallback intake

2026-11-29. Verified P0514 main `0070812dc605b9d74e3f02578a3e228c462bd437`,
tree `2c15808a408b12dfb9817d1f65200b1c93cc2a9d`; reconstructed exact
tracked source from P0511 author archive and P0512–P0514 payloads/manifests.
Candidate 0.0.380-dev. Forever client 1.60.1 build 71139 interface 16001;
source/deployed/captured 0.0.379-dev match.

## Live failure and bounded source finding

User: debuff randomly went back to Blizzard. Session219 incident #25414
(2026-11-29 13:57:49 EST), screenshot timestamp-correlated (0s, inferred,
not exact client filename proof), shows one gold timed icon marked 20m
below/overlapping the upper-right quest tracker and the usual helpful
lane at lower right. Player harmful snapshot: playerVisible1,
playerShown=false, nativeActive=true, stockPlayerHarmful=true,
stockPlayerPlacementReason=stock-player-lane-requested. Native remains
usable; no duplicate harmful renderer or target aura failure established.
P0391's one-time stockPlacementAttempted guard prevents recovery even
if stock returns to its captured original anchor. The exact reset event,
frame identity of the pictured icon, and current native anchor are NOT
proven by the cached request; no native readback for diagnostic proof.
Journal #25413 combat-exit-observed then #25414 incident three seconds
later; this timing is not proof of a combat-driven reset. L-041 OPEN
(related L-039 tracker overlap; not L-028 target or L-054 helpful).

## Candidate and invariants

Retain P0391's native player harmful renderer, timers, tooltips, private
and critical aura handling. No aura suppression, duplicate renderer,
secret payload inspection, periodic or UNIT_AURA anchor retry. On world
entry, PLAYER_REGEN_ENABLED, or ADDON_RESTRICTION_STATE_CHANGED, consider
only the same ordinary, positively nonprotected/nonforbidden stock root
outside lockdown. Read ordinary anchor tuples solely to decide whether
it is still exactly the Logres position or the exact captured initial
stock layout. For the latter, request placement once on that event;
restore original points on refusal and retain visible native fallback.
Unknown/secret points, changed owner, different native/user anchor,
failed or unavailable capabilities do not authorize mutation. External
anchor change relinquishes the claim. Original opaque restoration tokens
are not compared unless every field is ordinary. No postwrite readback
or polling. OFF restores only a still-owned exact anchor; no changed
external anchor overwrite. Deferred OFF keeps the original restore token
across a later ON; a replaced global root is not mutated. Original native renderer and target routing
remain unchanged. Record addon-owned event, result, registration and
recovery-request count; none is visual proof. Source fixture tests
ordinary reset/retention, combat/secret/protected/forbidden refusal,
external offset, changed root, restoration and no UNIT_AURA recovery.

## P0514 / L-005 prior incident retained

2026-11-25 user reported Blizzard NPC progress once, revisit worked and
bug did not return. Session P0514 0.0.379-dev #24487/#24489 screenshots
show Donyal Tovald, Stormwind Library q579 required Library Scrip in
native progress. Prior journal #24483–#24486 shows presentation then
incomplete-item-row-unavailable fallback; #24508–#24509 subsequent
Logres ownership and Goodbye. Native fallback and revisit scoped PASS;
initial presentation FAIL/intermittent. Required name/quantity/API cause
unknown; uncached item is hypothesis only. Preserve guarded native
fallback, no speculative retry. L-005 PARTIAL; no quest runtime change.
P0510/11 natural tests pending; L-061 recipe coverage OPEN.

## Acceptance

Natural gameplay with player timed debuff. Observe intended lane through
combat entry/exit and zone transitions, no duplicate or invisible aura,
normal tooltip and stock restore when immersion OFF. Report Bug on
recurrence; new cached fields indicate attempted recovery, not pixel
proof. If still stock after a qualifying transition, isolate exact
native owner and reset source; do not add broad reassertion. Client
UNVERIFIED; release requires complete exact-candidate checker audit,
actual-source fixture, syntax/diff hygiene and guarded archive checks.
