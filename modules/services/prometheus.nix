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
        enable = true;
        listenAddress = "[::1]";
        webExternalUrl = inventory.services.prometheus.webExternalUrl;
        scrapeConfigs =
          let
            exporters = config.services.prometheus.exporters;
          in
          [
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
              metrics_path = "/node";

              scheme = "https";

              static_configs = [
                {
                  targets = [
                    "metrics.${inventory.overlay.sites.nbg.hosts.gw.hostName}.${inventory.overlay.sites.nbg.hosts.gw.domain}"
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
            {
              job_name = "snmp-exporter";
              scrape_interval = "30s";
              static_configs = [
                {
                  targets = [
                    "${exporters.snmp.listenAddress}:${toString exporters.snmp.port}"
                  ];
                }
              ];
            }
          ];
      };
    };
}
