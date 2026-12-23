# SPDX-FileCopyrightText: 2026 maximizzar <mail.maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, lib, ... }: {
    services = {
      nginx = {
        statusPage = true;
        virtualHosts."${config.networking.hostName}" = lib.mkIf (!config.boot.isContainer) {
          locations."= /metrics/nginx" = {
            proxyPass = "http://${config.services.prometheus.exporters.nginx.listenAddress}:${toString config.services.prometheus.exporters.nginx.port}${config.services.prometheus.exporters.nginx.telemetryPath}";
          };
        };
      };

      prometheus.exporters.nginx = {
        enable = config.services.nginx.enable;
        listenAddress = "[::1]";
      };

    };
  };
}
