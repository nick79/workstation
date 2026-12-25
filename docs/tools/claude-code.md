# Claude Code configuration

Claude Code is a Homebrew cask, and it updates itself. This repository manages
only the shared part of its user configuration, from `modules/home/claude/`.
All personal configuration stays on each Mac.

## What is shared and what is not

| Item | Location | Shared through this repository |
|---|---|---|
| The rules for all projects, for example the file deletion rule | `~/.claude/rules/*.md` | Yes, as read-only links |
| The status line script | `~/.claude/statusline-command.sh` | Yes, as a read-only link |
| The `personal-writing-style` skill | `~/.claude/skills/personal-writing-style/SKILL.md` | Yes, as a read-only link |
| `statusLine`, `attribution`, the `ask` rules for delete commands, the `deny` rules for the Keychain, the `deniedMcpServers` entries for the Google connectors and the plugins in `enabledPlugins` | `~/.claude/settings.json` | Yes. Each activation merges them into the file |
| The model, the theme, the TUI and all other keys of `settings.json` | `~/.claude/settings.json` | No. Change them with `/model` and `/config` |
| Personal instructions (from `#` and `/memory`) | `~/.claude/CLAUDE.md` | No. They are private and stay on the Mac |
| Auto memory (the message "Saved 2 memories") | `~/.claude/projects/<project>/memory/` | No. It stays on the Mac |
| Project instructions | The `CLAUDE.md` of each repository | They are a part of that repository |

This has two results. Work memories and private memories do not mix. No
personal data gets into this public repository.

## How the merge of settings.json works

Activation does not replace `~/.claude/settings.json`. It changes six keys
and keeps all other keys:

- It sets `statusLine` to the value in `settings.shared.json`.
- It sets `attribution` to the value in `settings.shared.json`.
- It adds the shared `permissions.ask` rules that the file does not have.
- It adds the shared `permissions.deny` rules that the file does not have.
- It adds the shared `deniedMcpServers` entries that the file does not have.
- It sets each plugin in the shared `enabledPlugins` to `true`. It keeps the
  other plugins of the Mac.

Example: the file on a Mac before an activation.

```json
{
  "model": "opus",
  "permissions": {
    "ask": ["Bash(docker system prune *)"]
  }
}
```

The same file after the activation. The model and the rule of the Mac stay.
The lists are shortened in this example.

```json
{
  "model": "opus",
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline-command.sh"
  },
  "attribution": { "commit": "", "pr": "" },
  "permissions": {
    "ask": ["Bash(docker system prune *)", "Bash(rm *)", "Bash(rmdir *)"],
    "deny": ["Bash(security find-generic-password *)", "Bash(gh auth token*)"]
  },
  "deniedMcpServers": [{ "serverUrl": "https://gmailmcp.googleapis.com/*" }],
  "enabledPlugins": { "claude-security@claude-plugins-official": true }
}
```

## Usual tasks

### Change the default model on this Mac only

Run `/model` in Claude Code. No other step is necessary, because activation
does not change `model`.

### Add a rule for all projects on all Macs

This example adds a rule about commit messages.

1. Create `modules/home/claude/commit-messages.md`:

   ```markdown
   # Commit messages

   - Write the subject line as a command, with a maximum of 60 characters.
   - Do not add a co-author line.
   ```

2. Add the file to `modules/home/claude/default.nix`, below the line for
   `file-deletion.md`:

   ```nix
   home.file.".claude/rules/commit-messages.md".source = ./commit-messages.md;
   ```

3. Run `ws switch`.
4. Start Claude Code again and run `/memory`. The list must contain the new
   file.

Write one file for each topic, and keep each rule short.

### Add a note for this Mac only

There are two procedures:

- Start a message with `#`, for example `# This Mac has no Docker VM`.
- Run `/memory` and select the user `CLAUDE.md`.

The note goes into `~/.claude/CLAUDE.md`.

### Change the status line

1. Edit `modules/home/claude/statusline-command.sh`.
2. Run `ws switch`.
3. Start Claude Code again.

You cannot edit `~/.claude/statusline-command.sh` directly, because it is a
read-only link.

To do a test of the script without Claude Code, send it JSON on standard
input:

```bash
echo '{"cwd":"'"$PWD"'"}' | bash modules/home/claude/statusline-command.sh
```

The command prints the status line for the current directory: the directory
name, the Git branch and the Git status.

In a session, the status line also shows the model and its effort level. If a
flagged request moves the session to a fallback model, the status line shows
the name of that model.

### Add a shared permission rule

Add the rule to `modules/home/claude/settings.shared.json` and run `ws switch`.
Use one of the two lists:

