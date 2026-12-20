# Storage — Alfred workflow

Shows disk usage for your Mac and every mounted external disk. Type `storage` or `disk`.

- Usage ring and bar for the main disk; a card per external disk (blue under 75% used, orange from 75%, red from 90%).
- The window resizes to fit the number of disks and refreshes every 10 seconds.
- `⌘R` refresh · `⌘1`–`⌘6` open a volume in Finder · `⌥⌘1`–`⌥⌘6` eject it.

## Install

Download the latest `.alfredworkflow` from [Releases](../../releases) and open it.

## Release

Push a tag such as `v0.1.2`; the GitHub Action builds and publishes `Storage-<tag>.alfredworkflow`.
The scripts in `storage.alfredui/scripts/` must stay executable (mode 755); the workflow also `chmod`s them before zipping.

## Development

`./dev.sh` builds `dist/Storage.alfredworkflow` and opens it (Alfred asks to import/replace).
`./dev.sh --sync` copies the files straight into the already-installed workflow with no prompt (import it once first).
`./dev.sh --build` only builds the zip.

The icon artwork is in `logo.svg`. To regenerate the workflow's PNG on macOS, run `swift render-logo.swift icon.png`.
