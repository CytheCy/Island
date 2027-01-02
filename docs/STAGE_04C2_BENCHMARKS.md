# Stage 4C.2 measurements

## Host and protocol

The checkout began at `b43d3ce`. The local host was the ASUS Zenbook, Core Ultra 7 155U, 14 logical processors, 30 GiB RAM, Fedora 45 KDE Wayland, Linux 7.3.11-300.fc45.x86_64, Intel MTL and Mesa 26.3.2 direct OpenGL 4.6. Internal panel 2880 × 1800 at 60 Hz and scale 1.9. Godot 4.8.stable.official.6b1d9928d, standard Linux x86-64, pinned Voxel Tools 1.7x with seven general workers. The original field probe and first rock trial started on battery at 42% with tuned balanced-battery. AC and tuned balanced were available for the comparison series. No clock or thermal lock. There are no new Lenovo measurements.

Unless noted the following are windowed X11 on XWayland, Compatibility, 1600 × 900, full scale, Medium, 72° FOV, Salish v5 seed 158 with the normal 1,024 m viewer. A is the 15 s uncapped harbor pan twice in the same process. G50 uses the Village route at 50 km/h with VSync requested, 90 seconds and a lab round trip at 60 s. G80 uses 80 km/h uncapped for 20 s, checkpoint interval 10 s. The harness follows wall time, so frame counts and probe coordinates can vary. Original runs already counted offset hits. The baseline added edge classification, shape sweeps, frame bands and resource samples before any production change. The updated runs also check exact retries, lifetimes and publication counters. These are single passes.

## Matched wall intervals

FPS is measured process frames per monotonic second. Times are nearest-rank milliseconds including waits. The last column counts intervals strictly above 25 / 33 / 50 / 100 ms.

| Case | Build | FPS | p50 | p95 | p99 | max | Counts |
|---|---|---:|---:|---:|---:|---:|---|
| A first | before | 238.31 | 3.990 | 5.246 | 6.980 | 10.981 | 0 / 0 / 0 / 0 |
| A first | after | 236.83 | 4.063 | 5.028 | 6.790 | 8.218 | 0 / 0 / 0 / 0 |
| A return | before | 233.96 | 4.041 | 5.330 | 7.727 | 11.973 | 0 / 0 / 0 / 0 |
| A return | after | 234.53 | 4.152 | 4.934 | 5.343 | 7.099 | 0 / 0 / 0 / 0 |
| G50 | before | 59.90 | 16.681 | 17.255 | 17.736 | 33.789 | 8 / 2 / 0 / 0 |
| G50 | after | 59.94 | 16.672 | 17.348 | 17.897 | 31.120 | 4 / 0 / 0 / 0 |
| G80 | before | 186.25 | 4.907 | 8.782 | 10.844 | 15.853 | 0 / 0 / 0 / 0 |
| G80 | after | 209.56 | 4.559 | 6.401 | 8.409 | 13.296 | 0 / 0 / 0 / 0 |

G80 p95 fell 27%. G50 exceeded the 16.67 ms p95 target in both runs. The matched baseline had no intervals over 50 ms, so it cannot establish a reduction. The [earlier Lenovo G](STAGE_04C1_BENCHMARKS.md) is not a matched software control.

## Utilization and streaming

Main and total CPU percentages use Linux ticks with one logical processor equal to 100%. Render is deduplicated client DRM render-engine time over elapsed time. It combines passes. Physics is the mean sampled Godot physics monitor. Peak RSS uses five-second traces in the measurement window. Detail and rock peaks are inclusive slice maxima since visit start. Jobs are per-frame summed native task counters. The script peaks may include resource initialization.

