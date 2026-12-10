# Retrieval and cache boundaries

`tools/porting/state/assets.sqlite` indexes tracked paths and non-ignored untracked files. Its Git blob values come from the Git index. A modified file needs the SHA-256 reported by `logic` or `extract`; do not use a Git object ID as a current-content hash without checking it.

`porting/assets.json` records the native subset's output hashes, original paths/Git IDs/content hashes, and extraction method. Run `python3 tools/porting/verify_assets.py` before changing curated assets. The SQLite dependency table records these explicit relationships; an empty dependency list means unknown, not dependency-free.

Cached JPEXS output lives under `tools/porting/state/extractions/`, keyed by SWF content and JAR hash as well as class and kind. Full logs stay there. The tool is deliberately limited to a selected class or one file's images and a bounded Java heap/CPU count. Existing binary cache and logs are ignored by Git; a new clone can reuse committed native assets and reviewed AS3 without installing a decompiler.

When extraction is necessary, use the local JPEXS 26.6.0 JAR at `tools/local/vendor/ffdec/ffdec.jar`, or pass an available JAR with `--ffdec`. If missing, report the exact missing tool and obtain/install that specific version only as needed. Do not compensate by scanning/decompiling thousands of files. Record the resulting source hash and tool version in the checkpoint.

The native build uses only the curated files under `native/public/assets`; no SWF, Ruffle, DLL, Wine, or database is needed to run that prototype. Its Sunflower replay is a deterministic fixture. Reproducing Java combat requires a separate, evidence-backed feature: inputs, turn ordering, skill rules, server messages, and persistence are not established by a visually similar animation.

## Original animation frames

`python3 tools/porting/catalog.py extract path/to/motion.swf --kind sprite --symbol 12 --frames 11` exports one selected primary timeline. JPEXS needs `-selectid ID -select ID:1-N -sublength 1`: increasing sublength alone can export repeated primary frame 1. Verify both frame count and distinct image hashes. The recipe version, symbol, and frame count are in the cache key.

`python3 tools/porting/build_animations.py` regenerates the committed atlas from `porting/animations.json`, requires Pillow and the local JPEXS jar, and rejects clips with too few unique images. Generated PNG/JSON assets let players run the native app without Java or Python. Source/tool hashes and clip counts are recorded in the atlas/asset manifest. Start from `porting/checkpoints/animations.json`; inspect only missing references.
