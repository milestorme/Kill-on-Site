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
  <img alt="Midnight 4.1.7" src="https://img.shields.io/badge/Midnight-4.1.7-7952b3?style=flat-square">
  <img alt="Forever 4.1.7" src="https://img.shields.io/badge/Forever-4.1.7-367c58?style=flat-square">
  <img alt="License MIT" src="https://img.shields.io/badge/License-MIT-blue?style=flat-square">
</p>

**KillOnSight (KoS)** is a PvP awareness addon for World of Warcraft. Identify hostile players, track enemy guilds, receive configurable warnings, record PvP encounters and coordinate guild bounty hunting.

Supports Retail, Classic Era / Anniversary, Burning Crusade, Wrath, Mists of Pandaria and WoW Forever through client-specific packages.

[Features](#-core-features) · [Battlegrounds](#-battleground-nearby-lite) · [Bounties](#-guild-bounty-board) · [Installation](#-installation) · [Commands](#-commands)

## 🆕 Latest release — 4.1.7

**WoW Forever and Retail Midnight** now share a consistent Nearby experience in the open world and battlegrounds.

- **4.1.7:** Matched fonts, sizes, style flags, window scale and Unicode fallback between regular and BG Nearby. Scale changes preserve the independently saved battleground position.
- **4.1.6:** Introduced Battleground Nearby Lite with scoreboard class information, tracked-player alerts and dynamic window sizing.
- Recent releases also improve kill attribution, guild sync performance, bounty record preservation and Revenge usability.

For full release history, see the changelogs in each package or [GitHub Releases](../../releases).

## 🧩 Choose your game version

| Client | Package | Notes |
|---|---|---|
| Retail Midnight (12.x) | [`KillOnSight-midnight/`](KillOnSight-midnight/) | **4.1.7** · Interface 120107 · Name-Realm identities |
| WoW Forever 1.60.1 | [`KillOnSight-forever/`](KillOnSight-forever/) | **4.1.7** · Interface 16001 · First Last identities |
| Retail before Midnight (11.x) | [`KillOnSight/`](KillOnSight/) | Legacy Retail branch |
| Classic Era / Anniversary and TBC | [`KillOnSight/`](KillOnSight/) | Classic feature set |
| Wrath / Mists of Pandaria Classic | Matching release package | Where available |

Use the package matching your client. Do not combine files from different packages. Bounty, Revenge and Battleground Nearby Lite are currently available in the Forever and Midnight packages. Other features vary with the APIs available to each client.

## ⚔️ Core features

| Feature | Description |
|---|---|
| **Nearby** | Automatically resizing enemy list with class colours, tracked-player priority, fading inactive entries and quick actions. |
| **KoS & Guild KoS** | Track hostile players and guilds, maintain notes and receive configurable alerts. |
| **Honor** | Keep a separate list of respected players. Personal KoS takes precedence over Honor; Honor suppresses Guild KoS alerts. |
| **Stealth awareness** | Supported Stealth, Vanish, Prowl and Shadowmeld signals, with icons, sounds and warnings. |
| **Targeted You** | Enemy-targeting warnings with selectable sounds where supported. |
| **Enemy Statistics** | Searchable encounter history, sightings, wins, losses, class, guild and faction information where available. |
| **Attackers** | Separate combat-event history on supported legacy clients; not exposed in Forever or Midnight. |
| **Customisation** | Fonts, window scale, transparency, sounds, alerts, profiles and minimap controls where supported. |

**Portrait indicators (where supported):** ⚪ Silver — Personal KoS · 🟡 Gold — Guild KoS · 🟢 Green — Honored · 🟣 Purple — Bounty.

**Nearby is not a radar.** Detection uses information exposed by the game client, including nameplates, target, mouseover and available unit events. Ordinary nameplate disappearance is not proof of stealth.

## 🧭 Battleground Nearby Lite

*Forever and Midnight — introduced in 4.1.6, appearance improved in 4.1.7.*

- Detect publicly identifiable enemy nameplates, including during combat.
- Class colours and static icons from available scoreboard information, including late arrivals.
- KoS, Bounty and Revenge indicators and tracked-player proximity alerts.
- Dynamic width and height, with 30-second inactive retention and dimming.
- Shared Nearby fonts, scale, visibility, row limits, lock, name display and background settings; independent saved battleground position.
- Safe handling of unavailable or restricted values and reduced repeated rendering work.

Battleground combat statistics, kill attribution, live portraits, secure targeting and automatic bounty completion remain disabled. BG Nearby Lite is a separate, lightweight awareness mode, not full open-world combat tracking.

## 💀 Guild Bounty Board

*Forever and Midnight.*

Create shared PvP objectives from Nearby, Stats, the KoS list in Options or the searchable Bounty Board. Guild members can place separate offers on the same target, review contributors and claim history, and compete on a guild leaderboard.

- One-time or repeatable offers, including custom and zero-point rewards.
- Automatic claims from confirmed killing blows where supported, or manual claims with optional notes.
- Claim approval by the bounty creator or an eligible guild officer.
- Edit or close your own offers without removing previously approved rewards.
- Configurable bounty alerts, completion notifications and optional guild announcements.
- Automatic guild synchronisation and offline record recovery.

**Rewards are virtual bounty points, not in-game gold.** Players cannot claim their own bounties or approve their own claims. Open the board with `/kos bounty`.

<details>
<summary><strong>Bounty tiers and automatic escalation</strong></summary>

| Tier | Default points | Verified deaths |
|---|---:|---:|
| Annoyance | 25 | 1 |
| Ganker | 50 | 2 |
| Corpse Camper | 100 | 3 |
| Guild Nemesis | 250 | 5 |
| Most Wanted | 500 | 10 |

Reward values and death thresholds are configurable. Automatic posting is disabled by default and runs only after a new verified death. It raises eligible automatically created offers, not manual/edited offers or offers with existing claims. Death counts expire after 30 days without another verified death.

</details>

<details>
<summary><strong>Guild synchronisation and data protection</strong></summary>

Bounties, claims and approvals are synchronised between participating guild members. Contributors control their own offers. Guild roster changes no longer delete, archive or hide stored offers; valid current guild membership is required for new participation and communication.

Offline recovery requires an online guildmate with a cached copy. Recovered records are marked as cached until confirmed or corrected by their original author. The system relies on trusted guildmates: forwarded records and client-reported kills are not independently authenticated.

Bounty synchronisation does not modify personal KoS, Guild KoS or Honor lists. Forever and Midnight use separate bounty protocols; use compatible releases. No external account or server is required.

</details>

## 🔥 Revenge system

*Forever and Midnight.*

Track verified PvP deaths and confirmed revenge kills independently of guild membership. A dedicated searchable Revenge view, Nearby tags, Stats and Bounty details help identify outstanding and completed encounters.

Receive local notifications and sounds, with optional chat announcements and screenshots (disabled by default). Records expire after 30 days. Killing your own bounty target can count towards revenge and personal PvP statistics but cannot award bounty points.

## 🔗 Sharing & additional features

**Player and guild sharing:** Select a KoS, Guild KoS, Honor, Stats or Nearby entry, choose **Share**, press **Ctrl+C**, then paste into a supported chat channel. KoS users can review and import the clickable link; non-users see readable text. Personal notes remain private. This is separate from automatic bounty synchronisation.

**Crowd control announcements:** Optional Say warnings for Sap (`Sapped!`), Polymorph (`Sheeped!`) and Banish (`Banished!`). Announcements wait for eligible keyboard input, suppress duplicates and discard expired effects. Disabled in restricted instance content, including battlegrounds. Nearby players do not need KoS installed.

**Updates:** The What's New popup displays the latest release notes on first login after an update. Peer version checking exchanges installed versions with guild and group members; it does not query the web.

Sharing and crowd control announcements are available in Forever and Midnight, subject to client restrictions.

## ⚡ Performance & safety

The modern detection and identity pipeline reuses existing PvP outcome processing for Bounty and Revenge. Event-driven detection, bounded scans, cached lookups, virtualised Stats rendering and deferred UI refreshes reduce unnecessary work.

Guild synchronisation uses bounded batches, deduplication and rate-limited replay. Combat and secret-value safeguards respect client restrictions. Automatic Stats pruning defaults to 180 days and 25,000 records in supported builds.

## 📥 Installation

Download from [CurseForge](https://www.curseforge.com/wow/addons/kill-on-sight) or [GitHub Releases](../../releases), choosing the matching game version.

### Manual installation (including WoW Forever)

1. Fully exit WoW and download the matching release ZIP.
2. Extract the actual `KillOnSight` folder containing the `.toc` file.
3. Copy it into your client's `Interface/AddOns/` directory. The final path must be `Interface/AddOns/KillOnSight/`.
4. Start WoW, enable KillOnSight and use `/kos` to open the interface.

| Client | Typical AddOns directory |
|---|---|
| Retail / Midnight | `World of Warcraft/_retail_/Interface/AddOns/` |
| Classic Era | `World of Warcraft/_classic_era_/Interface/AddOns/` |
| Classic / TBC Anniversary | `World of Warcraft/_anniversary_/Interface/AddOns/` |
| WoW Forever | `World of Warcraft/_forever_/Interface/AddOns/` |

Exact installation paths may vary. Install only one matching copy per client. **When upgrading, back up and retain SavedVariables** to preserve existing records and settings.

### Import existing KoS lists

- **Spy:** Enable Spy, log in or `/reload`, then run `/kos importspy`. Only KoS entries are imported, available notes are retained and duplicates are skipped. Spy may be disabled afterwards.
- **VanasKoS:** Use the separate VanasKoS Importer where available and follow its README for offline import.

## 💬 Commands

| Command | Action |
|---|---|
| `/kos` or `/kos show` | Toggle main window |
| `/kos help` | Command help |
| `/kos bounty` | Bounty Board and Revenge settings (Forever / Midnight) |
| `/kos importspy` | Import Spy entries |
| `/kos version` | Installed version where supported |
| `/kos whatsnew` | Reopen release notes (Midnight) |

<details>
<summary><strong>Additional commands and diagnostics</strong></summary>

| Command | Action |
|---|---|
| `/kos add <name>` / `/kos remove <name>` | Add / remove KoS player |
| `/kos addguild <guild>` / `/kos removeguild <guild>` | Add / remove enemy guild |
| `/kos list` | List tracked entries |
| `/kos statsprune` | Show Stats retention policy |
| `/kos statsprune on` / `off` | Enable / disable pruning |
| `/kos statsprune maxdays <N>` | Maximum record age |
| `/kos statsprune maxentries <N>` | Maximum entry count |
| `/kos statsprune now` | Prune now |
| `/kos bounty sync` | Request guild bounty synchronisation |
| `/kos bounty status` | Bounty and roster status |
| `/kos bounty test` | Isolated guild self-tests; no real data changes or messages |
| `/kosbg report` | Battleground diagnostic report |
| `/kos perf on` / `/kos perf` | Enable / display performance diagnostics |
| `/kos perf reset` / `/kos perf off` | Clear / disable performance diagnostics |

Command availability varies by package. Bounty and BG commands are for Forever and Midnight; diagnostics are optional and profiling is off by default.

</details>

## 🌍 Localisation

Forever and Midnight include 16 locale catalogues: English, German, French, Spanish (Spain and Latin America), Portuguese (Brazil and Portugal), Italian, Russian, Polish, Korean, Simplified and Traditional Chinese, Japanese, Dutch and Danish. Coverage varies in legacy packages.

## 🧩 Client-specific notes

<details>
<summary><strong>WoW Forever 1.60.1</strong></summary>

- Full **First Last** identities without realms, including legacy identity reconciliation.
- Surnames may be hidden in Nearby without changing stored identities.
- Stealth awareness is limited to available aura and spell signals.
- Battlegrounds use Nearby Lite; normal detection remains disabled in other restricted instances.

</details>

<details>
<summary><strong>Retail Midnight 12.x</strong></summary>

- Full **Name-Realm** identities keep players with identical names separate; realm display in Nearby is optional.
- Existing reliable realm-qualified records are migrated; unresolved short-name records are preserved separately.
- Retail API restrictions limit stealth, combat information, alerts and automatic PvP outcome attribution. Restricted or uncertain evidence is not treated as a verified kill or death.
- Battlegrounds use Nearby Lite. Manual bounty claims remain available where automatic attribution is unavailable.

</details>

## ❤️ Support & feedback

[Report an issue](../../issues) with your game version, addon version, relevant Lua errors, reproduction steps and whether it occurred in combat, an instance or the open world.

Package-level READMEs and changelogs contain additional release details, audit notes and validation information. Automated and mocked tests do not replace live client and multiplayer testing.

## License

MIT

---

<p align="center"><strong>KillOnSight — Track. Hunt. Survive.</strong></p>
<p align="center">Developed by <strong>Milestorme</strong> · Contributor: <strong>Minstrel</strong></p>
