# Seed architecture

World.key is a signed integer stored losslessly in the checkpoint. The developer selector accepts signed 32-bit values. World.derive(system, index = 0) hashes the UTF-8 decimal key, domain name and decimal index separated by forward slashes. Read the first eight SHA-256 hex digits as an unsigned 32-bit value. There is no shared random cursor or dependence on list order. Use stable integer object addresses for the index, independent of load order.

Reserved names are shape, elevation, geology, coastline, erosion, moisture, temperature, soil, forest, tree, vegetation, rocks, agriculture, roads, settlements and decoration. Only elevation drives the synthetic graph. That test uses a 16-bit phase, so distinct keys can produce the same landscape. Derived values also have finite width and should never identify save directories.

The graph is a pure function of sample coordinates and phase. Native workers share the compiled graph. Tests compare buffers in different generation orders and check a fresh process against persisted edits. Cross-platform floating-point identity is unverified. Bump World.GENERATOR for field or seed interpretation changes and World.VERSION for configuration changes. Preserve previous generators or migrate backed-up copies before accepting old worlds.
