# Battleground validation (4.1.6)

Run `lua Tools/test_battleground.lua .` from the addon root. The mock suite checks public/secret values, scoreboard classes, late arrivals, class conflicts, row retention, position, resize, visibility, list edits and mouseover throttling. Mock tests do not reproduce Blizzard protected-frame taint or measure live CPU.

`/kosbg report` prints basic counters. `/kosbg debug on` enables detailed event counters; `/kosbg debug off` disables them. Diagnostic output is intentionally in English for support.
