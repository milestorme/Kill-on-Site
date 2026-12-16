# KillOnSight (KoS) — Retail Midnight

**Version 4.1.7 | Retail Midnight (Interface 120107) — release**

### Author: Milestorme

### Contributor: Minstrel

Kill on Sight is a PvP awareness addon for Retail Midnight. It records hostile players you encounter, highlights players and guilds you choose to track, and provides a nearby list and configurable alerts.

## New in 4.1.7 — Nearby font and scale consistency

- Regular and battleground Nearby share the same font selection, size, style flags, window scale and Unicode fallback.
- Scale changes apply immediately, preserving the separate saved BG window position. Existing detection, settings and bounty functionality are unchanged.

## New in 4.1.6 — Battleground Nearby Lite

- Detects publicly identifiable enemies via nameplates, using full Name-Realm identities, scoreboard class colours and static icons (including late arrivals), KoS/Bounty/Revenge indicators and tracked-player alerts.
- Retains inactive enemies for 30 seconds with dimming, automatically resizes, and saves its position independently per profile. Shares Nearby visibility, realm-suffix display, row limit, lock, font, background transparency and auto-hide settings.
- Throttled mouseover processing, cached row rendering, temporary scoreboard class cache and 16-locale support.
- No battleground kill logging, live portraits, secure targeting or automatic bounty claims. `/kosbg off` disables Nearby Lite for the session.
- Optional kill attribution diagnostic: `/kosbgkill on` before entering, `/kosbgkill` after playing. Off by default; no claims or writes.
- Ported from Forever 4.1.6; live Midnight testing is still required.

## New in 4.1.5 — kill tracking and sync reliability

- Tightened kill and death attribution using the exact player GUID from combat and death evidence.
- Avoids assigning an ambiguous death to a recent mouseover; unconfirmed deaths remain unassigned.
- Prevents duplicate kill credit, expires stale engagement observations, and retries failed guild bounty updates with a bounded queue.
- Existing saved data and bounty communication format are retained.

## New in 4.1.4 — Performance and synchronisation optimisation

- Bounded incoming guild sync processing, batched historical rebuilds and debounced guild roster refreshes to reduce CPU spikes.
- Bulk incoming work pauses during combat and restricted instances; cached replay, duplicate handling, UI updates and Revenge lookups are more efficient.
- Optional performance diagnostics: `/kos perf on` to enable, `/kos perf` to view, `/kos perf reset` to clear and `/kos perf off` to disable. Disabled by default.
- Existing bounty history, SavedVariables, guild communication protocol and features are retained. See `Tools/PERFORMANCE-TEST.md` for validation and known limits.

## New in 4.1.3 — KoS bounty placement and localisation

- Select a player in the KoS list in Options and click **Place Bounty** to open the existing bounty dialog with their full name prefilled.
- Completed the bounty, synchronisation and Revenge localisation key audit across all 16 included locales; removed redundant translation assignments.
- Existing bounty data preservation and guild synchronisation remain unchanged.

## New in 4.1.2 — Critical bounty data preservation hotfix

- Guild roster updates no longer delete, archive or hide stored bounty records.
- Existing validated rewards and withdrawal history are preserved; previous preservation-build archives are recovered on guild scope load.
- Guild membership remains required for new participation and communication. Existing guild protocol and self-claim restrictions are unchanged.
- All guildmates should update promptly. Previously permanently deleted records require a surviving backup or other copy.

## New in 4.1.1 — Bounty and Revenge usability

- Login and manual synchronisation feedback, with observed peer and record summaries and a board activity line.
- Configurable new bounty, reward increase, claim, withdrawal and completion notifications; historical updates are batched and duplicates suppressed.
- Dedicated searchable and sortable personal Revenge view, including completed encounters and bounty placement, even without guild membership.
- Pending Revenge tags in Nearby and Stats, configurable proximity alerts, and corrected Revenge column spacing and header fitting.
- Existing guild records and wire protocol are preserved. At the time of 4.1.1, new strings used English fallback; the missing translations were addressed in 4.1.3.

## Bounty & Revenge — introduced in 4.1.0

