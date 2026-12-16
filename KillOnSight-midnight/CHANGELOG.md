# Changelog

## 4.1.7 - Nearby Font and Scale Consistency (Retail Midnight)

### Fixed
- BG Nearby now uses the same window scale, font selection, font size and style flags as regular Nearby, correcting the mismatch in text appearance.
- Shared font resolution supports custom fonts and Unicode fallback; unavailable custom fonts fall back safely.
- Aligned the BG Nearby title and player-count font styles with regular Nearby.
- Apply scale changes immediately while preserving the independently saved battleground window position.

### Compatibility
- Existing settings, SavedVariables, battleground detection and bounty synchronisation are unchanged.

## 4.1.6 - Battleground Nearby Lite (Retail Midnight)

### Added
- Battleground Nearby Lite detects publicly identifiable enemy nameplates, including in combat, with KoS, Bounty and Revenge indicators and tracked-player alerts.
- Match canonical Name-Realm identities to avoid confusing cross-realm players. Use public scoreboard class colours and static class icons, including late arrivals.
- Automatic width and height, independent saved position, 30-second inactive retention and dimming, and existing Nearby visibility and auto-hide settings.

### Improved
- Localised battleground interface and alerts across all 16 included locales; updated the instance restriction message and legacy Stats pruning and Spy import messages.
- Throttled repeated mouseover observations, cached row measurements and visual updates, reused render tables and separated scoreboard class updates from target classification.
- Respect Nearby realm-suffix visibility, row limit, lock, font and background opacity; refresh visible tags when KoS entries change and respect Revenge proximity preferences.

### Fixed
- Reject secret class values when adding KoS or Honor entries and rendering cached class information.

### Compatibility
- Battleground kill logging, live portraits, secure targeting and automatic bounty completion remain disabled. Optional read-only kill diagnostics are off by default.
- Existing Retail SavedVariables and bounty sync protocol are retained. Ported from Forever 4.1.6; live Midnight testing is still required.

## 4.1.5 - Kill Tracking and Sync Reliability (Retail Midnight)

### Fixed
- Attribute a loss only when the killer can be identified from the death recap or encounter GUID. Leave ambiguous deaths unassigned instead of crediting the most recently observed player.
- Prevent duplicate kill credit and discard expired engagement observations before they can affect later outcomes.
- Retry failed guild bounty transmissions a bounded number of times while retaining the queued update.

### Improved
- Resolve kill and loss records through direct player GUIDs to avoid mismatches when names repeat or change display format.

### Compatibility
- Preserve existing SavedVariables and the guild bounty wire format. No migration is required.

## 4.1.4 - Performance and Synchronisation Optimisation (Retail Midnight)

### Improved
- Reduced guild bounty sync CPU spikes by processing incoming messages in bounded, deduplicated batches and deferring bulk work during combat and restricted instances.
- Batched historical decision and bounty index rebuilds, preserving live updates, claims and withdrawals.
- Debounced guild roster events and avoided unnecessary historical rebuilds when ordinary roster status changes.
- Bounded cached record replay preparation, coalesced concurrent sync requests and reduced duplicate decoding and encoding.
- Throttled sync-driven UI refreshes and cached target keys and local Revenge identity to reduce repeated work.

### Added
- Optional performance diagnostics: `/kos perf on`, `/kos perf`, `/kos perf reset` and `/kos perf off`. Profiling is disabled by default.

### Compatibility
- Preserved existing SavedVariables, bounty and leaderboard history, guild communication protocol and all existing features. No new permanent polling or record pruning.

## 4.1.3 - KoS Bounty Placement and Localisation (Retail Midnight)

### Added
- Added a Place Bounty button to the player KoS list in Options, opening the existing bounty dialog with the selected player prefilled.
- Keep the action disabled without a valid selection, clear stale selections, and validate the selected player using full Name-Realm identity rules.

### Fixed
- Completed a localisation key audit across all 16 included locales, filling missing bounty, synchronisation, Revenge and selection messages.
- Removed redundant localisation assignments and checked translation keys and format placeholders for consistency.
- Localised the Stats share selection warning using the existing selection message.
- Localised realm-qualified name instructions for bounty placement.

### Compatibility
- Retained existing bounty data preservation, SavedVariables, guild synchronisation and communication protocol. No new polling or recurring processing.

## 4.1.2 - Critical Bounty Data Preservation Hotfix (Retail Midnight)

### Fixed
- Fixed a critical bounty data-loss bug where guild roster refreshes could incorrectly mark members as departed and remove their bounty records.
- Guild roster changes no longer delete, archive or hide stored bounty offers, claims or withdrawals. Membership checks now govern communication and new participation rather than bounty lifecycle.
- Preserve validated approval history and awarded leaderboard points across roster changes; current permissions still apply to new claims and decisions.
- Recover records archived by the earlier preservation build when loading the guild scope, retaining newer revisions and preserving conflicts separately. Clear obsolete departure cutoffs without reopening explicitly withdrawn offers.

### Compatibility
- Existing SavedVariables, guild isolation, communication protocol and self-claim restrictions are retained.
- All guildmates should update to 4.1.2 promptly. Older clients remain vulnerable to the original bug. Records already permanently deleted require a surviving backup or other copy.

## 4.1.1 - Bounty and Revenge Usability Update (Retail Midnight)

### Added
- Automatic login synchronisation summaries and manual Sync feedback, including observed peer responses, new bounties, changed records, cooldowns and unavailable roster status.
- Configurable guild bounty activity notices for new offers, reward increases, claims on your offers, withdrawals and completed bounties, with an optional new-bounty sound.
- Bounty Board status line showing observed peer activity, queued messages and the last activity time.
- Dedicated personal Revenge view with search, sorting, pending/completed filtering, death and revenge kill counts, encounter dates and direct bounty placement. Revenge remains accessible without guild membership.
- Red pending Revenge tags in Nearby and Stats, plus configurable Revenge proximity alerts using the existing enemy detector.

### Fixed
- Corrected overlapping Revenge column headings with dedicated widths, aligned row cells and automatic header font fitting, without changing Board, Claims or Leaderboard column positions.
- Batched historical sync updates into summaries and suppressed duplicate or unchanged record notifications to reduce chat spam.

### Compatibility
- Existing SavedVariables, guild record protocol and self-claim restrictions are retained. Optional sync acknowledgements are backward-compatible with 4.1.0; older clients may not acknowledge empty responses.
- Sync summaries report observed activity rather than guarantee complete recovery. New interface strings use English fallback pending translation. Existing translations remain intact.

