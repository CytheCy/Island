extends RefCounted
## Call once after measurement, before sorting the raw monotonic intervals.
static func summarize(frames: Array[float]) -> Dictionary:
	var consecutive := 0
	var worst_run := 0
	var below := 0
	var longest_below := 0
	var window := 0.
	var elapsed := 0.
	var intervals := 0
	var windows := 0
	var below_windows := 0
	for dt: float in frames:
		elapsed += dt
		consecutive = consecutive+1 if dt>25. else 0
		worst_run = maxi(worst_run,consecutive)
		intervals += 1
		window += dt
		if window>=1000.:
			# Avoid classifying a 59.94 Hz panel as a sustained stall.
			var under := intervals*1000./window<59.
			below = below+1 if under else 0
			longest_below = maxi(below,longest_below)
			below_windows += int(under)
			windows += 1
			window = 0.
			intervals = 0
	var n := frames.size()
	var ordered := frames.duplicate()
	ordered.sort()
	var result := {"frames":n,"fps":n*1000./elapsed,"max":ordered[-1],"elapsed_ms":elapsed,
		"consecutive25":worst_run,"windows":windows,"below59":below_windows,"longest_below59":longest_below}
	for percent: int in [500,900,950,990,999]:
		var key := "p999" if percent==999 else "p%d"%(percent/10)
		result[key] = ordered[ceili(n*percent/1000.)-1]
	for threshold: int in [25,33,50,100]:
		result["over%d"%threshold] = n-ordered.bsearch(float(threshold),false)
	return result
