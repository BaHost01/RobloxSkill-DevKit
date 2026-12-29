# Prism Quarry · simulator

Mine at a violet prism, sell at the gold market and upgrade at the blue workshop.
Prompts use the player's current input device. All three stations use the same server-owned bag.

## Playtest

- [ ] At level 1, six interactions give six gems. Selling returns 12 credits and empties the bag.
- [ ] Sell again or try to upgrade with an empty wallet. Nothing is awarded or deducted.
- [ ] Spend 12 credits to reach level 2. Each interaction now adds two gems.
- [ ] Check the 12-gem capacity and level 6 cap. A second player gets independent progress.

## Tune and extend

Edit `Rules.capacity`, the unit price and upgrade curve in `src/server/Rules.luau`.
Measure the number of interactions to the next upgrade at every level.
For zones, check the unlocked tier, proximity and active node on the server before adding resources.
For a prestige reset, define which fields survive, preview the cost and reward, and test two
simultaneous reset requests against the same revision. Keep any cosmetic follower animation local.
