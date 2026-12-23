# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, ... }: {
    services.resolved = {
      enable = (!config.services.bind.enable) && (!config.services.pdns-recursor.enable);
    };
  };
}