## 4.1.0 - Midnight: Bounty & Revenge Release

### New features
- Major Retail Midnight rework based on the complete 4.1.0 feature foundation, with realm-qualified Name-Realm identities and one-time migration of existing Retail records.
- Guild Bounty Board with searchable and sortable target lists, class colours, contributor details, configurable reward tiers, custom points, and one-time or repeatable offers.
- Automatic confirmed killing-blow claims where supported, manual claims, creator and eligible officer approvals, claim history and a guild leaderboard. Self-claiming and self-approval are prohibited.
- Guild-scoped bounty synchronisation with offline record recovery, contributor ownership, roster validation and stale-record protection.
- Configurable verified-death bounty escalation, optional automatic posting, completion notifications and optional guild announcements.
- Independent Revenge tracking with verified death recaps, revenge notifications and sounds, optional Say/Party/Guild announcements and automatic screenshots.
- Purple Bounty indicators in Nearby, Stats and target portraits, plus quick bounty placement from player menus.
- Enemy Targeted You alerts with selectable and previewable sounds; public crowd-control callouts for Sap, Polymorph and Banish where supported.
- Retained stealth detection paths for Stealth, Vanish, Prowl and Shadowmeld, subject to Retail API availability.
- Honor list, individual player and guild sharing with clickable import links, private notes and configurable realm display in Nearby.

### Improvements and fixes
- Rebuilt detection and identity processing, incremental bounty indexing, cached lookups, efficient list rendering and fewer unnecessary UI refreshes without new permanent bounty polling.
- Improved combat lockdown, secret-value handling, protected chat, portrait safety and guild roster validation.
- Bounty and Revenge localisation across all 16 included locales, plus legacy translation improvements.
- What's New opens on world entry with a Midnight-specific seen-version marker; use `/kos whatsnew` to reopen the release notes.
- Updated Retail TOC interface to 120107 (12.1.7) and restored automatic changelog generation for the login popup.

### Compatibility
- This release package targets Retail Midnight. Existing Retail SavedVariables are retained; backing them up before upgrading is recommended.
- Detection, verified combat outcomes, stealth alerts and public chat depend on information and permissions exposed by the Retail client. Manual bounty claims remain available when verified kill evidence is unavailable.
- Guild members should use this compatible Midnight release. Bounty rewards are virtual points; cached records rely on trusted guildmates. Forever uses a separate bounty protocol.

## 4.1.0 - Guild Bounty and Revenge (WoW Forever)

### Added
- Native guild Bounty Board with a searchable, sortable split-pane layout, class colours and icons, target details, closed history, Claims and Leaderboard views.
- Place bounties from Nearby, Stats or the Bounty Board; support multiple contributors, shared reasons, custom virtual points (including zero), and one-time or repeatable rewards.
- Five configurable reward tiers: Annoyance (25), Ganker (50), Corpse Camper (100), Guild Nemesis (250) and Most Wanted (500).
- Automatic confirmed killing-blow claims and manual claims with optional notes, timestamps and location when available. Creators or current rank 0/1 guild officers approve claims; self-claiming and self-approval are prohibited.
- Edit or close your own offers while retaining previously approved rewards; track guild leaderboard points and completed bounty history.
- Guild-scoped synchronisation with versioned withdrawals, roster validation, rate-limited messages and offline recovery of offers, claims and approvals from online guildmates. Recovered records are marked Cached until confirmed by their author.
- Purple Bounty indicators in Nearby, target portraits and Stats, with existing alert precedence, Honor handling and full First Last identity matching.
- Configurable verified-death tier suggestions and optional automatic bounty escalation (off by default); manually posted or claimed offers are never automatically replaced.
- Local approved-bounty completion notices and optional guild announcements, with duplicate and historical replay protection.
- Independent Revenge system with verified death-recap attribution, confirmed same-player killing blows, status in Stats and Bounty details, configurable sound and screen notices, optional Say/Party/Guild announcements and local screenshots.
- Dedicated Bounty and Revenge settings, plus /kos bounty, /kos bounty sync, /kos bounty status and /kos bounty test commands.

### Improved
- Localised Bounty and Revenge across all 16 included locales; corrected 325 legacy translation entries for notes, profiles, targeting sounds, Spy import and selected labels.
- Incremental bounty indexing, cached counts, visible-row rendering, reduced redundant refreshes and relay cleanup; reuse existing enemy detection without new permanent polling.
- Hardened combat and secret-value handling for guild messages, incomplete rosters, identity, death recaps, targeting, stealth, portraits and protected chat. Deferred Nearby UI changes reuse the existing combat-end handler.

### Compatibility and validation
- WoW Forever 1.60.1 only for this package (Interface 16001). Existing SavedVariables are retained; Bounty uses KOSBounty3. Guildmates should update to the current release. No standalone Hitlist import.
- Rewards are virtual points, not gold. Offline recovery requires an online guildmate with cached data; relayed records and client-reported claims are not independently authenticated.
- The final regression candidate passed 131 isolated guild assertions in each of 16 locales (2,096 runs), plus mocked UI and safety tests. Live multiplayer, protected API behaviour and native-language review remain subject to in-game verification.

## 4.0.7 - Public crowd-control callout fix

### Fixed
- Queue public /say callouts for Sap, Polymorph, and Banish until the next keyboard input instead of sending directly from the aura event, addressing protected chat errors in Forever.
- Recheck the active crowd-control aura before sending; discard expired or unconfirmed callouts and prevent duplicate announcements for the same active control.
- Preserve public announcements for nearby friendly players without requiring them to install KillOnSight, while retaining instance restrictions and normal keyboard input propagation.
- Use event-driven aura detection without adding background polling.

## 4.0.6 - Sharing and update awareness

### Added
- Share one selected KoS target, Guild KoS entry, Honor entry, or Stats player from its list or context menu. The Nearby player menu also offers Share.
- Copy a readable name-share message into guild, officer, group, raid, instance, battleground, whisper, Battle.net whisper, say, yell, community, emote, or custom channel chat. KillOnSight users see a clickable link to review and import the single entry; notes are not included.
- Show a Blizzard-style What's New popup on the first login after each addon version change, with a saved version marker to prevent repeats on later logins or reloads.
- Exchange versions with guild and party/raid members, and show a chat warning once for each newer version received. Add `/kos version` to display the installed version.
- Add localized sharing, What's New, version-check, and command text across all 16 included locales.
- Generate the in-game What's New text from every heading and bullet in the newest changelog section, keeping the popup aligned with the release notes.

