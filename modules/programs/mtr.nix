# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.programs = { config, lib, ... }: {
    programs.mtr = {
      enable = lib.mkDefault (
        (config.features.desktop.enable || config.features.qemu-guest.enable)
        && config.features.command-line.enable
      );
    };
  };
}
