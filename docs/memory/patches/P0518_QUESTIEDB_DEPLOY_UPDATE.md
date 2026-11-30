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

External tooling only; runtime version unchanged. See release receipt for exact static audit.