## 4.0.5 - Crowd-control callouts

### Added
- Automatically say “Sapped!”, “Sheeped!”, or “Banished!” when Sap, Polymorph, or Banish is applied to you in the open world.
- Include Polymorph’s sheep, turtle, and pig forms.
- Keep these callouts disabled in battlegrounds, arenas, dungeons, and raids, following KillOnSight’s instance restrictions.

## 4.0.4 - Alert banner overlap fix

### Fixed
- Prevented the targeted-player and stealth notification banners from overlapping when both appear at the same time.
- Recentered the remaining banner after the other alert closes.

## 4.0.3 - Nearby surname display option

### Added
- Added an option to hide surnames in the Nearby window while keeping full character names for tracking and targeting.
- Adjusted Nearby auto-width sizing so the minimal window can shrink to fit shorter displayed names.

## 4.0.2 - Complete stealth rank detection

### Fixed
- Detect all Rogue Stealth ranks, both Rogue Vanish ranks and their stealth auras, and all three Druid Prowl ranks.
- Restore aura-based Hidden alerts when an enemy player is using a higher-rank Stealth, Vanish, or Prowl aura.

## 4.0.1 - Options menu cleanup

### Improved
- Reorganized the Options tab into clearer sections for KoS / Guild alerts, Target Alerts, and Nearby settings.
- Moved the enemy-targeting toggle and sound selector out of the KoS / Guild alert controls.
- Added a localized Target Alerts section heading across all 16 included locales.

### Fixed
- Run legacy per-realm data migration once so saved deletions and Stats resets are not re-imported on later loads.
- Use full Forever player identities for Stats row search and KoS / Honor actions.
- Keep Nearby row labels and secure targeting actions bound to the same player during combat.
- Attribute PvP wins to the exact player victim reported by PARTY_KILL instead of the most recently observed enemy.
- Fix adding the current target to Honor when the name field is empty.
- Restore Forever aura-based stealth detection and recognize Shadowmeld spellcasts.
- Ignore duplicate guild additions without replacing the saved guild entry or note.

## 4.0.0 - WoW Forever architecture rebuild

### Changed
- Centralized live player observations through a shared detection entry point used by target, mouseover, nameplate, unit-state, and target-alert paths.
- Consolidated per-observation classification and Stats metadata updates to avoid repeated database work while preserving Nearby, KoS, Guild KoS, Honor, and encounter behavior.
- Made WoW Forever First Last identity the canonical player key across detection, lists, Nearby, Stats, and target portraits.
- Reconciled legacy first-name/last-name SavedVariables before merging historical realm tables; retained original source tables and merged verified matching Stats without losing encounter outcomes or timestamps.
- Removed redundant Stats-list construction and repeated list/detail refreshes. Large Stats lists use virtualized rows.
- Completed localization coverage for all 154 English UI keys in each of the 16 included locales.
- Updated the README to describe the current WoW Forever features and controls.

### Compatibility
- Keeps the existing `KillOnSightDB` SavedVariables name and addon folder for in-place upgrades.
- No database reset is required. Back up the SavedVariables file before updating as a precaution.

## 3.6.6 - Enemy targeting sound options

### Added
- Added a dedicated Enemy Targeting Sound selector in the Alerts options, saved per profile.
- Added six selectable sounds: High Threat (default), Nearby Detection, Radar Sweep, Warning Siren, Double Pulse, and Alert Chime.
- Added a Preview button to audition the selected targeting sound.
- Bundled the new targeting sounds with volume-adjusted audio variants compatible with the existing alert volume slider.

### Compatibility
- Preserved enemy-targeting detection, popup presentation, Nearby integration, and duplicate-alert cooldown.
- Existing profiles use High Threat by default without requiring a SavedVariables reset.

## 3.6.5 - List notes and Nearby guild actions

### Added
- Added editable, persistent notes to Guild KoS and Honoured lists using the existing note editor and tooltip.
- Added Add Guild to KoS and Remove Guild from KoS actions to the Nearby player context menu when guild information is available.

### Fixed
- Adjusted Guild KoS column widths to keep Notes visible and wrapped long guild names onto two lines instead of truncating them.
- Requested immediate Nearby refresh after adding or removing a player from KoS in the Statistics details panel, without waiting for another sighting.

### Compatibility
- Preserved outdoor targeting, alert logic, instance restrictions, and existing SavedVariables.

## 3.6.4 - Restore original outdoor targeting behavior

### Fixed
- Restored the previously working outdoor enemy-targeting detection logic without the experimental name-based fallback.
- Retained instance restrictions so targeting alerts and combat tracking remain disabled in dungeons, raids, delves, scenarios, battlegrounds, and arenas.
- Kept existing popup, sound, Nearby integration, and alert cooldown behavior unchanged.

### Improved
- Increased outdoor enemy-targeting scan frequency from once per second to twice per second to reduce polling delay.
- Kept pet-target tracking at one-second intervals and retained the existing 30-second duplicate-alert cooldown.
- Preserved the original targeting logic, notifications, Nearby integration, and instance restrictions.

### Compatibility
- No SavedVariables reset or migration required.

## 3.6.3 - Instance restrictions and protected-value safeguards

### Fixed
- Disabled live enemy detection, TargetAlert scanning, and PvP combat/statistics tracking inside dungeons, raids, delves, scenarios, battlegrounds, and arenas.
- Aligned TargetAlert, Detector, and Midnight Stats instance checks with the addon's open-world-only detection behavior.
- Prevented protected (secret) GUID values from being compared or used as tracking-table keys in targeting and combat event paths.
- Guarded PARTY_KILL, UNIT_DIED, pet-target tracking, and encounter handling against unavailable or protected GUIDs.
- Cleared temporary targeting and combat tracking state when processing is disabled in an instance.

### Compatibility
- Preserved open-world enemy alerts, Nearby integration, and best-effort pet kill attribution when usable data is available.
- No SavedVariables reset or migration required.

## 3.6.2 - Pet kill attribution

### Added
- Added best-effort attribution of enemy player deaths to your character when your combat pet was recently targeting that player.
- Integrated pet-target tracking with the existing enemy scan and Stats win tracking.
- Added safeguards to reduce duplicate win credits from overlapping kill and death events.

