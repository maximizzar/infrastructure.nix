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
      options.features.gaming.enable = lib.mkEnableOption "Collection of programs and packages that are gaming related.";
      config = lib.mkIf config.features.gaming.enable {
        hardware.graphics.enable = lib.mkDefault true;

        programs = {
          gamemode.enable = true;
          gamescope.enable = true;
        };

        environment.systemPackages = with pkgs; [
          # Compat tools
          dxvk

          # Monitor and mgnt
          mangohud
          protonplus

          # Launcher
          prismlauncher
          itch
          dolphin-emu
        ];
      };
    };
}
