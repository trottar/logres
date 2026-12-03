# P0557 MiniQuestFilter v1.0.1 source investigation

Original CurseForge release file 9820775, downloaded through the browser's manual download link. SHA-256: `64822cdc4fd4fdec4b6980b498dd2cf676e9c28da524eddc12777218e2e57581`. TOC lines 1 and 5 declare interface 16001 and version 1.0.1. Reviewed archive Lua as text. No installation or execution. Logres GitHub main and local checkout match P0556 `4eaa5352720a885e39504316448ec4d7c9bb948f`, source 0.0.415-dev. P0551–P0553 establish failed tracking suppression attempts and stock isolation for the turn-in question mark. That observation does not identify the separate available-giver exclamation mark. P0556 defers display refinement and keeps native presentation.

## Source paths

All paths relative to the archive's MiniQuestFilter directory.

| Mechanism | Exact source | Consequence |
| --- | --- | --- |
| Native tracking | Core.lua:68–110, Engine/PinFilter.lua:23–30,57–80,87–121, Locales/Locales.lua:1390–1418 | Enumerates tracking types and uses localization patterns against names. Calls C_Minimap.SetTracking or legacy SetTracking for quest categories on master toggle, and separately for trivial quests. No filter-ID capability check, per-pin selector, or setter readback. When master is switched off by user action it can enable matching general quest tracking that was previously off. |
| Native areas and arrow | Engine/PinFilter.lua:123–148, Core.lua:113–133 | Writes minimapShowQuestBlobs and the three quest blob alphas. Master suppression also hides blobs. Separate option calls SetStaticPOIArrowTexture if present, with an empty or hard-coded default texture. These paths cannot prove individual exclamation-mark suppression. |
| World map | Engine/PinFilter.lua:150–153,388–398,416–420 | Writes questPOI=1 on apply and in WorldMapFrame OnShow HookScript. This forces a global setting instead of preserving the user's prior world-map state. |
| Lua pin discovery | Engine/PinFilter.lua:159–239,269–316 | Scans direct children of Minimap and MinimapCluster. Reads questID/questId/GetQuestID, generic data.Id and title/name fields, then looks for broad texture/atlas substrings when no ID or title was found. Some core/addon frame names are excluded. There is no owner-verified available-giver classifier or path to an internal engine blip. |
| Lua pin rules | Data/FilterRules.lua:51–97, Data/QuestDatabase.lua and Data/Presets.lua | Allowlist, master hide, ignore list, curated categories and localized cloth title matching. No accepted-state or ready-to-turn-in exclusion. A generic titled child can reach the master-hide branch. |
| Mutation and restoration | Engine/PinFilter.lua:242–267,301–309 | Weak-key alpha cache. Restores a revisited frame when it no longer matches. Original mouse state is never captured. No exact native settings snapshot, pool identity guard, or transactional release. |
| Dispatch | Init.lua:15–20,75–133, Engine/PinFilter.lua:377–398 | Login applies settings. World, zone, tracking, quest-log and supertracking events schedule a coalesced scan through C_Timer.After. This is event-driven rather than a perpetual timer. QuestFrame gets a convenience button on quest-dialog events. The world-map OnShow hook is the presentation hook. |

Representative excerpts:

```lua
-- Engine/PinFilter.lua:100–104
if MatchesNameList(name, ns.TRACKING_QUEST_NAMES) then
    if cdb.hideAllMinimapQuests and active then
        ns.SetTrackingSafe(i, false)
```

```lua
-- Engine/PinFilter.lua:124–125
local hideBlobs = cdb.hideMinimapBlobs or cdb.hideAllMinimapQuests
ns.SetCVarSafe("minimapShowQuestBlobs", hideBlobs and "0" or "1")
```

```lua
-- Engine/PinFilter.lua:249–252
pcall(frame.SetAlpha, frame, 0)
if not (InCombatLockdown and InCombatLockdown()) then
    if type(frame.EnableMouse) == "function" then
        pcall(frame.EnableMouse, frame, false)
```

Core and Init hold compatibility wrappers and dispatch. Data modules and locales supply policies and pattern lists. ConfigFrame, MinimapAndBadge and StatusHUD invoke the same ApplyAll path through UI controls. Themes supplies cosmetics. No second native suppression engine was found in those modules.

## Exact-build comparison and safety