## 3.6.1 - Enemy targeting alerts

### Added
- Added an optional Enemy Targeting You alert for visible hostile players, including enemies not on the KoS list.
- Added a class-coloured targeting warning popup styled consistently with stealth alerts.
- Added the detected enemy to the Nearby list when available, retaining known player details and KoS classification.
- Added an enemy-targeting sound using the existing Nearby alert sound and alert volume slider.
- Added localized settings and warning text across all supported languages.
- Added duplicate-warning suppression with a per-player cooldown.

## 3.6.0 - Alert volume control and tab layout

### Added
- Added a persistent 0–100% alert volume slider in Options for KoS, Guild KoS, Nearby enemy, and stealth warning sounds.
- Added volume-adjusted copies of the original Raid Warning sound so KoS and Guild KoS alerts retain their familiar audio at lower volume settings.

### Changed
- Moved the Honor tab before Options, leaving Options as the final tab.
- Preserved the existing individual alert sound enable/disable settings.

## 3.5.9 - Mouseover performance and stealth detection stability

### Performance
- Reduced redundant world-mouseover detection work for unchanged enemy players, improving responsiveness in crowded PvP encounters.
- Coalesced repeated Stats and GUI refresh work for already-seen players while retaining immediate processing of new identities and changed metadata.
- Limited repeated GUI refresh requests for tracked KoS and Guild KoS players without changing alert checks.
- Retained specialization tooltip probe throttling and periodic cleanup of temporary inspection and mouseover caches.

### Stealth detection
- Improved short-lived recent-target identity recovery for observed Vanish spellcast events.
- Kept stealth detection dependent on available spellcast or aura evidence; nameplate disappearance alone does not trigger Hidden alerts due to false positives.
- Enemy Vanish may remain undetectable when WoW Forever does not expose a usable spellcast or aura event.

### Compatibility
- Preserved KoS, Honor, Guild KoS, Nearby, Stats, and existing SavedVariables without migration.

## 3.5.8 - Mouseover performance and inspection cleanup

### Performance
- Reduced repeated unsuccessful specialization tooltip probes while hovering over enemy players or Nearby entries.
- Added periodic cleanup of expired specialization cache entries, inspection retry metadata, tooltip probe timestamps and stale unit references to reduce retained temporary data.

### Fixed
- Initialized and guarded tooltip probe tracking to prevent nil-table errors in NearbyFrame.lua.

### Compatibility
- Retained the 3.5.7 stealth detection and combat-safe Nearby updates.
- No SavedVariables migration or reset required.

## 3.5.7 - Stealth detection accuracy and combat-safe Nearby updates

### Fixed
- Reworked Hidden detection to prioritise observed successful Stealth, Prowl and Vanish spell casts rather than inferring stealth solely from disappearing nameplates, reducing false alerts during normal movement and mounted travel.
- Retained a short-lived cache of recently removed nameplate identities to associate late spell-cast events with the correct player.
- Prevented protected Nearby frame height changes during combat, avoiding ADDON_ACTION_BLOCKED errors from SetHeight().

### Changed
- Nearby continues recording new players while combat sorting is frozen. Rows remain within the current frame height during combat, with overflow available via scrolling.
- Deferred Nearby height updates and normal player sorting resume after combat.
- Preserved existing Hidden notifications, cooldown and Nearby integration.

### Performance
- Throttled unsuccessful specialization tooltip probes to once per player per second, reducing repeated mouseover work.
- Added periodic cleanup of expired specialization caches, retry metadata, tooltip probe timestamps and stale inspection unit references.
- Initialized and guarded tooltip probe bookkeeping to prevent nil-table errors.

### Compatibility
- No SavedVariables migration or reset required.

## 3.5.6 - Prevent death-triggered Hidden alerts

### Fixed
- Fixed false "Hidden Detected" notifications when a recently targeted stealth-capable enemy dies and their nameplate disappears.
- Added death-state checks before inferring stealth from nameplate disappearance, including cached death information and target death status where available.
- Preserved the improved Vanish/Prowl detection and existing stealth notification behavior from 3.5.5.

### Compatibility
- No SavedVariables migration or reset required.

## 3.5.5 - Improved stealth and Vanish detection

### Fixed
- Fixed missing stealth notifications when a targeted enemy Rogue vanishes or another stealth-capable enemy disappears from nameplate range.
- Cached visible nameplate player identity, class, guild and GUID before nameplate removal so detection does not rely on an already-invalid unit token.
- Improved recent-target and engagement tracking for disappearance-based hidden alerts.
- Restricted inferred hidden alerts to supported stealth-capable classes and recent observations to reduce false positives from ordinary nameplate loss.
- Preserved existing stealth notifications and Nearby hidden-state integration.

### Compatibility
- No SavedVariables migration or reset required.

## 3.5.4 - Honor overrides Guild KoS

### Changed
- Honored players are exempt from guild-wide KoS alerts even when their guild is listed in Guild KoS.
- Honor takes priority over Guild KoS for the Nearby status and target portrait, showing the green Honor dragon and `[Hon]` tag.
- Personal KoS retains highest priority: an individually KoS-listed player is still treated as KoS even when honored.
- Updating Honor membership refreshes Nearby status without requiring a reload.
- Guild KoS list membership is unchanged; the exemption applies to the honored player only.

### Compatibility
- No SavedVariables migration or reset required.

## 3.5.3 - Honor List and WoW Forever identity consolidation

### Added
- Added an independent Honor List for respected opposing-faction players, with add/remove actions from Nearby and Stats.
- Added Honor indicators in Nearby: a green dragon portrait overlay and `[Hon]` tag, without triggering KoS alerts.
- Added Stats actions to manage Honor membership and add a recorded enemy guild to Guild-KoS.
- Added localized interface text for the Honor feature across all 16 supported locales.

### Fixed
- Fixed missing Honor List class icons by passing resolved class information to the icon renderer.
- Standardized full First Last character identities across KoS, Honor, Nearby, Stats and Attackers lookups.
- Migrated legacy WoW Forever Stats identities where the old `realm` field contained the player's surname, with a separate migration backup.
- Prevented duplicate surnames from appearing when migrated full names were displayed alongside legacy surname fields.
- Prevented unsafe first-name-only Stats merges, preserving separate characters with the same given name.
- Improved full-name matching for class lookups, KoS alerts, portrait indicators, and historical PvP statistics.
- Retained existing saved data and avoided resetting encounter counts, win/loss totals, or tracked lists.

