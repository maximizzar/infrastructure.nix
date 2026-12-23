# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, lib, ... }: {
    services.fprintd = {
      enable = lib.mkDefault config.features.desktop.enable;
      tod.enable = false;
    };
  };
}
