# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.nixSettings = { lib, ... }: {
    nix = {
      enable = true;

      gc = {
        automatic = true;
        persistent = true;
        randomizedDelaySec = "1800";
        options = "--delete-older-than 15d";
      };

      optimise = {
        automatic = true;
        dates = [
          "04:45"
        ];

        persistent = true;
        randomizedDelaySec = "1800";
      };
    };

    nix.settings = {
      auto-optimise-store = true;
      allowed-users = [ "@users" ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "maximizzar"
      ];

    };

    nix.settings.trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    ];

    nix.settings.substituters = [
      "https://cache.nixos.org"
    ];

    system.stateVersion = lib.mkDefault "26.05";
  };
}
