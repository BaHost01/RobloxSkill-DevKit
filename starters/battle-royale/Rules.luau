--!strict
local Rules = { duration = 45, health = 100 }
function Rules.circle(remaining: number): (number, number, number)
	local t = math.clamp(1 - remaining / Rules.duration, 0, 1)
	return 44 - 40 * t, 21 * t * math.sin(t * 9), 20 * t * math.cos(t * 9)
end
function Rules.canPush(distance: number): boolean
	return distance > 0 and distance <= 14
end
function Rules.damage(hp: number, distance: number, radius: number, dt: number): number
	return if distance <= radius then hp else math.max(0, hp - 30 * dt)
end
function Rules.finished(alive: number, solo: boolean, remaining: number): boolean
	return alive == 0 or (alive == 1 and not solo) or remaining <= 0
end
return Rules
