# RemoPilot 1.4.37 for macOS

- Fixed a recovery loop for requests that never reached the Agent. Existing acknowledged receipts retain their original request IDs and execution evidence.
- Task retention now removes retained inputs when their run is pruned. Audit sync resumes when a session's primary recording Mac becomes ready.
- Fixed cleanup for completed recording workers, Chrome requests that time out, and expired window snapshots. A timed-out browser write keeps its recovery evidence.
- Reduced background refresh work and improved the performance of long histories. The app now recovers from stalled status queries and restarts eligible desktop helpers safely.
- Signed and notarized DMG installers are available for Apple Silicon and Intel Macs.
