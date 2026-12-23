# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ config, inventory, ... }: {

  # VirtioFS
  fileSystems."/media" = {
    device = "jellyfin-media";
    fsType = "virtiofs";
    options = [
      "nofail"
      "ro"
    ];
  };

  # Add extra disk for jellyfin-data
  disko.devices.disk.jellyfin = {
    type = "disk";
    imageSize = "8G";
    content = {
      type = "gpt";
      partitions.state = {
        size = "100%";
        content = {
          type = "filesystem";
          format = "ext4";
          extraArgs = [
            "-L"
            "jellyfin-data"
          ];
          mountpoint = config.services.jellyfin.dataDir;
          mountOptions = [ "noatime" ];
        };
      };
    };
  };

  services = {
    jellyfin.enable = true;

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
