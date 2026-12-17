---
memory_schema: 1
as_of: 2026-09-30
project: logres
---

# Agent Operating Rules

## Authority

The repository is the durable source of Project Logres continuity.

Do not rely on assistant memory, chat history, or an earlier summary when the repository contains a more specific canonical record. Before restating a decision, API boundary, rejected approach, or architectural invariant, open the record that defines it.

Raw evidence and current source outrank later summaries when they disagree.

"Memory" in this project means `docs/memory/`. It does not mean assistant/product memory.

## Startup

For substantial work:

1. read `docs/memory/CURRENT.md`;
2. read only CURRENT-linked records relevant to the active task;
3. consult `docs/memory/MEMORY.md` selectively for durable rules/facts;
4. consult decisions, investigations, evidence, architecture, dated history, and handoffs only as needed;
5. inspect exact current source before modifying it.

Do not eagerly load the entire memory hierarchy.

## Development environment

Canonical development environment:
- Windows 11 host;
- WSL for source development, Git, scripting, and tooling;
- repository working tree in the WSL Linux filesystem, normally `~/Projects/logres`;
- WoW itself runs on Windows;
- deployment into the Windows WoW AddOns directory will be handled by an explicit script/configuration later.

Do not hard-code a user-specific Windows or WSL path in tracked source. Machine-specific deployment paths belong in ignored local configuration.

Project text files use LF line endings in the WSL working tree.

## Git control boundary

The user owns all commits and pushes.

Agents/assistants may:
- inspect repository state;
- design patches;
- generate files or archives;
- propose commit messages;
- analyze pushed GitHub state.

Agents/assistants must not:
- push;
- assume a commit or push happened;
- silently mutate the remote repository.

A checkpoint is not considered durable until the user has committed/pushed it and the resulting repository state has been verified.

## Development method

Prefer:

**one narrow question -> one targeted investigation/probe -> evidence -> explicit result -> one coherent patch**

Before modification:
1. inspect exact current state;
2. state the intended invariant or hypothesis;
3. make the smallest coherent change;
4. validate the relevant behavior;
5. update durable memory in the same work.

Avoid unrelated cleanup.

## Mandatory keyboard/controller parity gate

For every changed live interaction or gameplay presentation, read `docs/memory/investigations/CONTROLLER_PARITY.md` and inspect its keyboard AND controller analog before implementation. Record distinct action/input owner, source/mode eligibility, visible selection/actions, Back/native restoration, combat/device transition, and relevant negative tests. A keyboard PASS does not establish controller PASS (or vice versa). Native controller initialization may intentionally hide mouse controls; use exact source-qualified ordinary readiness, not an unguarded visibility bypass. Reuse the shared controller focus owner for qualified custom views rather than competing bindings. Retain usable native fallback for unsupported sources. Update the matrix and stable issue ID in the same checkpoint; full hardware/visual parity requires natural client evidence, otherwise explicitly mark UNVERIFIED. Passive shared surfaces and intentional native fallback are distinct from missing controller adapters.

## Mandatory issue-first triage

`docs/memory/investigations/ISSUE_LEDGER.md` is the **mandatory first lookup** before analyzing, changing, deferring, or resolving any reported bug. Look up its stable L-ID; create a new ID before work if none matches. Record user-observed symptom, date/build, reproducibility, affected owner, source and live evidence, attempted fixes (including failures), fallback, and the exact resolution or OPEN reason.

A patch, commit, successful static check, or absence of a repeated failure is never sufficient evidence to close a gameplay issue. Close only after recording scoped runtime PASS, fix and verified pushed commit, regression gate and untested variants. Reopen the same L-ID on recurrence and retain prior negative and positive outcomes. The historical `ISSUE_REGISTER.md` and individual evidence records remain the full audit trail. Update the ledger in the same checkpoint as every meaningful bug fix.

## Negative-result discipline

Failures are project knowledge.

Every meaningful experiment, probe, implementation attempt, design trial, or patch must record applicable negative results, including:
- failed approaches;
- rejected designs;
- unsupported APIs;
- regressions;
- partial successes;
- wrong assumptions;
- rollback causes;
- tests that failed;
- approaches abandoned for complexity, performance, restrictions, or aesthetics.

A negative result should state:
1. what was attempted;
2. why it was attempted;
3. what actually happened;
4. what evidence established the result;
5. whether the path is CLOSED, DEFERRED, or may be retried under stated conditions;
6. what future work should learn from it.

Do not delete or rewrite history merely because a later approach succeeds. Mark superseded records and point to the newer authority.

Absence of a failure section must not be used to imply success. When a validation run is clean, say explicitly that no failures were observed within its tested scope.

## Evidence and claims

Distinguish:
- **design intent** — what Logres is supposed to do;
- **API/source finding** — what documentation/source code says;
- **runtime evidence** — what WoW Forever actually did in a test;
- **decision** — what the project chooses;
- **inference** — a conclusion not directly measured.

A compile/load check is not runtime validation of behavior.

For API questions, prefer current primary documentation/source and record uncertainty. WoW Forever behavior that materially affects architecture should eventually be confirmed in-client where practical.

## Stable design boundaries

Do not casually violate settled design decisions for conventional UI convenience.

In particular:
- information suppression can be intentional;
- hidden enemy level/classification is not automatically a missing feature;
- no conventional player health bar is an identity-level design decision;
- action geometry is cluster-based, not a traditional long row;
- the compass belongs to immersion/world context and may disappear in instances;
- PvP is a state modifier that increases useful presentation without discarding the design language.

