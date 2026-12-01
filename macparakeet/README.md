# MacParakeet → Obsidian

`macparakeet-sync` copies MacParakeet prompt results (Summary, Action Items &
Decisions, …) into the Obsidian vault. Transcripts, audio, and JSON stay in
MacParakeet. Hazel watches the recordings folder and runs the script whenever a
meeting's Markdown changes.

```sh
make install-macparakeet          # installs ~/.local/bin/macparakeet-sync
macparakeet-sync --all            # sync every meeting (backfill)
macparakeet-sync <meeting folder> # sync one meeting; any path inside it works
```

Requires `jq` (Homebrew).

## Behaviour

- **Source**: `~/Library/Application Support/MacParakeet/meeting-recordings/<UUID>/`
  (`manifest.json`, `prompt-results.json`, and `meeting.md` for speaker labels).
- **Destination**: `Obsidian Vault/meetings/MacParakeet/YYYY/MM-Month/`, using
  the local date the recording started.
- **Filename**: `<YYYY-MM-DD>-<Title>-<Prompt-Name>.md`. A leading date in the
  title is dropped; whitespace, `/`, and `:` become hyphens.
- **Frontmatter**: `tags` (`meeting-notes`, `ai-generated`, and the meeting's
  MacParakeet labels with whitespace as hyphens), `meeting-name`, `meetingID`, `result-id`, `daily`
  (link to the daily note), `people` (speaker labels as links, excluding `Me`
  and `Unattributed`),
  `source` (the UUID folder).
- Only meetings with `status: completed` and at least one prompt result produce
  notes. Files written while recording, before `manifest.json` exists (such as
  `notes.md`), are skipped without an error.
- Each sync replaces every note with the meeting's `meetingID`, so renames,
  re-runs, and deleted prompt results clean up after themselves. Unchanged notes
  are not rewritten.
- Notes for meetings deleted in MacParakeet stay in Obsidian.
- The Obsidian copies are a mirror: edit in MacParakeet, not in the vault.

Override paths with `MACPARAKEET_RECORDINGS` and `MACPARAKEET_SYNC_DEST`.

## Hazel rules

Add the folder `~/Library/Application Support/MacParakeet/meeting-recordings`
(in the Finder "Go to Folder" sheet, ⇧⌘G, paste the path).

**Rule 1 — Descend into meetings**

- If **all** of the following conditions are met:
  - Kind **is** Folder
- Do the following:
  - Run rules on folder contents

This makes Hazel look inside each UUID folder and its `prompt-results/`.

**Rule 2 — Sync meeting to Obsidian**

- If **all** of the following conditions are met:
  - Extension **is** `md`
  - Date Last Modified **is after** Date Last Matched
- Do the following:
  - Run shell script → embedded script, shell `/bin/zsh`:

    ```sh
    "$HOME/.local/bin/macparakeet-sync" "$1"
    ```

The second condition makes the rule fire again whenever MacParakeet rewrites
`meeting.md` or a prompt result (renames, speaker edits, new prompts). The
script takes a lock, so several files firing at once is fine.

If Hazel misbehaves, a launchd agent with `WatchPaths` on the recordings folder
running `macparakeet-sync --all` is the fallback.