- **Guild Bounty Board:** Coordinate shared PvP targets, place one-time or repeatable bounties, use configurable reward tiers and earn virtual points for approved claims.
- **Guild synchronisation:** Recover shared bounty records from online guildmates even if the original contributor is offline. Each contributor controls their own offers.
- **Revenge:** Track verified PvP deaths and celebrate confirmed revenge kills, independently of guild membership or bounty rewards.
- **Integrated awareness:** Purple Bounty indicators, Nearby and Stats placement actions, and configurable notices use KillOnSight's existing detection and alert systems.
- **Performance and safety:** Incremental indexing, coalesced UI updates, combat safeguards and expanded localisation across all 16 included locales.

## Features

- **Player KoS list:** Add, remove, and annotate players. KoS sightings are highlighted in Nearby and can trigger chat, screen-flash, and sound alerts.
- **Guild KoS:** Track hostile guilds and identify their members in Nearby. Guilds can be added from a player's Nearby context menu or through the Guilds tab.
- **Honor list:** Keep a separate list of respected players. Honor entries are tagged in Nearby and Stats and use a green target-portrait marker; Honor status does not trigger a KoS alert.
- **Nearby window:** Lists detected hostile players, shows full Name-Realm identities, class information when known, KoS/Guild/Honor tags, and hidden-state indicators. Entries are ordered by priority and recent activity. Scroll to browse additional players; click a row to target and right-click for player, guild, Honor, and announcement actions.
- **Battleground Nearby Lite:** A separate read-only window for identifiable enemy players in battlegrounds, with cached class icons, tracked-target alerts and shared appearance settings. Normal combat tracking and secure targeting stay disabled in battlegrounds.
- **Nearby customization:** Configure visibility, independent nearby-detection sound, lock state, auto-hide, scale, background transparency, name font and size, and maximum visible rows. The window can be moved when unlocked.
- **Alerts and sound:** Configure KoS/Guild sound, nearby-detection sound, enemy-targeting alerts, screen flash, and alert volume. Choose and preview a dedicated targeting sound. Alert sounds can be muted by setting volume to zero.
- **Stealth/hidden detection:** Detect supported stealth, Vanish, Prowl, and Shadowmeld states, display the state in Nearby, and provide a separate banner and sound alert when enabled.
- **Enemy Statistics:** Record first and last seen time, sightings, class, guild, faction, wins, and losses. Search and sort the list, inspect a selected player's details, reset Stats, and add/remove KoS or Honor entries or add the player's guild to Guild KoS.
- **Notes:** Save notes for KoS players, tracked guilds, and Honor players. Note icons in the relevant lists show the note on hover and open the editor when clicked.
- **Share entries:** Share one selected KoS target, guild, Honor entry, or Stats player at a time. The Share window selects a ready-to-copy message; paste it into chat to send. Non-users see readable text, while KillOnSight users can click the link to review and import the entry. Shares include the name only; notes remain local.
- **Supported chat:** Share links work in guild and officer, party and raid, instance and battleground, whisper (including Battle.net whisper), say, yell, community, and custom channel messages.
- **What's New popup:** On the first login after an addon version changes, show a Blizzard-style note containing the complete latest changelog section. The Midnight-specific version marker is saved after the note appears on world entry, so it will not show again on later logins or `/reload`. Use `/kos whatsnew` to reopen it manually.
- **Peer version checking:** Exchange installed versions with guild and party/raid members, and show a chat notice when a newer version is received.
- **Minimap button:** Left-click to open the main window. Right-click to add your current player target to KoS. Its position and visibility are managed by the minimap button library.
- **Profiles:** Create, copy, rename, reset, and delete settings profiles. Nearby layout and alert options are saved per profile.
- **Saved data and identity:** Uses realm-qualified Name-Realm identities. Legacy records with explicit realm evidence are rekeyed; unresolved short-name records remain separate. Back up SavedVariables before upgrading.
- **Localization:** Includes enUS, deDE, frFR, esES, esMX, itIT, ptBR, ptPT, ruRU, koKR, zhCN, zhTW, jaJP, nlNL, daDK, and plPL.

## Main window tabs

- **Players:** Manage KoS players and their notes.
- **Guilds:** Manage tracked guilds and their notes.
- **Stats:** Review sightings and PvP outcomes; sort, search, inspect details, reset, and manage KoS/Honor/Guild KoS status.
- **Bounty:** Browse shared guild offers, submit and review claims, inspect the leaderboard, and configure Bounty and Revenge. Revenge settings are available without a guild.
- **Options:** Configure alerts, sounds, Nearby appearance, and profiles.
- **Honor:** Manage the separate Honor list and notes.

