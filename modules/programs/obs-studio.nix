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
      programs.obs-studio = {
        enable = lib.mkDefault config.features.desktop.enable;
        plugins = with pkgs.obs-studio-plugins; [
          droidcam-obs
        ];
        enableVirtualCamera = true;
      };
    };
}
