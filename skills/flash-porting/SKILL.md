---
name: flash-porting
description: Port Ninja Kita Flash features to Phaser and TypeScript using bounded SQLite asset search, cached class or method extraction, Ruffle observations, and feature checkpoints. Use for the native port and its evidence retrieval, not unrelated legacy deployment or license patches.
---

# Flash porting

Start from the relevant file in `porting/checkpoints/` and its listed references. The first slice is `npc-first-quest.json`; combat continuation is `sunflower.json`; animation work starts at `animations.json`. Treat the `status` and unverified items as evidence boundaries, not assumptions that the whole game has been ported.

Use `python3 tools/porting/catalog.py` from the repo root:

- `index`: build/refresh metadata in SQLite outside the model context. Rebuild after changing source inventories; the database is a generated local cache.
- `search 'npc dialog' --limit 5`: get total matches and a few paths, Git object IDs, sizes, and known dependency facts. Narrow the query before increasing output.
- `logic tools/local/as3/GameUI/AsUILogic/Task/_ok3453.as --method _kr2754 --limit 70`: retrieve the specific cached method. Full output stays on disk; SHA-256 is the working-file cache key. Git IDs refer to the indexed Git object, not a modified working file.
- `extract path/to/file.swf --class package.ClassName`: use only when a referenced class is missing. Cache keys include file content, tool hash/version, class, and extraction kind. Never start with a repository-wide decompile. Use `--kind image` for one identified SWF's images.
- `logs tools/local/state/interactive-browser.log --limit 6`: summarize relevant events/errors with a link to the full local log. Prefer the checked-in observations when the runtime log is unavailable.

Read [retrieval.md](references/retrieval.md) for asset provenance, tool cache, and missing-cache handling. Consult `porting/observations/ruffle-first-quest.json` for already verified behavior before starting Ruffle. `tools/local/as3` contains reviewed legacy compatibility code; it is a reference, not a Phaser implementation to copy wholesale.

Implement and test one feature boundary at a time. Keep transitions/rewards in typed domain state, separate from rendering. Use native DOM controls for dialogue/actions; the legacy frame-skin click interception does not need to be recreated. Keep prototype browser saves distinct from the original database.

Before handing off, update the feature checkpoint with exact source paths/hashes, decisions, tests actually run, artifact/log paths, and remaining work. Preserve the distinction between legacy observations and prototype simulations. For the next session, return the checkpoint plus only the references required by the next feature.

For sprite work, read `porting/animations.json` and run `python3 tools/porting/build_animations.py`. Reuse its cached, selected timelines; do not export every motion. See the timeline selection caveat in the retrieval reference.
