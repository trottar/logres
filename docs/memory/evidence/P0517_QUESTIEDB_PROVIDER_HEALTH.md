# P0517 — QuestieDB provider health and startup recovery

2026-11-29 | L-030 OPEN / MAJOR | P0516 baseline `7c40b9633689f25da1455529b3be9ec3df5ed78e`, tree `ced6bc6579af0795b9693141eebd90e814258527`.

## Evidence

- User: arrived in Lakeshire, no quest givers on compass despite visible
  available-quest NPC. Forever build 71139, P0516 0.0.381-dev, incident
  #26931 session 226 map 1433. Native available-quest source scanned 0;
  QuestieDB state `provider-unavailable-or-incompatible`, zoneNPCs 0,
  questNPCs 0, spawns 0, eligibilityChecks 0, availableQuestPoiShown 0.
- Same failure in #26723 and #27116 (session 228). Latest uploaded
  diagnostics includes historical `questiedbprobe` contract-compatible,
  registered=yes loaded=yes tocFlavor=Forever tocMode=baked tocVersion=1.0.6;
  this is NOT a current provider-load measurement. No exact cause of missing
  global or contract failure established by old aggregate guard.
- GitHub release API upstream QuestieDB v1.1.7, published 2026-11-28;
  Forever asset digest `516ae36419d5ac7c9876b8775233babd11a7039e984b711d3afacaddad04e171`.
  Source `src/config.lua` contractVersion=5 minSupportedContract=1; do not
  weaken existing contract 1/4 guards. Runtime compatibility not proven.
- User wants normal addon synchronization; no custom downloader, launcher,
  mandatory reload, forced enable, install mutation or network from Lua.

## Source candidate

- At startup record registration, enabled state, loaded versus loading,
  loadability/reason, TOC version/flavor/mode, library and NPC/quest readers,
  exact contract result/range and refusal reason; keep last sampled health in
  incident snapshot and existing developer-panel probe. Retain ordinary false
  in legacy manual load-state helper. No protected UI reads.
- Only on first module enable (PLAYER_LOGIN lifecycle), one native load
  attempt when positively registered/enabled/loadable and ordinary not
  loaded/loading, out of combat. Handle synchronous ADDON_LOADED without
  duplicate index; late exact QuestieDB ADDON_LOADED re-enters existing map
  source; other addon events ignored. Unknown metadata/secret values fail safe.
- Warning on world entry/relevant transitions, deduplicated by problem;
  clear warning state on recovery. Unavailable index clears stale counts.
  No change to eligibility, marker styling/radius, native offers or calendar.
- Warning is chat text, not a new world HUD; Quiet Mode can hide passive chat.
  Existing manual probe and bug export retain health independently.

## Tests and limitations

Focused actual-source fixture covers startup load, missing registration,
explicit disabled/loadability/combat gates, in-flight and already-loaded
missing library, contract refusal/error/secret, native load refusal, one-shot
and late event recovery, no duplicate indexing, warning deduplication and
real source NPC scan. Full historical audit and exact payload receipt required
before release. No WoW runtime result inferred. Updater-managed installation
is external; verify current enabled Forever package and probe after restart.

Related evidence: #26723 native Bonus XP renderer in intended location,
P0515 recovery counter 0; visual style remains Blizzard by P0391 policy,
not a P0515 positioning PASS. L-041 styling OPEN; L-061 missing trainer
stats OPEN; P0510/11 natural tests pending; P0516 visual gate pending.
