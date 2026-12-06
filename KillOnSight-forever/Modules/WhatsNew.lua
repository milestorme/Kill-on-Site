-- Generated from CHANGELOG.md by Tools/generate_whats_new.py. Do not edit by hand.
_G.KillOnSight_WhatsNew = {
  version = "4.1.3",
  body = "Added:\n\n• Added a Place Bounty button to the player KoS list in Options, opening the existing bounty dialog with the selected player prefilled.\n\n• Keep the action disabled without a valid selection, clear stale selections, and validate the selected player using full First Last identity rules.\n\nFixed:\n\n• Completed a localisation key audit across all 16 included locales, filling missing bounty, synchronisation, Revenge and selection messages.\n\n• Removed redundant localisation assignments and checked translation keys and format placeholders for consistency.\n\n• Localised the Stats share selection warning using the existing selection message.\n\nCompatibility:\n\n• Retained existing bounty data preservation, SavedVariables, guild synchronisation and communication protocol. No new polling or recurring processing.",
}