The legacy Attackers tab is not exposed in this build.

## Spy KoS import

KillOnSight can import KoS entries from Spy if Spy has been enabled at least once.

1. Enable Spy and log in once (or use `/reload`) so Spy's SavedVariables are available.
2. Run `/kos importspy`.
3. Spy can be disabled afterwards if you no longer need it.

Only Spy KoS entries are imported. Existing KillOnSight entries are not duplicated. Imported notes/reasons are retained as notes and do not affect KoS logic. If Spy has no KoS entries, KillOnSight reports that nothing was imported.

## Commands

- `/kos` or `/kos show` — Toggle the main window.
- `/kos help` — Show command help.
- `/kos version` — Show the installed version. KillOnSight checks versions shared by guild and group members.
- `/kos add <name>` — Add a player to KoS. Use the player's Name-Realm name.
- `/kos remove <name>` — Remove a player from KoS.
- `/kos addguild <guild>` — Add a guild to Guild KoS.
- `/kos removeguild <guild>` — Remove a guild from Guild KoS.
- `/kos list` — List current KoS and Guild KoS entries.
- `/kos importspy` — Import Spy KoS entries.
- `/kos statsprune` — Show the Stats retention policy.
- `/kos statsprune on|off` — Enable or disable automatic Stats pruning.
- `/kos statsprune maxdays <N>` — Set the maximum age of retained Stats entries.
- `/kos statsprune maxentries <N>` — Set the maximum number of retained Stats entries.
- `/kos statsprune now` — Prune Stats immediately using the current policy.

- `/kos bounty` — Open the Bounty Board.
- `/kos bounty sync` — Request guild bounty synchronisation.
- `/kos bounty status` — Show Bounty and roster status.
- `/kos bounty test` — Run the isolated guild simulation without changing real data or sending messages.

## Version checking

KillOnSight sends its installed version to guild members on login and to party/raid members on login or when joining a group. If it receives a newer version from another KillOnSight user, it prints an update notice once for that version. This is a peer check: it does not query the web, so it learns about a newer build only after a member running that build announces it. Use `/kos version` to see your installed version.

## Building the What's New popup

The game cannot read `CHANGELOG.md` directly. Before packaging a release, update the top changelog section and the TOC version, then run `python Tools/generate_whats_new.py` from the addon directory. The script checks that both versions match and compiles every heading and bullet from that newest changelog section into `Modules/WhatsNew.lua`, which the game loads for the popup.

## Installation

