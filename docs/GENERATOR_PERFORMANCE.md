# Generator performance · Stage 4C.2

## Fidelity gate

The same [probe](../tests/world/field.gd) ran before and after the production changes. It writes raw decompressed SDF, packed indices and packed weights in that order. Two complete streams compared equal with `cmp`, 2,483 blocks and 111,080,634 bytes each. The reference SHA-256 is `9547ce0703f4faba59c0500b1ba6749c98309073ad99fb1f2b2c2b926f71fbc9`. Use the same official Linux engine and extension. For a future change, from the checkout root run the first command before editing and the rest afterwards.

```sh
./run.sh --headless -s tests/world/field.gd -- reference
./run.sh --headless -s tests/world/field.gd -- candidate
cmp benchmarks/world/reference.bin benchmarks/world/candidate.bin
./run.sh --headless -s tests/rock_probe.gd -- 845305 845310 158 845306 845643 845571
./run.sh --headless -s tests/world/field_cost.gd
```

The probe uses the actual v1–v5 planner classes. All five cover 155 and 158. V4 and v5 add 845305, 845306, 845310, 845530, 845571, 845643 and the two difficult ascent seeds 845626 and 723520. Aligned 16³ samples overlap displaced 17³ samples across LOD0–5. The 35³ LOD0 samples include cliffs, harbor, summit, available creek and pond anchors, the 845305 tunnel site, signed coordinates, air and deep solid. The separate rock probe checks adjacent near-surface samples within one version. The byte comparison checks like requests across builds, including clipped values. Different request footprints need not clip far SDF identically.

A rejected experiment populated resistance and freedom for the full regional grid. `plan.cells` contains land only. The trial changed 4,762 bytes beginning at byte 67,048,261. Both field and rendering setup retain the original land mask. The accepted change borrows typed packed arrays outside the loop and replaces repeated modulo in the fixed 1024² water interpolation with exact power-of-two wrapping. The existing flat-index wrap and intermediate float32 rounding are preserved. No seed, saved format, lattice, density or material expression changed.

## Cost boundaries

The v5 field adds a two-octave fold, transformed grain and rib, district and freedom maps, and Y-dependent recessed rock. Noise phase stays in absolute coordinates. Removing one expression can alter density, near-surface material and clipping together. The [substitution study](../tests/world/field_cost.gd) is isolated from production. Its controls substitute cheap fields or remove material output. They are sensitivity tests and cannot be added together as exclusive timings.

With the baseline graph, ten-seed medians of five-call means for 35³ v5 cliff buffers were 10.405 ms with XZ caching enabled and 10.458 ms disabled. The equivalent v4 medians were 6.685 and 6.804 ms. Clipped v5 air and solid controls took about 0.006 and 0.020 ms with caching. Tiny first-call times include setup. Native range analysis already avoids most work in uniform regions. The cache switch gave little separation. Review the pinned compiler's handling of dependency-free Y inputs and verify operation counts with a native profiler before proposing any extension change. The default graph settings remain in force.

The equivalence jobs overlapped other headless checks. Use the [matched field and setup measurements](STAGE_04C2_BENCHMARKS.md) for performance comparisons. The accepted edits target setup and avoid repeated large generation requests during decoration. They do not establish a faster native v5 kernel. Replacing the fold by an interpolated map, relaxing material precision, or changing the clipping threshold needs a new equivalence review.

### Isolated substitution results

V5 seed 845305, cliff, LOD0, 35³, one warm call and 20 timed calls per graph, µs from the monotonic clock converted to ms. These headless values describe CPU generation only.

| Diagnostic | Median ms | p95 ms |
|---|---:|---:|
| Original graph | 11.081 | 11.447 |
| Substitute fold | 9.787 | 10.101 |
| Substitute rib | 10.125 | 10.249 |
| Substitute grain | 10.312 | 10.518 |
| Substitute all three | 8.629 | 8.789 |
| Substitute resistance and freedom | 8.076 | 8.187 |
| Substitute all maps except elevation | 5.450 | 5.501 |
| Omit material output | 9.257 | 10.441 |
| Original repeat | 10.867 | 11.055 |

These results point to both regional image sampling and noise. Reusing the immutable XZ results across the vertical dimension is the highest-value native profiling question. A new plugin or a baked island-wide field is unwarranted. Plan-to-graph startup measurements and the 16³ to 4³ support change are separate from this kernel study.

## Stage 4C.3 · native follow-up proposal

The [new component sweep](../tests/world/field_cost.gd) separates the regional resistance and freedom images, cover, grade, deposit, noise and execution options. See [results](STAGE_04C3_BENCHMARKS.md). Preserve clipping, XZ cache and optimized execution defaults. The [restart test](../tests/island_route.gd) also checks raw decompressed edited blocks against the independently reopened checkpoint.

The pinned source offers a specific profiling lead. In `voxel_graph_compiler.cpp`, `move_outer_group_operations_up` initially recognizes X and Z. Its generic dependency loop assumes an outer operation until it encounters an inner input. A dependency-free Y input can therefore be classified as outer. If all nodes sort into that group there may be no first inner operation. The runtime's skip offset and optimized execution map then warrant inspection. This is a source-level hypothesis for the weak cache sensitivity, without an instrumented native build.

**Separate decision required.** First profile operation counts per slice, range rejection and temporary traffic using the exact pinned Linux x86-64 compiler and plugin. If redundant work is confirmed, propose an upstream change marking Y and input SDF as inner dependencies and preserving immutable XZ intermediates per task across slices. Do not cache by unbounded world coordinate. Test default and optimized execution maps, uniform regions, single-point and vertically varying inputs, signed offsets, mixed LOD overlaps, generator versions, saved edits and concurrency. Keep the exact arithmetic order, noise library, float behavior and clipping. Reject even a single unintended raw byte change. Validate on both Fedora hosts with official standard Godot, debug and release extension builds and the same export templates. Preserve the prior binary and rollback path. No new save identifier for an equivalent implementation.

Engineering estimate only. A 35-slice buffer could eliminate up to 34 repeated evaluations of a purely horizontal operation if it runs every slice today. The observed image and noise deltas overlap. A first decision threshold would be a reproducible 15% reduction in near-surface CPU time with no regression in uniform requests. Allow several days for instrumentation and several weeks for a portable patch, conformance testing and review. Maintaining a fork adds ABI, packaging, security update and revalidation costs at every engine or extension upgrade. Prefer upstream review. A custom native field implementation would inherit those costs plus permanent maintenance of every old kernel. No dependency or generator change is part of 4C.3.
