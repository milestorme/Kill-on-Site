-- Generated from CHANGELOG.md by Tools/generate_whats_new.py. Do not edit by hand.
_G.KillOnSight_WhatsNew = {
  version = "4.1.5",
  body = "Fixed:\n\n• Preserve the confirmed victim GUID when no cached engagement is available, so valid combat-log kills can still update Stats, bounty progress and Revenge.\n\n• Attribute a loss only when the killer can be identified from the death recap or encounter GUID. Leave ambiguous deaths unassigned instead of crediting the most recently observed player.\n\n• Prevent duplicate kill credit and discard expired engagement observations before they can affect later outcomes.\n\n• Retry failed guild bounty transmissions a bounded number of times while retaining the queued update.\n\nImproved:\n\n• Resolve kill and loss records through direct player GUIDs to avoid mismatches when names repeat or change display format.\n\nCompatibility:\n\n• Preserve existing SavedVariables and the guild bounty wire format. No migration is required.",
}
