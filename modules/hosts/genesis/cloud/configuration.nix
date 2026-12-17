# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.cloudConfiguration =
    {
      config,
      inventory,
      ...
    }:
    let
      host = inventory.overlay.sites.genesis.hosts.cloud;
    in
    {
      imports = with self.nixosModules; [
        qemuVm
        webServer
      ];

      networking = {
        inherit (host) hostName domain;
        nftables.enable = true;
        firewall = {
          enable = true;

        };
      };

      fileSystems."${config.services.opencloud.stateDir}" = {
        device = "cloud";
        fsType = "virtiofs";
        options = [ "nofail" ];
      };

      # ACME
      security.acme.certs.${config.networking.fqdn} = {
        domain = config.networking.fqdn;
        webroot = "/var/lib/acme/acme-challenge";
        postRun = "systemctl reload nginx";
      };

      services = {
        # VHost configuration
        nginx = {
          # proxyTimeout = "3600s";
          virtualHosts."${config.networking.hostName}" = {
            locations."/" = {
              proxyPass = "http://${config.services.opencloud.address}:${toString config.services.opencloud.port}";
              extraConfig = ''
                client_max_body_size 0;
                proxy_request_buffering off;
                proxy_buffering off;
              '';
            };
          };
        };
        opencloud.enable = true;
        prometheus.exporters = {
          node.enable = true;
        };
      };

      # Own custom Modules
      maximizzar.networking.default.MACAddress = host.MACAddress;
    };
}