| Case | Build | Main / CPU % | Render % | Physics ms | Draws / primitives | Peak RSS MiB | Jobs | Detail / rock ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| A first | before | 60 / 96 | 95.9 | 0.59 | 176 / 392199 | 398 | 0 | 5.94 / 2.47 |
| A first | after | 56 / 92 | 95.9 | 0.61 | 176 / 390142 | 391 | 0 | 1.50 / 2.38 |
| A return | before | 62 / 100 | 95.9 | 0.37 | 176 / 392454 | 425 | 0 | 6.37 / 2.46 |
| A return | after | 65 / 101 | 96.3 | 0.66 | 176 / 387915 | 424 | 0 | 1.80 / 2.55 |
| G50 | before | 22 / 87 | 49.3 | 0.95 | 215 / 382818 | 453 | 4550 | 9.68 / 4.18 |
| G50 | after | 19 / 85 | 50.5 | 0.94 | 214 / 381041 | 459 | 4546 | 2.38 / 3.35 |
| G80 | before | 42 / 168 | 92.9 | 1.54 | 205 / 379986 | 425 | 4110 | 11.31 / 3.21 |
| G80 | after | 41 / 187 | 95.4 | 1.87 | 204 / 377455 | 429 | 3934 | 2.07 / 3.62 |

G50 saw up to seven active workers in both runs. Peak sampled used voxel memory was 14.07 / 10.39 MiB. Both reached 410 mesh and 20,328 data blocks, three sampled active rock owners and 180 retained rock meshes. Sampled hull sets fell from 64 to 39. The new main-thread native backlog peaked at 97. Detail integration fell from 6.177 to 3.352 seconds cumulative, rock placement rose from 360 to 482 ms, including 352 ms in candidate selection and 67 ms in contacts. The new G50 visit completed 761 detail jobs, with seven cancellations and 1.682 s of worker execution. Maximum dispatch wait was 0.713 ms, completion to first observed integration 499 ms and request to completed cell 5.26 s including startup. Two completed or partially consumed jobs could wait. See [scope and limits](STREAMING_OPTIMIZATION.md).

| Entry | Before safe / settled s | After safe / settled s |
|---|---:|---:|
| A first | 2.485 / 2.724 | 2.982 / 3.257 |
| A return | 2.523 / 2.766 | 2.416 / 2.651 |
| G50 | 2.658 / 2.948 | 2.578 / 2.854 |
| G80 | 2.445 / 2.626 | 2.313 / 2.561 |

Entry starts after planning. Safe means the normal movement gate released. Settled includes 14 more physics frames and lab setup. A first graph setup changed from 279 to 244 ms and map setup from 20.8 to 6.3 ms. The slower first gate prevents any general claim of faster cold entry. The first/return pair reuses the process and OS caches.

## Reproduction

Install the pinned extension as described in the README and use the same Godot build. Start on AC, record the display and profile, and leave the benchmark window visible. Run one graphical process at a time from the checkout root. For a single portable report on either computer use `python3 tests/world/compare.py`. It takes about three minutes on this host. Copy the printed comparison JSON. It contains hardware, engine, revision, actual renderer and resolution, timings and counters. Recheck size and AC before comparing. Use `--wayland` separately.

```sh
./test.sh
./test.sh --graphics
./test-lab.sh
./test-lab.sh --graphics
./production.sh test
./production.sh graphics
./islands.sh verify --headless
./islands.sh restart
./tests/character.sh
./tests/details.sh test --headless
./run.sh --headless -s tests/rock_forms.gd
TAG=-c2 ./tests/rocks.sh --disable-vsync
ROCK_STRESS=1 TAG=-stress ./tests/rocks.sh --disable-vsync
ROCK_WATCHDOG=1 TAG=-watch ./tests/rocks.sh --disable-vsync
./tests/world/contact.sh --headless
./tests/world/contact.sh --disable-vsync --resolution 1600x900
ROCK_SITES=1 ./tests/world/contact.sh --headless
./islands.sh repeat --disable-vsync
python3 tests/world/lab.py test
python3 tests/world/compare.py
python3 tests/world/lab.py render --off --capture
python3 tests/world/lab.py A --wayland --off
python3 tests/world/lab.py A --wayland
./tests/world/matrix.sh speeds
SIZE=1920x1080 ROCKS=1 ./tests/details.sh profile
./benchmark.sh
./tests/world/matrix.sh endurance
python3 tests/world/lab.py explore --seconds 7200
ROCKS=1 TAG=-c2 ./tests/details.sh traversal
```

