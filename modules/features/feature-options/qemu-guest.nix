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
      options.features.qemu-guest.enable = lib.mkEnableOption "Collection of programs and packages to setup a qemu-guest.";
      config = lib.mkIf config.features.qemu-guest.enable {
        services.qemuGuest.enable = true;

        users.users.maximizzar.enable = true;
        security.sudo.wheelNeedsPassword = false;

        environment.systemPackages = with pkgs; [ ];
      };
    };
}
