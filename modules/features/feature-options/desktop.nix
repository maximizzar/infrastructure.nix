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
      options.features.desktop.enable = lib.mkEnableOption "Collection of programs and packages to enhance a desktop system.";
      config = lib.mkIf config.features.desktop.enable {
        environment.systemPackages = with pkgs; [
          btop
          just
          xan
        ];
      };
    };
}
