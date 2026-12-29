--!strict
export type Hero = {
	hp: number,
	level: number,
	wins: number,
	phase: "idle" | "fight" | "reward",
	enemy: number,
}
local Rules = { maxHp = 12 }
function Rules.new(): Hero
	return { hp = Rules.maxHp, level = 1, wins = 0, phase = "idle", enemy = 0 }
end

function Rules.act(h: Hero, action: string): string
	if action == "Heal" then
		h.hp = Rules.maxHp
		return "Health restored at the spring."
	elseif action == "Bounty" and h.phase == "reward" then
		h.wins += 1
		h.level += 1
		h.phase = "idle"
		return "Level up! Heal at the spring before your next bounty."
	elseif action == "Bounty" and h.phase == "idle" then
		h.enemy = 6 + 3 * h.level
		h.phase = "fight"
		return "Follow the trail. Defeat the red guardian."
	elseif action == "Strike" and h.phase == "fight" then
		if h.hp == 0 then
			return "Recover at the spring first."
		end
		h.enemy = math.max(0, h.enemy - (2 + h.level))
		if h.enemy == 0 then
			h.phase = "reward"
			return "Victory! Return to the guild for your reward."
		end
		h.hp = math.max(0, h.hp - 4)
		if h.hp == 0 then
			return "Out of energy. Visit the spring to recover."
		end
		return string.format("Guardian has %d HP. Strike again!", h.enemy)
	end
	if h.phase == "fight" then
		return "Your bounty is active. Find the guardian."
	end
	return "Visit the guild to continue."
end
return Rules