Use SIZE=2880x1800 for the Zenbook fullscreen sweep. The [generator controls](GENERATOR_PERFORMANCE.md) and [visual comparisons](RENDERING_PERFORMANCE.md) have additional instructions. Raw exports stay under benchmarks. Baseline JSONL stems were A-1798765293252182789, G-1798765336793885609 and G-1798765435058042295. Updated stems were A-1798766059211729895, G-1798766103180073129 and G-1798766201311158913.

For the isolated historical failure, run `./tests/world/legacy_timeout.sh` with commit `b43d3ce` available locally and an initialized engine cache. It exports a temporary checkout, forces the old elapsed-time condition after the first landing and expects the original 160 s wrapper to expire. This command deliberately spends nearly three minutes waiting on the old recovery screen. The current-code `ROCK_WATCHDOG` check above expects an explicit retry and successful completion. Neither diagnostic changes the normal game clock.

## Additional controls

The original and updated uncapped Medium five-view sweeps used the same existing 1,200 intervals on 158. Before gave 190.15 FPS, 5.132 / 7.040 / 7.399 ms and 8.132 max. After gave 194.40 FPS, 5.054 / 6.897 / 7.390 ms and 8.614 max. One separate ground-off control reached 101.587 ms on the new build. That spike remains unattributed.

The initial six-cliff field probe averaged 5.76 / 9.90 ms on v4 / v5 and the new probe 6.37 / 10.81 ms. The first was on battery and the second on AC. They are useful version ratios within a run, not evidence for a change in kernel speed. See [raw equivalence](GENERATOR_PERFORMANCE.md).

| Uncapped G km/h | FPS | p95 ms | p99 ms | maximum | misses / probes | peak jobs |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 183.00 | 6.46 | 9.71 | 26.02 | 0 / 2745 | 2078 |
| 15 | 168.13 | 7.38 | 10.15 | 22.33 | 26 / 2522 | 3086 |
| 30 | 178.87 | 7.43 | 9.45 | 17.53 | 20 / 2684 | 4270 |
| 50 | 186.49 | 7.00 | 10.27 | 14.06 | 21 / 2798 | 4268 |
| 80 | 171.26 | 8.00 | 10.99 | 18.60 | 27 / 2569 | 4257 |

Each speed ran 15 s. Every miss had both a successful same-column retry and a capsule sweep, with zero unmeshed centers. These separate shorter runs are not interchangeable with the 20 s comparison. The native Wayland A visits reported **3040 × 1710** at 190% desktop scaling for a 1600 × 900 request. Uncapped gave 95.08 FPS and 11.55 ms p95. VSync requested gave 45.13 FPS and 33.60 ms p95. Do not subtract the XWayland times to estimate backend cost.

The unmodified uncapped 845305 rock test passed both processes on this machine. After revision the uncapped writer took 3.000 s to settled entry, reached the cliff in 2.700 s, edited in 27.03 ms, saved in 114.02 ms and restored 13 nearby identities in a separate reader. Peak placement in the writer fell from 9.83 to 3.10 ms. The separate dense High trial retained 377 rocks and 298 collision owners over 12 moves. It measured 143.95 FPS at 495 draws, 404,847 primitives and a 6.58 ms peak placement slice. In that visit the natural landing was one meter away from the other run and its own 12 edited IDs matched. It also verified a five-cut tunnel, history and three harbor approaches. Headless correctness checks overlapped some graphical integration tests, including this stress run. The matched A/G series was sequential and isolated.

The updated synchronized Medium sweep gave 60.00 FPS, 16.661 / 17.285 / 17.773 ms with 18.336 max. Fullscreen 2880 × 1800 Medium uncapped gave 76.55 FPS, 11.710 / 18.789 / 23.920 ms with 25.917 max. The synthetic all-in-view 20,000-object test gave 125.96 FPS, 8.591 ms p95 and four draws. Cedar Cove completed all three renderer loops. Its numbers do not represent island terrain.

## Uninterrupted runs

G used the Stage 4C.1 endurance command with 60 s checkpoint interval, 50 km/h, seed 158 and the existing synthetic group. Survey used seed 158 and 80 km/h. It follows land strips 48 m apart linked along the plan axes, with the camera at least 1 m above sea level plus the eye offset. The route reverses after 129,744 m. The remaining 30.26 km deliberately revisits cells. It crosses water between land patches. The viewer is a test instrument. These runs do not move a production vehicle. Times are local Pacific on 2026-12-31.

