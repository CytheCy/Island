# Wetlands

A slope taper from 0.035 to 0.31 rise/run scales pooling. Add wetland tendency, flow, freshwater proximity and a low-elevation preference. Multiply by dampness, then smoothly remap 0.42–0.94 to the full suitability range. Store one byte per 8 m cell. The shader interpolates wetness and sediment to gently darken and cool affected ground. The chart shows a green wash. A survey wet cell scores at least 128 and is outside a retained pond.

A saturated meadow can be walkable and dry at the surface. Only retained pools and streams generate visible water or trigger immersion. Shallow retained basins supply occasional patches of open water. Use the original mask for broad distribution and the current water and support checks for local decisions. Wetland previews do not simulate tidal exchange, groundwater or soil changes after editing. No plant placement runs.
