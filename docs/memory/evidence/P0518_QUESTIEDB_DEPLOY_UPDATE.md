# P0518_QUESTIEDB_DEPLOY_UPDATE

P0517 main `ff244966` verified. User reports QuestieDB unavailable through
CurseForge in their setup; supersedes P0517 ordinary-manager assumption.
Every `tools/deploy_logres.sh` invocation checks the official stable GitHub
Forever asset, validates checksum and flavor/version, stages outside AddOns,
backs up old installation and rolls back a failed swap. Current version skips
ZIP download; failed check stops deploy before Logres replacement. Close WoW
before deployment, restart and verify P0517 provider health. No bundled data,
Lua changes, automatic reload or login-time network. L-030 OPEN / MAJOR;
WSL live download and Forever validation UNVERIFIED. Evidence: `docs/memory/evidence/P0518_QUESTIEDB_DEPLOY_UPDATE.md`.

## Evidence and policy
User explicitly requests updating QuestieDB as part of every Logres update;
P0517's CurseForge recommendation was not usable. Verified P0517 commit
`ff24496695852495dddc3285b50b2b3c4f30d5f7`, tree
`20ba9268e88abe0f292de3c2dbc650c0dc8cac1f`. Official upstream latest API returned
v1.1.7, stable, Forever ZIP 8358058 bytes, sha256
`516ae36419d5ac7c9876b8775233babd11a7039e984b711d3afacaddad04e171`.
The release is resolved dynamically, not pinned. No GitHub mutation or
redistribution. Prior in-game capture #27116 remains FAIL, P0517 client
UNVERIFIED. No change to current-player filters, Compass, or Lua version.

## Tests and limitations
Offline actual Python fixtures exercise fresh install, current version no ZIP,
upgrade and backup, checksum mismatch, missing digest, wrong URL, prerelease,
path traversal, Windows reserved name/case collision, wrong flavor, offline
failure, injected rename failure with rollback, downgrade refusal, and actual
shell deploy ordering. Full historical suite and exact archive readback are
release gates. Live GitHub binary download and WSL/Windows filesystem behavior
are not available in this execution environment; fixtures are not client proof.
Close WoW before deployment; no forced restart, no automatic client process
inspection. Existing installation with matching TOC is not rehashed. Offline
failure blocks deployment rather than silently accepting stale data. No new
runtime test result; L-030 remains OPEN / MAJOR. P0517 health validation remains.
