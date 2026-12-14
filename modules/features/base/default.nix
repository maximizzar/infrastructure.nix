# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.base =
    let
      modules = with self.nixosModules; [
        programs
        features
        security
        services

        upkgs

        # nix-config
        inventory
        sources
        nixSettings
        myLib

        # Services
        metrics
      ];
    in
    {
      imports = modules;
    };
}
