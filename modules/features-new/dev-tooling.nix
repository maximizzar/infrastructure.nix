# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.features =
    {
      config,
      lib,
      pkgs,
      upkgs,
      ...
    }:
    {
      options.features.dev-tooling.enable = lib.mkEnableOption "Collection of programs and packages to enable development.";
      config = lib.mkIf config.features.dev-tooling.enable {
        environment.systemPackages = with pkgs; [
          binsider
          upkgs.devenv
        ];
      };
    };
}
