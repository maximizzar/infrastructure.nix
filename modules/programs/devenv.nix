# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.programs =
    {
      config,
      lib,
      upkgs,
      ...
    }:
    {
      programs.devenv = {
        enable = lib.mkDefault config.features.dev-tooling.enable;
        package = upkgs.devenv;
      };
    };
}
