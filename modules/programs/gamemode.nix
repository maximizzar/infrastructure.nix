# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.programs =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.gamemode = {
        enable = lib.mkDefault config.features.gaming.enable;
        settings = {

          custom = {
            start = "${pkgs.libnotify}/bin/notify-send 'GameMode started'";
            end = "${pkgs.libnotify}/bin/notify-send 'GameMode ended'";
          };

        };
        enableRenice = true;
      };
    };
}
