--!strict
export type State = { cash: number, bank: number, level: number }
local Rules = { limit = 5 }
function Rules.new(): State
	return { cash = 0, bank = 0, level = 1 }
end
function Rules.price(s: State): number?
	return if s.level < Rules.limit then 6 * s.level else nil
end
function Rules.tick(s: State)
	s.bank = math.min(100, s.bank + s.level)
end
function Rules.collect(s: State)
	s.cash += s.bank
	s.bank = 0
end
function Rules.buy(s: State): boolean
	local cost = Rules.price(s)
	if not cost or s.cash < cost then
		return false
	end
	s.cash -= cost
	s.level += 1
	return true
end
return Rules
