{ ... }:

# GUI applications stay Homebrew casks, since most update themselves and Nix
# fits self-updating signed macOS apps poorly, but the list is declared here
# so a clean install reproduces it. The module manages an existing Homebrew;
# it does not install one (bootstrap Step 4).
#
# This list is for every Mac. A host adds its own apps with
# homebrew.casks in hosts/<name>/default.nix; nix-darwin joins the two lists.
{
  homebrew = {
    enable = true;

    casks = [
      # ChatGPT desktop and the Codex app, OpenAI's desktop assistant and
      # coding agent. Both update themselves and ask for an OpenAI login at
      # first start.
      "chatgpt"
      "claude"
      "claude-code@latest"
      "codex"
      "firefox"
      "font-jetbrains-mono-nerd-font"
      "ghostty"
      "iina"
      # Parallels Desktop, for virtual machines. It updates itself. Each Mac
      # needs its own license or trial, activated in the app.
      "parallels"
      "rectangle"
      "the-unarchiver"
      # Visual Studio Code, the development editor (docs/tools/vscode.md).
      # It updates itself; the cask also installs the `code` command. Its
      # settings and extensions stay on each Mac, set up from the guide.
      "visual-studio-code"
      # Yubico Authenticator, the companion app to a YubiKey: it sets the
      # FIDO2 and PIV PINs and shows the OATH (TOTP) codes kept on the key.
      # It does not update itself; `ws brew` upgrades it.
      "yubico-authenticator"
    ];

    onActivation = {
      # Never uninstall anything that is not declared. An app taken off a
      # list is removed by hand with `ws remove`, not by activation.
      cleanup = "none";
      # Activation only installs what is missing. Casks update themselves or
      # through `brew upgrade`, run deliberately.
      autoUpdate = false;
      upgrade = false;
    };
  };
}
