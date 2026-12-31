# Simulation interest

Distances below are trial values. Camera visibility, physics safety, relevance and schedule cadence are separate decisions.

| Distance | Trial update | Work |
|---|---|---|
| 0–50 m | 20 decisions/s, physics at engine tick | Local interaction, avoidance, detailed poses and contact |
| 50–150 m | 1–5 Hz | Simple motion, limited decisions, selective collision |
| 150–400 m | 0.2–1 Hz | Route segments and shared regional costs |
| 400–1000 m | Every 15–60 s | Schedule checks and analytical travel |
| Beyond | Due events only | Persistent assignment, next timestamp, aggregate occupancy |

[Experiment](../tests/world/simulation.gd) checks distance twice a second, gives road vehicles 75 m and full actors 5 m exit hysteresis. Proxy workloads pin selected IDs. Other actors update at configured full Hz, 1 Hz, once per 5 or 15 seconds by ID, or by event. Only cheap integer state and yaw change. At production speed use per-category lookahead, minimum residency and a promotion quota. Pin passengers, quest interactions or imminent crossings explicitly. Distant importance rarely requires a live rigid body.

[Delivery](../tests/world/delivery.gd) stores a robot ID, ordered 8 m waypoints from business to home, departure and optional block time. At 4 m/s each leg lasts two seconds. Compute expected XZ directly on approach. G probes live terrain within 18 m and moves a temporary box each frame. Missing support releases the representation. Leaving continues abstract progress. A blocked timestamp freezes progression. Repeated projection, unloading, relocation and restoration are tested with an injected floor and independently exercised on the streamed route.

For production, commit local deviations as timestamped remaining legs. Blend small pose differences within the safe corridor. Reject water, excessive grade, occupied space and edited gaps. Distinguish absent collision from a confirmed blockage. On route revision mismatch stop at the last valid waypoint, queue a detour and preserve cargo, destination and ID. Reconcile estimated arrival and downstream events. No automatic detour or local driving controller is implemented.
