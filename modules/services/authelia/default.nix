# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.authServer =
    { config, lib, ... }:
    let
      domain = "maximizzar.org";
      port = 9091;
      enable = config.services.authelia.instances."${domain}".enable;
    in
    {
      imports = [ ./_clients ];
      networking.firewall = lib.mkIf enable {
        allowedTCPPorts = [
          port
          80
        ];
        allowedUDPPorts = [ port ];
      };

      services.authelia.instances."${domain}" = {
        settings = {
          default_2fa_method = "totp";

          log = {
            format = "json";
            level = "info";
          };

          telemetry.metrics.enabled = true;
          theme = "grey";

          # TODO: authentication_backend.file.path = cfg.usersDatabase;
          storage.local.path = "/var/lib/authelia-${domain}/db.sqlite3";
          notifier.filesystem.filename = "/var/lib/authelia-${domain}/notification.txt";

          access_control = {
            default_policy = "deny";
            rules = [
              {
                domain = "auth.maximizzar.org";
                policy = "bypass";
              }
            ];
          };

          session.cookies = [
            {
              inherit domain;
              authelia_url = "https://auth.${domain}";
              default_redirection_url = "https://${domain}";
            }
          ];

          server = {
            address = "tcp://[::]:${toString port}";
            tls = {
              certificate = "/var/lib/acme/${config.networking.fqdn}/fullchain.pem";
              key = "/var/lib/acme/${config.networking.fqdn}/key.pem";
            };
          };

        };

      };

    };
}
