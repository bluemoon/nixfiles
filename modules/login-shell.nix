{ config, pkgs, lib, ... }:
let
  primaryUser = config.system.primaryUser;
  hasPrimaryUser = primaryUser != null;

  realShell = "/run/current-system/sw/bin/fish";
  wrapperPath = "/usr/local/bin/fish-login";

  # The encrypted /nix volume is unlocked by a launchd daemon, and
  # /run/current-system is recreated by another one after that. A terminal
  # that restores its sessions at login can win that race, so the account's
  # login shell must live outside /nix and wait for the real one.
  wrapper = pkgs.writeText "fish-login" ''
    #!/bin/sh
    real=${realShell}

    tries=0
    while [ ! -x "$real" ]; do
      if [ "$tries" -ge 120 ]; then
        echo "fish-login: $real still missing after 60s, falling back to zsh" >&2
        exec /bin/zsh -l
      fi
      tries=$((tries + 1))
      sleep 0.5
    done

    # Children should spawn fish directly, not this wrapper.
    export SHELL="$real"

    # The kernel drops the leading-dash argv[0] when it runs a script, so
    # treat a bare invocation as the login shell.
    if [ "$#" -eq 0 ]; then
      exec -l "$real"
    fi
    exec "$real" "$@"
  '';
in {
  programs.fish.enable = true;
  environment.shells = [ pkgs.fish wrapperPath ];

  system.activationScripts.postActivation.text =
    lib.optionalString hasPrimaryUser ''
      # Copied, not linked: it has to be readable before /nix is mounted.
      mkdir -p ${dirOf wrapperPath}
      install -m 0755 -o root -g wheel ${wrapper} ${wrapperPath}

      # macOS does not pick the login shell up from users.users like NixOS does.
      chsh -s ${wrapperPath} ${primaryUser}
    '';
}
