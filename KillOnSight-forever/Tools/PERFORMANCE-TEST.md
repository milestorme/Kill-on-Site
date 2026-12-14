# KillOnSight 4.1.5 – performance validation

The 4.1.5 release includes the 4.1.4 sync performance work plus the tracking and sync reliability fixes described in CHANGELOG.md.

The release version is bumped to 4.1.5; SavedVariables schema and bounty wire prefix/format remain unchanged.

- Deferred, deduplicated incoming guild queue: up to 16 messages per slice, with an approximately 0.8 ms dispatch budget checked between messages; 8,192 pending-message cap with recovery sync on overflow. Heavy individual calls and the final derived-state rebuild can exceed the budget.
- Pause incoming processing and bulk refreshes during combat/restricted instances; resume on eligible events.
- Batch historical decision/dependency rebuilds, preserving synchronous live decision/withdrawal processing within each slice.
- Debounce guild roster events; do not rebuild historical records for ordinary roster status changes. Keep legacy officer authorization recovery.
- Bound historical outgoing queue preparation, coalesce concurrent replay requests, suppress duplicate parsing/encoding, and cache target keys and local revenge identity.
- Throttle sync-related UI updates; keep the legacy guild broadcast protocol and send throttle. No record pruning or database migration added.
- Optional /kos perf on, /kos perf, /kos perf reset, /kos perf off. Timings in milliseconds; nested methods overlap, so do not add their totals together. Profiling off by default.

Standalone Lua tests included the bounty regression, performance, and tracking/sync suites. In the controlled test, 64 historical decisions required 4 rebuilds; 50 roster events triggered 1 scan; 128 offline records were examined in 6 bounded replay slices. In-game CPU and actual guild transport are not measured by these tests.

Run from the addon directory using a standalone Lua interpreter or texlua:

```sh
texlua Tools/test_bounty_regressions.lua .
texlua Tools/test_bounty_performance.lua .
texlua Tools/test_tracking_sync.lua .
```
