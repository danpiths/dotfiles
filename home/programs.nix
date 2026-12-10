{
  homeDirectory,
  pkgs,
  nurPkgs,
  catppuccinTheme,
  config,
}: {
  home-manager = {
    enable = true;
  };

  direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };
  direnv-instant.enable = true;

  nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3 --keep-one";
    darwinFlake = "${homeDirectory}/dotfiles"; # sets NH_OS_FLAKE variable for you
  };

  bat.enable = true;

  zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = [
      "--cmd cd"
    ];
  };

  # Shared MCP servers for Claude Code and Codex. Sign-in tokens stay in each
  # harness's own local storage.
  mcp = {
    enable = true;
    servers = {
      linear.url = "https://mcp.linear.app/mcp";
      wispr-flow.url = "https://api.wisprflow.ai/connect/mcp";
    };
  };

  # Claude Code is installed by Homebrew, so this module only delivers the shared
  # MCP servers (as a generated personal plugin) and settings. Claude Code writes
  # to settings.json itself, so the declared settings are merged into it during
  # activation instead of replacing the file.
  claude-code = {
    enable = true;
    package = null;
    enableMcpIntegration = true;
    mutableSettings = true;
    settings = {
      theme = "auto";
      # Subagents may not spawn their own subagents.
      env.CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH = "1";
      # Subagents default to Sonnet. A model passed on the spawn call or set in
      # an agent definition still wins, and forks inherit the parent's model.
      env.CLAUDE_CODE_SUBAGENT_MODEL = "sonnet";
    };
  };

  # Codex and its desktop app write to config.toml, so the declared MCP servers
  # are merged into it during activation instead of replacing the file.
  codex = {
    enable = true;
    enableMcpIntegration = true;
    mutableSettings = true;
  };

  # Only here so delta can write its settings into git config. The package stays
  # null so macOS keeps using the system git, and ~/.gitconfig stays hand-managed.
  git = {
    enable = true;
    package = null;
    settings.merge.conflictStyle = "zdiff3";
    # Delta's git integration only covers diff, log, show, and blame.
    settings.pager.stash = "${config.programs.delta.package}/bin/delta";
    settings.pager.grep = "${config.programs.delta.package}/bin/delta";
  };

  delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      line-numbers = true;
      # One plain "file:line: context" line per hunk instead of a boxed header.
      hunk-header-style = "file line-number syntax";
      hunk-header-decoration-style = "none";
      syntax-theme = {
        latte = "Catppuccin Latte";
        frappe = "Catppuccin Frappe";
        macchiato = "Catppuccin Macchiato";
        mocha = "Catppuccin Mocha";
      }.${catppuccinTheme};
    };
  };

  lazygit = let
    # Lazygit fills in {{colorScheme}} with dark or light based on the terminal
    # background. Navigate doesn't work inside lazygit and line numbers crowd
    # its narrow panes, so both are turned off here even though git config turns
    # them on for the CLI. The file header names each file, which matters when
    # a commit's diff spans several, so the hunk headers leave the file name out.
    # The hyperlinks make each hunk header's line number clickable to open that
    # line in the editor.
    delta = "${config.programs.delta.package}/bin/delta --{{colorScheme}} --paging=never --features='-navigate -line-numbers' --hunk-header-style='line-number syntax' --hyperlinks --hyperlinks-file-link-format=\"lazygit-edit://{path}:{line}\"";
  in {
    enable = true;
    settings.git = {
      overrideGpg = true;
      # Cycle through these with |.
      diffRenderers = [
        {
          name = "delta";
          command = "${delta} {{if gt .width 160}}--side-by-side{{end}}";
        }
        {
          name = "delta side-by-side";
          command = "${delta} --side-by-side";
        }
        {
          name = "git";
          type = "rawGit";
        }
      ];
    };
  };

  fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  k9s.enable = true;

  lazydocker.enable = true;

  gh-dash = let
    ghDashThemes = {
      latte = {
        colors = {
          text = {
            primary = "#4c4f69";
            secondary = "#8839ef";
            inverted = "#dce0e8";
            faint = "#5c5f77";
            warning = "#df8e1d";
            success = "#40a02b";
            error = "#d20f39";
          };
          background.selected = "#ccd0da";
          border = {
            primary = "#8839ef";
            secondary = "#bcc0cc";
            faint = "#ccd0da";
          };
        };
      };
      frappe = {
        colors = {
          text = {
            primary = "#c6d0f5";
            secondary = "#ca9ee6";
            inverted = "#232634";
            faint = "#b5bfe2";
            warning = "#e5c890";
            success = "#a6d189";
            error = "#e78284";
          };
          background.selected = "#414559";
          border = {
            primary = "#ca9ee6";
            secondary = "#51576d";
            faint = "#414559";
          };
        };
      };
      macchiato = {
        colors = {
          text = {
            primary = "#cad3f5";
            secondary = "#c6a0f6";
            inverted = "#181926";
            faint = "#b8c0e0";
            warning = "#eed49f";
            success = "#a6da95";
            error = "#ed8796";
          };
          background.selected = "#363a4f";
          border = {
            primary = "#c6a0f6";
            secondary = "#494d64";
            faint = "#363a4f";
          };
        };
      };
      mocha = {
        colors = {
          text = {
            primary = "#cdd6f4";
            secondary = "#cba6f7";
            inverted = "#11111b";
            faint = "#bac2de";
            warning = "#f9e2af";
            success = "#a6e3a1";
            error = "#f38ba8";
          };
          background.selected = "#313244";
          border = {
            primary = "#cba6f7";
            secondary = "#45475a";
            faint = "#313244";
          };
        };
      };
    };
  in {
    enable = true;
    settings = {
      repoPaths = {
        "maximhq/bifrost" = "${homeDirectory}/code/maximhq/bifrost-universe/bifrost";
      };

      theme = ghDashThemes.${catppuccinTheme};
    };
  };

  zsh = import ./programs/zsh.nix {inherit homeDirectory pkgs config;};
  tmux = import ./programs/tmux.nix {inherit pkgs catppuccinTheme;};
  nvf = import ./programs/nvf {inherit pkgs catppuccinTheme;};
  starship = import ./programs/starship.nix;
  eza = import ./programs/eza.nix;
  kitty = import ./programs/kitty.nix;
}
