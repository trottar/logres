# P0574 — Shared chart tracking controls

Baseline P0573 2526217be0374007ef8139c33fbdd4ea8a81d04d. Latest Forever export matches P0573 0.0.430-dev, session337 #40517; provenance only, no new functional PASS.

Chart menu exposes Auctioneer, Banker, Battlemaster, Innkeeper, generic Trainers, Repair, Stable Master and Flight Master through existing ambient category keys. Chart and compass intentionally share preference state. No bulk control requested. Existing chart query uses bounded historical service location hints. REPAIR covers flagged armorers and other repair NPCs without inferring service from titles. Existing prefs, projection and native lease remain in place.

Installed QuestieDB ObjectDB exposes names, coordinates and faction but no mailbox classification. A verified mailbox source remains needed. NpcDB exposes generic npcFlags and optional subName; generic training remains until class/profession classifications have proof. Low-Level Quests remains stock; no eligibility widening. Other native tracking and unsupported categories use Stock blips. No native settings writes. Client validation pending including menu geometry, zoom/input, close/reopen, combat and restore.