| Measure | G, 17:34–18:04 | Survey, 18:04–20:04 |
|---|---:|---:|
| Measured seconds | 1,800.013 | 7,200.010 |
| Frames / FPS | 107,972 / 59.984 | 431,851 / 59.979 |
| Median / p95 / p99 ms | 16.673 / 17.390 / 17.875 | 16.673 / 17.489 / 18.183 |
| Maximum ms | 34.094 | 50.185 |
| Above 25 / 33 / 50 / 100 ms | 23 / 4 / 0 / 0 | 154 / 46 / 1 / 0 |
| Distance km / distinct 64 m bins | 25.00 / 40 | 160.00 / 1,527 |
| Main / process CPU % | 20.46 / 89.90 | 24.13 / 136.12 |
| DRM render % / physics ms | 50.79 / 0.82 | 46.05 / 0.96 |
| Draws / primitives mean | 214 / 380302 | 137 / 272583 |
| Peak workers / jobs / native main backlog | 7 / 5105 / 97 | 7 / 7736 / 119 |
| Peak detail / rock slices ms | 4.95 / 4.99 | 4.29 / 9.71 |
| Raw misses / same-column hits / capsule hits on misses | 1676 / 1676 / 1676 | 23725 / 6373 / 6399 |
| Unmeshed centers | 0 | 0 |
| Lab checkpoints / mean ms | 29 / 8.26 | 119 / 15.77 |

The complete exports are G-1798767241216793374 and explore-1798769049400681598. All G misses were on grid lines, 738 on 16 m lines and 938 on intervening 8 m lines. In the survey, every one of 17,326 unresolved downward sweeps was at a nearest plan cell classified as sea. The ray ends 18 m below the route and the ocean surface is visual. This classification does not establish the exact depth or rule out submerged collision defects. There were 26 more sweep hits than same-column recoveries. They remain distinct and cannot authorize motion. A diagnostic probe before the survey warmup saw unmeshed terrain during the initial camera transfer. The timed survey began after gate and drain.

The survey maximum occurred at 3,343.563 s with 134 µs of lab work and zero jobs sampled at frame start. This is insufficient evidence to assign the interval to a particular pass. G recorded 1,800 fully connected power samples and four other readings, including three with no online supply. Survey recorded 3,521 connected and 3,664 disconnected samples. The latter is mixed-power evidence. Both completed all cleanup checks. See [resource trends](RESOURCE_LIFETIME.md) for memory and service times.

## Controller and cache checks

The separate 30-minute Stage 4C traversal with ground objects and rocks completed at 20:34 local. It started on battery, with 114 charging and eight discharging readings overall. It recorded 107,962 intervals over 8.430 km ground travel with flight in the final six minutes. Overall FPS was 59.979, median 16.661 ms, p95 17.860, p99 18.705 and max 43.076. Walking and sprinting gave 60.00 and 59.97 FPS. The existing support counters reported zero misses, missing supports, unmeshed or below-ground events. The roof exit and boulder jump succeeded. A dig changed collision in 49.64 ms and both history operations ran. Peak jobs reached 20,678 including long relocations. Detail and rock slices reached 3.17 and 6.91 ms. Exit cleared used voxel blocks and jobs.

A fresh private Mesa and XDG cache followed by a second process reusing those caches gave 4.020 / 2.604 s to release, 4.916 / 2.879 s to settled setup and 235.15 / 233.38 FPS. This does not flush the OS page cache or measure compilation alone. To reproduce, run the loop in a shell with a new temporary directory.

```sh
cache=$(mktemp -d)
for pass in cold warm; do
    XDG_CACHE_HOME="$cache" MESA_SHADER_CACHE_DIR="$cache" python3 tests/world/lab.py A --off --seconds 15
done
rm -rf -- "$cache"
```

## Retest after the rock startup guard

The same portable command completed on balanced AC, XWayland, 1600 × 900. Source stems were A-1798779021935878980, G-1798779066362933265 and G-1798779164871496975. The report was comparison-1798779021880226098.json. The matching earlier rows above remain the controls. The art panel's maximum range is now also used for corner exclusion when its slider is lowered. All measured runs used the default maximum.

