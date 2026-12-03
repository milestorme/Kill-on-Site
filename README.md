<p align="center">
  <img src="assets/killonsight-banner.png" alt="Kill on Sight — PvP Awareness for World of Warcraft" width="100%">
</p>

<h1 align="center">Kill on Sight</h1>

<p align="center"><strong>Know your enemies. Coordinate your guild. Claim your revenge.</strong></p>

<p align="center">
  <a href="https://www.curseforge.com/wow/addons/kill-on-sight">Download on CurseForge</a> ·
  <a href="../../releases">GitHub Releases</a> ·
  <a href="../../issues">Report an Issue</a>
</p>

<p align="center">
  <img alt="Midnight 4.1.0" src="https://img.shields.io/badge/Midnight-4.1.0-7952b3?style=flat-square">
  <img alt="Forever 4.1.0" src="https://img.shields.io/badge/Forever-4.1.0-367c58?style=flat-square">
  <img alt="License MIT" src="https://img.shields.io/badge/License-MIT-blue?style=flat-square">
</p>

**KillOnSight (KoS)** is a PvP awareness, threat-detection and enemy-tracking addon for World of Warcraft. Identify hostile players and guilds, receive configurable alerts, record PvP encounters and coordinate guild bounty hunting with your allies.

This repository contains separate packages for several WoW clients. Features vary according to the APIs available in each game version.

## 🆕 What's new in 4.1.0 — Bounty & Revenge

**Now available for both WoW Forever and Retail Midnight.**

The 4.1.0 release introduces a native Guild Bounty Board, independent Revenge tracking and extensive improvements to the underlying architecture. Midnight has been reworked on the same feature foundation as Forever, with realm-qualified player identities and safeguards for Retail's restricted APIs.

- **Guild Bounty Board:** Create shared PvP objectives, submit claims and compete on a guild leaderboard.
- **Offline synchronization:** Recover shared bounty records from online guildmates even when their original authors are offline.
- **Automatic escalation:** Suggest or optionally increase bounty rewards based on verified PvP deaths.
- **Revenge:** Track verified deaths and celebrate confirmed revenge kills with optional announcements and screenshots.
- **Integrated awareness:** Purple Bounty indicators in Nearby, Stats and target portraits, alongside existing KoS and Guild KoS indicators.
- **Targeted You and crowd control:** Configurable enemy-targeting alerts and public Sap, Polymorph and Banish announcements, where supported.
- **Performance and safety:** Rebuilt detection and identity processing, incremental indexing, fewer unnecessary UI refreshes and improved combat and secret-value handling.
- **Localization:** Bounty and Revenge translated across all 16 included locales, with hundreds of legacy translation corrections.

## 🧩 Choose the package for your game

| WoW client | Repository folder | Notes |
|---|---|---|
| Retail Midnight (12.x) | [`KillOnSight-midnight/`](KillOnSight-midnight/) | **4.1.0** — targets Interface 120107 (12.1.7). Name-Realm identities, Bounty, Revenge, sharing, Targeted You and crowd-control announcements. Stealth detection paths retained, subject to Retail API availability. |
| WoW Forever 1.60.1 | [`KillOnSight-forever/`](KillOnSight-forever/) | **4.1.0** — Interface 16001. First Last identities, Bounty, Revenge, sharing, stealth awareness and crowd-control announcements. |
| Retail before Midnight (11.x) | [`KillOnSight/`](KillOnSight/) | Retail API branch. Stealth and attacker tracking depend on available events. |
| Classic Era / Anniversary and TBC | [`KillOnSight/`](KillOnSight/) | Classic feature set includes stealth and Attackers tracking; legacy guild Sync is available in supported builds. |
| Wrath / Mists of Pandaria Classic | Matching game-version release | Use the appropriate release package where available. Features depend on client support. |

**Use the package matching your client. Do not combine files from different package folders.** Bounty and Revenge are currently included in the Forever and Midnight 4.1.0 releases; older packages retain their respective feature sets.

