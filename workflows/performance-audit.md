# Performance audit

Define the device, graphics settings, build, map region, player count and symptom. Pick a repeatable
action such as opening the inventory 20 times. Compare the same camera path after warm-up.
Use [performance techniques](../references/performance-optimization.md) for the identified bottleneck.

| Symptom | Capture | First experiment |
| --- | --- | --- |
| Hitch when UI opens | Client frame times, layout or script work | Reuse cells and defer offscreen rows |
| Lag with many players | Server script and physics time, sends per player | Narrow update recipients or partition queries |
| Growth each respawn | Instance count, Lua heap and tracked connections after idle | Release one character scope and repeat |
| Slow join | Time to interactive controls and required assets | Defer optional content and inspect streaming assumptions |

Use the MicroProfiler and named regions for engine observations. Compare median and slow-frame
times across repeated runs, keeping sample lengths equal. Report absolute numbers, units,
before and after, variance, trade-offs and any regression in controls or visuals.
With files only, identify candidate hot paths with source locations and a measurement plan.
Never invent a frame rate or infer device performance from part count alone.
