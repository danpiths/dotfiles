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
      # The syntax theme only colors code text. Added and removed lines get
      # delta's stock dark or light backgrounds unless set here, and the dark
      # ones clash with Catppuccin's bluish base. Values come from
      # catppuccin/delta: 20% red or green over the base, 35% for emphasis.
      minus-style = {
        latte = "syntax #e9c4cf";
        frappe = "syntax #544452";
        macchiato = "syntax #4c3a4c";
        mocha = "syntax #493447";
      }.${catppuccinTheme};
      minus-emph-style = {
        latte = "bold syntax #e5a2b3";
        frappe = "bold syntax #704f5c";
        macchiato = "bold syntax #6a485a";
        mocha = "bold syntax #694559";
      }.${catppuccinTheme};
      plus-style = {
        latte = "syntax #cce1cd";
        frappe = "syntax #475453";
        macchiato = "syntax #3e4b4c";
        mocha = "syntax #394545";
      }.${catppuccinTheme};
      plus-emph-style = {
        latte = "bold syntax #b2d5ae";
        frappe = "bold syntax #596b5e";
        macchiato = "bold syntax #51655a";
        mocha = "bold syntax #4e6356";
      }.${catppuccinTheme};
      # Line numbers, the file header, and blame rows fall back to delta's stock
      # colors too, from catppuccin/delta as well. The decoration keeps delta's
      # default underline and only takes Catppuccin's color.
      line-numbers-minus-style = {
        latte = "bold #d20f39";
        frappe = "bold #e78284";
        macchiato = "bold #ed8796";
        mocha = "bold #f38ba8";
      }.${catppuccinTheme};
      line-numbers-plus-style = {
        latte = "bold #40a02b";
        frappe = "bold #a6d189";
        macchiato = "bold #a6da95";
        mocha = "bold #a6e3a1";
      }.${catppuccinTheme};
      line-numbers-zero-style = {
        latte = "#9ca0b0";
        frappe = "#737994";
        macchiato = "#6e738d";
        mocha = "#6c7086";
      }.${catppuccinTheme};
      line-numbers-left-style = {
        latte = "#9ca0b0";
        frappe = "#737994";
        macchiato = "#6e738d";
        mocha = "#6c7086";
      }.${catppuccinTheme};
      line-numbers-right-style = {
        latte = "#9ca0b0";
        frappe = "#737994";
        macchiato = "#6e738d";
        mocha = "#6c7086";
      }.${catppuccinTheme};
      file-style = {
        latte = "#4c4f69";
        frappe = "#c6d0f5";
        macchiato = "#cad3f5";
        mocha = "#cdd6f4";
      }.${catppuccinTheme};
      file-decoration-style = {
        latte = "#9ca0b0 ul";
        frappe = "#737994 ul";
        macchiato = "#6e738d ul";
        mocha = "#6c7086 ul";
      }.${catppuccinTheme};
      blame-palette = {
        latte = "#eff1f5 #e6e9ef #dce0e8 #ccd0da #bcc0cc";
        frappe = "#303446 #292c3c #232634 #414559 #51576d";
        macchiato = "#24273a #1e2030 #181926 #363a4f #494d64";
        mocha = "#1e1e2e #181825 #11111b #313244 #45475a";
      }.${catppuccinTheme};
      hunk-header-file-style = {
        latte = "bold #4c4f69";
        frappe = "bold #c6d0f5";
        macchiato = "bold #cad3f5";
        mocha = "bold #cdd6f4";
      }.${catppuccinTheme};
      hunk-header-line-number-style = {
        latte = "bold #6c6f85";
        frappe = "bold #a5adce";
        macchiato = "bold #a5adcb";
        mocha = "bold #a6adc8";
      }.${catppuccinTheme};
      # Moved lines, when git's diff.colorMoved is on.
      map-styles = {
        latte = "bold purple => syntax #cbb1f2, bold blue => syntax #a6c1f5, bold cyan => syntax #9dd7ef, bold yellow => syntax #eacfa9";
        frappe = "bold purple => syntax #66597e, bold blue => syntax #505d81, bold cyan => syntax #546b7a, bold yellow => syntax #6f6860";
        macchiato = "bold purple => syntax #5c517c, bold blue => syntax #47557b, bold cyan => syntax #4a6475, bold yellow => syntax #6a635d";
        mocha = "bold purple => syntax #5b4e74, bold blue => syntax #445375, bold cyan => syntax #446170, bold yellow => syntax #6b635b";
      }.${catppuccinTheme};
      # catppuccin/delta leaves the rest at delta's stock colors, so these swap
      # each default for its Catppuccin counterpart: purple to mauve, blue to
      # text or overlay0, green to green, and the 256-color backgrounds to the
      # blends above.
      minus-empty-line-marker-style = {
        latte = "normal #e9c4cf";
        frappe = "normal #544452";
        macchiato = "normal #4c3a4c";
        mocha = "normal #493447";
      }.${catppuccinTheme};
      plus-empty-line-marker-style = {
        latte = "normal #cce1cd";
        frappe = "normal #475453";
        macchiato = "normal #3e4b4c";
        mocha = "normal #394545";
      }.${catppuccinTheme};
      whitespace-error-style = {
        latte = "reverse #8839ef";
        frappe = "reverse #ca9ee6";
        macchiato = "reverse #c6a0f6";
        mocha = "reverse #cba6f7";
      }.${catppuccinTheme};
      inline-hint-style = {
        latte = "#9ca0b0";
        frappe = "#737994";
        macchiato = "#6e738d";
        mocha = "#6c7086";
      }.${catppuccinTheme};
      grep-file-style = {
        latte = "#8839ef";
        frappe = "#ca9ee6";
        macchiato = "#c6a0f6";
        mocha = "#cba6f7";
      }.${catppuccinTheme};
      grep-header-file-style = {
        latte = "#4c4f69";
        frappe = "#c6d0f5";
        macchiato = "#cad3f5";
        mocha = "#cdd6f4";
      }.${catppuccinTheme};
      grep-line-number-style = {
        latte = "#40a02b";
        frappe = "#a6d189";
        macchiato = "#a6da95";
        mocha = "#a6e3a1";
      }.${catppuccinTheme};
      grep-match-word-style = {
        latte = "bold syntax #eacfa9";
        frappe = "bold syntax #6f6860";
        macchiato = "bold syntax #6a635d";
        mocha = "bold syntax #6b635b";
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