## ⚔️ Core features

- **KoS and Guild KoS:** Track individual hostile players and entire enemy guilds, with notes, visual indicators and configurable alerts.
- **Nearby:** A compact, automatically resizing enemy list with class-colored names, prioritized tracked players, fading inactive entries and right-click actions. Detection uses available nameplates, target, mouseover and unit events.
- **Honor list:** Maintain a separate list of respected players with notes and green indicators. Personal KoS takes precedence over Honor, while Honor suppresses Guild KoS alerts.
- **Stealth awareness:** Detect supported Stealth, Vanish, Prowl and Shadowmeld states, with inline icons and optional warnings. Availability depends on the client.
- **Targeted You:** Receive a warning when an enemy player targets you, with selectable and previewable sounds where supported.
- **Alerts:** Configurable sound, volume, screen flash, chat messages and center-screen notifications.
- **Enemy Statistics:** Persistent sightings, first and last seen, class, guild, faction and PvP wins/losses where supported. Search, sort and manage tracked entries directly from Stats.
- **Attackers:** Dedicated combat-event history in supported packages. Not exposed in Forever or Midnight 4.1.0.
- **Configuration:** In-game options, minimap button, profiles, Nearby customization and automatic Stats pruning where supported.

**Nearby is not a radar.** KillOnSight can only detect information the game client exposes. Ordinary nameplate disappearance is not proof of stealth.

## 💀 Guild Bounty Board

*Available in Forever and Midnight 4.1.0.*

Place bounties on hostile players and coordinate world PvP with fellow guild members using a dedicated, searchable, sortable split-pane interface.

- Post bounties from Nearby, Stats or the Bounty Board.
- View target details, contributors, shared reasons, reward points and claim history.
- Multiple guild members can post separate offers on the same target.
- Create one-time or repeatable bounties, including custom and zero-point offers.
- Edit or close your own offers; previously approved rewards are retained.
- Submit automatic claims from confirmed killing blows, where supported, or submit manual claims with optional notes.
- Review and approve claims as the bounty creator or an eligible guild officer.
- Track earned points and approved claims on the guild leaderboard.
- Receive completion notifications and optional guild chat announcements.
- Recognize active bounty targets through purple Nearby, Stats and portrait indicators.

**Players cannot claim their own bounties or approve their own claims.** Rewards are virtual bounty points, not in-game gold.

### 🏆 Bounty tiers and automatic escalation

| Tier | Default points | Default verified-death threshold |
|---|---:|---:|
| Annoyance | 25 | 1 |
| Ganker | 50 | 2 |
| Corpse Camper | 100 | 3 |
| Guild Nemesis | 250 | 5 |
| Most Wanted | 500 | 10 |

Reward values and death thresholds are configurable. Automatic posting is disabled by default. When enabled, it only raises eligible automatically created offers; manually created or edited bounties and offers with existing claims are protected from automatic replacement.

### 🤝 Guild synchronization

Bounties, claims and approvals are synchronized between participating users in the same guild. Each contributor controls their own offers, and departed guild members' contributions are removed from the active view after a confirmed roster update.

Offline recovery requires at least one online guildmate with a cached copy of the missing records. Recovered records are marked as cached until confirmed or corrected by their original author. The system relies on trusted guildmates; forwarded records and client-reported kills are not independently authenticated.

Bounty synchronization does not modify personal KoS, Guild KoS or Honor lists. No external account or server is required. Forever and Midnight use separate bounty protocols; guildmates should install the matching compatible release.

Open the board with **`/kos bounty`**.

## 🔥 Revenge system

*Available in Forever and Midnight 4.1.0.*

- Track verified PvP deaths using readable death recap information.
- Recognize confirmed killing blows against the same player.
- Display outstanding and completed revenge status in Stats and Bounty details.
- Receive dedicated Revenge Achieved notifications and an optional sound.
- Optionally announce revenge in Say, Party or Guild chat.
- Optionally capture a local screenshot after a successful revenge kill.
- Prevent duplicate revenge notifications; records expire after 30 days.

