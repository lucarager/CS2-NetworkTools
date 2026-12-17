# Contributing to Network Tools

Network Tools runs inside people's saved cities. Every change has to preview what it builds, build exactly that, and never put a save at risk. This guide covers bug reports, feature requests and pull requests.

## Ways to help

- **Report a bug** with the [bug report form](https://github.com/lucarager/CS2-NetworkTools/issues/new?template=bug_report.yml). Attach logs: without them most bugs can't be fixed.
- **Suggest a feature** with the [feature request form](https://github.com/lucarager/CS2-NetworkTools/issues/new?template=feature_request.yml).
- **Translate** on [Crowdin](https://crowdin.com/project/networktools-cs2). Don't edit the files in `NetworkTools.Mod/L10n/lang/` by hand; Crowdin overwrites them.
- **Write code.** Issues labelled `good first issue` are a good start.
- **Test** open pull requests in the game and report what you see.

For help using the mod, ask on the [Discord](https://discord.gg/C2XQUYHwuV). Everyone here follows the [Code of Conduct](CODE_OF_CONDUCT.md).

## Before you write code

Small bug fixes can go straight to a pull request. Link the issue or describe how to reproduce the bug.

For anything else (a new tool or mode, a behavior change, UI work, a refactor, anything over a few hundred lines), open an issue first and wait for the maintainer to agree on the approach. The mod has a roadmap. Someone may already be on the same thing; modes marked "coming soon" often are. And once the design is settled, the review can stick to the code. For a new tool, mode or option, read [DESIGN.md](DESIGN.md) first.

Comment on the issue to claim it. An assigned issue with no activity for a few weeks opens up again.

## Setting up

Follow [Development](README.md#development) in the README. The parts people trip on:

- Clone with `--recurse-submodules`. `NetworkTools.Mod/Common/` is the [CS2-LucaModsCommon](https://github.com/lucarager/CS2-LucaModsCommon) submodule.
- Build with `dotnet build CS2-NetworkTools.sln`, not the `.csproj`. The UI parameter codegen needs the solution directory.
- `NetworkTools.Mod/UI/src/generated/parameters.generated.ts` is generated from the `public` parameter fields under `Systems/` and isn't checked in.
- C# changes load only after a game restart.

## The quality bar

- **The preview is the result.** Apply builds exactly what the preview shows: geometry, elevations, side roads.
- **Stay vanilla.** What a tool builds is plain game data, and a city loads the same with Network Tools removed. No custom components on roads, nodes or other city entities, and no systems that keep running on the city after an apply.
- **Don't corrupt the save.** Only write to the save when there is no other way. Anything saved must load cleanly with Network Tools removed, and the PR has to say what is saved and why.
- **Leave nothing behind.** Remove every component and entity the mod adds once it has done its job, whether the player applies, cancels or switches tools. Markers like `NT_Selected` and `NT_Highlighted` never outlive the tool. When a tool stops (`OnStopRunning`), also reset its phase and selection and undo any overlay or visibility change.
- **Read entities safely.** Before reading an entity you stored, check it still exists and has the component you expect; the player may have deleted it. Take buffers read-only unless you write to them. Release builds don't bounds-check native collections, so an out-of-range read silently returns stale data.
- **Off means unchanged.** With a new option off, the tool behaves exactly as before.
- **Stay fast.** Heavy geometry goes in Burst jobs. No per-frame allocations on the main thread, and no work while the tool is inactive.
- **Localize every string.** Each l10n key needs an entry in `NetworkTools.Mod/L10n/EnUsConfig.cs`.
- **Play well with other mods.** Prefer an ECS system to a Harmony patch, and explain any patch in the PR. Don't take keybindings the game or popular mods use.
- **Try it with popular mods.** If you can, check your change with a few common road and tool mods enabled, such as Anarchy, Move It, Road Builder and Traffic. Nobody expects every combination; say in the PR which ones you tried.
- **Hide unfinished work.** Mark an unready mode `Disabled` in its `[EnumOption]`. Debug builds unlock it; Release builds keep it off.
- **Match the rest of the mod.** Reuse the existing parameter widgets, handles and icon style.

## Code conventions

- Systems, classes and components start with `NT_` (`NT_BaseToolSystem`, `NT_Selected`). Private fields use `m_` (`m_Log`), public fields PascalCase.
- Braces open on the same line for namespaces, classes and methods. `.editorconfig` covers the rest.
- Tools live in `NetworkTools.Mod/Systems/Tools/<ToolName>/` and extend `NT_BaseToolSystem`. Large systems are partial classes: `X.cs`, `X.Lifecycle.cs`, `X.Jobs.cs`, `X.JobMethods.cs`.
- Check `Colossal.Mathematics.MathUtils` for bezier, line and bounds math before writing your own.
- Log with `PrefixedLogger`, created in `OnCreate()` with `new PrefixedLogger(nameof(MySystem))`. Remove per-frame and per-change debug logs before you submit.
- Comments describe the code as it is now. Issue numbers, old behavior and the bug behind a change go in the commit message.
- UI code in `NetworkTools.Mod/UI/` follows the ESLint and Prettier config there. Run `npx eslint --fix <files>` on the files you change.

## Tests

Try every change in the game on a **Release** build, and say in the PR what you tried. That part is required.

Add automated tests wherever the change allows it. A test keeps the next change from quietly breaking yours, and it shows the reviewer which cases you thought about.

- Pure logic and geometry goes in unit tests in `NetworkTools.Tests/`. They run outside the game in seconds; [Testing](README.md#testing) explains how, including under Mono.
- Flows that need the game can get a scenario in `NetworkTools.Mod/Tests/Integration/`.

If a change could have tests and doesn't, say why in the PR. Expect to be asked for them on new geometry or math.

## Pull requests

- **One change per PR.** A fix, a feature and a refactor are three PRs. Land large features in steps that each build and work. Aim for under about 500 changed lines, tests excluded, and agree on anything bigger in the issue.
- **Branch from `main`** and rebase onto it instead of merging it in.
- **Commit messages** follow [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`), e.g. `fix: keep the Connect tool's selection valid after a node is deleted`.
- **Fill in the PR template** as described in [Writing it up](#writing-it-up). Add a screenshot or short video for anything visible in the game.
- **Add a changelog entry** for anything players will notice: a short file in `NetworkTools.Mod/Properties/Changelog/unreleased/` ([format](NetworkTools.Mod/Properties/Changelog/unreleased/README.md)). PRs titled `feat` or `fix` need one. Don't bump the version or edit the versioned changelogs.
- **Changes to `Common/`** go to [CS2-LucaModsCommon](https://github.com/lucarager/CS2-LucaModsCommon) first.
- **Leave "Allow edits by maintainers" on** so small fixes can be pushed to your branch.
- **CI must pass.** It runs the UI codegen, the TypeScript type check, ESLint on changed UI files, and the changelog check. It can't build the mod, which needs the game, so the build and the in-game test are up to you.

## Writing it up

This goes for issues, PR descriptions, review replies and code comments.

- Start with what changes for players. Then why, then how you tested it.
- A small fix needs two or three sentences. A feature rarely needs more than a screen; if yours does, the PR probably does too much.
- Write what the diff doesn't show: the reason, what you tried in the game, what you're unsure of, and anything risky (saved data, Harmony patches, performance). Skip file-by-file walkthroughs, restated code and lists of test names.
- Be specific. "Sloped a 4-lane road over a hill with a side road, preview and apply" tells the reviewer what you covered. "Thoroughly tested" tells them nothing.
- Leave out headings over a single sentence, emoji lists, closing summaries, and words like "comprehensive", "robust" and "seamless".

Reviewers may ask you to shorten a description before they look at the code.

## Own your contribution

You can use AI tools for code and for drafting text. You're still the author of what you submit:

- Understand every line, and answer review questions yourself. Don't paste an AI's reply into a review thread.
- Check every claim. If the PR says you tested in the game, you did. If it says it fixes a crash, you reproduced the crash and saw it stop.
- Edit generated text until it reads like you. Delete any sentence you wouldn't have written.
- Test in the game. A clean build says nothing about whether the tool works.
- Keep the PR to the change itself: no generated docs, agent instruction files or unrelated rewrites.
- Say in the PR that you used AI, and for what.

## Review

Reviews check correctness first, then the quality bar, then readability. Most PRs get some questions or change requests. The project is maintained in spare time, so reviews can take a while. A PR that waits on its author for over a month may be closed; reopen it when you get back to it.

## License

Network Tools is [MIT licensed](LICENSE.txt). By contributing, you license your work under it and confirm you have the right to.
