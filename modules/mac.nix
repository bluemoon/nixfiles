{ config, pkgs, lib, self, ... }:
let
  primaryUser = config.system.primaryUser;
  hasPrimaryUser = primaryUser != null;
  primaryHome = if hasPrimaryUser then "/Users/${primaryUser}" else null;
in {
  imports = [ ./login-shell.nix ./aerospace.nix ];

  # Default primary user; hosts can override.
  system.primaryUser = lib.mkDefault "bradfordtoney";

  # Set state version
  system.stateVersion = 6;

  nix = lib.mkIf config.nix.enable {
    package = pkgs.nix;
    extraOptions = ''
      system = aarch64-darwin # M1 gang
      extra-platforms = aarch64-darwin x86_64-darwin # But we use rosetta too
      experimental-features = nix-command flakes
      build-users-group = nixbld
      extra-substituters = https://pi.cachix.org https://nix-community.cachix.org
      extra-trusted-public-keys = pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk= nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=
    '';
  };

  users.users = lib.optionalAttrs hasPrimaryUser {
    ${primaryUser} = {
      home = primaryHome;
      shell = pkgs.fish;
      uid = 501;
    };
  };

  fonts = {
    packages = with pkgs;
      [
        ibm-plex
        #self.packages.${pkgs.system}.pragmata-pro
      ];
  };
  # Remap caps lock to escape
  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToEscape = true;
  };

  # Power management
  power.sleep.display = 15; # Display off after 15 min
  power.sleep.computer = "never"; # Never sleep

  # Autohide dock
  system.defaults = {
    dock = {
      autohide = true;
      showhidden = true;
      mru-spaces = false;
      orientation = "left";
    };
    NSGlobalDomain = {
      AppleFontSmoothing = 1;
      InitialKeyRepeat = 10;
      KeyRepeat = 1;
    };
  };
}
