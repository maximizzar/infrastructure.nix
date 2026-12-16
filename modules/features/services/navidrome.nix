# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.navidrome =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.maximizzar.navidrome;
    in
    {
      imports = with self.nixosModules; [
        webServer
      ];

      options.maximizzar.navidrome = {
        enable = lib.mkEnableOption "Navidrome Service";

        environmentFile = lib.mkOption {
          type = lib.types.str;
          description = "Environment file, used to set any secret ND_* environment variables.";
          default = null;
        };

        subdomain = lib.mkOption {
          type = lib.types.str;
          description = "Subdomain under which the service gets consumed by clients";
          default = config.networking.hostName;
        };

        domain = lib.mkOption {
          type = lib.types.str;
          description = "Domain under which the service gets consumed by clients";
          default = "maximizzar.org";
        };

        fqdn = lib.mkOption {
          type = lib.types.str;
          description = "Should be the FQDN which points to the navidrome backend it self.";
          default = config.networking.fqdn;
        };

        metrics.enable = lib.mkEnableOption "exposing navidrome server metrics";
      };

      config = lib.mkIf cfg.enable {
        # ACME
        security.acme.certs.${cfg.fqdn} = {
          domain = cfg.fqdn;
          webroot = "/var/lib/acme/acme-challenge";
          postRun = "systemctl reload nginx";
        };

        services = {
          navidrome = { inherit (cfg) enable environmentFile; };
          # VHost configuration
          nginx.virtualHosts = {
            "navidrome" = {
              serverName = cfg.fqdn;

              sslCertificate = "/var/lib/acme/${cfg.fqdn}/fullchain.pem";
              sslCertificateKey = "/var/lib/acme/${cfg.fqdn}/key.pem";
              sslTrustedCertificate = "/var/lib/acme/${cfg.fqdn}/chain.pem";

              forceSSL = true;
              kTLS = true;
              enableACME = true;

              quic = true;
              extraConfig = ''
                add_header Alt-Svc 'h3=":443"; ma=86400' always;
              '';
              locations."/".proxyPass = "http://unix:/run/navidrome/navidrome.sock:/";
            };

            # Exposes the navidrome servers metrics under the metrics subdomain on /navidrome
            "metrics".locations."/navidrome" = {
              proxyPass = "http://unix:/run/navidrome/navidrome.sock:/metrics";
            };
          };
        };

        # Ensure UNIX socket read can work

        # Add navidrome group to NGINX groups
        users.users.nginx.extraGroups = [
          config.services.navidrome.group
        ];

        # This is needed for nginx to be able to read other processes
        # directories in `/run`. Else it will fail with (13: Permission denied)
        systemd.services.nginx.serviceConfig.ProtectHome = false;
      };

    };
}