Forever 71139 UI source mirror at [Gethe/wow-ui-source d9c22e32](https://github.com/Gethe/wow-ui-source/tree/d9c22e32cb240afb82bb2ecefbb78ef935333f59/Interface/AddOns). Blizzard_APIDocumentationGenerated/MinimapDocumentation.lua:234 documents SetTracking. Blizzard_Minimap/Camelot/MinimapConstants.lua:3–5 classifies QuestPOIs as always-on. The addon's localized lookup adds no new tracking capability over P0551/P0552. Blizzard_APIDocumentationGenerated/MinimapFrameAPIDocumentation.lua:151,171,191 documents the three blob alpha setters, and :311 documents UpdateBlips. The file supplies no individual giver-blip visibility setter and does not document SetStaticPOIArrowTexture in this build. Feature testing that method in the imported addon's code is not evidence it is available or effective on Forever.

The generic child scanner could affect a Lua-owned marker if its fields match. The archive gives no evidence that the native exclamation mark has such a frame, or that accepted destinations and unrelated controls will survive the broad matcher. Master hide explicitly removes native objective areas, and forcing questPOI on defeats exact world-map preference restoration.

Core.lua:11–27 checks issecretvalue and a general aura secrecy predicate. Neither proves pin metadata safe. PinFilter.lua:178–198 inspects private fields and can branch on values before safe normalization. The scanner has no per-owner protected/forbidden gate. Alpha writes can run in combat while mouse disabling is skipped, potentially creating invisible hit regions. pcall catches an exception but does not prove the write took effect or prevent taint. Restoration enables mouse unconditionally outside combat, drops its saved record even on setter failure, and does not prove the frame still represents the same pin. The HUD count increments by filter decision, not verified disappearance. CVar, tracking, arrow and blob writes lack an exact prior-state lease.

## P0557 recommendation

Do not port or depend on MiniQuestFilter. Its source provides no verified path to selectively hide the native available-giver exclamation mark while preserving accepted destinations, objective areas, unrelated icons, world-map settings and stock restoration. Keep the geographic density regions and native fallback. Leave density contrast deferred.

The only new lead is the distinction between an actual Lua-owned available-giver pin and a client-rendered blip. Continue only if exact-build source identifies a specific supported owner and an ordinary available-only identity, or a documented dedicated API becomes available. Then validate the single owner and its lifecycle out of combat before considering a reversible lease that saves input and presentation, restores exact state before release and fails open. Generic frame traversal, texture-name guesses, global CVar writes and repeated QuestPOIs toggles are unsuitable. No runtime MiniQuestFilter effectiveness is claimed.

## P0556 runtime intake and P0557 documentation checkpoint

Verified remote main `4eaa5352720a885e39504316448ec4d7c9bb948f`; supplied clean tracked author kit reconstructs tree `3a07a3c8eaf3a9c1c1f45c106e210fa2abaa688d`. Outer and nested handoff manifests verified. Original audit SHA-256 before this appendix: `11aa0d25ba0bd16085485431ed9dabe2dc4a9a18bed8b7e4f3fe6ea42d03cca1`. Original addon archive hash matches the report. No third-party code incorporated or executed. P0557 was read-only before this docs checkpoint.

Forever 1.60.1 build71139, session307, source/deployed/captured 0.0.415-dev match; export 2026-12-02 22:53:48 ET. Diagnostics SHA-256 `21240d14bef4e8a880d190a65564463252cdacae87d74fa7dffeb9256cf6a381` matches archive copy; report ZIP SHA-256 `cf9635d29202360fc21fa2a9e746271e05d4f8d3e264d813fc660c87b7d21edf`. Screenshot association inferred from mtime, not exact client identity. Latest five snapshots:

| Incident | Screenshot suffix | Regions | Tiles | Checks | Coverage | Peak |
|---|---|---:|---:|---:|---|---:|
| 36776 | 225311 | 4 | 1688 | 249 | complete | 1.499783 |
| 36778 | 225323 | 4 | 1689 | 256 | qualified-budget-subset | 1.499783 |
| 36780 | 225326 | 4 | 1888 | 215 | complete | 1.413321 |
| 36782 | 225327 | 4 | 1672 | 256 | qualified-budget-subset | 1.499783 |
| 36784 | 225331 | 6 | 918 | 256 | qualified-budget-subset | 1.492598 |

All five have local-history-complete, local incomplete0, provider rows7/native offers0, query/field/density failures0, acceptedRows0/markers0/offsetMarkers0. Terminal subset presentation scoped PASS (three capped cases); no completeness claim. User: “Last one was hard to see markers”; #36784 normal terrain makes gold density hard to distinguish, earlier black terrain recurrence L-072 remains unresolved. Contrast FAIL/PARTIAL; user explicitly deferred refinement. User then requested removal of native quest giver marks. No accepted-marker or P0554 placement proof, no new stock isolation. #35933 was a native turn-in question mark, not a verified available-giver owner. The MiniQuestFilter audit above is source-only, not runtime evidence of its effectiveness or a new stock test.

Decision: preserve current chart, native markers and all objective areas, accepted destinations, unrelated POIs, preferences and exact restoration. No blanket CVar, texture/atlas guessing, generic frame scan, polling or repeat QuestPOIs test. Suppression BLOCKED pending new exact-build dedicated API or confirmed available-only marker owner; even then require lifecycle/input/coverage/restoration proof before code. L-030/L-072/L-074 remain PARTIAL; P0554 UNVERIFIED. Density contrast DEFERRED. No runtime or version change; no WoW redeploy. Continue with next user-selected task, not another speculative minimap probe.
