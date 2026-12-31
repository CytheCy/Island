# Portable island recipes

Use Save recipe on a finished chart before entering the world. Recipes lists thumbnails and names. Edit the name and choose Rename or Duplicate. Load regenerates the chart. Export and Import use a JSON file picker. The library lives at `user://recipes/` under random identifiers, separate from playable SQLite checkpoints. No current player pose, buildings or edited terrain are included.

Format 1 is UTF-8 JSON up to 98,304 bytes. Required keys are generator `salish`, version 4 or 5, format 1, name (1–32 characters), signed 32-bit seed, domains (coast, geology, water, character), 34 resolved settings in [control order](GENERATION_CONTROLS.md), 38 Boolean locks (four domains then 34 settings), zero-based site, summary, chart and thumbnail. Thumbnail encodes 112×112 row-major RGB8 in base64. Chart is the SHA-256 hex digest of the lowercase hex text of the default 512² RGB8 chart. It detects reproduction drift and does not authenticate the author.

Load validates types, ranges, lengths and version before generation. It checks the landing and recomputed chart before replacing history. Unsupported or malformed inputs cannot open a world. The import parser uses JSON and bounded raw RGB data without executable objects or resource paths. Full-precision numeric export supports same-engine reproduction. Loaded recipes show explicit values. Clear a slider to Auto to resume seeded changes. Lock flags apply to subsequent rerolls. Seed and resolved inputs reproduce geography independently of the recipe name.

Run `./tests/character.sh` for separate writer and reader processes, reference terrain and quad comparison, malformed data, domain tests and controls. A further process regenerates all [nine example recipes](ISLAND_DIVERSITY_SURVEY.md#reproduce-interesting-islands) and checks their chart digests and primary sites. Use isolated test data homes for automation.

New charts use version 5. A version 4 import regenerates version 4. Both share the planner and can have identical chart digests. The version selects the native field and determines whether the independent rock stream is active. Export preserves the current chart’s generator.
