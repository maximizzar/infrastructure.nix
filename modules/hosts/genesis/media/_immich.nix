# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ config, inventory, ... }: {

  # VirtioFS
  fileSystems = {
    "${config.services.immich.mediaLocation}" = {
      device = "immich";
      fsType = "virtiofs";
      options = [ "nofail" ];
    };

    "/mnt/immich-external" = {
      device = "immich-external";
      fsType = "virtiofs";
      options = [ "nofail" ];
    };
  };

  services = {
    immich.enable = true;
    postgresql.ensureUsers = [
      {
        name = "immich";
        ensureClauses.superuser = true;
      }
    ];

    # vHost
    nginx.virtualHosts."${config.networking.hostName}-immich" = {
      serverName = config.networking.fqdn;
      listen = [
        {
          addr = "[::]";
          port = inventory.services.immich.port;
          ssl = true;
        }
      ];

      sslCertificate = "/var/lib/acme/${config.networking.fqdn}/fullchain.pem";
      sslCertificateKey = "/var/lib/acme/${config.networking.fqdn}/key.pem";
      sslTrustedCertificate = "/var/lib/acme/${config.networking.fqdn}/chain.pem";

      forceSSL = true;
      kTLS = true;
      enableACME = true;

      quic = true;
      extraConfig = ''
        add_header Alt-Svc 'h3=":443"; ma=86400' always;
      '';
      locations."/" = {
        proxyPass = "http://${config.services.immich.host}:${toString config.services.immich.port}";
        proxyWebsockets = true;
      };

    };
  };
}
