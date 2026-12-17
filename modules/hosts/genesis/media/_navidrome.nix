# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ config, ... }:
let
  fqdn = "navidrome." + config.networking.fqdn;
in
{
  # ACME
  security.acme.certs.${fqdn} = {
    domain = fqdn;
    webroot = "/var/lib/acme/acme-challenge";
  };

  services = {
    navidrome = {
      enable = true;
      environmentFile = config.sops.secrets.navidrome_env.path;
    };

    # VHost configuration
    nginx.virtualHosts = {
      "navidrome" = {
        serverName = fqdn;

        sslCertificate = "/var/lib/acme/${fqdn}/fullchain.pem";
        sslCertificateKey = "/var/lib/acme/${fqdn}/key.pem";
        sslTrustedCertificate = "/var/lib/acme/${fqdn}/chain.pem";

        forceSSL = true;
        kTLS = true;
        enableACME = true;

        quic = true;
        extraConfig = ''
          add_header Alt-Svc 'h3=":443"; ma=86400' always;
        '';
        locations."/".proxyPass = "http://unix:/run/navidrome/navidrome.sock:/";

        # Block access to /metics on navidrome vhost.
        # Use the main vhost, so we can reuse the nginx exporter config logic.
        locations."/metrics" = {
          extraConfig = ''
            deny all;
          '';
        };
      };
    };

  };

  # Ensure UNIX socket read can work

  # Add navidrome group to NGINX groups
  users.users.nginx.extraGroups = [
    config.services.navidrome.group
  ];
}
