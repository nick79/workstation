{ ... }:

# Neovim, built with NixVim: a small editor for quick edits in the terminal
# (commit messages, configuration files, a file that Claude Code or a script
# points to). Development happens in VS Code (docs/tools/vscode.md), so
# there are no language servers, completion, formatters or debuggers here.
# A Home Manager module: it writes ~/.config/nvim/init.lua and puts the Nix
# `nvim` on PATH. User guide: docs/tools/neovim.md.
{
  programs.nixvim = {
    enable = true;

    # NixVim compares its own release number with that of nixpkgs and warns
    # when they differ. Both inputs follow their development branches
    # (flake.nix), and NixVim raises its number some time after nixpkgs
    # does, so the warning appears after every nixpkgs release without
    # anything being wrong. Turn the check on again if either input ever
    # moves to a release branch.
    version.enableNixpkgsReleaseCheck = false;

    imports = [
      ./options.nix
      ./colorscheme.nix
      ./keymaps.nix
      ./treesitter.nix
    ];
  };
}
