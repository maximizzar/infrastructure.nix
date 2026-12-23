# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.mediaConfiguration =
    { config, inventory, ... }:
    let
      host = inventory.overlay.sites.genesis.hosts.media;
    in
    {
      imports = with self.nixosModules; [
        qemuVm
        mediaSecrets

        ./_immich.nix
        ./_jellyfin.nix
      ];

      disko.devices.disk.main = {
        imageSize = "32G";
        content.partitions.root.priority = 3;
      };

      # VirtioFS for navidrome
      fileSystems."${config.services.navidrome.settings.MusicFolder}" = {
        device = "music";
        fsType = "virtiofs";
        options = [
          "ro"
          "nofail"
        ];
      };

      networking = {
        inherit (host) hostName domain;
        nftables.enable = true;
        firewall = {
          allowedTCPPorts = [
            inventory.services.immich.port
            inventory.services.jellyfin.port
            inventory.services.navidrome.port
          ];
          allowedUDPPorts = [
            inventory.services.immich.port
            inventory.services.jellyfin.port
            inventory.services.navidrome.port
          ];
        };
      };

      services = {
        navidrome = {
          enable = true;
          environmentFile = config.sops.secrets.navidrome_env.path;
        };

        nginx = {
          enable = true;
          serverNamesHashBucketSize = 256;

          # navidrome metrics location
          virtualHosts."${config.networking.hostName}" = {
            locations."= /metrics/navidrome" = {
              proxyPass = "http://unix:/run/navidrome/navidrome.sock:/metrics";
            };

          };

          # navidrome vHost
          virtualHosts."${config.networking.hostName}-navidrome" = {
            serverName = config.networking.fqdn;
            listen = [
              {
                addr = "[::]";
                port = inventory.services.navidrome.port;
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

            locations = {
              "/" = {
                proxyPass = "http://unix:/run/navidrome/navidrome.sock:/";
                proxyWebsockets = true;
              };

              # Block access to /metics on navidrome vhost.
              "/metrics" = {
                extraConfig = ''
                  deny all;
                '';
              };

            };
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

      # Own custom Modules
      maximizzar.networking.default.MACAddress = host.MACAddress;
    };
}