Revenge works independently of guild membership and bounty claims. Killing your own bounty target can count toward revenge and personal PvP statistics, but cannot award bounty points. Chat announcements and automatic screenshots are disabled by default.

## 🚨 Crowd control announcements

*Available in Forever and Midnight 4.1.0, subject to client API availability.*

Notify nearby friendly players when affected by supported crowd control:

| Ability | Say announcement |
|---|---|
| Rogue — Sap | Sapped! |
| Mage — Polymorph | Sheeped! |
| Warlock — Banish | Banished! |

Announcements are queued until eligible keyboard input to respect client chat restrictions. Duplicate announcements are suppressed, expired effects are discarded, and the feature is disabled in restricted instance content. Nearby players do not need KillOnSight installed to read the message.

## 🔗 Player and guild sharing

*Available in Forever and Midnight 4.1.0.*

Share one selected KoS target, enemy guild, Honor entry or Stats player, or use the Share action in Nearby.

1. Select the entry and choose **Share**.
2. Press **Ctrl+C** to copy the prepared message.
3. Paste it into a supported chat channel.
4. Other KillOnSight users can click the link, review the entry and confirm an import.

Non-users see a readable text message. Only the selected name and share type are sent; personal notes remain private. Recipients decide what to import. Manual sharing is separate from automatic guild bounty synchronization.

## 🔔 What's New and version checking

- The **What's New** popup displays the current release's changelog on the first login after an update, without repeating on subsequent logins or reloads.
- Midnight 4.1.0 includes a separate version marker and `/kos whatsnew` to reopen the popup manually.
- Peer version checking exchanges installed versions with guild and group members and reports newer versions when announced. It does not query CurseForge or the web.
- Use `/kos version` to display the installed version in supported packages.

## ⚡ Performance and data management

The 4.1.0 architecture reuses existing enemy detection and PvP outcome processing for Bounty and Revenge rather than running duplicate scanners.

- Event-driven detection and bounded scans.
- Cached identities, target indexes and record counts.
- Incremental bounty updates and rate-limited synchronization.
- Virtualized Stats rows and visible-row Bounty rendering.
- Deferred and coalesced UI refreshes where appropriate.
- No new permanent polling timers for Bounty and Revenge.
- Improved combat lockdown, secret-value, portrait, roster and protected-chat safeguards.
- Automatic Stats pruning (default: 180 days and 25,000 entries in supported builds).

## 📥 Import existing KoS lists

### Spy

Enable Spy, log in once or use `/reload`, then run `/kos importspy`. Only KoS entries are imported; existing entries are not duplicated, and available notes are retained. Spy can be disabled afterward.

### VanasKoS

Use the separate **VanasKoS Importer** where available and follow its README to import existing lists offline.

## 💬 Commands

Common commands (availability varies by package):

| Command | Action |
|---|---|
| `/kos` or `/kos show` | Toggle the main window |
| `/kos help` | Show command help |
| `/kos add <name>` | Add a player to KoS |
| `/kos remove <name>` | Remove a player from KoS |
| `/kos addguild <guild>` | Add a Guild KoS entry |
| `/kos removeguild <guild>` | Remove a Guild KoS entry |
| `/kos list` | List tracked entries |
| `/kos importspy` | Import KoS entries from Spy |
| `/kos version` | Show installed version in supported builds |
| `/kos statsprune` | Show Stats retention policy |
| `/kos statsprune on` / `/kos statsprune off` | Enable or disable pruning |
| `/kos statsprune maxdays <N>` | Set maximum record age |
| `/kos statsprune maxentries <N>` | Set maximum entries |
| `/kos statsprune now` | Prune immediately |

### Bounty & Revenge — Forever and Midnight

