# Logres production media

Runtime-facing visual assets live under `Logres/Media/`.

`Theme.lua` is the single runtime path/token registry for approved production
visual primitives. Component modules should consume these paths/tokens instead
of hard-coding media paths independently.

## Action

The first translated family is the approved D-039 action-button primitive.

Files:
- `Action/action_frame.tga` — persistent bronze frame/chrome;
- `Action/action_hover.tga` — restrained hover edge emphasis;
- `Action/action_pressed.tga` — stronger pressed/key-activation treatment;
- `Action/action_checked.tga` — persistent checked/toggled accent;
- `Action/action_flash.tga` — brief independent activation flash.

The native WoW action icon remains dominant. Cooldown, range, insufficient
resource, unusable state, count, and hotkey semantics continue to come from the
existing proven action runtime.

Canonical art reference:
`docs/design/approved/03_action_button_primitive.png`.

These 64x64 RGBA TGA files are production derivatives, not replacements for the
approved reference sheet.


## Percentage bar

P0120 translates the approved D-039 resource/percentage-bar primitive into a
reusable normal/compact runtime surface.

Files:
- `Bar/percentage_fill.tga` — neutral textured fill recolored by the native
  StatusBar consumer;
- `Bar/percentage_diamond.tga` — restrained bronze/dark diamond endcap shared by
  normal and compact bars.

`Theme.lua` owns normal/compact geometry, track/border/text tokens, resource
color families, target/ally health colors, and the media paths.

The runtime bar retains visible percentage text. Player health remains excluded:
it continues to use the D-036 health-tunnel/peripheral-pressure path.

Canonical art reference:
`docs/design/approved/02_resource_bar_primitive.png`.


## Cast-state cue

P0121 translates approved D-039 cast-state sheet 05 into one shared heraldic
frame and semantic glyph textures:
- `Cast/cast_frame.tga`;
- `Cast/player_cast.tga`;
- `Cast/player_channel.tga`;
- `Cast/target_cast.tga`;
- `Cast/target_channel.tga`;
- `Cast/interrupted.tga`.

The cue remains symbolic only: shape is primary, color secondary, and no cast
progress/timing/spell text/icon metadata is added. Production lifecycle still
comes from the existing unit-filtered spellcast event path.

Canonical art reference:
`docs/design/approved/05_cast_state_cue_primitive.png`.


## Context message

P0122 translates approved D-039 Context sheet 09 into one shared transient
presentation family for XP and objective-progress pulses.

Files:
- `Context/context_line.tga` — restrained line treatment;
- `Context/context_diamond.tga` — central authored diamond;
- `Context/context_glow.tga` — subtle additive completion emphasis.

`Quest/ContextVisual.lua` owns construction/style only; XP and objective modules
retain their existing data/event producers. A warmer completion palette is used
only from the existing objective `finished` transition.

Canonical art reference:
`docs/design/approved/09_context_message_component.png`.

## Compass

P0123 translates the proven heading/manual-waypoint subset of approved D-039
Compass sheet 12 into production media:

- `Compass/compass_baseline.tga` — weathered brass tape baseline with restrained
  edge recession;
- `Compass/compass_center.tga` — fixed brighter-brass center
  gnomon/spear-notch;
- `Compass/compass_tick_cardinal.tga` — stronger cardinal tick;
- `Compass/compass_tick_intercardinal.tga` — quieter intercardinal tick;
- `Compass/compass_manual_waypoint.tga` — muted steel-blue open destination
  diamond with exact-bearing stem.

`Theme.lua` owns the geometry and runtime paths. The Compass runtime continues to
own only its proven heading and manual user-waypoint sources. P0123 does not add
quest/POI/tracking sources, fabricate waypoint identity, derive pseudo-distance
from map-coordinate deltas, or change the stock-minimap boundary.

Canonical art reference:
`docs/design/approved/12_compass_glyph_and_state_sheet.png`.

## Player-health tunnel

P0124 translates the frozen D-036 / approved sheet-11 health-tunnel direction
into five full-screen alpha-mask layers:

- `Health/health_outer.tga` — soft outer charcoal pressure;
- `Health/health_injury.tga` — cold-burgundy injury pressure;
- `Health/health_critical.tga` — narrower critical aperture;
- `Health/health_near_death.tga` — severe near-death tunnel;
- `Health/health_death.tga` — death-only clear-field collapse.

`Theme.lua` owns the asset paths and tint families. The masks are production
derivatives; the approved reference remains
`docs/design/approved/11_health_tunnel_continuous_progression.png`.

Live health still uses native secret-safe
`UnitHealthPercent -> CurveObject -> Texture:SetAlpha` transport. The assets do
not authorize Lua inspection or threshold branching on live health.

## Active Quest

P0126 translates approved D-039 sheet 10 into an optional one-focus upper-right
quest presentation.

