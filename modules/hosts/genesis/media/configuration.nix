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
      ];

      fileSystems."/media/music" = {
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
          enable = true;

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
          virtualHosts."${config.networking.hostName}" = {

            locations = {
              "/navidrome".proxyPass = "http://unix:/run/navidrome/navidrome.sock:/";

              # Block access to /metics on navidrome vhost.
              # Use the main vhost, so we can reuse the nginx exporter config logic.
              "/navidrome/metrics" = {
                extraConfig = ''
                  deny all;
                '';
              };

              "/metrics/navidrome" = {
                proxyPass = "http://unix:/run/navidrome/navidrome.sock:/metrics";
              };

            };
          };
        };

        prometheus.exporters = {
          node.enable = true;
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