### Compatibility
- SavedVariables migration is automatic; backing up `WTF/Account/.../SavedVariables/KillOnSight.lua` before updating is recommended.
- No manual database reset is required. In-game regression testing remains recommended for legacy data.

<!-- 3.5.2 DEV: Forever legacy name/realm-as-surname schema v2 migration; new SavedVariables snapshot; safe full-identity consolidation. -->

### 3.5.2 – Full-name consolidation (development follow-up)
- Centralised canonical player-name comparison for portrait targets, Stats group filtering, guild detection and database list operations.
- Prevented first-name-only portrait matching from selecting another player with the same given name.
- Retained the existing one-time saved-data migration and its backup; no new destructive conversion is performed.
- Kept existing Honor, KoS and Guild-KoS behaviour and release version unchanged.

<!-- 3.5.2 DEV: Added one-time, backed-up WoW Forever identity migration for KoS, Honor and Stats. Conservative merge; ambiguous first-name entries retained. -->
## 3.5.2 - Honor List, Stats actions and data fixes
- KoS, Guild-KoS, and Honor management tabs now show newest additions first, with stable ordering for entries added in the same second. Existing saved entries retain their original added timestamps.

### Added
- Introduced a separate Honor List tab for tracking respected opposing-faction players independently of KoS and Guild-KoS.
- Added Nearby right-click actions to add or remove players from the Honor List.
- Added a green dragon-style indicator and a compact [Hon] tag for honoured players in Nearby.
- Persisted Honor List entries across sessions and recognised honoured players on subsequent sightings.
- Added Stats selection actions to add/remove a player from the Honor List and add their recorded guild to Guild-KoS.
- Disabled the Guild-KoS action when guild information is unavailable or the guild is already listed.

### Fixed
- Corrected PvP win/loss and encounter attribution to use full WoW Forever character identities, preventing first-name-only Stats records from receiving outcomes.
- Restored target portrait dragon overlays for KoS and Guild-KoS using WoW Forever full-name identity matching; added the green Honor portrait overlay.
- Corrected WoW Forever Stats identity handling to avoid creating duplicate records for the same First Last player.
- Added a Stats migration to consolidate existing duplicate player records when opening Stats, retaining available encounter and player information.
- Restored class colours and class icons for KoS players by resolving class data against full-name Stats records and compatible legacy name keys.
- Prevented Honor List membership alone from triggering KoS alerts.

### Localisation
- Added localisation keys for the Honor List, Nearby actions, Honoured tags/tooltips, and new Stats actions.
- Updated all 16 supported locale files for the new interface text, replacing hardcoded English strings and placeholders.

### Compatibility
- Existing KoS, Guild-KoS, Honor List, and Stats data are retained.
- Stats duplicate consolidation is applied to existing saved records; no manual reset is required.

## 3.5.1 - WoW Forever KoS detection and Nearby identity fixes

### Fixed
- Corrected KoS lookups for WoW Forever characters with First Last names so previously saved KoS players are recognised when seen again.
- Restored KoS status tags in Nearby and KoS alerts when matching players are detected.
- Fixed duplicate Nearby entries caused by different identity keys for the same character, including cases where a second entry appeared after a delayed KoS alert.
- Improved reconciliation of duplicate Nearby records while retaining existing sighting and notification state.

### Compatibility
- No SavedVariables migration required; existing KoS entries are preserved.

## 3.5.0 - Class-aware Hidden detection

### Fixed
- Restricted disappearance-based Hidden inference to Rogues, Druids, and Hunters to reduce false-positive stealth alerts from other classes.
- Prevented unknown-class enemies from triggering inferred Hidden alerts.
- Applied the class restriction to nameplate-removal detection using previously recorded class information.
- Preserved confirmed stealth-aura detection for all classes, including racial abilities such as Shadowmeld.

### Compatibility
- No SavedVariables migration required.
- Inferred Hidden detection remains heuristic and may still produce alerts when eligible classes disappear for reasons other than stealth.

## 3.4.9 - Nearby responsiveness and player announcements

### Added
- Restored the Nearby player right-click Announce submenu from 3.3.0, with Say, Party, Raid, Guild and LocalDefense destinations where available.
- Announcements include available enemy details such as name, level, class, guild, location and KoS status.

### Fixed
- Changed Nearby Announce to prefill the chat input for manual sending, avoiding protected automatic chat sends.\n- Improved Nearby refresh scheduling to reduce uneven or laggy updates.
- Improved Nearby sorting responsiveness for newly detected players while preserving safe mouseover row-order protection and combat behavior.
- Prevented duplicated class text in Nearby player tooltips when specialization information repeats the class name.
- Hardened Nearby GUID handling and sorting-cache maintenance.
- Improved Nearby refresh error visibility.

### Removed
- Removed the unused peer-to-peer Sync module, its addon-message listener, `/kos sync` command, and minimap Sync Now action.
- Removed Sync-specific menu/help translations in all supported locales.
- Stopped generating Sync change-log entries for KoS and guild edits; retained legacy SavedVariables fields for compatibility and did not erase existing KoS data.

### Compatibility
- Preserved existing KoS data, SavedVariables, and Nearby window behavior.
- Retained existing client Interface compatibility declarations pending verification against the exact game build.

## 3.4.8 - WoW Forever name, targeting and KoS list fixes

### Fixed
- Nearby list: clicking a player now targets their full First Last character name on WoW Forever.
- Nearby list: display full First Last names rather than only first names when the surname is available.
- Nearby list: resolve known surnames from Stats and refresh the displayed full name promptly when targeting or detecting a player.
- KoS Players list: show class colours and class icons using matching Stats records, including previously saved KoS entries.
- KoS Players list: display recovered First Last names for older entries where the surname was stored in the Stats realm field.
- KoS Players list: match both legacy first-name keys and newer full-name keys against Stats, including newly added players.

### Compatibility
- Preserve existing KoS entries and encounter statistics without requiring players to be removed and re-added.
- Retain existing SavedVariables and avoid changing standard realm-based behaviour on other WoW clients.

## 3.4.7 - WoW Forever Nearby targeting fix
- Fixed Nearby left-click targeting for Forever two-part character names by using the complete `First Last` name and not treating the surname as a realm.
- WoW Forever: Nearby now displays the full First Last character name, matching Stats and targeting.

## 3.4.6
- updated to work with forever