Files:
- `Quest/active_quest_panel.tga` — dark aged-parchment / bronze authored panel;
- `Quest/active_quest_divider.tga` — restrained heraldic divider;
- `Quest/active_quest_glyph.tga` — compact Logres quest-focus glyph.

`Theme.lua` owns the asset paths, geometry, and color tokens. Objective percentage
rows reuse the existing shared percentage-bar assets/tokens.

Canonical art reference:
`docs/design/approved/10_active_quest_component.png`.

Exact objective wording and mechanical counts are inspection-only. The assets do
not authorize quest-control ownership, Objective Tracker suppression, or quest
navigation.

## NPC quest narrative

P0130 translates approved D-039 sheet 07 into the production `QUEST_DETAIL`
reader while keeping Blizzard quest controls fully available.

Files:
- `Quest/quest_narrative_panel.tga` — broad aged-parchment / bronze reading field;
- `Quest/quest_narrative_divider.tga` — restrained authored narrative divider;
- `Quest/quest_page_chevron.tga` — presentation-only page navigation glyph.

`Theme.lua` owns geometry, typography, colors, and media paths.

The production reader preserves source quest prose, splits long body text into
discrete word-boundary pages, wraps objective text in its own bounded region, and
shows page controls only when multiple pages exist.

Canonical art reference:
`docs/design/approved/07_npc_quest_narrative_block.png`.

These assets do not authorize Accept/Decline/Continue/reward/gossip mutation or
Blizzard quest/gossip suppression.

## NPC quest offer controls

P0132 translates the approved D-039 sheet-08 quest-offer interaction controls into
the production offer presentation while Blizzard's own controls remain visible as
fallback.

Production derivative:
- `Quest/quest_offer_action_rule.tga` — restrained thin authored underline/glint
  beneath the text-first offer action labels.

The offer controls intentionally remain simple:
- Decline is quiet parchment text;
- Accept carries the stronger gold emphasis;
- hover/pressed state changes tint only;
- long offers expose Accept / Decline only on the final narrative page;
- deterministic preview is non-mutating;
- blocked/unsupported state points the player back to the standard quest controls.

`Theme.lua` owns control geometry, typography, colors, and the media path.

Canonical art reference:
`docs/design/approved/08_npc_quest_interaction_states.png`.

P0132 does not suppress Blizzard controls and does not authorize Continue,
Complete, reward selection/claim, or gossip selection.

## Player helpful aura/status

P0137 translates the runtime-proven player `HELPFUL|PLAYER` subset into the
approved D-039 sheet-04 passive aura primitive.

Production derivatives:
- `Aura/aura_frame_passive.tga` — restrained bronze/dark minimal icon frame;
- `Aura/aura_count_plate.tga` — compact lower-right stack-count backing.

The native WoW spell icon remains unchanged and dominant.

Production behavior:
- at most four player-origin helpful icons;
- stack count only when the ordinary application count is greater than one;
- no duration countdown in this checkpoint;
- no timer sweep;
- no hover/click behavior;
- event-driven updates only.

`Theme.lua` owns geometry, colors, and media paths.

Canonical art reference:
`docs/design/approved/04_status_aura_icon_primitive.png`.

Blizzard player aura presentation remains visible and complete. P0137 does not
claim player harmful/urgent, target, private, or group aura ownership and does
not authorize stock suppression.

## P0214 — approved sheet-03 action production refresh

The five shared 64x64 RGBA TGA action textures are a direct visual-family derivative of the approved sheet-03 reference state study, with an intentionally transparent game-icon center. Shared action UI continues to use the same Theme paths, 42px secure buttons, 5px spacing, and fixed approved v4 bar anchors. Production asset hashes are checked by `tools/check_action_visual_contract.py` and `tools/check_h3_approved_action_derivative_contract.py`. The canonical approved reference PNG is unchanged. This is not a claim that gameplay feedback or visual rendering has been accepted yet.

## P0215 visual fidelity refinements — shared resource and one-focus quest

P0215 replaces only the shared sheet-02 resource-status fill and diamond texture and sheet-10 Active Quest parchment, divider and focus glyph with derived small uncompressed BGRA TGA media at their original dimensions. The source references under `docs/design/approved/` are unchanged. Bar fill remains neutral because existing native `StatusBar:SetStatusBarColor` owns mana/rage/energy/focus/target/ally palette; no duplicate label pixels are baked into textures. The Active Quest parchment likewise contains no printed quest titles, objective names or progress values. Runtime `Theme.lua` paths, shared resource/compact bar geometry, percent-value transport, text placement and quest source/control policy remain unchanged. Live fit remains visually unverified until tested in WoW.

## P0216 focused production geometry / quest completion states

No new image files. The approved D-039 sheet-03 action textures remain on each secure button, while the shared cluster-wide opaque BACKGROUND rectangle is removed. Each individual button retains its original dark inner ground. The existing sheet-02 production TGA fill/diamond is used for a player-resource-only Theme `resource` style (210px track, 12px diamond, 38px text, total 268px), leaving normal and compact bars unchanged for enemy, ally/pet, and objective presentation. Sheet-10 Active Quest keeps the approved parchment/divider/glyph assets; its already source-proven ready/complete state now presents a distinct rule and heraldic seal without new source queries or mechanical count labels.

