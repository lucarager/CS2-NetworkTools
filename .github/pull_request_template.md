<!--
Keep it short: two or three sentences for a small fix, rarely more than a screen for a feature.
Write what the diff doesn't show. See "Writing it up" in CONTRIBUTING.md.
-->

## What and why

<!-- What changes for players, and why. For a bug, what caused it. Mention anything risky or anything you're unsure of. -->

Closes #

## How I tested it

<!-- The game version, what you did in the game, and what you checked. Name the actual cases. -->

## Screenshots or video

<!-- Before and after, for anything visible. Delete this section if nothing is. -->

## Checklist

- [ ] For a feature or behavior change: the approach was agreed on in the linked issue, and no mode goes over 5 parameters ([DESIGN.md](https://github.com/lucarager/CS2-NetworkTools/blob/main/DESIGN.md)).
- [ ] The PR does one thing, with no unrelated changes or reformatting.
- [ ] Built with `dotnet build CS2-NetworkTools.sln` and tried in the game on a Release build.
- [ ] The preview matches what Apply builds.
- [ ] The result is plain game data: no components, running systems or saved data left behind in the city.
- [ ] Every new UI string has a key in `L10n/EnUsConfig.cs`.
- [ ] Tests added or updated where the logic can be tested outside the game.
- [ ] For a change players notice: an entry in `NetworkTools.Mod/Properties/Changelog/unreleased/`.
- [ ] I understand every line of this change and checked every claim in this description. If I used AI tools, I say so above.
