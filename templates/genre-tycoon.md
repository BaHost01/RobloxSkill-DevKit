# Solar Works · tycoon

Each player spawns on an assigned plot with one tower. Energy accumulates at the gold
collector. Collect it, then use the blue construction terminal to add a tower.

## Playtest

- [ ] Collect after six production ticks. The first additional tower costs six credits.
- [ ] Watch the collector increase by two per tick. Collect twice immediately and check for duplicate credit.
- [ ] Walk onto another player's plot. Their bank and buildings must stay unchanged.
- [ ] Reach five towers and try building again. Leave, rejoin and confirm the old plot is gone.
- [ ] Reset on the second client. They return to their own plot without losing the session balance.

## Tune and extend

`Rules.tick` caps the bank at 100. `Rules.price` uses six times the current tower count.
`Game.join` allocates the first free slot, attaches prompts and builds the initial geometry.
`Game.leave` frees the slot and destroys its folder. Extend the deck when increasing the tower limit.
For a branching build tree, validate prerequisites, balance and a unique building ID together.
Save the purchased IDs and derive the scene from them on load. Never persist instance references.
