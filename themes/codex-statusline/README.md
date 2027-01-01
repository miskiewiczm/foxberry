# Foxberry status line for Codex CLI

One local MCP provider works with Foxberry and Nightberry. The footer follows
the theme saved in Codex. You can keep the same provider when you switch.

## Try it

Run the commands below from the root of the Foxberry repository on macOS
or Linux. Use Python 3.11 or newer and a Codex CLI with custom status line
support. Tested with Codex CLI 0.180.0 on macOS. Python's standard library
is enough. Git is optional.

```sh
python3 -I -S themes/codex-statusline/foxberry.py --try
```

This launches Codex with the provider selected for this run only. Close it
and run `codex` normally to return to your saved settings.

## Install

1. Install the [Codex color themes](../codex/) if you haven't already.
   These commands assume the default Codex home, `~/.codex`.

   ```sh
   mkdir -p "$HOME/.codex/themes"
   cp themes/codex/foxberry.tmTheme themes/codex/nightberry.tmTheme "$HOME/.codex/themes/"
   ```

2. In `~/.codex/config.toml`, set `theme = "foxberry"` under `[tui]` for a light
   terminal or `theme = "nightberry"` for a dark one. Edit the existing table
   if present. The provider reads this saved setting on change. Other themes
   and missing settings use the light palette. A terminal color change alone
   does not switch the footer.

3. Copy the script and register it once. The copy keeps the provider working
   if you move the repository.

   ```sh
   mkdir -p "$HOME/.codex/statusline"
   cp themes/codex-statusline/foxberry.py "$HOME/.codex/statusline/"
   codex mcp add foxberry -- "$(python3 -I -S -c 'import sys; print(sys.executable)')" -I -S -u "$HOME/.codex/statusline/foxberry.py"
   ```

4. Start a new Codex session. Open `/statusline`, select **Choose a status
   line provider**, then **Foxberry · Auto**. Codex saves your selection.
   If the provider is missing, run `codex mcp get foxberry` in your shell
   and check both absolute paths.

## Read the footer

The directory and current Git branch come first, followed by the model and
its color-coded reasoning effort. The final field shows the agent state.

| Field | Meaning |
| --- | --- |
| `ctx 70%/258k` | 70% of the context window is in use. Each filled square represents 10%. The window size is rounded to three significant digits. |
| `ctx —` | Codex has yet to report context usage. |
| `5h 82% 7d 64% left` | Remaining allowance for each reported window. Missing windows are omitted. |

The bar and limit values turn orange at 75% **used** and red at 90% used.
The provider receives snapshots over standard input, reads the user TOML
configuration for the theme and runs `/usr/bin/git symbolic-ref` in the
current directory. It makes no network requests and reads no session logs.

## Update or remove

To update, repeat the script copy from step 3 and restart Codex. No new
registration is needed.

To switch back, choose **Default status line** in `/statusline`. To unregister
the provider as well, run `codex mcp remove foxberry`. This leaves the script
and syntax themes on disk.

## Test

```sh
python3 -I -S themes/codex-statusline/test_statusline.py
```

The tests use a temporary configuration and simulated thread snapshots.
See [third-party notices](../../THIRD_PARTY_NOTICES.md) for the upstream starter.
