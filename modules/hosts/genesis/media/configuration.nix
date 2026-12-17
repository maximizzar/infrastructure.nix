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

        ./_navidrome.nix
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
        nginx = {
          enable = true;
          virtualHosts."${config.networking.hostName}" = {
            locations."/metrics/navidrome" = {
              proxyPass = "http://unix:/run/navidrome/navidrome.sock:/metrics";
            };
          };
        };

        prometheus.exporters = {
          node.enable = true;
        };
      };

      # This is needed for nginx to be able to read other processes
      # directories in `/run`. Else it will fail with (13: Permission denied)
      systemd.services.nginx.serviceConfig.ProtectHome = false;

      # Own custom Modules
      maximizzar.networking.default.MACAddress = host.MACAddress;
    };
}