## P0217 dock / native fallback and sparse unit-label translation

Two additive RGBA TGA assets in `Dock/`: `dock_tab.tga` (96x34) and `dock_fallback.tga` (128x34). Their weathered bronze corner and rail pixels derive via nine-slice from the **already-approved** `Action/action_frame.tga` (sheet 03/D-040), over a restrained dark translucent fill. Theme owns both texture paths and fallback colors. Native-access six tabs use the small skin; PET STOCK/BUFFS/TARGET manually operated native fallback buttons use the wider skin while retaining exact clickable 110x23 geometry, labels and normal Blizzard restoration. Shared action-button art, active quest, resource bars and all protected surfaces are untouched. Theme `hudTypography` owns hairline tint for target name and compact ally/pet identity rows; percentage source and text remain native-safe.

## P0218 compact status/aura state presentation

`StatusAuras` continues to use Blizzard-native aura icons, its approved passive frame, and the source/tooltip gates already in place. For ordinary addon-owned visible auras, P0218 reuses the existing `Aura/aura_count_plate.tga` behind valid stack-count text and a narrow Theme-colored urgent-only top rule. The primary visual authority is sheet 04: actual icon dominant, restrained urgency, lower-right stacks without invented duration/sweep. `NativeDebuffs.lua` stays Blizzard-native secure and unchanged; `PlayerHelpfulAuras.lua` retains its accepted original treatment. This is not a claim of populated harmful live-state proof.

## P0219 compass approved secondary role assets

The three new TGA files in `Compass/` are direct small-scale redraws of approved sheet-12 roles: quest pennon (10x18 px runtime art), neutral bronze/bone local POI seal (9x9), and muted-amber tracking facet (4x5). `Theme.compass` defines asset paths and role sizes; production `Compass.lua` creates noninteractable textures that are **hidden except during explicit developer-panel art preview**. They are not sourced from or claiming real quest/POI/tracking detections. Heading/manual waypoint artwork, bearing source, stock minimap and v4 anchors are unchanged.

## P0546 — Original minimap quest region

`Compass/minimap_quest_region.tga` is an original procedural 128x128 straight-alpha BGRA 3-sigma Gaussian footprint, not Questie artwork. Reproducible with `python3 tools/generate_minimap_quest_region.py`; SHA-256 `5afef6a10cc6df7b67becb2b6feba1656bbd4f7616a1ae6cc2d4a5c281e54b86`. Theme supplies the tint (P0546 dark ink; P0547 gold), geography supplies scale/UV crop and opacity. See docs/memory/evidence/P0546_MINIMAP_GEOGRAPHIC_REGIONS.md.

P0548: `Compass/minimap_quest_field.tga` is an original 1024x1024 BGRA atlas for the merged geographic field, generated by `python3 tools/generate_minimap_quest_field.py`. SHA-256 `9c8d44349986e41ac356c3af817cc3be368b4188ee1ce875be01a8e9b4dc9ff2`. It encodes the approved gold/bronze palette at four shared corner indices with one-texel gutters and replaces the live per-pin tint path; the original radial asset stays unchanged for provenance. See docs/memory/evidence/P0548_MINIMAP_MERGED_FIELD.md.

## P0577 chart service symbols

`Compass/chart_service_markers.tga` is the transparent 512x512 atlas derived from the user-approved engraved-ink SVG family. Exact sources: `docs/design/navigation/P0577_SERVICE_MARKER_SOURCE.json`; regenerate with `tools/render_p0577_service_markers.py` (authoring-only CairoSVG/Pillow). Theme owns UVs; existing detail pool uses a 20x16 footprint, text fallback and unchanged placement.

## P0578 R1 expanded chart service symbols

P0578 expands that same family to 19 roles (V, T, H, Tb, Pe, Ba, Rf, Tm added); the 1024x512 atlas preserves all eleven original 100x80 RGBA cells byte-for-byte. Current generator: `tools/render_p0578_service_markers.py`; source: `docs/design/navigation/P0578_SERVICE_MARKER_SOURCE.json`. P0577 generator is historical only. New artwork follows the approved palette; the individual additional silhouettes remain subject to user visual review. Existing 20x16 footprint, fallback, placement and navigation semantics unchanged.

P0581 adds `Compass/chart_player_arrow.tga`, original 64x64 transparent engraved arrow, authored in `docs/design/navigation/P0581_PLAYER_ARROW.svg` and rendered by `tools/render_p0581_player_arrow.py` (authoring only). North-up art rotates around its center within the existing 24-unit reservation. No imported artwork; previous diamond/heading remains fallback. The 19-category service atlas is unchanged.
