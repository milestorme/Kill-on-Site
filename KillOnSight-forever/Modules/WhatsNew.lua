-- Generated from CHANGELOG.md by Tools/generate_whats_new.py. Do not edit by hand.
_G.KillOnSight_WhatsNew = {
  version = "4.0.7",
  body = "Fixed:\n• Queue public /say callouts for Sap, Polymorph, and Banish until the next keyboard input instead of sending directly from the aura event, addressing protected chat errors in Forever.\n\n• Recheck the active crowd-control aura before sending; discard expired or unconfirmed callouts and prevent duplicate announcements for the same active control.\n\n• Preserve public announcements for nearby friendly players without requiring them to install KillOnSight, while retaining instance restrictions and normal keyboard input propagation.\n\n• Use event-driven aura detection without adding background polling.",
}
