# Developer checkpoint v1

The test world ID is test_ followed by the seed in decimal, using n for a negative sign. One slot pair per ID lives under `user://islands/<id>/`. No world catalog is required. The Lab snapshot is unrelated.

1. Open a private work-PID-timestamp.sqlite file, copying the verified active database for restore. Native VoxelStreamSQLite caches writes and stores compressed changed 16³ blocks including SDF, packed IDs, weights and derived LOD blocks. Unchanged terrain regenerates. Key caching stays off. Private work files are disposable and stale Linux process files are removed on later opens.
2. F5 freezes movement and editing, waits for quiet frames, requests save_modified_blocks, checks completion and abort, then flushes the native stream. Copy the database to the inactive a.sqlite or b.sqlite and verify SHA-256.
3. Write pending, flush, close and rename to manifest in the same directory. The first 64 ASCII characters encode SHA-256 over the hex text of the remaining bytes. Those bytes are a Godot binary Variant array with format, ID, world metadata, slot filename, database digest and pose. Metadata is [configuration version, synthetic, generator version, seed, AABB, spacing, data edge, registry version]. Pose holds position, body Euler rotation and local camera Euler rotation as Vector3 values. Engine precision and rotation order apply.
4. Ignore pending on load. Validate checksums and metadata before offering the file to SQLite. Refuse damaged or incompatible checkpoints, including on attempted replacement. Back up the folder for manual recovery. A valid previous manifest continues to point to its original slot if publication is interrupted. An unsafe pose can fall back to a surface relocation.

Block replacement trades extra bytes for scattered changes against bounded restoration work per block and direct native streaming. Sample overrides would require merge, indexing and LOD rebuilding. Historical brush replay scales with edit count. Whole-database copy and hashing here scale with modified data and can stall large saves. Plan incremental revisions before shipping. This is single-writer local development storage. There is no concurrent-writer lock, directory fsync, automatic rollback of later corruption, migration, or native flush error return. Checksums detect damage and provide no authentication. Only load trusted local worlds. Save before switching scenes or quitting.

## Generated islands

The Stage 3A catalog scans only `isle_` directories, with 16 random bytes encoded in hex. Every new exploration gets its own ID even when the same plan is reused. An island extends the v1 configuration array with the name, resolved seven settings, geography summary including accepted attempt and adjusted tendencies, chosen landing index and candidate records. Its generator fields are `salish`, version 1. Metadata size is bounded by a 64 KiB manifest limit. Existing synthetic v2 metadata is unchanged.

Catalog reads verify the manifest checksum, ID, slot and schema before listing. The load worker regenerates the deterministic plan only for supported versions. The normal checkpoint open path compares full metadata and verifies database bytes before restoration. Publication still uses alternating SQLite slots and a manifest rename. The UTC date uses manifest modification time. The 88 px original map thumbnail is a disposable cache written after publication. Missing thumbnails do not invalidate committed data. Catalog and restore are single-writer local operations. Save explicitly before closing.

Salish v2 keeps the array indices and SQLite contract. Index 2 identifies the generator, index 3 the world seed, index 9 the 16 resolved tendencies and index 10 the accepted geography including coast_seed, geo_seed, strike and anchor. Both domain seeds may differ from the world seed. The RNG derives the rest. The catalog checks version and settings length together, rebuilds v1 with Plan or v2 with Geology and retains the full metadata comparison. Resaving a v1 plan writes v1. No migration runs. See [generation](GEOLOGICAL_GENERATION.md).

## Salish v3

The v3 configuration keeps 13 fields, with 22 resolved settings at index 9 and integer hydro_seed alongside coast_seed and geo_seed at index 10. The catalog dispatches by stored version. A seventh outer manifest entry holds a packed suppression bitset in deterministic water quad order, covered by the existing digest and publication rename. A bit of one hides the original quad. Session edits do not alter the plan. V1, v2 and synthetic writes retain the original six entries. Oversized manifests fail publication. See [freshwater](FRESHWATER.md).

## Stage 3D

Salish v4 retains the 13 metadata fields and the v3 seven-entry manifest with suppression bits. The generator number at index 2 is 4, index 9 contains 34 resolved controls and index 10 adds character_seed beside the other three keys. Metadata includes proposal and accepted controls. The loader dispatches explicitly by version, regenerates with those inputs, compares configuration and checks the database before restoring pose and changes. V1, v2 and v3 retain their generator and manifest rules. [Recipes](GENERATION_RECIPES.md) are separate JSON files and carry no playable identity or edits.

## Stage 4C

Salish v5 stores 5 at configuration index 2. Its remaining metadata layout, water bits, commit protocol and database format are unchanged from v4. Use the stored generator for loading. The same plan and seed can produce different unedited voxels between v4 and v5. Applying an old sparse database to the newer field would corrupt the meaning of edits. V5 reconstructs independent rocks from candidate IDs and [restored support](ROCK_EDITING.md). The stream and temporary F8 controls are absent from the manifest.
