# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, lib, ... }: {
    services.avahi =
      let
        desktop = config.features.desktop.enable;
        server = config.features.server.enable;
      in
      {
        # Only some servers need mdns,
        # so only enable it for desktop systems.
        enable = lib.mkDefault desktop;
        nssmdns6 = lib.mkDefault desktop;
        settings = {
          publish =
            if server then
              {
                disable-publishing = false;
                disable-user-service-publishing = false;
                publish-addresses = true;
              }
            else
              { };
          server.use-ipv4 = false;
        };
      };
  };
}
