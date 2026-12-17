# Designing tools and modes

Read this before proposing a new tool, mode, option or preset. Each one is UI that players have to learn, and every combination of them has to be tested.

These are strong defaults. If your idea needs to break one, say which and why in the issue, and we'll talk it through before you build it.

## Tools, modes, options and presets

- **A tool** is defined by what you click and the kind of result you get. Node tools change topology, shape tools reshape an existing path, and creation tools lay new network.
- **A mode** is a different shape or method for the same input and the same kind of result. Slope's Constant, Ease and Arch all take a path and give it a new height profile.
- **An option** adjusts a mode's result. The player sets it after seeing the preview.
- **A preset** is a named set of values for a mode's options.

Most design questions come down to which of these an idea is.

## A new tool

A new tool takes a different input (a segment, a node, a path, two nodes, empty ground) or produces a different kind of result. Shared code doesn't make two things one tool: Slope and Curve share `RoadShapeToolSystem` and stay separate because players think about height and curvature separately.

The bar is high. All nine `Shift+1`–`Shift+9` shortcuts are taken, and the toolbar has limited room. A proposal for a new tool says whether an existing tool could take the job instead.

## A new mode

A mode gives a result with a different shape, or needs its own handles and parameters. Arch needs a height and a position; Ease needs two lengths.

Two modes that share nearly all their parameters and differ by one switch should be one mode with an option.

## A new option

Off means exactly today's behavior. Tunnel is the model: one toggle that means the same thing in Connect, Slope and Parallel.

- Before adding an option, check whether the value can be worked out from the selection. A loop's short or long arc follows from the sweep between the two nodes, so nobody has to pick it.
- A toggle that shows and hides other parameters is usually a mode.
- If an option's label needs a sentence to explain it, it's two features or it has the wrong name.

## Presets

A preset that only fills in an existing mode's options counts as one parameter: a single picker in that mode.

A "preset" that needs its own geometry code is a mode, whatever it's called, and goes through the mode rules above. Pick the shape from the selection where only one fits, and let the player choose only when several do. Name it by its geometry ("270° loop"); a real-world name can go in the tooltip.

## Is it general enough?

- Would a typical city builder use it in a normal session?
- Can existing modes get the same result in a few more steps? If so and it's niche, it probably stays out.
- Every option doubles the cases where the preview must match the apply. Three Slope modes with Tunnel on and off are already six.

Generate's grid mode is the counterexample: about a dozen parameters, a lot of work, little use. Don't cite it as precedent.

## The budget

- **Aim for 5 parameters per mode at most**, not counting the network picker. Shared options like Tunnel count. Going over needs a reason in the issue.
- **Avoid a "More" or "Advanced" section.** Needing one usually means the mode should be simplified, or it doesn't fit Network Tools.

## The player experience

- Picking a mode and clicking gives a useful result without touching a parameter. Seed defaults from the selection, the way Connect and Parallel start with the selected network.
- Spatial values (positions, lengths, heights along the path) get a handle in the world. Sliders are for values that aren't spatial, like a percentage. Handles and sliders stay in sync.
- When Apply is disabled, say why next to it.
- A word means the same thing in every tool. If "Elevation" exists in two tools, it behaves the same in both.
- Every tool and mode has a one-sentence description in the README. If the sentence needs "and" or "or", it's probably two things.
- Mode names say the result (Straighten, Smooth, Align), and the mode's icon shows the result's shape.
- Features that span tools, such as Tunnel, the network picker, snapping and filters, live in shared code and behave the same everywhere.

## The UI

- Labels are plain words with units (m, %, °). Every parameter has a one-sentence tooltip.
- Mode buttons have a text label or tooltip next to the icon.
- Overlays don't rely on color alone: selected, eligible and error states also differ in shape or line weight.
- Translations often run 30% longer than English. Leave room.
- Test at the game's smallest and largest UI scale. A mode's parameters fit in the panel at 1080p without scrolling.

## Proposing one

Open a [feature request](https://github.com/lucarager/CS2-NetworkTools/issues/new?template=feature_request.yml) with:

- the purpose in one sentence
- the input (what the player clicks) and the result
- each parameter with its default, five at most
- why it's a tool, mode, option or preset
- a sketch or mockup

New modes ship marked `Disabled` until they're solid, so they can be tried in Debug builds without reaching players.