| Command | Action |
|---|---|
| `/kos bounty` | Open the Bounty interface and Revenge settings |
| `/kos bounty sync` | Request guild bounty synchronization |
| `/kos bounty status` | Show Bounty and roster status |
| `/kos bounty test` | Run isolated guild self-tests without changing real data or sending messages |
| `/kos whatsnew` | Reopen the release notes (Midnight 4.1.0) |

The legacy `/kos sync` command is for supported Classic/TBC packages only; it is not the Bounty synchronization command.

## 🛠️ Manual installation

1. Download the matching release ZIP or select the appropriate repository package folder.
2. Extract or copy the actual `KillOnSight` addon folder (the one containing its `.toc` file) into your client's `Interface/AddOns/` directory.
3. Confirm the final path is `.../Interface/AddOns/KillOnSight/`.
4. Restart WoW or run `/reload`, then use `/kos` to open the interface.

| Client | Typical AddOns directory |
|---|---|
| Retail / Midnight | `World of Warcraft/_retail_/Interface/AddOns/` |
| Classic Era | `World of Warcraft/_classic_era_/Interface/AddOns/` |
| Classic / TBC Anniversary | `World of Warcraft/_anniversary_/Interface/AddOns/` |
| WoW Forever | `World of Warcraft/_forever_/Interface/AddOns/` |

The exact installation location may vary. Do not copy the outer repository package directory as the addon folder unless it contains the `.toc` file. Install only one matching copy in each client.

**Upgrading:** Back up your SavedVariables first. Existing player records and settings are retained through supported migrations. Do not delete SavedVariables unless you intend to reset your data.

## 🌍 Localization

Forever and Midnight 4.1.0 include 16 locale catalogues:

| Language | Locale | Language | Locale |
|---|---|---|---|
| English | `enUS` | Russian | `ruRU` |
| German | `deDE` | Polish | `plPL` |
| French | `frFR` | Korean | `koKR` |
| Spanish (Spain) | `esES` | Simplified Chinese | `zhCN` |
| Spanish (Latin America) | `esMX` | Traditional Chinese | `zhTW` |
| Italian | `itIT` | Japanese | `jaJP` |
| Portuguese (Brazil) | `ptBR` | Dutch | `nlNL` |
| Portuguese (Portugal) | `ptPT` | Danish | `daDK` |

Locale coverage varies in older packages. Translation corrections are welcome. Shared bounty records use language-independent protocol fields, allowing players with different supported locales to synchronize.

## 🧭 Client-specific notes

### WoW Forever 1.60.1

- Characters use **First Last** names without realms. Full identities are retained even when surnames are hidden in Nearby.
- Legacy identity records are reconciled during migration.
- Enemy stealth awareness uses supported aura and spell signals; it cannot detect every unseen player.
- Detection is disabled in instances in the current Forever build.

### Retail Midnight 12.x

- Characters use **Name-Realm** identities, keeping players with identical names on different realms separate. Realm display in Nearby is optional.
- Existing Retail records with reliable realm information are migrated; unresolved short-name records are preserved separately.
- The reworked release retains stealth, Targeted You, crowd control, Bounty and Revenge detection paths. Actual availability depends on the data and permissions exposed by Midnight.
- Restricted or uncertain combat data is not treated as verified bounty or revenge evidence. Manual bounty claims remain available when automatic kill attribution is unavailable.

### Validation

The 4.1.0 development suite includes 131 isolated guild assertions across all 16 locales (2,096 assertion runs), Lua syntax checks and mocked interface and combat-safety tests. These checks do not replace live multiplayer, client-specific taint testing or native-speaker review. See the individual package README and changelog for release details and development audit reports.

## ❤️ Support and feedback

Bug reports, suggestions and localization corrections are welcome. Please include the game version, KillOnSight version, relevant Lua errors, reproduction steps and whether the issue occurred in combat, an instance or the open world.

## License

MIT

---

<p align="center"><strong>KillOnSight — Track. Hunt. Survive.</strong></p>
<p align="center">Developed by <strong>Milestorme</strong> · Contributor: <strong>Minstrel</strong></p>
