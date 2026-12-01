# VS Code

VS Code is the editor for development on this workstation. Neovim stays as
the editor for quick edits in the terminal. See [neovim.md](neovim.md).

This guide has two parts:

- The base setup is for each Mac. It contains the settings, the theme, and
  the extensions for Markdown and Python.
- Each other stack has its own section, with its own extensions and settings.
  Do only the sections of the stacks that you use on that Mac.

Homebrew installs VS Code as the cask `visual-studio-code`. The cask is in the
shared list in `modules/darwin/homebrew.nix`, thus each Mac gets it. The cask
also installs the `code` command in `/opt/homebrew/bin`.

VS Code updates itself. Activation does not update it. This repository does
not manage the settings or the extensions of VS Code. They stay on each Mac:

| Item | Location |
|---|---|
| The settings | `~/Library/Application Support/Code/User/settings.json` |
| The custom keys | `~/Library/Application Support/Code/User/keybindings.json` |
| The extensions | `~/.vscode/extensions` |

Do the setup one time on each Mac, in the sequence of this guide.

## First start

1. Start VS Code from Spotlight, or run `code` in a terminal.
2. Write the settings. See [The settings](#the-settings).
3. Install the extensions. See [The extensions](#the-extensions).
4. Connect Claude Code. See [Claude Code](#claude-code).
5. Do the section of each other stack that you use on this Mac. See
   [The stacks](#the-stacks).
6. Read [The keys](#the-keys), and keep the cheat sheet near you for the first
   weeks.

VS Code shows a **Sign in** button for Settings Sync. Settings Sync copies the
settings between Macs through a Microsoft or GitHub account. It is not
necessary, because the settings in this guide are complete. On a work Mac, a
personal account also puts the configuration of that Mac into a personal cloud
account.

## Open a project from the terminal

```bash
cd ~/github/myapp
code .
```

`code` opens the directory as a project and gives the terminal back
immediately.

| Command | Result |
|---|---|
| `code .` | Opens the current directory in its own window |
| `code -r .` | Opens the current directory in the window that you used last |
| `code notes.md` | Opens one file in the window that you used last |
| `code -g app.py:42` | Opens a file with the cursor on line 42 |
| `code -d old.json new.json` | Shows the differences between two files |
| `code -w notes.md` | Waits until you close the file. Use this form when a command needs an editor |

### Trust a project

VS Code opens a new directory in Restricted Mode, and shows a banner at the
top of the window. In Restricted Mode, VS Code does not run the code of the
project. Thus the tasks, the debugger, ESLint, the Ruff of the project and
Claude Code are off.

1. For your own project, click **Manage** in the banner, then **Trust**.
2. For a repository that you do not know, read the code first. Stay in
   Restricted Mode until you know what the repository does.

### The .vscode directory

VS Code keeps the settings of one project in the `.vscode` directory of that
project. The files contain no passwords and no user names, and a team usually
commits them:

| File | Contents |
|---|---|
| `.vscode/settings.json` | The settings of the project. They have priority over your settings |
| `.vscode/extensions.json` | The extensions that the project recommends |
| `.vscode/launch.json` | The configurations of the debugger |
| `.vscode/tasks.json` | The commands that VS Code can run for the project |

## The settings

1. Press `Cmd-Shift-P`, and type `user settings json`.
2. Select **Preferences: Open User Settings (JSON)**.
3. Replace the contents of the file with the block below, and save the file.

Until the extensions are installed, VS Code marks some lines of this file.
The marks go away when you install the extensions:

- The two theme lines show a message, and VS Code uses its default colours.
- The line with `charliermarsh.ruff` has a wavy line and the message "Value
  is not accepted". VS Code accepts only a formatter that is installed.
- The settings of an extension, for example `python.testing.pytestEnabled`
  and `markdownlint.config`, are grey, with the message "Unknown
  Configuration Setting".

```jsonc
{
  // Appearance. The theme and the font agree with Ghostty and Neovim.
  "workbench.colorTheme": "Monokai Pro Light (Filter Sun)",
  "workbench.iconTheme": "Monokai Pro Light (Filter Sun) Icons",
  "editor.fontFamily": "'JetBrainsMono Nerd Font', Menlo, monospace",
  "editor.fontSize": 15,
  "editor.fontLigatures": true,
  "terminal.integrated.fontFamily": "'JetBrainsMono Nerd Font'",
  "terminal.integrated.fontSize": 15,
  "editor.minimap.enabled": false,
  "editor.rulers": [80, 100],
  "editor.guides.bracketPairs": "active",
  "workbench.startupEditor": "none",
  "scm.defaultViewMode": "tree",

  // Files. A file is saved when the editor loses the focus, for example
  // when you go to the terminal. Thus Claude Code and the command-line tools
  // always read the current text.
  "files.autoSave": "onFocusChange",
  "files.trimTrailingWhitespace": true,
  "files.insertFinalNewline": true,
  "files.trimFinalNewlines": true,
  "explorer.fileNesting.enabled": true,

  // Directories of tools. They stay out of the file list and the search.
  // .direnv contains links into the Nix store, thus VS Code must not watch it.
  "files.exclude": {
    "**/.direnv": true,
    "**/__pycache__": true,
    "**/.pytest_cache": true,
    "**/.ruff_cache": true
  },
  "files.watcherExclude": {
    "**/.direnv/**": true
  },

  // Editing.
  "editor.linkedEditing": true,
  "diffEditor.hideUnchangedRegions.enabled": true,

  // The terminal. zsh has its own completion, thus the completion list of
  // VS Code is off.
  "terminal.integrated.scrollback": 10000,
  "terminal.integrated.suggest.enabled": false,

  // Git. A file with conflicts opens in the 3-way merge editor. The profile
  // lets a key open lazygit in a tab (see "lazygit in a tab").
  "git.mergeEditor": true,
  "terminal.integrated.profiles.osx": {
    "lazygit": { "path": "lazygit", "overrideName": true }
  },

  // Claude Code is the only assistant. This hides Copilot and its chat.
  "chat.disableAIFeatures": true,
  "chat.copilotCliCommand.enabled": false,

  // Privacy and updates. A new version of an extension is installed three
  // days after its release. A bad release is usually removed before that.
  "telemetry.telemetryLevel": "off",
  "extensions.autoUpdateDelay": 72,

  // Markdown.
  "markdown.validate.enabled": true,
  "markdown.updateLinksOnFileMove.enabled": "prompt",
  "markdownlint.config": {
    "MD013": false
  },
  "[markdown]": {
    "editor.wordWrap": "on",
    "files.trimTrailingWhitespace": false
  },

  // Python. uv supplies Python, Ruff does the lint and the format, Pylance
  // does the type checks. The terminal stays the same as in Ghostty, thus
  // VS Code does not activate the environment there.
  "python.analysis.typeCheckingMode": "standard",
  "python.analysis.autoImportCompletions": true,
  "python.testing.pytestEnabled": true,
  "python.terminal.activateEnvironment": false,
  "python-envs.terminal.autoActivationType": "off",
  "[python]": {
    "editor.defaultFormatter": "charliermarsh.ruff",
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
      "source.fixAll.ruff": "explicit",
      "source.organizeImports.ruff": "explicit"
    }
  },
  "notebook.formatOnSave.enabled": true
}
```

Each stack section below has a block with the name "Settings for this stack".
To add such a block, put its lines before the last `}` of this file, and put
a comma after the line that was the last one before.

Notes about these settings:

- The value `"explicit"` means that the action runs when you press `Cmd-S`. It
  does not run when VS Code saves the file automatically. The format runs in
  the two cases.
- The font size is a preference. Ghostty uses 17. `Cmd-=` and `Cmd--` change
  the size of the full window.
- A setting in the `.vscode/settings.json` file of a project has priority over
  this file.
- The Settings editor (`Cmd-,`) shows the same settings with a search field.
  Type `@modified` there to see only the settings that you changed.

## The extensions

These are the extensions of the base setup, for each Mac. Install them in
this sequence. The theme comes first, because the settings name it. The
Python extension comes before Ruff, because Ruff uses the Python environment
that it finds. Claude Code comes last, because it reads the problems that the
other extensions report.

| Step | Extension | Identifier | Task |
|---|---|---|---|
| 1 | Monokai Pro | `monokai.theme-monokai-pro-vscode` | The colour theme and the file icons |
| 2 | EditorConfig | `EditorConfig.EditorConfig` | Obeys the `.editorconfig` file of a project. VS Code does not read that file without the extension |
| 3 | markdownlint | `DavidAnson.vscode-markdownlint` | Shows style problems in Markdown files |
| 4 | Python | `ms-python.python` | Python support. It also installs Pylance, the Python Debugger and Python Environments |
| 5 | Ruff | `charliermarsh.ruff` | The lint rules and the format for Python |
| 6 | Claude Code | `anthropic.claude-code` | Connects Claude Code to the editor |

Install them from the terminal by their identifiers:

```bash
code --install-extension monokai.theme-monokai-pro-vscode
code --install-extension EditorConfig.EditorConfig
code --install-extension DavidAnson.vscode-markdownlint
code --install-extension ms-python.python
code --install-extension charliermarsh.ruff
code --install-extension anthropic.claude-code
```

Then make sure that the list is correct:

```console
$ code --list-extensions
anthropic.claude-code
charliermarsh.ruff
davidanson.vscode-markdownlint
editorconfig.editorconfig
monokai.theme-monokai-pro-vscode
ms-python.debugpy
ms-python.python
ms-python.vscode-pylance
ms-python.vscode-python-envs
```

Monokai Pro is a paid theme. Without a licence it works, but it shows a
message from time to time. A licence costs 14.50 euros one time. To enter the
licence, press `Cmd-Shift-P` and select **Monokai Pro: enter license**.

HTML, CSS, JSON, TypeScript and JavaScript need no extension for the language
itself. VS Code contains their language support, Emmet and a Markdown preview.
The extensions for the lint and the format of a JavaScript project are in
[JavaScript, TypeScript, HTML and CSS](#javascript-typescript-html-and-css).

### Extensions for a special task

Install these extensions only when you have the task.

| Extension | Identifier | Task |
|---|---|---|
| Jupyter | `ms-toolsai.jupyter` | Notebooks. See [Jupyter notebooks](#jupyter-notebooks) |
| Code Spell Checker | `streetsidesoftware.code-spell-checker` | Spelling in Markdown and in comments |
| Even Better TOML | `tamasfe.even-better-toml` | Colours and checks for `pyproject.toml` and other TOML files |
| YAML | `redhat.vscode-yaml` | Checks YAML files against a schema, for example a workflow of GitHub Actions |
| Nix IDE | `jnoortheen.nix-ide` | Colours for Nix files, for example in this repository |
| Container Tools | `ms-azuretools.vscode-containers` | See [Containers and databases](#containers-and-databases) |
| PostgreSQL | `ms-ossdata.vscode-pgsql` | See [Containers and databases](#containers-and-databases) |

### Rules for a safe extension

An extension runs as your user and can read your files. Malicious copies of
popular extensions are a known attack. Obey these rules:

1. Install an extension by its exact identifier, as in this guide. Do not
   search for a name and click the first result.
2. Look for the blue tick next to the name of the publisher. The tick means
   that the publisher proved that it owns its web domain. Nix IDE and Even
   Better TOML have no tick. For such an extension, make sure that the link to
   its repository is correct.
3. Keep the list short. Do not install an extension for a function that VS
   Code already has. Auto Rename Tag, Auto Close Tag, Bracket Pair Colorizer
   and Markdown Mermaid are examples of extensions that are not necessary now.
4. Do not trust a repository that you do not know. ESLint, Prettier and
   markdownlint run JavaScript from a trusted project.

## Markdown

VS Code contains the Markdown support. No extension is necessary to write and
to read Markdown.

| Keys or action | Result |
|---|---|
| `Cmd-K V` | Opens the preview next to the text. The two sides scroll together |
| `Cmd-Shift-V` | Opens the preview in a tab |
| `Cmd-Shift-O` | Goes to a heading of the document |
| Paste a URL on selected text | Makes a Markdown link from the selection |
| Paste an image from the clipboard | Saves the image as a file next to the document and adds the link |
| `Cmd-Shift-M` | Shows the problems: broken links and the results of markdownlint |

The preview shows Mermaid diagrams and mathematical formulas without an
extension.

For an editor that shows the formatted text while you type, right-click the
tab of the file, select **Reopen Editor With**, and select **Markdown
Editor**. VS Code calls this editor experimental.

The settings in this guide do these things for Markdown:

- `markdown.validate.enabled` shows a link to a file or a heading that does
  not exist.
- `markdown.updateLinksOnFileMove.enabled` asks to update the links when you
  move or rename a file.
- Long lines wrap in the window.
- Spaces at the end of a line stay, because two spaces there are a line break
  in Markdown.

markdownlint shows each problem with a wavy line. Put the cursor on the line
and press `Cmd-.` to repair it. To repair all problems of a file, press
`Cmd-Shift-P` and select **markdownlint: Fix all supported markdownlint
violations in the document**.

The settings turn off the rule MD013 (line length), because tables and links
are frequently longer than 80 characters. A project can have its own rules in
a `.markdownlint.json` file in its root:

```json
{
  "MD013": { "line_length": 100, "tables": false, "code_blocks": false },
  "MD033": false
}
```

## Python with uv

uv supplies Python and the packages. VS Code uses the `.venv` directory that
uv makes in the project. See [projects.md](projects.md#python) for the files
of a Python project.

The tools have these tasks:

| Tool | Task |
|---|---|
| The Python extension | Finds the `.venv`, runs the tests, starts the debugger |
| Pylance | Completion, navigation, rename and the type checks |
| Ruff | The lint rules and the format. Its settings are in `pyproject.toml` |
| pytest | The tests |

Pylance is the only type checker in this setup. The setting
`python.analysis.typeCheckingMode` has the value `standard`, thus Pylance
shows type errors as problems. `ty` from Astral is an alternative, but it is a
beta version, and its extension replaces Pylance. Do not install two type
checkers. They show the same problem two times.

### Set up a Python project one time

1. Add pytest and Ruff to the project. The project then sets their versions,
   and VS Code uses the Ruff in `.venv`:

   ```bash
   cd ~/github/myapp
   uv add --dev pytest ruff
   ```

2. Open the project with `code .`, and trust it.
3. Open a Python file. Make sure that the status bar shows `.venv` with the
   Python version, at the bottom right.
4. If the status bar shows a different Python, press `Cmd-Shift-P`, select
   **Python: Select Interpreter**, and select the entry with `.venv`.
5. Click the Testing icon in the Activity Bar. The view shows the tests of the
   project.

If the tests are not in the `tests` directory, give pytest the path in
`.vscode/settings.json`:

```json
{
  "python.testing.pytestArgs": ["src/tests"]
}
```

### Python: daily work

- When you save a file, Ruff formats it. When you press `Cmd-S`, Ruff also
  repairs the lint problems that it can repair, and it sorts the imports.
- The Problems view (`Cmd-Shift-M`) shows the results of Pylance and of Ruff
  together. `F8` goes to the next problem.
- `Cmd-.` on a problem shows the repairs. For a name that is not imported,
  Pylance offers the import.
- `F2` gives a symbol a new name in all files. `F12` goes to the definition.
  `Shift-F12` shows the references.
- After `uv add`, the new package is available immediately. If Pylance does
  not find it, select **Python: Restart Language Server** in the Command
  Palette.

### Tests and the debugger

- In the Testing view, click the run icon of a test, a file or the full list.
  The same icons are in the gutter of a test file.
- To debug one test, right-click its icon in the gutter and select **Debug
  Test**.
- To debug a script, open the file and press `F5`. Select **Python Debugger**,
  then **Python File**.
- `F9` sets or removes a breakpoint on the current line.

| Key | Action in the debugger |
|---|---|
| `F5` | Start, or continue to the next breakpoint |
| `F10` | Step over |
| `F11` | Step into |
| `Shift-F11` | Step out |
| `Shift-F5` | Stop |

For a program that needs arguments or a module name, write a configuration in
`.vscode/launch.json`. This example starts a FastAPI application with
`uvicorn`:

```jsonc
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "API",
      "type": "debugpy",
      "request": "launch",
      "module": "uvicorn",
      "args": ["myapp.main:app", "--reload"],
      "console": "integratedTerminal",
      "justMyCode": true
    }
  ]
}
```

Set `justMyCode` to `false` to step into the code of the packages.

### Jupyter notebooks

1. Install the Jupyter extension:

   ```bash
   code --install-extension ms-toolsai.jupyter
   ```

2. Add the kernel package to the project. The full `jupyter` package is not
   necessary for notebooks in VS Code:

   ```bash
   uv add --dev ipykernel
   ```

3. Open an `.ipynb` file, or select **Create: New Jupyter Notebook** in the
   Command Palette.
4. Click **Select Kernel** at the top right, then **Python Environments**,
   then the `.venv` of the project.
5. Press `Shift-Enter` to run a cell and go to the next cell.

Example: a project for data analysis.

```bash
mkcd ~/github/analysis
uv init
uv add pandas matplotlib
uv add --dev ipykernel ruff
code .
```

Create `explore.ipynb`, select the kernel, and run this cell:

```python
import pandas as pd
pd.DataFrame({"a": [1, 2, 3]}).describe()
```

Ruff formats the cells of a notebook when you save it. To use JupyterLab in
the browser, without VS Code, run `uv run --with jupyter jupyter lab` in the
project.

## The stacks

The base setup is complete for Markdown and Python. Each section below adds
one more stack. Do a section only on a Mac where you use that stack. Each
section has the same parts: the extensions, the settings, the steps for a
project, and the daily work.

| Stack | Extensions | Section |
|---|---|---|
| JavaScript, TypeScript, HTML, CSS | ESLint, Prettier | [JavaScript, TypeScript, HTML and CSS](#javascript-typescript-html-and-css) |
| Vue | Vue (Official) | [Vue](#vue) |
| Java, Spring | Language Support for Java, Debugger for Java, Test Runner for Java, Spring Boot Tools, Spring Boot Dashboard | [Java and Spring](#java-and-spring) |
| Ruby, Rails | Ruby LSP | [Ruby](#ruby) |
| Elixir, Phoenix | Expert, Phoenix Framework | [Elixir and Phoenix](#elixir-and-phoenix) |
| Go | Go | [Go](#go) |
| Rust | rust-analyzer, LLDB DAP | [Rust](#rust) |
| C, C++ | clangd, CMake Tools, LLDB DAP | [C and C++](#c-and-c) |
| PHP, Laravel | Intelephense, PHP Debug, Laravel | [PHP](#php) |
| Terraform | HashiCorp Terraform | [Terraform](#terraform) |

VS Code starts the extension of a language only when a file of that language
is open. Thus the extensions of one stack do not make the other projects
slow.

Read [The toolchain of a project](#the-toolchain-of-a-project) before the
first stack. It applies to all stacks with a dev shell.

## The toolchain of a project

Each project gets its toolchain from its own files. See
[projects.md](projects.md). The extensions find that toolchain in different
ways:

| Stack | Where the extensions find the tools |
|---|---|
| Python | The `.venv` directory of the project. VS Code finds it automatically |
| TypeScript, ESLint, Prettier, Vue | The `node_modules` directory of the project. They run on the JavaScript runtime that VS Code contains |
| Java, Ruby, Elixir, Go, Rust, C and C++, PHP, Terraform | The dev shell. The extension starts the compiler, the interpreter or the language server from `PATH` |

The terminal of VS Code always has the dev shell. zsh loads it through direnv
there, as in Ghostty.

### Open a project with its dev shell

A VS Code window gets the environment of the terminal that ran the `code`
command. This is true also when VS Code already runs. Thus the rule for a
project with a dev shell is: open it with `code .` from its directory.

```console
$ cd ~/github/myapp
direnv: loading ~/github/myapp/.envrc
direnv: using flake
$ code .
```

The window keeps that environment until you close it. This has four results:

- Use one window for one project. To go to a different project, run `code .`
  in the directory of that project. Do not use **File > Open Recent** or
  **File > Open Folder** for a project with a dev shell. A window that
  changes its folder keeps the environment of the first project.
- When VS Code starts, it can open the windows of the last session again.
  Those windows do not have the dev shell. The setting below turns this off.
- After `nix flake update`, or a change to `flake.nix` or `.envrc`, the
  window has the old environment. **Developer: Reload Window** does not
  change it. Close the window, go to the terminal, wait until direnv loads
  the new dev shell, and run `code .` again.
- `code .` for a directory that is already open only shows its window.

Settings for the stacks that use the dev shell:

```jsonc
  "window.restoreWindows": "none"
```

### Tasks and the dev shell

A task runs in the environment of its window. To make a task independent of
the way that the window opened, put `direnv exec .` before the command.
direnv then loads the dev shell for that one command.

Example: a task in `.vscode/tasks.json` that starts the development server.

```jsonc
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "dev server",
      "type": "shell",
      "command": "direnv exec . pnpm dev",
      "isBackground": true,
      "problemMatcher": []
    }
  ]
}
```

To run the task, press `Cmd-Shift-P`, select **Tasks: Run Task**, and select
`dev server`.

## JavaScript, TypeScript, HTML and CSS

The project gets Node and pnpm from its dev shell. See
[projects.md](projects.md#javascript--typescript--vue--react). TypeScript,
ESLint and Prettier are `devDependencies` of the project, and the extensions
use those versions.

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| ESLint | `dbaeumer.vscode-eslint` | The lint rules for JavaScript and TypeScript |
| Prettier | `esbenp.prettier-vscode` | The format for JavaScript, TypeScript, JSON, HTML and CSS |
| Live Preview (optional) | `ms-vscode.live-server` | Shows an HTML page in VS Code and loads it again after each change |

```bash
code --install-extension dbaeumer.vscode-eslint
code --install-extension esbenp.prettier-vscode
```

Settings for this stack. Prettier does the format, but only in a project that
has a Prettier configuration file. ESLint repairs what it can when you press
`Cmd-S`.

```jsonc
  "js/ts.updateImportsOnFileMove.enabled": "always",
  "js/ts.tsdk.promptToUseWorkspaceVersion": true,
  "prettier.requireConfig": true,
  "[javascript][javascriptreact][typescript][typescriptreact]": {
    "editor.defaultFormatter": "esbenp.prettier-vscode",
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
      "source.fixAll.eslint": "explicit"
    }
  },
  "[json][jsonc][html][css][scss]": {
    "editor.defaultFormatter": "esbenp.prettier-vscode",
    "editor.formatOnSave": true
  }
```

### Set up a JavaScript or TypeScript project one time

1. Load the dev shell and install the packages:

   ```console
   $ cd ~/github/webapp
   direnv: loading ~/github/webapp/.envrc
   direnv: using flake
   $ pnpm install
   ```

2. Open the project with `code .`, and trust it.
3. Open a TypeScript file. Press `Cmd-Shift-P`, select **TypeScript: Select
   TypeScript Version**, then **Use Workspace Version**. VS Code writes the
   path into `.vscode/settings.json`:

   ```json
   {
     "js/ts.tsdk.path": "node_modules/typescript/lib"
   }
   ```

   Without this step, VS Code uses its own TypeScript version. The errors in
   the editor can then be different from the errors of `pnpm tsc`. In a
   cloned project that already has this setting, VS Code asks if it can use
   the version of the project. Select **Allow**.

4. Make sure that the project has an ESLint configuration
   (`eslint.config.js`) and a Prettier configuration. The smallest Prettier
   configuration is a `.prettierrc` file with the contents `{}`.

### JavaScript and TypeScript: daily work

- When you save a file, Prettier formats it. When you press `Cmd-S`, ESLint
  also repairs the problems that it can repair.
- `Cmd-.` shows the repairs and the refactorings for the code at the cursor.
  `Ctrl-Shift-R` shows only the refactorings.
- When you move or rename a file in the Explorer, VS Code updates the imports
  in the other files.
- `Cmd-Shift-P`, then **TypeScript: Restart TS Server**, repairs most cases
  where the editor shows old errors.
- In HTML, type an Emmet abbreviation and press `Tab`. For example,
  `ul>li.item*3` becomes a list with three items.
- When you change the name of an HTML tag, VS Code changes the closing tag
  with it. This is the setting `editor.linkedEditing`.
- Hold the pointer on a colour value in CSS to open the colour picker.

### Run and debug

Run the commands of the project in the terminal of VS Code (``Ctrl-` ``). The
dev shell is loaded there:

```bash
pnpm dev
pnpm test
```

To debug Node code, use the JavaScript Debug Terminal. It needs no
configuration:

1. Press `Cmd-Shift-P`, and select **Debug: JavaScript Debug Terminal**.
2. Set a breakpoint with `F9`.
3. Run the command in that terminal, for example `pnpm dev` or
   `pnpm vitest run`. The debugger stops at the breakpoint.

To debug code in the browser, press `Cmd-Shift-P`, select **Debug: Open
Link**, and type the address of the development server, for example
`http://localhost:5173`.

### A project that uses Biome

Biome does the lint and the format in one tool. Install the Biome extension,
and put these settings in the `.vscode/settings.json` of that project:

```json
{
  "[javascript][javascriptreact][typescript][typescriptreact][json][jsonc][css]": {
    "editor.defaultFormatter": "biomejs.biome",
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
      "source.fixAll.biome": "explicit",
      "source.organizeImports.biome": "explicit"
    }
  }
}
```

## Vue

Do the section
[JavaScript, TypeScript, HTML and CSS](#javascript-typescript-html-and-css)
first. Vue adds one extension to that stack. React needs no extension. VS
Code contains the support for JSX and TSX.

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| Vue (Official) | `Vue.volar` | The language support for `.vue` files |
| Vitest (optional) | `vitest.explorer` | Shows the Vitest tests in the Testing view |
| Tailwind CSS IntelliSense (optional) | `bradlc.vscode-tailwindcss` | Completion for Tailwind classes. Only for a project that uses Tailwind |

```bash
code --install-extension Vue.volar
```

Settings for this stack:

```jsonc
  "[vue]": {
    "editor.defaultFormatter": "esbenp.prettier-vscode",
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
      "source.fixAll.eslint": "explicit"
    }
  }
```

Notes:

- The Vue extension uses the TypeScript support of VS Code. Do not set
  `js/ts.experimental.useTsgo` to on. The Vue extension does not work with
  that TypeScript version.
- The Vitest extension starts `node` from `PATH`. Thus it needs a window with
  the dev shell. See
  [Open a project with its dev shell](#open-a-project-with-its-dev-shell).
- If the editor shows old errors in a `.vue` file, select **Vue: Restart
  Server** in the Command Palette.
- To debug in the browser, press `Cmd-Shift-P`, select **Debug: Open Link**,
  and type the address of the Vite server, for example
  `http://localhost:5173`.

## Java and Spring

The dev shell supplies the JDK and `JAVA_HOME`. See
[projects.md](projects.md#java--spring). The Java extension contains its own
Java for its language server. It uses the JDK of the dev shell to compile and
to run the project. It finds that JDK from `JAVA_HOME` when the window opens.

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| Language Support for Java | `redhat.java` | Completion, navigation, refactoring, the format, the import of Maven and Gradle projects. It includes the Lombok support |
| Debugger for Java | `vscjava.vscode-java-debug` | Run and debug |
| Test Runner for Java | `vscjava.vscode-java-test` | JUnit and TestNG in the Testing view |
| Spring Boot Tools | `vmware.vscode-spring-boot` | Completion in `application.properties` and `application.yml`, navigation to beans and endpoints |
| Spring Boot Dashboard | `vscjava.vscode-spring-boot-dashboard` | Starts, stops and debugs Spring Boot applications |
| Maven for Java (optional) | `vscjava.vscode-maven` | A tree of the Maven goals |
| Gradle for Java (optional) | `vscjava.vscode-gradle` | A tree of the Gradle tasks |

```bash
code --install-extension redhat.java
code --install-extension vscjava.vscode-java-debug
code --install-extension vscjava.vscode-java-test
code --install-extension vmware.vscode-spring-boot
code --install-extension vscjava.vscode-spring-boot-dashboard
```

Settings for this stack:

```jsonc
  "java.configuration.updateBuildConfiguration": "automatic",
  "java.debug.settings.hotCodeReplace": "auto",
  "[java]": {
    "editor.defaultFormatter": "redhat.java",
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
      "source.organizeImports": "explicit"
    }
  }
```

### Java: set up a project one time

1. Load the dev shell, and make sure that Java has the version of the
   project:

   ```console
   $ cd ~/github/myapp
   direnv: loading ~/github/myapp/.envrc
   direnv: using flake
   $ java -version 2>&1 | head -1
   openjdk version "21.0.11" 2026-04-21 LTS
   ```

2. Open the project with `code .`, and trust it.
3. Open a Java file. The extension imports the Maven or Gradle project. The
   first import downloads the dependencies, and this can take some minutes.
   The status bar shows the progress.
4. Press `Cmd-Shift-P`, and select **Java: Configure Java Runtime**. Make
   sure that the JDK of the project has a path in `/nix/store` and the
   version of the project.

The format comes from the formatter of the extension. A project can have its
own style file. Put the file in the project, and name it in
`.vscode/settings.json`:

```json
{
  "java.format.settings.url": ".vscode/eclipse-formatter.xml"
}
```

A project that uses Spotless or google-java-format does the format in its
build, for example with `./mvnw spotless:apply`. For such a project, set
`editor.formatOnSave` to `false` in the `[java]` block of its
`.vscode/settings.json`.

### Java: daily work

- When you save a file, the extension formats it. When you press `Cmd-S`, it
  also sorts the imports and removes the ones that are not used.
- To run or debug a program, click **Run** or **Debug** above its `main`
  method.
- For a Spring Boot application, click the Spring Boot Dashboard icon in the
  Activity Bar. The dashboard shows the applications, their beans and their
  endpoints. Click the run icon or the debug icon of an application.
- While you debug, a saved change to the body of a method goes into the
  running program. This is the setting `java.debug.settings.hotCodeReplace`.
- The Testing view shows the tests. The same icons are in the gutter of a
  test class.
- The setting `java.configuration.updateBuildConfiguration` loads the
  project again after a change to `pom.xml` or `build.gradle`.
- When the editor shows errors that the build does not have, select **Java:
  Clean Java Language Server Workspace** in the Command Palette.
- Run the build in the terminal, for example `./mvnw verify` or
  `./gradlew build`.

## Ruby

The dev shell supplies Ruby, and Bundler installs the gems into `.gems` in
the project. See [projects.md](projects.md#ruby-rails-sinatra-padrino).

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| Ruby LSP | `Shopify.ruby-lsp` | Completion, navigation, the format, the lint results, the tests, the debugger, ERB files |

```bash
code --install-extension Shopify.ruby-lsp
```

Settings for this stack. The value `none` tells Ruby LSP to use the Ruby of
its window, which is the Ruby of the dev shell:

```jsonc
  "rubyLsp.rubyVersionManager": {
    "identifier": "none"
  }
```

The extension itself turns on the format when you save a Ruby file.

### Ruby: set up a project one time

1. Make sure that the linter is in the `Gemfile` of the project. Ruby LSP
   uses RuboCop or Standard only when the `Gemfile` names it:

   ```ruby
   group :development do
     gem "rubocop", require: false   # or "standard"
   end
   ```

2. Load the dev shell and install the gems:

   ```console
   $ cd ~/github/myapp
   direnv: loading ~/github/myapp/.envrc
   direnv: using flake
   $ bundle install
   ```

3. Add `.ruby-lsp/` to the `.gitignore` of the project. Ruby LSP keeps its
   own bundle in that directory.
4. Open the project with `code .`, and trust it.
5. Open a Ruby file. Ruby LSP installs its gems into `.gems` the first time.
   Click **{}** next to `Ruby` at the right of the status bar. Make sure
   that the Ruby version is the version of the project.

For a project that uses Standard, put these settings in its
`.vscode/settings.json`:

```json
{
  "rubyLsp.formatter": "standard",
  "rubyLsp.linters": ["standard"]
}
```

### Ruby: daily work

- When you save a file, RuboCop or Standard formats it. The Problems view
  shows the lint results.
- For a Rails application, Ruby LSP adds its Rails support automatically. The
  application must start without an error, because Ruby LSP loads it.
- The Testing view shows the Minitest tests. For RSpec, add
  `gem "ruby-lsp-rspec", require: false` to the development group of the
  `Gemfile`.
- **Ruby LSP: Go to relevant file** goes from a class to its test and back.
- When the editor shows old results, select **Ruby LSP: Restart**.

To debug, add a configuration to `.vscode/launch.json`. The first
configuration runs the open file. The second connects to a Rails server:

```jsonc
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "ruby_lsp",
      "request": "launch",
      "name": "Debug the open file",
      "program": "ruby ${file}"
    },
    {
      "type": "ruby_lsp",
      "request": "attach",
      "name": "Attach to the Rails server"
    }
  ]
}
```

For the second configuration, start the server in the terminal first:

```bash
bundle exec rdbg -O -n -c -- bin/rails server -p 3000
```

## Elixir and Phoenix

The dev shell supplies Elixir, Erlang and Expert. mix and hex keep their
caches in the project. See [projects.md](projects.md#elixir--phoenix).

Expert is the language server of the Elixir team. It replaces the three
older servers: ElixirLS, Lexical and Next LS. Its publisher calls it an early
version.

| Expert has | Expert does not have |
|---|---|
| Go to definition, find references, go to implementation, call hierarchy | A debugger |
| Go to a symbol in the file and in the project, hover, completion | The tests in the Testing view |
| The compiler errors and warnings while you type | Dialyzer in the editor |
| The format, also for HEEx templates | Rename |
| Code actions, for example add an alias or extract a function | Credo in the editor |

These functions are sufficient to read and to edit code. The other tasks stay
in the terminal. See [Elixir: daily work](#elixir-daily-work).

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| Expert | `ExpertLSP.expert` | Connects VS Code to the Expert of the dev shell. Colours for Elixir and EEx files |
| Phoenix Framework | `phoenixframework.phoenix` | Colours for HEEx templates and `~H` sigils |

```bash
code --install-extension ExpertLSP.expert
code --install-extension phoenixframework.phoenix
```

The publishers of the two extensions have no blue tick. The first extension
comes from the Expert team, and the second from the Phoenix team. Do not
install ElixirLS (`JakeBecker.elixir-ls`) together with Expert. The two
extensions then format and examine the same files. ElixirLS also does not
support the Elixir 1.18 with Erlang/OTP 28 that the dev shell supplies.

Settings for this stack. The first two lines use the Expert of the dev shell,
which agrees with the Elixir of the project. Without them, the extension
looks for a version manager and downloads its own copy of Expert:

```jsonc
  "expert.server.versionManager": "none",
  "expert.server.releasePathOverride": "expert",
  "files.associations": {
    "*.heex": "phoenix-heex"
  },
  "[elixir][eex][html-eex][phoenix-heex]": {
    "editor.defaultFormatter": "ExpertLSP.expert",
    "editor.formatOnSave": true
  }
```

### Elixir: set up a project one time

1. Load the dev shell. Install hex and rebar into the project, and get the
   dependencies:

   ```console
   $ cd ~/github/myapp
   direnv: loading ~/github/myapp/.envrc
   direnv: using flake
   $ mix local.hex --force
   $ mix local.rebar --force
   $ mix deps.get
   ```

2. Make sure that the dev shell contains Expert:

   ```console
   $ which expert
   /nix/store/<hash>-expert-0.2.4/bin/expert
   ```

3. Open the project with `code .`, and trust it.
4. Open an Elixir file. Expert builds its engine for the Elixir version, then
   it compiles the project and makes an index. The first start for an Elixir
   version takes less than one minute and needs the network.
5. Open the Output view (`Cmd-Shift-U`), and select **Expert** in the list.
   Make sure that the log shows the Elixir of the dev shell and the end of
   the index:

   ```text
   [myapp] Found elixir executable at /nix/store/<hash>-elixir-1.18.6/bin/elixir
   [myapp] Engine initialized for project myapp
   Compiled myapp in 2.7 seconds
   Indexed 4 source files in 16ms
   ```

Expert keeps its build and its index in the `.expert` directory of the
project. That directory contains its own `.gitignore` file, thus Git does not
show it. Expert does not change `_build`.

To get the format for HEEx templates, the `.formatter.exs` file of the
project must name the plugin. A new Phoenix project already has these lines:

```elixir
[
  plugins: [Phoenix.LiveView.HTMLFormatter],
  inputs: ["*.{heex,ex,exs}", "{config,lib,test}/**/*.{heex,ex,exs}"]
]
```

### Elixir: daily work

- `F12` goes to the definition of a function or a module. `Shift-F12` shows
  the references. `Cmd-F12` goes from a behaviour or a protocol to its
  implementations.
- `Cmd-T` finds a module or a function in the project by its name.
- Right-click a function and select **Show Call Hierarchy** to see the
  functions that call it.
- When you save a file, Expert formats it as `mix format` does. The format
  obeys the `.formatter.exs` file of the project.
- The Problems view shows the compiler errors and warnings.
- When the editor shows old results, select **Expert: Restart language
  server**. If the search does not find a symbol, select **Expert: Rebuild
  code search index**.

Do these tasks in the terminal:

| Task | Command |
|---|---|
| Run all tests | `mix test` |
| Run one test | `mix test test/myapp/user_test.exs:12` |
| Start Phoenix with a shell | `iex -S mix phx.server` |
| Stop at a line | Put `dbg()` or `IEx.pry()` in the code, and start the program with `iex` |
| Credo | `mix credo` |
| Dialyzer | `mix dialyzer`, with the `dialyxir` package in `mix.exs` |

## Go

The dev shell supplies Go, gopls, delve and golangci-lint. See
[projects.md](projects.md#go).

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| Go | `golang.go` | Completion, navigation, the format, the lint results, the tests, the debugger |

```bash
code --install-extension golang.go
```

Settings for this stack. The first line stops the questions about new
versions of the tools, because the tools come from the dev shell. The other
lines select golangci-lint as the linter:

```jsonc
  "go.toolsManagement.checkForUpdates": "local",
  "go.lintTool": "golangci-lint-v2",
  "go.alternateTools": {
    "golangci-lint-v2": "golangci-lint"
  }
```

The extension itself turns on the format and the sort of the imports when you
save a Go file.

The debugger needs the developer mode of macOS. Turn it on one time on each
Mac:

```bash
sudo /usr/sbin/DevToolsSecurity -enable
```

### Go: set up a project one time

1. Open the project with `code .` from its directory, and trust it.
2. Press `Cmd-Shift-P`, and select **Go: Locate Configured Go Tools**. Make
   sure that `go`, `gopls` and `dlv` have a path in `/nix/store`.
3. If the extension asks to install or to update a tool, select **Cancel**.
   An installation goes into `~/go/bin`, and the extension then uses that
   copy in place of the tool of the dev shell.

### Go: daily work

- When you save a file, gopls formats it and sorts the imports.
- golangci-lint examines the package when you save. Its settings are in the
  `.golangci.yml` file of the project.
- Click **run test** or **debug test** above a test function. The Testing
  view shows all tests.
- To debug a program, open its `main.go`, press `F5`, and select **Go: Launch
  Package**.
- When the editor shows old results, select **Go: Restart Language Server**.

## Rust

The dev shell supplies rustc, cargo, rustfmt, clippy and rust-analyzer. See
[projects.md](projects.md#rust).

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| rust-analyzer | `rust-lang.rust-analyzer` | Completion, navigation, the format, the results of clippy, the tests |
| LLDB DAP | `llvm-vs-code-extensions.lldb-dap` | The debugger. It uses the LLDB of the Xcode Command Line Tools |

```bash
code --install-extension rust-lang.rust-analyzer
code --install-extension llvm-vs-code-extensions.lldb-dap
```

Settings for this stack. The first line uses the rust-analyzer of the dev
shell, which agrees with the compiler of the project:

```jsonc
  "rust-analyzer.server.path": "rust-analyzer",
  "rust-analyzer.check.command": "clippy",
  "rust-analyzer.testExplorer": true,
  "lldb-dap.executable-path": "/Library/Developer/CommandLineTools/usr/bin/lldb-dap",
  "[rust]": {
    "editor.defaultFormatter": "rust-lang.rust-analyzer",
    "editor.formatOnSave": true
  }
```

### Rust: set up a project one time

1. Open the project with `code .` from its directory, and trust it.
2. Open a Rust file. Press `Cmd-Shift-P`, and select **rust-analyzer:
   Status**. Make sure that the status shows no error about the standard
   library.

### Rust: daily work

- When you save a file, rustfmt formats it, and clippy examines the project.
- Click **Run** or **Debug** above `fn main` or above a test function. The
  Testing view shows all tests.
- `Cmd-.` on a line shows the repairs and the changes that rust-analyzer
  offers.
- When the editor shows old results, select **rust-analyzer: Restart
  server**.
- CodeLLDB (`vadimcn.vscode-lldb`) is a second debugger. It shows the values
  of Rust types more clearly, but its publisher has no blue tick.

## C and C++

The compiler is Apple clang from the Xcode Command Line Tools. The dev shell
supplies CMake, pkg-config and the libraries. See
[projects.md](projects.md#c--c). clangd, clang-format and the debugger also
come from the Xcode Command Line Tools. Thus they agree with the compiler.

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| clangd | `llvm-vs-code-extensions.vscode-clangd` | Completion, navigation, the format, the checks of clang-tidy |
| CMake Tools | `ms-vscode.cmake-tools` | Configure, build, run and test with CMake |
| LLDB DAP | `llvm-vs-code-extensions.lldb-dap` | The debugger |

```bash
code --install-extension llvm-vs-code-extensions.vscode-clangd
code --install-extension ms-vscode.cmake-tools
code --install-extension llvm-vs-code-extensions.lldb-dap
```

Do not install the C/C++ extension of Microsoft (`ms-vscode.cpptools`)
together with clangd. The two extensions then show each result two times.

Settings for this stack:

```jsonc
  "clangd.path": "/usr/bin/clangd",
  "clangd.arguments": ["--clang-tidy"],
  "cmake.debugConfig": {
    "type": "lldb-dap"
  },
  "lldb-dap.executable-path": "/Library/Developer/CommandLineTools/usr/bin/lldb-dap",
  "[c][cpp]": {
    "editor.defaultFormatter": "llvm-vs-code-extensions.vscode-clangd",
    "editor.formatOnSave": true
  }
```

### C and C++: set up a project one time

1. Open the project with `code .` from its directory, and trust it. CMake
   Tools gets `cmake` from the dev shell.
2. CMake Tools asks for a kit or a preset. Select the preset of the project.
   If the project has no presets, select the kit with **Clang** and the path
   `/usr/bin/clang`.
3. Press `Cmd-Shift-P`, and select **CMake: Configure**. CMake writes
   `build/compile_commands.json`. clangd finds that file automatically.
4. Select **clangd: Restart language server** one time after the first
   configure.

### C and C++: daily work

- When you save a file, clangd formats it. The style comes from the
  `.clang-format` file of the project. The checks come from its `.clang-tidy`
  file.
- `F7` builds the project. `Shift-F5` starts the debugger for the target that
  is selected. `Ctrl-Shift-F5` runs the target without the debugger.
- `Option-Cmd-O` goes from a source file to its header and back.
- The Testing view shows the tests of CTest.
- After a change to `CMakeLists.txt` that the editor does not see, select
  **CMake: Delete Cache and Reconfigure**.

## PHP

The dev shell supplies PHP and Composer. The tools of the project are in
`vendor/bin`. See [projects.md](projects.md#php).

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| Intelephense | `bmewburn.vscode-intelephense-client` | Completion, navigation, the problems, the format |
| PHP Debug | `xdebug.php-debug` | The debugger, with Xdebug |
| Laravel (only for Laravel) | `laravel.vscode-laravel` | Routes, views, configuration, Blade templates, Pint, the tests |

```bash
code --install-extension bmewburn.vscode-intelephense-client
code --install-extension xdebug.php-debug
```

Intelephense has free functions and functions that need a licence. The
licence costs 30 euros one time. To enter it, select **Intelephense: Enter
licence key**.

| Free | With a licence |
|---|---|
| Go to definition, find references, go to a symbol | Go to implementation, go to type definition |
| Completion, hover, signature help | Rename, code actions |
| The problems, the format | Type hierarchy, code lenses, inlay hints |

The free functions are sufficient to read code. Without a licence, find the
classes that implement an interface with `Shift-F12` on the name of the
interface.

Settings for this stack. The first two lines turn off the basic PHP support
of VS Code, because Intelephense replaces it:

```jsonc
  "php.suggest.basic": false,
  "php.validate.enable": false,
  "intelephense.environment.phpVersion": "8.4.0",
  "[php]": {
    "editor.defaultFormatter": "bmewburn.vscode-intelephense-client",
    "editor.formatOnSave": true
  }
```

### PHP: set up a project one time

1. Load the dev shell and install the packages:

   ```console
   $ cd ~/github/myapp
   direnv: loading ~/github/myapp/.envrc
   direnv: using flake
   $ composer install
   ```

2. Open the project with `code .`, and trust it.
3. Open a PHP file. Intelephense makes an index of the project and of
   `vendor`.

For a Laravel project that formats with Pint, install the Laravel extension,
and put these settings in the `.vscode/settings.json` of the project. Pint
then formats the file after each save, and Intelephense does not:

```json
{
  "Laravel.pint.runOnSave": true,
  "[php]": {
    "editor.formatOnSave": false
  }
}
```

### PHP: daily work

- When you save a file, Intelephense formats it in the PSR-12 style.
- The Problems view shows the errors that Intelephense finds. For PHPStan,
  run `vendor/bin/phpstan analyse` in the terminal.
- Run the tests in the terminal with `vendor/bin/phpunit` or
  `vendor/bin/pest`. In a Laravel project, the Laravel extension shows the
  tests in the Testing view.
- When completion does not find a class, select **Intelephense: Index
  workspace**.

To debug, the PHP of the dev shell must contain Xdebug. See
[projects.md](projects.md#php) for that dev shell. Then add this
configuration to `.vscode/launch.json`:

```jsonc
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Listen for Xdebug",
      "type": "php",
      "request": "launch",
      "port": 9003
    }
  ]
}
```

1. Set a breakpoint with `F9`, and press `F5`. VS Code waits for Xdebug.
2. Start the script or the server with the variable `XDEBUG_TRIGGER`:

   ```bash
   XDEBUG_TRIGGER=1 php artisan serve
   ```

## Terraform

The dev shell supplies Terraform and tflint. See
[projects.md](projects.md#terraform).

Extensions for this stack:

| Extension | Identifier | Task |
|---|---|---|
| HashiCorp Terraform | `hashicorp.terraform` | Completion, navigation, validation and the format |

```bash
code --install-extension hashicorp.terraform
```

For a project that uses OpenTofu, install `opentofu.vscode-opentofu` in place
of this extension.

Settings for this stack:

```jsonc
  "[terraform]": {
    "editor.defaultFormatter": "hashicorp.terraform",
    "editor.formatOnSave": true
  },
  "[terraform-vars]": {
    "editor.defaultFormatter": "hashicorp.terraform",
    "editor.formatOnSave": true
  }
```

### Terraform: set up a project one time

1. Load the dev shell, and get the providers and the rules of tflint:

   ```console
   $ cd ~/github/infra
   direnv: loading ~/github/infra/.envrc
   direnv: using flake
   $ terraform init
   $ tflint --init
   ```

2. Open the project with `code .`, and trust it. The extension uses the
   `terraform` command of the dev shell for the format, and it reads the
   providers from `.terraform`.

### Terraform: daily work

- When you save a file, the extension formats it as `terraform fmt` does.
- Completion knows the resources and the arguments of the providers after
  `terraform init`.
- **HashiCorp Terraform: validate** and **HashiCorp Terraform: plan** in the
  Command Palette run the two commands in the terminal.
- For tflint, run `tflint` in the terminal.
- The extension adds a view with a login to HCP Terraform. The login is not
  necessary. Right-click the view and hide it.

## Git

VS Code contains its Git support. No extension is necessary, and GitLens is
not a part of this setup. lazygit, ec and delta continue to work in the
terminal of VS Code as they do in Ghostty. See [git.md](git.md).

| Part | Where | Function |
|---|---|---|
| Source Control view | `Ctrl-Shift-G` | The changed files. Stage, commit, pull, push, stash |
| Graph | The lower part of the Source Control view | The history of all branches. Right-click a commit to make a branch or a tag from it, to cherry-pick it, or to compare it |
| Timeline | The lower part of the Explorer | The commits and the local history of the open file |
| Blame | The status bar | The author and the age of the current line. Click it to see the commit |
| Change marks | The gutter of the editor | A coloured bar next to each changed line. Click the bar to see the old text |

The setting `scm.defaultViewMode` shows the changed files as a tree, as
IntelliJ IDEA does.

To see the blame at the end of each line, select **Git: Toggle Git Blame
Editor Decoration** in the Command Palette.

### Example: commit a part of your changes

1. Press `Ctrl-Shift-G`. The view shows the changed files below **Changes**.
2. Click a file. The diff editor shows the old text at the left and the new
   text at the right.
3. To stage the full file, click **+** next to its name. To stage only some
   lines, select them in the diff editor and press `Cmd-K Option-Cmd-S`.
4. Type the message in the field at the top, and press `Cmd-Enter`.

The gitleaks scan of this workstation also runs for a commit from VS Code. If
the scan stops the commit, VS Code shows an error. Click **Show Command
Output** to read the result of the scan. See
[git.md](git.md#when-the-scan-finds-a-secret).

| Keys | Action |
|---|---|
| `Ctrl-Shift-G` | Open the Source Control view |
| `Cmd-Enter` | Commit, when the cursor is in the message field |
| `Cmd-K Option-Cmd-S` | Stage the selected lines |
| `Cmd-K Cmd-N` | Unstage the selected lines |
| `Cmd-K Cmd-R` | Discard the changes in the selected lines |
| `Option-F3` / `Shift-Option-F3` | Go to the next / previous change of the file, and show the old text |
| `Option-F5` / `Shift-Option-F5` | Go to the next / previous change in the diff editor |

### Resolve a conflict in three panes

After a merge or a rebase with conflicts, the Source Control view shows the
files below **Merge Changes**. Click a file. Because `git.mergeEditor` is on,
the file opens in the merge editor.

Set the layout one time. Click **...** at the top right of the merge editor,
and select **Column Layout**. The merge editor then has three columns:

| Left | Middle | Right |
|---|---|---|
| Incoming: the changes that come in | Result: the file that Git keeps | Current: the branch that you are on |

The sides are opposite to IntelliJ IDEA, which shows your changes at the left.
VS Code has no setting to change the sides.

1. To see the common ancestor also, click **...** and select **Show Base**.
2. Above each conflict, click **Accept Incoming**, **Accept Current** or
   **Accept Combination**. You can also type in the Result column.
3. Use the arrows in the toolbar of the Result column to go to the next
   conflict that is not resolved.
4. When no conflict is left, click **Complete Merge**, or press `Cmd-Enter`.
   VS Code stages the file and closes the merge editor.
5. When no file is left below **Merge Changes**, commit. For a rebase, run
   `git rebase --continue` in the terminal.

Caution: during a rebase, the two names change their meaning. **Current** is
the branch that you rebase onto, and **Incoming** is your own commit.

ec stays available as the second tool for the same task. Run `git mergetool`
in the terminal, or open ec from lazygit. See
[git.md](git.md#solve-a-merge-conflict).

### lazygit in a tab

The settings in this guide contain a terminal profile with the name `lazygit`.
A custom key opens that profile in a tab of the editor area. See
[Custom keys](#custom-keys) for the key. lazygit then uses the full window,
and `q` closes the tab.

When you press `e` on a file in lazygit, Neovim opens in the same tab.

## Claude Code

Claude Code works in VS Code in two ways:

| | Claude Code in the terminal of VS Code | The panel of the extension |
|---|---|---|
| The status line of this workstation | Yes | No |
| The `!` prefix for a shell command | Yes | No |
| Commands and skills | All | A part of them |
| Settings, permissions and history | `~/.claude` | The same `~/.claude` |
| A proposed edit | Opens in the diff editor of VS Code | Shows as a diff with buttons to accept or reject |
| A list of past sessions | `/resume` | A list in the side bar |

Use Claude Code in the terminal of VS Code, with the extension installed. The
terminal gives you all functions of Claude Code and the configuration of this
workstation. The extension connects the two programs: Claude sees the open
file, the selection and the problems, and each proposed edit opens in the diff
editor. The panel stays available for a short question.

Both ways use the Claude subscription. No API key is necessary. The panel asks
you to sign in through the browser the first time. In the terminal, `/status`
shows the account in use.

### Connect Claude Code one time

1. Install the extension `anthropic.claude-code`. See
   [The extensions](#the-extensions).
2. Open a project, and open the terminal with ``Ctrl-` ``.
3. Run `claude`. Claude Code connects to VS Code automatically.
4. Run `/terminal-setup` in Claude Code. This command adds a key to
   `keybindings.json`: `Shift-Enter` then starts a new line in the prompt. It
   also changes two terminal settings of VS Code for a correct display.

Claude Code in a Ghostty window can also connect. Run `/ide` there while the
project is open in VS Code.

### Daily use

| Keys or action | Result |
|---|---|
| ``Ctrl-` `` | Shows the terminal, or hides it |
| `Cmd-1` | Goes back to the editor |
| Select text in the editor | Claude Code sees the selection. Ask about "this code" |
| `Cmd-Esc` | Opens the panel of the extension |
| `Option-K` | Adds a reference to the selected lines to the prompt of the panel |
| `Cmd-J` | Shows or hides the lower panel with the terminal |

- The terminal can also be a tab next to the code. Press `Cmd-Shift-P`, and
  select **Terminal: Create New Terminal in Editor Area to the Side**. Then
  run `claude` there.
- The settings save a file when the editor loses the focus. Thus Claude Code
  reads the text that you see.
- The terminal of VS Code does not send a notification of macOS when Claude
  Code waits for you. To hear a sound, add the line
  `"preferredNotifChannel": "terminal_bell"` to `~/.claude/settings.json`.
- In the panel, Claude does not get the contents of a file that Git ignores
  or that `files.exclude` hides. This filter does not apply to Claude Code in
  the terminal. There, the permission rules in `~/.claude/settings.json`
  apply. See [claude-code.md](claude-code.md).

## The keys

Learn the default keys of VS Code. The official list for macOS is one page:
<https://code.visualstudio.com/shortcuts/keyboard-shortcuts-macos.pdf>.

The most important key is `Cmd-Shift-P`, the Command Palette. It finds each
command by its name and shows the keys of the command. Use it until your
hands know the keys.

This workstation helps in two ways. The function keys are standard function
keys, thus `F12` works without the `Fn` key. The macOS shortcuts for
`Ctrl-Space`, `Ctrl-Up`, `Ctrl-Down`, `Ctrl-Left`, `Ctrl-Right` and `F11` are
off, thus VS Code gets these keys.

### Find and go

| Keys | Action |
|---|---|
| `Cmd-Shift-P` | Command Palette: all commands |
| `Cmd-P` | Go to a file by its name |
| `Cmd-Shift-O` | Go to a symbol in the file |
| `Cmd-T` | Go to a symbol in the project |
| `Ctrl-G` | Go to a line |
| `F12` | Go to the definition |
| `Option-F12` | Show the definition in a small window |
| `Cmd-F12` | Go to the implementation |
| `Shift-F12` | Show the references |
| `Ctrl--` / `Ctrl-Shift--` | Go back / go forward |
| `Ctrl-Tab` | Go to a file that you used recently |
| `Cmd-Shift-F` / `Cmd-Shift-H` | Find / replace in all files |
| `F8` | Go to the next problem |

### Edit

| Keys | Action |
|---|---|
| `Cmd-.` | Quick Fix: repairs and refactorings at the cursor |
| `F2` | Rename a symbol in all files |
| `Shift-Option-F` | Format the document |
| `Cmd-/` | Make the line a comment, or the opposite |
| `Option-Up` / `Option-Down` | Move the line up / down |
| `Shift-Option-Up` / `Shift-Option-Down` | Copy the line up / down |
| `Cmd-Shift-K` | Delete the line |
| `Cmd-D` | Select the next occurrence of the selection, with one more cursor |
| `Cmd-Shift-L` | Select all occurrences of the selection |
| `Option-Cmd-Up` / `Option-Cmd-Down` | Add a cursor above / below |
| `Ctrl-Shift-Cmd-Right` / `Ctrl-Shift-Cmd-Left` | Make the selection larger / smaller |
| `Option-Cmd-[` / `Option-Cmd-]` | Close / open the fold at the cursor |
| `Ctrl-Space` | Show the completion list |

### Windows and views

| Keys | Action |
|---|---|
| `Cmd-B` | Show or hide the side bar |
| `Cmd-J` | Show or hide the lower panel |
| ``Ctrl-` `` | Show or hide the terminal |
| ``Ctrl-Shift-` `` | Open a new terminal |
| `Cmd-Shift-E` | The Explorer |
| `Ctrl-Shift-G` | The Source Control view |
| `Cmd-Shift-M` | The Problems view |
| `Cmd-Shift-X` | The Extensions view |
| `Cmd-\` | Split the editor |
| `Cmd-1` / `Cmd-2` | Go to the first / second editor group |
| `Cmd-0` | Go to the side bar |
| `Cmd-K Z` | Zen mode: only the text. `Esc Esc` goes back |
| `Cmd-,` | The settings |
| `Cmd-K Cmd-S` | The list of all keys |

`Cmd-K Z` means: press `Cmd-K`, release the keys, then press `Z`.

### From IntelliJ IDEA to VS Code

| Action | IntelliJ IDEA | VS Code |
|---|---|---|
| Find a file, a symbol or an action | `Shift Shift` | `Cmd-P`, `Cmd-T`, `Cmd-Shift-P` |
| Recent files | `Cmd-E` | `Ctrl-Tab`, or `Cmd-P` |
| Show the repairs | `Option-Enter` | `Cmd-.` |
| Rename | `Shift-F6` | `F2` |
| Go to the definition | `Cmd-B` | `F12` |
| Find the usages | `Option-F7` | `Shift-F12` |
| Format the code | `Option-Cmd-L` | `Shift-Option-F` |
| Make the selection larger | `Option-Up` | `Ctrl-Shift-Cmd-Right` |
| Duplicate the line | `Cmd-D` | `Shift-Option-Down` |
| Delete the line | `Cmd-Backspace` | `Cmd-Shift-K` |
| The project tree | `Cmd-1` | `Cmd-Shift-E` |
| The terminal | `Option-F12` | ``Ctrl-` `` |

Caution: three keys do a different thing in VS Code. `Cmd-B` hides the side
bar, `Cmd-D` selects the next occurrence, and `Option-Up` moves the line.

### Keys on a keyboard layout that is not U.S.

The tables give the keys of the U.S. layout. On the Serbian layouts, the
characters `/`, `\`, `[`, `]`, `-` and `` ` `` are on other keys. The list of
all keys (`Cmd-K Cmd-S`) shows each key for the layout that is active. Type
the name of a command there to see its key.

### Custom keys

Add a custom key only when a command has no key and you use it each day. Too
many custom keys make the default keys hard to learn.

1. Press `Cmd-K Cmd-S`, and type the name of the command.
2. Double-click the command, and press the new keys.
3. Read the message below the field. If it shows that a different command has
   the same keys, select different keys.

VS Code writes the custom keys to `keybindings.json`. To edit that file
directly, select **Preferences: Open Keyboard Shortcuts (JSON)** in the
Command Palette.

This guide uses two custom keys. The first key makes the lower panel as large
as the window, and small again. This is useful for Claude Code in the
terminal. The second key opens lazygit in a tab.

```jsonc
[
  {
    "key": "ctrl+alt+m",
    "command": "workbench.action.toggleMaximizedPanel"
  },
  {
    "key": "ctrl+alt+g",
    "command": "workbench.action.terminal.newWithProfile",
    "args": { "profileName": "lazygit", "location": "editor" }
  }
]
```

`/terminal-setup` of Claude Code adds its `Shift-Enter` key to the same file.
Keep that entry when you edit the file.

## Tips

- In the field of `Cmd-P`, type a prefix to change the search: `>` for
  commands, `@` for the symbols of the file, `#` for the symbols of the
  project, `:` for a line number. Type `?` to see all prefixes.
- A single click on a file opens it in a preview tab. The name of the tab is
  in italics, and the next file replaces it. Double-click the file, or start
  to type, to keep the tab.
- The Timeline view at the bottom of the Explorer shows the local history of
  a file. Each save makes an entry, also for a file that is not in Git. Use
  it to get back the text from one hour ago.
- `Option`-click adds a cursor. `Shift-Option` and a drag select a column.
- In the Settings editor, `@lang:python` shows the settings for one language,
  and `@ext:charliermarsh.ruff` shows the settings of one extension.
- When an extension behaves incorrectly, open the Output view
  (`Cmd-Shift-U`) and select the extension in the list at the right. Its log
  shows the cause.
- **Developer: Reload Window** in the Command Palette starts all extensions
  again. It keeps the open files.
- A profile is a second set of settings and extensions. When you add a
  language with many extensions, for example Java, put it in its own profile
  (**Profiles: Create Profile**). The extensions of that language then do not
  load in the other projects.
- **File: Compare Active File With** shows the differences between two files.
  **Compare Active File with Clipboard** compares with the text that you
  copied.

## Containers and databases

No extension is necessary for containers. The `docker` command works in the
terminal of VS Code. See [containers.md](containers.md).

The Container Tools extension adds a view with the containers, the images and
the logs. It uses the active Docker context. Colima makes its context the
active one when it starts, thus no setting is necessary:

1. Run `colima start` in a terminal.
2. Install the extension:

   ```bash
   code --install-extension ms-azuretools.vscode-containers
   ```

3. Click the Containers icon in the Activity Bar.

For PostgreSQL, the extension `ms-ossdata.vscode-pgsql` from Microsoft adds
connections, a list of the tables and a query editor. For a database behind a
bastion host, start an SSH tunnel first. See
[ssh.md](ssh.md#a-database-port-on-your-mac).

## A language that is not in this guide

To add a language that has no section in this guide, do these steps:

1. Give the project a `flake.nix` and an `.envrc` with the toolchain of the
   language. See [projects.md](projects.md).
2. Install the extension of the language by its identifier. Obey the
   [rules for a safe extension](#rules-for-a-safe-extension).
3. Open the project with `code .` from its directory. The extension then
   finds the toolchain of the dev shell on `PATH`.
4. If the language server of the extension must agree with the compiler, add
   the language server to the dev shell, as the Go, Rust and Elixir sections
   do.
5. Write the extensions, the settings and the steps into a new section of
   this guide.

## Problems and solutions

### The shell does not find the `code` command

Open a new terminal tab. Then make sure that the link exists:

```console
$ readlink /opt/homebrew/bin/code
/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code
```

If the link is not there, press `Cmd-Shift-P` in VS Code and select **Shell
Command: Install 'code' command in PATH**.

### An extension does nothing in a project

The project is in Restricted Mode. Look for the words **Restricted Mode** at
the left of the status bar. Click them, and trust the project. See
[Trust a project](#trust-a-project).

### The icons in the terminal are empty boxes

VS Code does not find the font. Make sure that the font is installed:

```console
$ ls ~/Library/Fonts | grep -c JetBrainsMonoNerdFont
48
```

If the result is `0`, run `ws switch`. Homebrew installs the font as the cask
`font-jetbrains-mono-nerd-font`. Then start VS Code again.

### Pylance does not find an import

1. Make sure that the status bar shows the `.venv` of the project. If it does
   not, select **Python: Select Interpreter**.
2. Run `uv sync` in the terminal.
3. Select **Python: Restart Language Server** in the Command Palette.

### Ruff does not format a Python file

1. Make sure that the project is trusted.
2. Open the Output view (`Cmd-Shift-U`), and select **Ruff** in the list. The
   log shows the Ruff version and the configuration file that it uses.
3. If the log shows a syntax error in `pyproject.toml`, repair that file.

### Prettier does not format a file

The setting `prettier.requireConfig` is on. Thus Prettier formats only in a
project that has a Prettier configuration file. Add a `.prettierrc` file to
the project. See
[Set up a JavaScript or TypeScript project one time](#set-up-a-javascript-or-typescript-project-one-time).

### ESLint shows no problems

1. Run `pnpm install`. The extension uses the ESLint in `node_modules`.
2. Make sure that the project is trusted.
3. Open the Output view (`Cmd-Shift-U`), and select **ESLint** in the list.
   The log shows the configuration error, if there is one.

### An extension does not find the compiler, the interpreter or a tool

Examples of this problem: the Java extension shows that it finds no JDK for
the project, Ruby LSP shows the Ruby of macOS, the Go extension asks to
install `gopls`, or rust-analyzer does not start.

The window does not have the dev shell, or it has an old one. The cause is
one of these:

- VS Code opened the window again at its start.
- The window opened from the Dock, from **File > Open Recent** or from
  **File > Open Folder**.
- The dev shell changed after the window opened.
- `direnv allow` is necessary for the project. Then the terminal shows the
  message `direnv: error ... .envrc is blocked`.

To repair it, close the window. In a terminal, go to the project directory,
and make sure that the tool is there, for example with `which ruby`. Then run
`code .`. See
[Open a project with its dev shell](#open-a-project-with-its-dev-shell).

### A task does not find `node`, `pnpm` or a different tool

The task runs in the environment of its window, and that window does not
have the dev shell. Open the project with `code .`, or put `direnv exec .`
before the command of the task. See
[Tasks and the dev shell](#tasks-and-the-dev-shell).

### `Cmd-Esc` opens the Game Overlay of macOS

macOS uses this key before VS Code gets it. Open **System Settings > Keyboard
> Keyboard Shortcuts > Game Controllers**, and set the Game Overlay shortcut
to off.

### The text in the terminal is damaged while Claude Code runs

Run `/terminal-setup` in Claude Code. It sets
`terminal.integrated.gpuAcceleration` to `off`, which prevents this problem.

### Remove VS Code

First remove `"visual-studio-code"` from `modules/darwin/homebrew.nix`, and
run `ws switch`. Then remove the application and its data:

```bash
ws remove visual-studio-code
```

Caution: this command also deletes the settings and the extensions. See
[ws.md](ws.md#remove-an-application-or-a-tool).