| List | Effect |
|---|---|
| `permissions.ask` | Claude asks before it runs the command |
| `permissions.deny` | Claude cannot run the command |

Example: make Claude ask before it uninstalls a Homebrew package.

```json
"ask": [
  "Bash(rm *)",
  "Bash(brew uninstall *)"
]
```

After the activation, make sure that the rule is in the file of the Mac:

```console
$ jq '.permissions.ask' ~/.claude/settings.json
[
  "Bash(rm *)",
  "Bash(rmdir *)",
  "Bash(unlink *)",
  "Bash(trash *)",
  "Bash(git clean *)",
  "Bash(find * -delete*)",
  "Bash(brew uninstall *)"
]
```

The `deny` list blocks the commands that print secrets from the Keychain. The
commands of Claude Code run as your user. Some Keychain items, for example the
token of `gh`, are readable without a macOS prompt.

### Remove a shared permission rule

The merge only adds entries. It does not remove a rule that a Mac has. Thus a
removal has two steps:

1. Remove the rule from `settings.shared.json`.
2. On each Mac, open `~/.claude/settings.json` in an editor and delete the
   rule.

The opposite also applies. If you delete a shared rule in Claude Code, the
next `ws switch` adds it again.

### Keep Claude out of commit messages

Two shared items apply to all projects on all Macs:

- `attribution` in `settings.shared.json`. Its two empty strings stop Claude
  Code from adding its co-author trailer to commits and its line to pull
  request descriptions.
- The rule `commit-attribution.md`. It tells Claude not to write such a line
  on its own.

To do a test, ask Claude for a commit in a test repository. Then read the
message:

```bash
git log -1 --format=%B
```

The message must not contain a `Co-Authored-By` line.

### Block a claude.ai connector

Claude Code loads the connectors of the claude.ai account. The
`deniedMcpServers` list in `settings.shared.json` blocks the Gmail, Google
Drive and Google Calendar connectors by their URLs.

To block one more connector:

1. Run `claude mcp list` and find the URL of the connector.
2. Add an entry to `deniedMcpServers` in
   `modules/home/claude/settings.shared.json`. Use the host of the URL and
   `/*`:

   ```json
   { "serverUrl": "https://mcp.example.com/*" }
   ```

3. Run `ws switch` and start Claude Code again.
4. Run `claude mcp list` again. The connector must not be in the output.

The merge only adds entries. To permit a connector again, remove its entry
from `settings.shared.json` and from `~/.claude/settings.json` on each Mac.

### Use the shared plugins

`enabledPlugins` in `settings.shared.json` turns on one plugin from the
official marketplace of Anthropic, for all projects:

| Plugin | Use |
|---|---|
| `claude-security` | Run `/claude-security` to scan a repository or a diff for vulnerabilities. It runs only when you start it |

Activation only turns the plugins on. Claude Code downloads the plugin files
into `~/.claude/plugins/`. After the first `ws switch` with a new plugin, start
Claude Code and then do a check:

```bash
claude plugin list
```

If a plugin is not in the list, install it one time:

```bash
claude plugin install claude-security@claude-plugins-official
```

The language server plugins of the marketplace, for example `pyright-lsp`,
are not in the list. Each of them needs one fixed language server binary on
the `PATH`. This repository installs no language tools globally, and a project
can use a different checker. Claude runs the check command of the project
instead.

To add one more plugin for all Macs, add `"<name>@<marketplace>": true` to
`enabledPlugins` and run `ws switch`. If you turn off a shared plugin in
Claude Code, the next `ws switch` turns it on again. To remove a shared
plugin, remove it from `settings.shared.json`. Then run
`claude plugin uninstall <name>` on each Mac.

## If activation shows a warning about settings.json

The warning is:

```text
/Users/alice/.claude/settings.json is not valid JSON; shared Claude Code settings were not merged
```

The file has a syntax error. Activation does not change the file.

1. Find the error. In this example, a comma is missing at the end of line 2:

   ```console
   $ jq . ~/.claude/settings.json
   jq: parse error: Expected separator between values at line 3, column 15
   ```

2. Repair the file, or restore it from a backup.
3. Run `ws switch` again.

## Claude Code and VS Code

With the Claude Code extension in VS Code, Claude sees the current file, the
selection and the problems, and VS Code shows each proposed edit as a diff.
Run `claude` in the terminal of VS Code. The status line, the rules and the
permissions of this guide apply there without a change. See
[vscode.md](vscode.md#claude-code).

## See what Claude Code loaded

| Command in Claude Code | Result |
|---|---|
| `/memory` | Shows the instruction files that Claude Code loaded. The rule files are in this list |
| `/status` | Shows the sources of the settings |
