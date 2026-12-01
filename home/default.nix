{
  homeDirectory,
  pkgs,
  nurPkgs,
  username,
  stateVersion,
  inputs,
  catppuccinTheme,
  config,
  lib,
  ...
}: let
  packages = import ./packages.nix {inherit pkgs nurPkgs;};
  zshPath = "${pkgs.zsh}/bin/zsh";
in {
  imports = [
    inputs.direnv-instant.homeModules.direnv-instant
    inputs.nvf.homeModules.default
  ];

  targets.darwin = {
    linkApps.enable = false;
    copyApps.enable = true;
  };

  home = {
    inherit
      packages
      username
      stateVersion
      homeDirectory
      ;
    file =
      {
        # Link live configuration directly. Agent instructions and skills are copied
        # into the store; Claude skills use a recursive merge.
        ".zsh_history" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/files/zsh/zsh_history";
        };
        ".config/graphite" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/files/graphite";
        };
        ".config/karabiner" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/files/karabiner";
        };
        # Rex only puts `rex` on PATH in its own terminals. This makes it
        # available to agents launched elsewhere, such as from T3 Code.
        ".local/bin/rex" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex";
        };
        # The T3 Code app writes this shim, which runs the app's own bundled CLI,
        # so `t3` always matches the installed app.
        ".local/bin/t3" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/.t3/bin/t3";
        };
        ".config/rex" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/files/rex";
        };
        ".t3/userdata/settings.json" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/files/t3/userdata/settings.json";
          force = true;
        };
        ".t3/userdata/client-settings.json" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/files/t3/userdata/client-settings.json";
          force = true;
        };
        ".t3/userdata/keybindings.json" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/files/t3/userdata/keybindings.json";
          force = true;
        };
        ".t3/workflows" = {
          source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/files/t3/workflows";
        };
        ".codex/AGENTS.md" = {
          source = ../files/agent-harness/AGENTS.md;
        };
        ".claude/CLAUDE.md" = {
          source = ../files/agent-harness/AGENTS.md;
        };
        ".claude/skills" = {
          source = ../files/agent-harness/skills;
          recursive = true;
        };
      }
      // lib.mapAttrs' (name: _: {
        name = ".agents/skills/${name}";
        value = {
          source = ../files/agent-harness/skills + "/${name}";
        };
      }) (builtins.readDir ../files/agent-harness/skills);

    sessionVariables = {
      MAKEFLAGS = "SHELL=${zshPath}";
      NH_SHOW_ACTIVATION_LOGS = "1";
    };
  };

  programs = import ./programs.nix {inherit homeDirectory pkgs catppuccinTheme config nurPkgs;};
}
