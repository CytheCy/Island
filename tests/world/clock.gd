extends RefCounted
## Integral world milliseconds. Sequence is both a stable tie breaker and cancellation handle.
var now := 0
var sequence := 0
var paused := false
var rate := 1
var heap: Array = []
var cancelled := {}


func schedule(at: int, id: int) -> int:
	sequence += 1
	var item := [maxi(now,at),sequence,id]
	var i := heap.size()
	heap.append(item)
	while i>0:
		var parent := (i-1)>>1
		if not _before(item,heap[parent]):
			break
		heap[i] = heap[parent]
		i = parent
	heap[i] = item
	return sequence


func cancel(handle: int) -> void:
	for item: Array in heap:
		if item[1]==handle:
			cancelled[handle] = true
			return


func _before(a: Array, b: Array) -> bool:
	return a[0]<b[0] or (a[0]==b[0] and a[1]<b[1])


func advance(ms: int, budget := 64) -> Array:
	var due := []
	if paused:
		return due
	now += maxi(ms,0)*rate
	while budget>0 and heap and heap[0][0]<=now:
		var first: Array = heap[0]
		if not cancelled.erase(first[1]):
			due.append(first)
		budget -= 1
		var last: Array = heap.pop_back()
		if not heap:
			break
		var i := 0
		while 2*i+1<heap.size():
			var child := 2*i+1
			if child+1<heap.size() and _before(heap[child+1],heap[child]):
				child += 1
			if not _before(heap[child],last):
				break
			heap[i] = heap[child]
			i = child
		heap[i] = last
	return due


func snapshot() -> Array:
	return [1,now,sequence,paused,rate,heap.duplicate(true),cancelled.duplicate()]


func restore(data: Array) -> void:
	assert(data[0]==1)
	now = data[1]
	sequence = data[2]
	paused = data[3]
	rate = data[4]
	heap = data[5].duplicate(true)
	cancelled = data[6].duplicate()