1. Download the addon from [CurseForge](https://www.curseforge.com/wow/addons/kill-on-sight).
2. Extract the addon into the Retail Midnight client's `Interface/AddOns/` directory.
3. Ensure the addon folder is exactly `Interface/AddOns/KillOnSight/`.
4. Restart WoW or enter `/reload`.

Install this build over the existing KillOnSight folder to keep using its SavedVariables. Do not install a second copy beside it.

## Bounty — Guild PvP coordination

Open **Bounty** in the main window or run `/kos bounty`. The board includes sortable columns, class-coloured names and icons when known, search, closed history, a selected target detail pane, claim approvals and a leaderboard. **Post Bounty** opens a dialog with five reward presets: Annoyance (25), Ganker (50), Corpse Camper (100), Guild Nemesis (250), Most Wanted (500). Custom points including zero are supported. You can also open the dialog from Nearby, Stats or the selected player in the KoS list in Options via **Place Bounty**. Use full Name-Realm names, a shared reason and optional repeatable rewards. Each contributor owns their own offers; private KoS notes are never copied.

The Bounty detail pane shows the creator, reward, reason, status and claims. Claims include optional notes, creation time and claim-time location if available. Only the creator or a current guild rank 0/1 officer may approve claims, and nobody can approve their own claim or claim a bounty they placed. The leaderboard counts approved virtual points, not gold. Edit replaces an active offer with a new one while closing the old offer; existing approved points remain, and pending claims on the old offer cannot earn rewards. Show closed displays the history of explicitly closed and completed offers. Other members cannot close your offers. New officer approvals require current rank 0/1 authority. Previously validated approvals retain their authorization after rank changes.

**Bounty Settings** adjusts the five reward presets, Nearby alerts, tier suggestions, and per-character/per-guild escalation thresholds (default 1, 2, 3, 5, 10 verified deaths). Counts persist after revenge and expire after 30 days without another verified death; older saved counts are retained where available. Optional automatic posting is OFF by default. It posts one-time bounties and raises only offers created by automation, never manually created/edited offers or offers with any claims. Automatic posting occurs only after a new verified death, not on login or settings changes. A new verified death can create another offer after a previous offer closes. Approved bounty completion notifications are enabled by default; optional guild chat announcements are OFF by default and are queued for the next eligible keypress outside combat/instances, expiring after two minutes. Notifications are only for the local hunter's newly received direct approval with uncached supporting records; old, cached, rejected or duplicate awards are not announced.

Bounty uses the existing enemy detector and confirmed `PARTY_KILL` outcome handler. Bounty targets are shown with a purple tag/skull in Nearby and a purple target portrait overlay; personal KoS and Guild KoS take precedence, and Honor suppresses Bounty alerts. Stats also displays a purple [Bounty] tag alongside existing tags for active offers and updates when the bounty state changes. Nearby alerts share existing sound/flash settings. A local revenge notice can follow a confirmed killing blow against a player identified by a readable death recap. Uncertain recaps do not create verified revenge entries. Existing heuristic pet wins never create bounty claims.

Commands: `/kos bounty`, `/kos bounty sync`, `/kos bounty status`, `/kos bounty test`. The self-test runs an isolated guild simulation without modifying real data or sending messages. Sync sends author-owned records and, on catch-up requests, cached records for offline guild members over the hidden guild addon channel. A valid guild roster is required for new participation and synchronization; a temporarily incomplete roster does not hide stored offers. Guild roster changes never delete, archive or hide stored bounty offers. New participation requires a valid current roster. Catch-up can recover offers, withdrawals, claims and decisions from a guildmate when the original author is offline. Recovered records are marked Cached until the original author confirms or corrects them. Cached awards are included in the leaderboard but marked in the detail view. Only current roster members with an explicitly offline status are eligible for relaying; known GUIDs are checked. Recovery needs at least one online guildmate who has the data; it is not a server-backed archive. Relaying trusts guildmates and cannot authenticate an offline author, so a modified client can falsify previously unseen cached records. Changes made while combat/instances block sending are queued until eligible. The peer-to-peer feature cannot independently prove a modified client's claims.

**Revenge Settings:** Open the Bounty tab and click Revenge Settings (available even without a guild). Settings are per character. Verified deaths open an outstanding revenge target; a confirmed killing blow on the same player GUID resolves it once. A subsequent verified death opens a new revenge opportunity. Records expire after 30 days and retain at most 200 targets. Revenge tracking, local notices, the chime (using the existing alert volume), and Stats status are enabled by default. Optional Say, Party and Guild announcements and delayed screenshots are disabled by default. Announcements require the next eligible keyboard input outside combat/instances and expire after two minutes; party/guild membership is rechecked before dispatch. Screenshots are local, coalesced for rapid kills and cancelled on world changes or settings changes. Revenge status is shown in the selected Stats detail and Bounty detail. Disabling revenge tracking clears outstanding revenge without resetting verified-death escalation counts. Killing your own bounty target does not earn points: self-claims remain prohibited.

## Compatibility and validation

- This release is for Retail Midnight. Other WoW editions require their corresponding KillOnSight builds.
- Existing Retail SavedVariables are retained, with a one-time realm identity migration. Bounty uses the separate Retail protocol `KOSBountyR1`; all participating guildmates need this compatible Midnight release. Forever Bounty records and protocols are not interchangeable. No standalone Hitlist import or officer archival of other contributors' offers is provided.
- Bounty and Revenge display strings support all 16 included locales. User notes and internal guild fields are not translated. Legacy English-first fallback assignments have also been corrected.
- The inherited development regression suite passed 131 isolated guild assertions in every supported locale (2,096 runs), Lua syntax checks and mocked UI, notification and combat safety regressions. These were source-build tests, not live Midnight multiplayer or taint-engine tests. Native-language fitting and real guild recovery still need live verification.
- See `LOCALISATION-AUDIT.md`, `PERFORMANCE-AUDIT.md`, `COMBAT-SAFETY-AUDIT.md` and `FINAL-REGRESSION-AUDIT.md` for the development audit records, synthetic benchmarks and validation scope.

See [CHANGELOG.md](CHANGELOG.md) for the full 4.1.7 release notes and previous releases.
