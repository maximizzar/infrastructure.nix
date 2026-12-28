# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services =
    {
      config,
      inventory,
      ...
    }:
    {
      services.prometheus = {
        listenAddress = "[::1]";
        webExternalUrl = inventory.services.prometheus.webExternalUrl;
        scrapeConfigs =
          let
            exporters = config.services.prometheus.exporters;
            genesis = inventory.overlay.sites.genesis;
            nbg = inventory.overlay.sites.nbg;
          in
          [
            {
              job_name = "navidrome";
              metrics_path = "/metrics/navidrome";
              scheme = "https";

              static_configs = [
                { targets = [ "${genesis.hosts.media.hostName}.${genesis.hosts.media.domain}" ]; }
              ];

            }
            {
              job_name = "node";
              scrape_interval = "30s";

              static_configs = [
                {
                  targets = [
                    "${exporters.node.listenAddress}:${toString exporters.node.port}"
                  ];
                }
              ];

            }
            {
              job_name = "node-https";
              scrape_interval = "15s";
              scrape_timeout = "5s";
              metrics_path = "/metrics/node";
              scheme = "https";

              static_configs = [
                {
                  targets = [
                    "${genesis.hosts.cloud.hostName}.${genesis.hosts.cloud.domain}"
                    "${genesis.hosts.forgejo.hostName}.${genesis.hosts.forgejo.domain}"
                    "${genesis.hosts.gw.hostName}.${genesis.hosts.gw.domain}"
                    "${genesis.hosts.media.hostName}.${genesis.hosts.media.domain}"
                    "${genesis.hosts.resolver.hostName}.${genesis.hosts.resolver.domain}"

                    "${nbg.hosts.gw.hostName}.${nbg.hosts.gw.domain}"
                  ];
                }
              ];

            }
            {
              job_name = "nginx";
              scrape_interval = "15s";
              scrape_timeout = "5s";
              metrics_path = "/metrics/nginx";
              scheme = "https";

              static_configs = [
                {
                  targets = [
                    "${genesis.hosts.cloud.hostName}.${genesis.hosts.cloud.domain}"
                    "${genesis.hosts.forgejo.hostName}.${genesis.hosts.forgejo.domain}"
                    "${genesis.hosts.gw.hostName}.${genesis.hosts.gw.domain}"
                    "${genesis.hosts.media.hostName}.${genesis.hosts.media.domain}"
                    "${genesis.hosts.resolver.hostName}.${genesis.hosts.resolver.domain}"

                    "${nbg.hosts.gw.hostName}.${nbg.hosts.gw.domain}"
                  ];
                }
              ];

            }
            {
              job_name = "fritz-exporter";
              scrape_interval = "60s";
              scrape_timeout = "20s";
              static_configs = [
                {
                  targets = [
                    # Because python still sucks [] now have to go here!
                    "[${exporters.fritz.listenAddress}]:${toString exporters.fritz.port}"
                  ];
                }
              ];
            }
          ];
      };
    };
}
