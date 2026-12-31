extends "character.gd"
## v5 intentionally reuses the complete accepted v4 plan. Only the native
## graph and the independent obstacle population change at entry.
func generate(seed_value: int, overrides: Array = []) -> bool:
	if not super.generate(seed_value,overrides):
		return false
	version = 5
	return true
