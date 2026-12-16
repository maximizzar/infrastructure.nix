# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { inventory, ... }: {
    services.immich = {
      accelerationDevices = null;
      # Immich external DB is a pain in the ass.
      settings = {
        server.externalDomain = inventory.services.immich.externalDomain;
      };

    };
  };
}
