# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.gw-genesisConfiguration =
    {
      config,
      inventory,
      pkgs,
      ...
    }:
    let
      site = inventory.overlay.sites.genesis;
      host = site.hosts.gw;
      modules = with self.nixosModules; [
        qemuVm
        gw-genesisSecrets

        vpn
        dnsdist
        proxy

        ./_networking.nix
      ];

      services_domain = "services.genesis.maximizzar.org";
    in
    {
      imports = modules;
      boot.kernelModules = [ "jool" ];

      environment.systemPackages = with pkgs; [
        dnsutils
        dig
      ];

      services = {
      };

      # Own custom Modules
      maximizzar = {
        vpn = {
          enable = true;
          openFirewall = true;
          ips = [ inventory.transit.peers.genesis.address ];
          privateKeyFile = config.sops.secrets."wg/private_key".path;
          peers = [
            {
              name = "nbg";
              publicKey = inventory.transit.peers.nbg.publicKey;
              allowedIPs = [
                inventory.transit.Prefix
                inventory.overlay.Prefix
              ];
            }
          ];

          persistentKeepalive = 25;
          endpoint = "[2a01:4f8:c2c:bd86:a2:57ff:fea0:dd70]:51820";
        };

        dnsdist = {
          enable = true;
          openFirewall = true;
          backend = inventory.overlay.sites.genesis.hosts.resolver.Ipv6Address;
          backend64 = inventory.overlay.sites.genesis.hosts.resolver.containers.resolver64.Ipv6Address;
          nat64Networks = [
            inventory.overlay.sites.genesis.networks.srv.Prefix
          ];

          acl = [
            "192.168.178.0/24"
            inventory.overlay.Prefix
          ];
        };

        proxy = {
          domain = "maximizzar.org";
          environmentFile = config.sops.secrets.ionos-acme.path;

          hosts = {
            authelia = {
              enable = true;
              subdomain = "auth";
              backend = {
                name = "auth";
                domain = services_domain;
                port = 9091;
              };
            };

            forgejo = {
              enable = true;
              backend.domain = services_domain;
            };

            grafana = {
              enable = true;
              backend = {
                domain = "monitoring." + services_domain;
                port = inventory.services.grafana.port;
              };
            };

            navidrome = {
              enable = true;
              backend = {
                domain = "media." + services_domain;
                port = inventory.services.navidrome.port;
              };
            };

            prometheus = {
              enable = true;
              backend = {
                domain = "monitoring." + services_domain;
                port = inventory.services.prometheus.port;
              };
            };

            cloud = {
              enable = true;
              backend.domain = services_domain;
            };

            immich = {
              enable = true;
              backend = {
                domain = "media." + services_domain;
                port = inventory.services.immich.port;
              };
            };

            jellyfin = {
              enable = true;
              backend = {
                domain = "media." + services_domain;
                port = inventory.services.jellyfin.port;
              };
            };

          };
        };

        networking.default.MACAddress = host.MACAddress;
      };

    };
}