## 3.4.5

- Added _IsDisabledInstance() hard gate at top of Detector:CheckUnit and OnNameplateRemoved as defense-in-depth against instance detection leaks
- Fixed tainted boolean comparisons from UnitIsUnit, UnitIsPlayer, UnitIsEnemy, UnitIsFriend, UnitCanAttack
- Rewrote IsInPvEInstance as single pcall block to catch tainted inInstance booleans

## 3.4.4

- Fixed TOC

## 3.4.3

- Fixed _ValidPlayerGUID taint errors caused by pcall(tostring) not actually untainting secret strings; all comparisons now wrapped in pcall(function() ... end)
- Hardened remaining bare instType comparisons in Core.lua and Portrait.lua

## 3.4.2

- Fixed Detector still firing inside Delves via UNIT_AURA/spellcast events that bypassed the instance gate
- Fixed tainted string comparisons in Detector (UnitName, UnitFullName, GetGuildInfo, UnitGUID) causing "attempt to compare local 'name'" errors in protected instances

## 3.4.1

### Fixed
- Tainted GUID/instance-type comparisons in NearbyFrame causing "attempt to compare local 'guid'" errors inside Delves by wrapping IsInInstance and UnitGUID checks in pcall.

## 3.4.0

### Fixed
- `Database.lua` `_StatsKey`: cached `name:match()` result to avoid evaluating the same pattern twice (backport from Classic v3.2.5)
- `Notifier.lua`: removed excessive blank lines between `_Print` and `IsInGoblinTown`
- `NearbyFrame.lua`: fixed inconsistent nil guard on modifier key check (Shift/Ctrl/Alt) in row click handler

## 3.3.9
- Fixed bug where detector was still active in delves

## 3.3.8

### Changed
- Restructured project: all modules moved into a dedicated `Modules/` folder for cleaner organisation.
- Libraries now load via a single `Libs/embeds.xml` instead of individual file entries in the TOC.

### Fixed
- Removed redundant double-export of `_G.KillOnSight_Core` at the end of Core.lua.

### Notes
- No gameplay, SavedVariables, or API changes — this is a project-structure and housekeeping release.
- `Midnight_Init.lua` remains in the addon root as the pre-module bootstrap.
- Load order is unchanged; all global captures verified correct.

## 3.3.7
- Fix: Prevent nil realmDB errors by lazily initializing database state when accessed early (DB:GetData / DB:GetProfile)

## 3.3.6

### Fixed
- Fix: Localized the battleground/arena "Nearby disabled" notice (new L.NEARBY_DISABLED_INSTANCE)
- Fix: Prevent UI taint and ADDON_ACTION_BLOCKED errors by deferring layout updates during combat
- Fix: Safe handling of frame positioning (SetPoint / ClearAllPoints) in combat lockdown
- Improvement: Centralized deferred execution system for combat-safe UI updates

## v3.3.5

### Changed
- Midnight version is now **Retail-only (Mainline)**.
- Removed all Classic-era compatibility code and conditional branches.
- Simplified multiple modules by eliminating `IS_RETAIL` checks and fallback logic.
- Replaced dependency on Core helper with a local `IsGroupOrSelfByName()` implementation in `Midnight_Stats.lua`.

### Fixed
- Fixed **Nearby frame lock state not persisting** due to incorrect saved variable key.
- Fixed **Options UI lock checkbox** not matching actual lock variable (`nearbyFrameLocked`).
- Fixed **localization bug** caused by `GetLocale()` shadowing locale table (affected KoS/Guild-KoS detection).
- Improved **font fallback handling** to prevent empty chat messages and provide proper warning output.

## v3.3.4

### Added
- Nearby list right-click option **"Copy Name"**
- Copy popup with auto-focus and pre-selected text for quick Ctrl+C copying

### Retail
- Improved PvE instance suppression to fully disable detector inside Delves
- Prevented Retail secret-string errors when inside instanced PvE content


## v3.3.3

### Fixed
 - Update Sync funtion
 
## v3.3.2

### Added
- Nearby: New Options slider to limit --max visible rows before scrolling-- (default --20--, adjustable --5–20--).

## v3.3.1

