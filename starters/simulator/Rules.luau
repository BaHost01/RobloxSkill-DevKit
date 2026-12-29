--!strict
export type Miner = { gems: number, cash: number, level: number }
local Rules = { capacity = 12 }
function Rules.new(): Miner
	return { gems = 0, cash = 0, level = 1 }
end

function Rules.act(miner: Miner, action: string): string
	local cost = miner.level * 12
	if action == "Mine" then
		miner.gems = math.min(Rules.capacity, miner.gems + miner.level)
		if miner.gems == Rules.capacity then
			return "Bag full. Find the gold market."
		end
		return "Mine again or visit the market."
	elseif action == "Sell" then
		if miner.gems == 0 then
			return "Mine some gems first."
		end
		miner.cash += miner.gems * 2
		miner.gems = 0
		return "Sold! Visit the blue workshop."
	elseif action == "Upgrade" then
		if miner.level >= 6 then
			return "Maximum drill level reached."
		end
		if miner.cash < cost then
			return string.format("You need %d credits for the next drill.", cost)
		end
		miner.cash -= cost
		miner.level += 1
		return "Drill upgraded. Mine more gems per use."
	end
	return "Unknown action."
end
return Rules
