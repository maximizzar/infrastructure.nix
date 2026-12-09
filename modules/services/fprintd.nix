# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = {
    services.fprintd = { config, lib, ... }: {
      enable = lib.mkDefault config.features.desktop.enable;
      tod.enable = true;
    };
  };
}
