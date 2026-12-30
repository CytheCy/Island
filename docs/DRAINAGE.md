# Drainage and retention

Each land sample chooses the largest positive fall per unit distance among its eight neighbors. The common factor of 8 m cancels. Diagonal falls use 1/√2. Stable neighbor order resolves equal positive slopes. On flats an equal-height receiver must have a smaller row-major index. This lexicographic descent precludes cycles. On a flat without a qualifying exit the cell is a local sink.

Count incoming edges and enqueue the headwaters. In topological order each cell passes its accumulated cell count to its receiver. A queue shorter than the land list fails generation. In reverse order propagate the terminal land index, including the last cell before entering ocean. Small neighboring mouths have distinct IDs. A watershed count therefore includes tiny shore and satellite catchments. The survey verifies increasing area, conserved terminal totals, neighboring receivers, downhill direction and terminal class.

Each inland sink with at least 36 contributing samples and 64 m shore clearance competes for retention. Scan boundary edges for the lowest maximum of both endpoints. Record the far side of this saddle as overflow. This is the first local spill, which may enter another sink. Priority flooding and breaching would give more continuous sea routes but could connect hundreds of shallow pockets through artificial flats or cuts. Local saddles preserve the unfilled geography. There is no recursive lake hierarchy.

A rainfall and soil-dependent supply score plus retention sets the water fraction. The nominal depth stays below the saddle with 18 cm freeboard and a 3.4 m pre-scaling cap. Rank candidates by depth, supply and square root of contributing area. Flood from the low point within the catchment below the selected level. Reject fewer than four samples and limit aggregate coverage to 420 regional cells. Up to six bodies survive. Shallow pools are under 65 cm deep. Above 155 cells the body is labeled a lake. These rules are raster approximations and cannot prove a watertight sub-meter perimeter.

Select sources in catchments of at least 100 cells, away from the shore, where accumulated area times rainfall adjusted for rock and soil exceeds a threshold. Prefer high or inland sources. Rank by catchment and local rain with a penalty for dry terminals. Only ocean and retained-basin paths can flow permanently. Seasonal paths may end in a dry hollow. Each selected route has at least eleven cells. Many tributaries contribute to accumulation, but only one main stem per selected terminal is carved. No seasonal switching, discharge units, hydraulic jumps or simulated overflow. The terminal water surface is tested separately from the 8 m graph.

## Stage 3D

The newer [v4 water pass](ISLAND_CHARACTER.md) considers multiple adjacent hollows, preserves final D8 receivers and allows tributaries. See [measurements](ISLAND_DIVERSITY_SURVEY.md).
