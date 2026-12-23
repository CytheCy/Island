# Coordinate contract

World positions are meters, Y up. Sea level is Y = 0. Angles are radians. The production origin is at the center of the horizontal envelope. Set World.bounds before opening a world, with edges aligned to half meters. Default intervals are half-open.

| Axis | Meters | Finest sample indices |
|---|---|---|
| X, Z | [−2048, 2048) | −4096 through 4095 |
| Y | [−96, 224) | −192 through 447 |

Use World.contains for exclusive upper faces. World.cell floors each coordinate divided by 0.5. World.block divides the resulting integer by 16 and floors again. Pass the mesh edge instead for a mesh address. Thus −0.01 m belongs to sample −1, data block −1 and local sample 15. LOD n has 0.5 × 2ⁿ m spacing. The volume transform scales native coordinates by 0.5. Keep its parent at identity.

The 320 m envelope accommodates the synthetic summit near 186 m and pit near −46 m. It leaves limited headroom for higher peaks or deeper workings. Evaluate those before locking a generator. 8192² × 640 = 42,949,672,960 samples would consume 240 GiB at six bytes each before overhead. The native outer box rounds outward to the coarsest mesh grid. Queries and edits enforce the unpadded bounds. The player needs interior clearance and tools need padding at borders. Test scenes retain their original dimensions.
