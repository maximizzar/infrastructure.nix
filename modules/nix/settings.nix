# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.nix = {
    nix.settings = {
      allowed-users = [ "@users" ];
      auto-optimise-store = true;
      experimental-features = [
        "ca-derivations"
        "external-builders"
        "flakes"
        "nix-command"
        "verified-fetches"
      ];
      trusted-users = [
        "root"
        "maximizzar"
      ];
      trusted-public-keys = [ "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=" ];
      substituters = [ "https://cache.nixos.org" ];
    };

  };
}
