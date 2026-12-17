# Unreleased changes

A pull request that changes something players will notice adds a short Markdown file here with its changelog lines. At release, `scripts/Release.ps1` moves them into `Properties/Changelog/<version>.md`. Refactors, tests, build and docs changes don't need one.

## Format

Name the file after your change, e.g. `connect-stale-selection.md`. Each line is an entry, written for players:

```md
- Fix (Connect tool): leaving the tool with two nodes picked, then reopening it from the panel, no longer crashes the game at the next save.
```

An entry starts with `- New`, `- Improved` or `- Fix`, an optional scope in parentheses, then a colon:

| Category | For |
| --- | --- |
| `New` | A new tool, mode, option or shortcut |
| `Improved` | Something that already existed works better, looks better or runs faster |
| `Fix` | Something that was broken works again |

A file can hold several entries. An indented line continues the entry above it, e.g. as a sub-list.

To check your entry and preview the next changelog, run this from the repository root:

```sh
pwsh ./scripts/Release.ps1
```
