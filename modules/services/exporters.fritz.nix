# SPDX-FileCopyrightText: 2026 maximizzar <mail.maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, lib, ... }: {
    services.prometheus.exporters = {
      fritz = {
        enable = lib.mkDefault config.services.prometheus.enable;
        settings.log_level = "WARNING";

        # Because python sucks no []
        listenAddress = "::1";
      };
    };
  };
}
