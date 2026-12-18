# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ config, inventory, ... }: {

  # VirtioFS
  fileSystems."/media/jellyfin" = {
    device = "jellyfin-media";
    fsType = "virtiofs";
    options = [
      "nofail"
      "ro"
    ];
  };

  services = {
    jellyfin.enable = false;
    # vHost
    nginx.virtualHosts."${config.networking.hostName}-jellyfin" = {
      serverName = config.networking.fqdn;
      listen = [
        {
          addr = "[::]";
          port = inventory.services.jellyfin.port;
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
        proxyPass = "http://localhost:${toString 8096}";
        proxyWebsockets = true;
      };
    };

  };

}
