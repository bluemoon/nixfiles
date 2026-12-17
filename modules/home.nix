{
  config,
  pkgs,
  home-manager,
  inputs,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;

  # Parts of snowflake-connector-python's test suite are not yet compatible
  # with Python 3.14 on Darwin. Override the Python package scope used by
  # snowflake-cli so the failing connector tests are skipped at the source.
  snowflakePythonPackages = pkgs.python3Packages.overrideScope (
    _final: prev: {
      snowflake-connector-python = prev.snowflake-connector-python.overridePythonAttrs (old: {
        disabledTestPaths = (old.disabledTestPaths or [ ]) ++ [
          "test/unit/aio/test_connection_async_unit.py"
        ];
        disabledTests = (old.disabledTests or [ ]) ++ [
          "test_log_debug_config_file_parent_dir_permissions"
        ];
      });
    }
  );

in
{
  # Let Home Manager install and manage itself.
  #programs.home-manager.enable = true;

  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  # home.username = "bradford";
  # home.homeDirectory = "/Users/bradford";
  home.sessionVariables = {
    EDITOR = "nvim";
    PNPM_HOME = "$HOME/.local/share/pnpm";
    DOCKER_HOST = "unix://${config.home.homeDirectory}/.colima/default/docker.sock";
    # SSL certificates for all programs
    SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
    NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
    CURL_CA_BUNDLE = "/etc/ssl/certs/ca-certificates.crt";
    GIT_SSL_CAINFO = "/etc/ssl/certs/ca-certificates.crt";
  };
  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.local/share/pnpm/bin"
  ];
  #
  programs.bash = {
    enable = true;
    shellAliases = {
      timeout = "gtimeout";
    };
  };

  programs.direnv = {
    enable = true;
    # enableFishIntegration = true;
    nix-direnv.enable = true;
  };

  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    flags = [ "--disable-up-arrow" ];
    settings = {
      auto_sync = false;
      search_mode = "fuzzy";
      filter_mode = "global";
      style = "compact";
    };
  };

  programs.bat = {
    enable = true;
  };

  # Better ls
  programs.eza = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
  };

  # ZOxide
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.nix-index = {
    enable = true;
    enableFishIntegration = true;
  };

  # pi coding agent (community flake: github:lukasl-dev/pi.nix).
  programs.pi.coding-agent = {
    enable = true;
    # settings.model = "...";
    # environment.OPENAI_API_KEY = config.age.secrets.<name>.path;  # agenix
  };

  # Git config
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Bradford Toney";
        email = "bradford.toney@gmail.com";
        signingkey = "~/.ssh/id_ed25519.pub";
      };
      alias = {
        st = "status";
      };
      core = {
        editor = "nvim";
      };
      # TODO: Breaks Cargo?
      # url."ssh://git@github.com/".insteadOf = "https://github.com/";
      pull.rebase = true;
      push.autoSetupRemote = true;
      commit.gpgsign = true;
      gpg.format = "ssh";
      gpg.ssh.program = "ssh-keygen";
      rerere.enabled = true;
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "${config.home.homeDirectory}/.colima/ssh_config" ];
    settings = {
      "*" = {
        IdentityFile = "~/.ssh/id_ed25519";
      };

      "studio" = {
        HostName = "mac-studio.home";
        User = "bradford";
        ForwardAgent = true;
      };

    };
  };

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "21.11";

  # home.file.".yabairc".source = ../programs/yabai/yabairc;
  # home.file.".skhdrc".source = ..programs/skhd/skhdrc;

  home.packages = [
    pkgs.coreutils-prefixed # GNU coreutils with g prefix (gtimeout, gdate, etc.)
    pkgs.any-nix-shell
    # pkgs.direnv
    pkgs.ast-grep
    pkgs.bun
    pkgs.fd
    pkgs.go
    pkgs.gh
    pkgs.gnupg
    pkgs.htop
    pkgs.jq
    pkgs.just
    pkgs.luajit
    pkgs.nodejs
    pkgs.nixfmt
    pkgs.nix-prefetch
    pkgs.openssl
    pkgs.protobuf
    pkgs.pkg-config
    pkgs.ripgrep
    pkgs.ripgrep-all
    pkgs.ruff
    pkgs.nil
    pkgs.rustup
    pkgs.tmux
    pkgs.tree
    pkgs.tree-sitter
    pkgs.tree-sitter-grammars.tree-sitter-nix
    pkgs.stylua
    pkgs.lua-language-server
    pkgs.zoxide
    pkgs.yarn
    pkgs.ruby
    pkgs.claude-code
    pkgs.pnpm
    pkgs.kamal
    pkgs._1password-cli
    pkgs._1password-gui
    pkgs.raycast
    pkgs.zig
    pkgs.uv
    pkgs.caddy
    pkgs.cmake
    pkgs.curl
    pkgs.colima
    pkgs.docker
    pkgs.duckdb
    pkgs.sqlcmd
    pkgs.pyrefly
    pkgs.jujutsu
    inputs.codex-cli.packages.${system}.default
    pkgs.opencode
    pkgs.postgresql_16
    pkgs.granted
    pkgs.grpcurl
    pkgs.overmind
    pkgs.python3Packages.localstack-client
    # libserdes' C++ bindings do not compile against the current avro-cpp/fmt;
    # kcat only links the C library, so build libserdes without them.
    (pkgs.kcat.override {
      libserdes = pkgs.libserdes.override { avro-cpp = null; };
    })
    pkgs.age
    inputs.agenix.packages.aarch64-darwin.default
    pkgs.sops
    pkgs.kubectl
    pkgs.hcloud

    # Shell enhancements
    pkgs.starship
    pkgs.pay-respects
    pkgs.tldr

    # System monitoring
    pkgs.btop
    pkgs.procs
    pkgs.duf
    pkgs.dust
    pkgs.bandwhich

    # File management
    pkgs.yazi

    # Network/HTTP
    pkgs.xh
    pkgs.doggo
    pkgs.ngrok

    # Data processing
    pkgs.yq-go
    pkgs.miller
    pkgs.jless
    # Upstream pins pandas<3 but nixpkgs moved to pandas 3; only the
    # runtime-deps check fails, so relax the pin.
    (pkgs.parquet-tools.overridePythonAttrs (old: {
      pythonRelaxDeps = (old.pythonRelaxDeps or [ ]) ++ [ "pandas" ];
    }))

    # Git/Diff
    pkgs.lazygit
    pkgs.delta
    pkgs.difftastic

    # Dev tools
    pkgs.hyperfine
    pkgs.tokei
    pkgs.watchexec

    # Containers
    pkgs.lazydocker
    pkgs.k9s
    pkgs.skopeo
    pkgs.fluxcd

    # Misc
    pkgs.glow
    pkgs.fastfetch
    pkgs.gnuplot
    (
      (pkgs.snowflake-cli.override {
        python3Packages = snowflakePythonPackages;
      }).overrideAttrs
      (old: {
        doCheck = false;
        doInstallCheck = false;
      })
    )
    (pkgs.awscli2.overrideAttrs (old: {
      doCheck = false;
      doInstallCheck = false;
    }))
    inputs.nixvim-config.packages.${system}.default
  ];

  imports = [
    ./home-manager/fish.nix
    ./home-manager/tmux.nix
    inputs.pi.homeModules.default
  ];
}
