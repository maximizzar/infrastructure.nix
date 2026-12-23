# SPDX-FileCopyrightText: 2026 maximizzar <mail.maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, lib, ... }: {
    services = {
      nginx.virtualHosts."${config.networking.hostName}" = lib.mkIf (!config.boot.isContainer) {
        locations."= /metrics/node" = {
          proxyPass = "http://${config.services.prometheus.exporters.node.listenAddress}:${toString config.services.prometheus.exporters.node.port}/metrics";
        };
      };

      prometheus.exporters.node = {
        enable = lib.mkDefault config.features.server.enable;
        listenAddress = "[::1]";
        enabledCollectors = [
          "systemd"
          "processes"
        ];
      };

    };
  };
}
