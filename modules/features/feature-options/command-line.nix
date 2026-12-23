# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.features =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.features.command-line.enable = lib.mkEnableOption "Collection of programs and packages to setup a nice command-line.";
      config = lib.mkIf config.features.command-line.enable {
        environment.systemPackages = with pkgs; [
          duf
          dust
          ripgrep
        ];
      };
    };
}
