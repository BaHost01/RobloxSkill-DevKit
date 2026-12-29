# Ember Trail · RPG

Accept a bounty at the gold guild. Follow the path to the guardian. Strike to take a turn,
return for your level, then visit the green spring to recover. Encounters are personal.

## Playtest

- [ ] Strike before accepting a quest. Check that no health or reward changes.
- [ ] Take a bounty and land three strikes. Return to the guild with four HP for one level.
- [ ] Interact with the guild again. A new bounty starts without duplicating the previous reward.
- [ ] Reach zero encounter HP. Attacks stop until you use the spring.
- [ ] Have two players attack the same guardian. Their progress remains independent.

## Tune and extend

`Rules.act` controls the idle, fight and reward states. Encounter HP is separate from
character health. Character reset preserves quest state during the session.
For shared bosses, introduce an encounter ID, bounded contribution records, one reward per
participant and an explicit reset. For a quest chain, test turn-in after reconnect and a
prerequisite that changes while a dialog is open. Keep rare drops and reward rolls on the server.
