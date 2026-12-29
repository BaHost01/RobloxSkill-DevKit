--!strict
export type Run = { gate: number, started: number, finish: number?, best: number? }
local Rules = {}
function Rules.new(best: number?): Run
	return { gate = 0, started = 0, finish = nil, best = best }
end
-- The caller only samples the next gate's local volume.
function Rules.cross(run: Run, x: number, y: number, z: number, now: number, count: number): boolean
	if run.gate >= count or not (math.abs(x) <= 4.5 and math.abs(z) <= 4.5 and y >= 1 and y <= 6) then
		return false
	end
	if run.gate == 0 then
		run.started = now
	end
	run.gate += 1
	if run.gate == count then
		local elapsed = now - run.started
		run.finish = elapsed
		run.best = math.min(run.best or math.huge, elapsed)
	end
	return true
end
return Rules
