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
      config = lib.mkIf config.features.gaming.enable {
        programs.steam = {
          enable = lib.mkDefault true;
          extest.enable = true;
          protontricks.enable = true;
          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;
        };
        environment.systemPackages = with pkgs; [ steam-run ];
      };
    };
}
