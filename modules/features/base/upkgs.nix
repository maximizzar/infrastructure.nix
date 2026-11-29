# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ inputs, ... }: {
  flake.nixosModules.upkgs = { pkgs, ... }: {
    _module.args.upkgs = import inputs.nixpkgs-unstable {
      system = pkgs.stdenv.hostPlatform.system;
    };
  };
}
