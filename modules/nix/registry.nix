# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ inputs, ... }: {
  flake.nixosModules.nix = {
    nix.registry = {
      nixpkgs.flake = inputs.nixpkgs;
    };
  };
}