Open the relevant decision before changing one of these.

## Memory synchronization

A meaningful code patch is incomplete until relevant durable memory is synchronized.

Depending on scope, update:
- `CURRENT.md`;
- `MEMORY.md` for durable facts;
- a decision record;
- an investigation/evidence record;
- `LEARNINGS.md` for reusable lessons;
- `roadmap/STATUS.md`;
- the dated memory file;
- the patch record.

Do not duplicate full evidence into active memory. Point to canonical detail.

## Handoffs

`CURRENT.md` is authoritative.

`handoffs/CURRENT_HANDOFF.md` is a compact transfer note only and must never become a second append-only CURRENT file.

## Mandatory assistant-side pre-handoff audit

Before **every code ZIP handoff**, the assistant must complete and record the
historical-contract and exact-candidate audit in
`docs/memory/PRE_HANDOFF_AUDIT.md`. This is a **hard gate before delivery**;
the user's applier PREWRITE checks are defense in depth, not the assistant's
first test. Inspect all relevant historical `tools/check_*.py` invariants
and API/owner/protected rules **before implementing**. Reject a candidate
whose new checker conflicts with an older contract rather than bypassing or
silently weakening the old contract. Construct the full exact post-transform
candidate locally, run **every** static checker and required syntax/diff tests
against it, verify the final ZIP/applier/rollback and SHA, and disclose
which tests actually ran. If the full candidate cannot be audited, **do not
handoff a code ZIP**. A docs-only checkpoint may be delivered with scoped
documentation validation and explicit limitations; never claim unrun tests
passed. Preserve PREWRITE failures as negative evidence. Static PASS is not
WoW runtime PASS.

## Patch handoff shell safety

The user's interactive development shell is zsh and has historically enabled
filename autocorrection.

Every patch apply/stage handoff must begin with:

`unsetopt CORRECT CORRECT_ALL 2>/dev/null`

This prevents a missing new patch artifact such as `P0112_MANIFEST.txt` from
being silently redirected toward an older artifact such as
`P0111_MANIFEST.txt`.

Never reference a patch manifest in staging/commit commands until:
1. the applier has printed its explicit PASS result; and
2. `test -f P00XX_MANIFEST.txt` succeeds.

After any applier failure:
- stop;
- inspect porcelain status and patch-owned file hashes;
- do not stage, reset, restore, or reapply until the partial state is classified.

Patch appliers that verify a clean/known baseline should be transactional over
their patch-owned files whenever practical: preserve pre-write contents and
restore/remove patch-owned files if a post-write checker fails.

Do not rely on `git diff --name-only` alone when it conflicts with `git status`;
use porcelain status plus direct `git hash-object` checks for the relevant paths.
When parsing `git status --porcelain`, preserve its leading whitespace exactly;
never call `.strip()` on the machine-readable output before reading status
columns.

Generated patch appliers must validate text anchors against the authoritative
baseline before handoff. If a fragment occurs more than once, do not use a
global unique-anchor replacement for it: scope the replacement to the owning
function/block or use an explicitly validated occurrence. Keep transform
construction pre-write so an anchor failure cannot leave tracked partial state.

When a patch adds or changes a static checker that validates generated source,
validate the checker against the exact prepared post-transform candidate before
any tracked write. Use a shadow tree when necessary. Do not validate the checker
and generator only in isolation; a checker/source self-mismatch is an artifact
validation failure that must be caught before handoff.

When an applier will run `git diff --check` after writes, also run an equivalent
pre-write hygiene check against the exact prepared candidate. A practical pattern
is `git diff --no-index --check <baseline-shadow> <candidate-shadow>` without any
commit or ref creation; return code 1 means ordinary differences, while whitespace
or conflict-marker errors must fail before tracked writes. Normalize generated
text to one intentional terminal newline unless the baseline contract explicitly
requires otherwise.

## WoW validation panel handoff

Before asking the user to run a WoW diagnostic, inspect currently registered developer-panel actions. If the action exists, supply the exact way to open the panel, phase/tab and button label; slash commands are optional fallbacks, never the only provided path. Explicitly state whether the probe is read-only, whether a visible UI change is expected, the exact fields to examine, and how diagnostics are exported. Avoid repeating a test when nothing relevant changed. Do not confuse a failed check at one guessed addon directory with proof that an addon visible in WoW is missing, and do not confuse a missing Lua global in a stale session with permanent installation state. Record assistant diagnostic/patch failures in durable evidence.

## Commands

Commands given to the user must be:
- copy/paste friendly;
- WSL-aware;
- explicit about the working directory when repository state matters.

Never ask the user to push on the assistant's behalf; the user performs commits/pushes by design.

## Static checker runtime-version policy

Before any candidate runtime version bump, validate the exact prepared candidate with `tools/check_checker_version_policy.py`. Durable `tools/check_*.py` feature contracts may require that Bootstrap and TOC versions are readable and equal, but must not hard-code an exact historical `0.0.xx-dev` runtime. Exact runtime versions belong in patch/evidence records, not permanent feature contracts.

Runtime-bump patch appliers must run the complete `tools/check_*.py` static checker suite against the exact prepared candidate before tracked writes. Do not hand-pick only the newest/relevant checkers when a synchronized version bump can invalidate older contracts.
