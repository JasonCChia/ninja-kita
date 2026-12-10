# Ninja Kita workspace

For the Phaser/TypeScript port, asset retrieval, Flash logic extraction, or porting checkpoints, read `skills/flash-porting/SKILL.md` first. Use its catalog commands instead of dumping repository file lists or entire decompiled classes.

The native prototype lives in `native/`; legacy server tools remain in `tools/local/`. Native browser tests use port 18120 and do not need the Wine/MariaDB stack. Keep legacy services stopped unless the user requests testing them.

Feature provenance and handoffs live in `porting/`. Distinguish observed legacy behavior, prototype decisions, and behavior still unverified; do not describe the local battle simulation as a port of the Java combat engine.
