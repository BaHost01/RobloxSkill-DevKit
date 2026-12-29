# Code review

Start with the requested diff or subsystem. Map the code to the running class and parent.
Read both ends of each changed contract, including tests and migration paths.
Use `doctor` for hints only. Review untouched code only where the change depends on it.

| Pass | Questions to resolve |
| --- | --- |
| Correctness | What action triggers the defect? Can two callbacks interleave at a yield? |
| Authority | Can a client supply an outcome, act for someone else or bypass a state transition? |
| Persistence | What does a failed read mean? Can a retry lose or duplicate a grant? |
| Lifecycle | Does initialization run once? Which work survives respawn, rejoin or round teardown? |
| Performance | Does cost scale per frame, player pair, replicated part or request? Is there a measurement? |
| UX | Can a phone and gamepad user discover, cancel, retry and see the result? |

Rank by player impact and likelihood. Lead with concrete defects. For each, cite file and line,
trigger, observed or inferred consequence, proposed fix and a regression test. Distinguish facts
from hypotheses. If there are no actionable findings, state scope and testing gaps.
For a requested repair, implement it and rerun the affected checks.
