# Frame and worker budgets

60 Hz allows 16.67 ms. Retain the Intel 155U Medium 1600 × 900 p95 goal. These are proposed limits for design reviews, not measured spare time. See [local observations and attribution limits](STAGE_04C1_BENCHMARKS.md). Work can overlap. Do not add CPU and GPU wall times or sum inclusive monitors.

## CPU

| Critical-path work | Proposed ms per frame |
|---|---:|
| Engine, input, UI and player | 2.0 |
| Physics, contacts and obstacle activation | 2.0 |
| All streaming integration and uploads | 2.0 |
| Simulation, AI and clock | 1.0 |
| Navigation results and local steering | 0.6 |
| Animation and representation changes | 1.2 |
| Audio control | 0.3 |
| Dirty capture and persistence handoff | 0.4 |
| Render preparation and submission on main | 3.0 |
| **Main total / reserve** | **12.5 / 4.17** |

If rendering is threaded, measure its queue and aim below 10 ms independently, charging any main-thread wait against the main reserve. No independent render-thread limit was verified. Bound audio mixing by the audio callback deadline. Do not block on a save or path search during ordinary movement.

Trial a background envelope of 30 core-ms per 16.67 ms interval on a four-core CPU, averaged over a second. Allow 16 for field generation, 5 for meshing, 4 for placement, 3 for path and simulation work and 2 for serialization. These are throughput shares across workers. Individual blocks may take multiple frames. Native scheduling is separate and does not expose these quotas. Measure service time, queue age, coverage ahead and contention before setting priorities. Preserve near collision over optional detail. A synchronous 35³ probe is a unit cost, not the runtime cost of every block.

## Graphics

| Proposed GPU lane | ms |
|---|---:|
| Terrain and material shading | 4.0 |
| Ground details and geology | 0.6 |
| Sky, ocean and freshwater | 1.0 |
| Forests and smaller vegetation | 2.0 |
| Building exteriors and interiors | 1.6 |
| People, animals, robots and vehicles | 1.4 |
| Weather | 0.5 |
| Shadows and local lighting | 1.6 |
| UI and resolve | 0.6 |
| **Total / reserve** | **13.3 / 3.37** |

Use exclusive pass timings before enforcing this split. Driver engine activity, frame intervals and draw counts alone cannot recover those numbers. Treat excess load as a profiling task. Test material cost at matched coverage, draw submission at matched primitives, rig updates at matched visibility and shadows on/off. Compare cold shader setup separately from steady work. Keep Compatibility until matched scenes, effects, energy and fallback support justify a separate migration.

## Stage 4C.2 validation

Use the [measured whole-frame and queue results](STAGE_04C2_BENCHMARKS.md) alongside this proposal. Detail work checks an 800 µs threshold between candidates and rock work checks 900 µs. One operation may exceed either number. These two consumers alone can use most of the proposed 2 ms integration allowance. Native attachment, first-use compilation and edits are additional costs. Track queue age and the count of missing forward supports alongside frame percentiles. Never improve a tail statistic by releasing an unverified landing. Preserve the independent [memory goals](MEMORY_BUDGETS.md).

## Permanent target after 4C.3

Minimum gaming hardware is an ASUS Zenbook with Core Ultra 7 155U, Intel MTL integrated graphics and about 30 GiB RAM, Fedora KDE. Require Compatibility, 1600 × 900, 100% render scale and Medium at a consistently paced 60 FPS. Report synchronized tails alongside matched uncapped processing and scheduling evidence. Keep the 16.67 ms p95 aspiration and separately count missed refreshes and long runs below cadence.

The Lenovo 81CT, i5-8250U, UHD 620, approximately 7.5 GiB on Fedora KDE is a development host for debug, automated tests and relative measurements. Do not constrain art, memory or architecture to it or add a special Performance tier. Scale up on future dedicated hardware. Preserve manual control and keep all physical and persistent outcomes independent of quality.

Review [4C.3 measurements](STAGE_04C3_BENCHMARKS.md), [timing boundaries](FRAME_PACING.md) and [memory ownership](MEMORY_BUDGETS.md) together. The proposed 5 GiB whole-game working set is revisable with evidence. Keep incremental terrain below 1 GiB and leave headroom for the OS, desktop and integrated graphics.