| Trial | FPS | Median / p95 / p99 / max ms | Above 25 / 33 / 50 / 100 ms | Safe / settled s | Detail / rock peak ms |
|---|---:|---|---|---|---|
| A first | 231.96 | 4.147 / 5.269 / 6.014 / 7.463 | 0 / 0 / 0 / 0 | 3.114 / 3.383 | 1.38 / 3.15 |
| A return | 233.55 | 4.187 / 4.964 / 5.438 / 6.779 | 0 / 0 / 0 / 0 | 2.408 / 2.640 | 1.64 / 1.87 |
| G50 | 59.78 | 16.675 / 17.301 / 17.790 / 34.370 | 19 / 10 / 0 / 0 | 2.605 / 2.873 | 1.81 / 2.85 |
| G80 | 202.43 | 4.755 / 6.414 / 8.571 / 13.021 | 0 / 0 / 0 / 0 | 2.442 / 2.624 | 1.81 / 3.56 |

| Trial | Main / CPU % | Render % | Physics ms | Draws / primitives | Peak RSS MiB | Jobs / main backlog |
|---|---:|---:|---:|---:|---:|---:|
| A first | 54.9 / 89.9 | 95.6 | 1.03 | 176 / 389641 | 387 | 0 / 0 |
| A return | 59.0 / 95.9 | 96.1 | 0.54 | 176 / 387815 | 422 | 0 / 0 |
| G50 | 18.1 / 85.5 | 50.0 | 0.83 | 214 / 381251 | 459 | 4551 / 97 |
| G80 | 47.2 / 203.7 | 95.2 | 1.95 | 204 / 376153 | 433 | 4186 / 71 |

G50 had 89 misses in 5,381 casts, G80 had 82 in 4,049. Both methods recovered all of them with zero unmeshed centers. Both used up to seven native workers. G50 sampled peak used voxel memory was 13.58 MiB. It retained 180 rock meshes and 39 hull sets with three active rock owners at the sample peak. Of the 2.962 s detail integration time, placement used 2.793 s including 1.476 s in 17,393 tile reads. Batch attachment used 100 ms. The longest single tile read was 516 µs. Detail job completion to integration peaked at 566 ms. Cumulative rock work was 450 ms. Mesh construction totaled 55.7 ms and hull creation 8.5 ms. These counters include the initial visit.

G80 again showed lower p95 than the original 8.782 ms. The G50 retest had more long frames than either earlier 90 s pass. Its largest interval came at 133 ms with 180 native tasks and 162 µs of measured lab work. This does not identify a cause. The repeat supports lower detail cost, with no consistent improvement in synchronized tail counts. Uncapped G80 also used more total CPU.

Five uncapped write/read pairs on 845305 restored 13, 12, 13, 13 and 13 objects respectively, matching their own snapshots. Three pairs forced the unpublished-queue condition and the recovery branch. No cells were consumed early. The final pair also passed excavation, tunnel, history, landing and dense tests. Dense retained 298 owners and 377 instances, at 141.06 FPS over 240 intervals and 4.58 ms peak placement. All ten processes exited successfully. This checks repeatability within the test's landing and 16 m snapshot radius. A one-meter difference in the accepted landing can change the set inside that radius.

## Verification reruns

The final island verification and both production suites exited successfully. The thin-roof, 45-cut and two-restore contact suite passed headlessly and on XWayland. The [ten-cliff geometry test](RENDERING_PERFORMANCE.md) also exited successfully. Its initial engine pass was discarded because the launcher was edited while running and exited 127 reading the moved text. One retry and the first historical timeout wrapper received SIGTERM (143) at the same time. No cause for the external signal was logged. Those attempts are excluded. The original timeout subprocess from that interrupted launch was allowed to finish before the clean historical reproduction.

The clean [historical control](STREAMING_OPTIMIZATION.md) ran from 20:59:47 to 21:02:27. The old writer expired with status 124 as expected after the injected delay condition. The diagnostic verified that the first arrival completed, the recovery screen held loading true, no cliff snapshot occurred, and no script error was logged. The wrapper completed with status zero.