### Fixed
- Stats --Seen-- count now increments correctly when players timeout or are re-encountered from Nearby.
- Fixed encounter resolution not firing when Nearby entries expired or were cleared.
- Resolved Lua errors:
  - GUI.lua missing `end` near EOF.
  - NearbyFrame.lua unexpected `\` symbol.
- Fixed Nearby frame incorrectly rendering certain special characters (e.g. `ß`) when using Avantgarde font.

### Improved
- Added smart font fallback for glyphs not supported by Avantgarde to keep names rendering correctly.
- Nearby display now stays visually consistent with Tooltip and Target frame name rendering.

## Version 3.3.0

### Added

- Profile system for Options (create, rename, edit).
- Account-wide KoS database shared across all characters and realms.
- Improved realm detection for cross-realm players.
- UTF-8 name handling for special characters in Nearby and Stats.
- Instant Options UI update when switching profiles.

### Improvements

- Nearby tooltip consistency with Stats data.
- Default Nearby background opacity set to 60% for new/reset profiles.
- Localization-friendly UI labels.

## Version 3.2.9

### Added

- Added Faction color to nearby tooltip and faction to stats.
- Store --realm-- in stats and display players as `Name-Realm` on Stats page.
- New --Nearby Background-- slider with profile persistence.
- Blizzard-style slider layout for Nearby Scale / Background.

### Changed

- Reworked Nearby sliders to match Name Size layout (label + value + slider).
- Converted UI text to locale keys:

  - `L.UI_NEARBY_SCALE`
  - `L.UI_NEARBY_BACKGROUND`
- Cleaned locale strings (removed debug text like “0=invisible”).

### Fixed

- Removed Realm: heading from tooltip
- Fixed font chat message spam

## Version 3.2.8

### Nearby Frame – Dynamic Auto Width

- Reworked auto-width system for improved reliability on Retail clients.
- Nearby frame now measures text using an unconstrained internal FontString to correctly expand for long entries.
- Faster, smoother width animation for more responsive resizing.
- Disabled text wrapping so entries remain on a single line.

### Combat Safety Fixes

- Fixed `ADDON_ACTION_BLOCKED` error caused by resizing the Nearby frame during combat.
- Nearby list --continues updating in combat-- so new enemies appear instantly.
- Frame resizing and re-sorting are safely deferred until combat ends.
- Pending width updates apply automatically on `PLAYER_REGEN_ENABLED`.

### Behaviour Improvements

- Prevented animation loop from attempting width updates during combat lockdown.
- Improved refresh flow so spec updates and new sightings do not cause protected calls.
- Stabilised Nearby updates in battlegrounds and high-combat environments.

### Internal

- Refactored NearbyFrame width calculation and update flow.
- Added safer handling for width animation and refresh queues.
- General cleanup to reduce taint risk on Retail UI.


## Version 3.2.7

### Nearby Frame Improvements

- Added --dynamic auto-width-- for Nearby list.
- Nearby frame now expands to fit the longest visible entry on a single line.
- Disabled text wrapping to prevent multi-line entries.
- Added smooth width animation with significantly faster expansion speed.
- Improved resize responsiveness when specs or fonts update.

### Performance & Behaviour

- Optimised width animation using dynamic speed scaling (fast expand, smooth settle).
- Reduced micro-resize jitter when multiple players update at once.
- Improved refresh handling after spec cache updates.

### Inspect / Spec Handling

- Improved inspect cache behaviour.
- Pre-warm inspect cache when Nearby entries appear (lightweight throttle).
- Prevent repeated inspect requests once a player spec is known.
- Faster tooltip spec updates.

### Font Handling

- Fixed issue where font selection required size change to apply.
- Font updates now apply instantly without blanking Nearby entries.
- Improved stability when switching fonts while players are visible.

### Internal

- Cleaned up NearbyFrame update flow.
- Reduced refresh lag caused by queued timers.
- General code refactor for smoother UI updates.

## v3.2.6

### Fixed

- Retail War Mode: specialization detection from tooltip now validates spec against the unit’s class to prevent incorrect specs appearing.
- Battlegrounds / instances: prevented “ADDON_ACTION_BLOCKED” errors caused by SetShown() during combat lockdown.
- Nearby frame visibility changes are now safely deferred until combat ends.
- Portrait.lua hardened against Blizzard protected “secret” values to prevent dragon icons appearing on all enemies in BGs.
- Disabled Nearby-related spec / portrait logic in instances where Nearby is suppressed.
- Errors caused by comparing protected GUID values in battlegrounds.
- Instance suppression now runs before GUID handling to prevent crashes.
- Nameplate spec system throwing “table index is secret” errors in BGs and instances.
- Retail inspect helpers running when Nearby should be disabled.

### Improved

- War Mode specialization detection using Blizzard tooltip data.
- Tooltip no longer shows “Inspecting...” unless an inspect is actually pending.
- War Mode specialization updates without requiring inspect requests.
- Prevented specs getting stuck on “Inspecting...”.

## v3.2.5

### Fixed

- Bug on instance enter

## v3.2.4

### Added

- Added Avantgarde font option (LibSharedMedia registration).

### Improved

- Retail inspect system rewritten for stability.
- Specs now queue from target and nameplates.
- Fixed Inspecting... getting stuck due to stale unit tokens.
- Added heartbeat + timeout recovery for inspect queue.

## 3.2.3

### Changed

- Core: consolidated GUI refresh debouncing to allow immediate and deferred updates without clobbering each other.
- Detector: added TTL cleanup for stealth/visibility state tables to prevent long-session buildup.
- Sync: switched to addon metadata version and safer percent-encoding for payload values.
- Minimap/Notifier: removed duplicate dropdown helper and unused anti-spam stub.

## 3.2.2

### Added

- Retail: pre-warm specialization inspect cache for new Nearby entries using a lightweight throttled queue.
- Retail: internal spec cache/backoff to avoid repeated inspect requests for the same player in crowded areas.

### Changed

- Retail: rewritten Inspect queue now prefers cached specs, tracks last-known unit tokens per GUID, and refreshes tooltips immediately on INSPECT_READY.

## 3.2.1

### Changed

- Retail: rewrote Nearby specialization inspection flow to update tooltips immediately when spec data is already cached.
- Retail: INSPECT_READY now updates the currently-hovered tooltip without requiring mouse-off/mouse-over.

### Fixed

- Retail: improved inspect unit resolution by caching last-known unit tokens and re-resolving via mouseover/target/focus/nameplates.
- Retail: reduced cases where spec would only appear after re-hovering.

## 3.2.0

### Added

- Nameplate scanning added for specialization inspect detection.
- Localized "Inspecting..." tooltip loading text.

### Fixed

- Combat lockdown ADDON_ACTION_BLOCKED issues with Nearby frame.
- Tooltip locale key showing instead of translated text.
- Lua syntax error in NearbyFrame.lua from nameplate inspect logic.

## 3.1.9

### Added

- Nearby tooltip now shows class (colored) and specialization (Retail via Inspect).
- Retail: automatic specialization detection for Nearby entries using INSPECT_READY.

## 3.1.8

### Added

- Added Nearby Name Font dropdown to the Options panel.
- Added Nearby Name Size slider to adjust player name text in the Nearby list.

  - Embedded LibSharedMedia-3.0 for expanded font support and automatic font detection.
- Added full localisation for:

  - Nearby name font
  - Nearby name size
  - across all supported game locales.

## 3.1.7

### Fixed

- Retail: ensure open-world win/loss stats credit when tracking targets or mouseover enemies.

## 3.1.6

### Fixed

- Retail: avoid UnitAura fallback in stealth checks to prevent AuraUtil secret-value errors.

## 3.1.5

### Fixed

- Nearby: avoid protected SetAttribute calls while clearing rows during combat.

## 3.1.4

### Fixed

- Nearby: pull full UnitFullName realm data so tooltips show realms when available.

## 3.1.3

### Fixed

- Nearby: avoid protected EnableMouse calls in combat to prevent action-blocked errors.

## 3.1.2

### Fixed

- Nearby: show realm name in the tooltip and keep click-to-target working for cross-realm players.

## 3.1.1

### Fixed

- Restored stealth inference on nameplate removal by passing the correct unit token and GUID.
- Prevented protected layout calls in combat by deferring Nearby minimal-mode layout changes until combat ends.
- Prevented protected SetHeight calls in combat by deferring Nearby frame height updates until combat ends.
- Restored Retail engagement tracking queuing for battleground win attribution.
- Allowed KoS portrait rings in battlegrounds and arenas (no suppression for KoS/Guild targets).
- Avoided Nearby menu errors by falling back when EasyMenu is unavailable.
- Fixed Nearby "Clear list" to fully reset cached entries.

## 3.1.0

### Fixed

- Removed a global `EasyMenu` shim that conflicted with other addons.
- Fixed an issue where RestedXP Guide menus were duplicated or replaced by KillOnSight entries.
- Improved compatibility with addons that rely on Blizzard’s native dropdown menu handling.

## 3.0.9 (Retail / Midnight 12.0.0)

### Stability & Crash Fixes

- Fixed multiple Retail 12.0.0 crashes caused by Blizzard returning protected
  --“secret values”-- for unit names.
- Hardened all nameplate removal handling to safely normalize unit names
  without string comparisons or method calls on protected values.
- Fixed boolean-test crashes caused by protected return values from
  `UnitTargetsPlayer()` and combat-window checks.

### Instance Safety

- Disabled Nearby / Detector processing inside:

  - Battlegrounds
  - Arenas
  - Dungeons (including Mythic+)
  - Raids
  - Scenarios
- Prevents Retail 12.x API edge cases and taint during instanced content.
- Nearby list is automatically cleared and hidden when entering instances.

### Data Handling

- Improved Retail name handling using `pcall` + `tostring` normalization.
- No changes to SavedVariables structure.
- No data loss or destructive behavior introduced.

---

## Version 3.0.8 (Retail Midnight)

- --Disable Nearby detector on Retail--

  - Prevents repeated forbidden-action errors and UI lockouts
  - Portraits no lonher show on KoS targets in BG and stats no longer log in BG due to blizzard API changes

## Version 3.0.7 (Retail Midnight Stability Update)

### 🚀 Retail (Patch 12.0 / Midnight)

- --Removed COMBAT_LOG_EVENT_UNFILTERED usage on Retail--

  - Prevents repeated forbidden-action errors and UI lockouts
  - Retail now uses unit-scoped and nameplate-based detection only
- --Nearby detection reworked for Retail--

  - Uses `NAME_PLATE_UNIT_ADDED`, target, and mouseover
  - Added --distance filtering-- to prevent far-range nameplates from flooding Nearby
- --Enemy Nameplates requirement handling--

  - When enemy nameplates are disabled:

    - Nearby switches to a limited mode (target/mouseover only)
    - A --localized warning-- is shown (includes “press V” shortcut)
  - Warning is shown --after sync messages-- for better UX
- --Attackers list disabled on Retail--

  - Removed from UI and options
  - Prevents misleading or unverifiable attacker data without combat log access

### 🛡️ Notification & Zone Rules

- --Sanctuary zones now fully respected--

  - KoS and Guild notifications no longer fire in sanctuaries

### 🌍 Localization

- Added new locale key:

  - `RETAIL_NEARBY_LIMITED_NAMEPLATES_OFF`
- Implemented across --all supported languages-- with native translations
- Removed hardcoded English warnings

### 🔧 Stability & Compatibility

- Updated embedded libraries where required to avoid BugSack/BugGrabber dependency issues

### 🧹 UI / Cleanup

- --Removed Stealth detection options from the UI--

  - Blizzard API changes in 12.0.x prevent reliable stealth detection
  - Stealth options are now fully hidden to avoid confusion

### ⚙️ Technical / Internal

- Removed reliance on deprecated or restricted combat log behavior
- Reduced unnecessary sorting and refresh work for better performance
- Improved Nearby list stability in combat-restricted environments

### Notes

Retail behavior intentionally differs from Classic-era clients due to Blizzard API changes in Patch 12.0.X Nearby detection on Retail requires --enemy nameplates enabled-- for full functionality.
Stealth alerts are not available in Retail 12.0.x due to Blizzard API restrictions.
This is a design limitation, not an addon bug.

## 3.0.6

### Fixed

- Deferred guild resolution (Spy-style): guild names now populate reliably for Nearby, Attackers, and Stats once the data becomes available (target/mouseover/nameplates)

- Attackers UI now refreshes automatically when guild info is enriched

- Fixed Nearby list click-to-target reliability, especially in battlegrounds (e.g. Alterac Valley).

  - Secure targeting attributes are now consistent and no longer desync during combat.
  - Clicking a player name now targets the correct unit reliably.

- Fixed KoS / Guild alert spam caused by repeated aura, combat log, and visibility updates.

  - KoS and Guild alerts (sound, screen flash, chat announce) now trigger --only once per player while they remain in the Nearby list--.
  - Alerts reset only after the player fully leaves the Nearby list and is seen again.

### Added

- Optional --Notes-- column on the KoS tab

  - Clickable note icon per entry (dimmed when empty)
  - Mouseover shows full note text in a wrapped, scrollable tooltip
  - Click opens a small editor to create/edit/clear notes
  - Notes are stored as `reason` in SavedVariables (Spy imports show here automatically)

### Changed

- `/kos importspy` now refreshes the KoS list immediately
- `/kos importspy` prints a message even when no new entries are found

### Notes

- Notes are metadata only and do not change KoS/Guild detection

---

## 3.0.5

### Added

- Added --Spy KoS import support--

  - New slash command: `/kos importspy`
  - Imports Kill-on-Sight entries from Spy’s SavedVariables
  - Automatically skips entries already present in KillOnSight
  - Safe to disable Spy after import
- Imported metadata (such as Spy “reason”) is stored safely and ignored by core KoS logic

### Notes

- Spy must be enabled and loaded at least once before importing
- No changes to KillOnSight KoS/Guild detection or behavior

---

## 3.0.4

### Fixed

- NPC --rare, rare elite, elite, and world boss-- targets now always display their dragon indicators
- Corrected client detection so Classic-era clients use proper target-frame handling
- Ensured Retail and Classic use appropriate visual paths without conflict

### Notes

- Player KoS and Guild behavior is unchanged
- This fix applies across Retail, Classic Era, TBC Anniversary, Wrath, and Titan-Reforged

---

## 3.0.3

### Added

- Full localization support for all major languages
- Shortened tooltip strings to prevent overflow on non-English clients
- Added TOC localization metadata

### Fixed

- Retail fallback handling for target frames
- Minor UI consistency issues across versions

---

## 3.0.2

### Fixed

- Cross-version targeting fallback logic
- Sanctuary zone handling for Nearby list
- Stability and performance improvements

---

## 3.0.1

### Added

- Retail target-frame support with safe fallbacks
- Improved stealth detection handling
- Performance optimizations and throttling improvements

