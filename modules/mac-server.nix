{ config, pkgs, lib, self, ... }:
let
  primaryUser = config.system.primaryUser;
  hasPrimaryUser = primaryUser != null;
  primaryHome = if hasPrimaryUser then "/Users/${primaryUser}" else null;
in {
  imports = [ ./login-shell.nix ];

  system.stateVersion = 6;

  nix = {
    package = pkgs.nix;
    extraOptions = ''
      system = aarch64-darwin
      extra-platforms = aarch64-darwin x86_64-darwin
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
    };
  };

  # Server: never sleep
  power.sleep.display = "never";
  power.sleep.computer = "never";
}
