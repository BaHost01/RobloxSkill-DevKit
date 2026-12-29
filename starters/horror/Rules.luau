--!strict
export type State = { count: number, time: number, active: { [number]: boolean }, result: string? }
local Rules = {}
function Rules.new(): State
	return { count = 0, time = 75, active = {}, result = nil }
end
function Rules.restore(state: State, id: number): boolean
	if state.result or state.active[id] or not (id == 1 or id == 2 or id == 3) then
		return false
	end
	state.active[id] = true
	state.count += 1
	return true
end
function Rules.escape(state: State): boolean
	if state.result or state.count ~= 3 then
		return false
	end
	state.result = "Team escaped!"
	return true
end
function Rules.advance(state: State, seconds: number)
	if state.result then
		return
	end
	state.time = math.max(0, state.time - seconds)
	if state.time == 0 then
		state.result = "Power lost."
	end
end
return Rules
