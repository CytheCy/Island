# Vehicles, traffic and water

Persist vehicle ID, owner, driver, assigned lane or water segment, route revision, passenger IDs, cargo, timestamps and parking or berth reservation. A passenger location resolves through the vehicle, including transfers. Parked vehicles remain records until relevant.

* Advance remote traffic from departure, segment duration, capacity and stops. Reserve intersections or queue arrivals regionally. Keep ferry departures deterministic and reserve boarding slots. Separate open-water progress from constrained port maneuvers.
* Promote nearby traffic to lane following, headway and turn checks. Negotiate priority at intersections and model pedestrian crossings. Bikes need distinct speed, shoulder and passing rules. Trucks need swept turn clearance. Delivery machines can change mode at a loading bay.
* Reserve full suspension, contacts, damage and wake interaction for player-near vehicles. Retain simplified moving obstacles for imminent conflicts. Release physics only at safe handoff points. Reconcile route distance and velocity with the timestamp on demotion.

[Speed checks](STAGE_04C1_BENCHMARKS.md) drive the existing viewer over the Village parent path at constant horizontal arc speed. At 5, 15, 30, 50 and 80 km/h an 8 m cell takes 5.76, 1.92, 0.96, 0.576 and 0.36 s. Sharp right-angle turns, a center ray and a meshing check stress streaming. They cannot verify tire footprints, safe braking or vehicle dynamics. At 80 km/h and assumed 5 m/s² deceleration, stopping alone takes about 49 m. Require a validated forward corridor or a lower permitted speed before driving. Test turns, downhill travel, streaming delays, bridges, edits and cold-cache teleports separately. Do not widen all native clipboxes or duplicate viewers speculatively.
