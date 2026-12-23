# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  grafana = rec {
    domain = "grafana.maximizzar.org";
    root_url = "https://${domain}";
    port = 3000;
  };
  immich = rec {
    domain = "immich.maximizzar.org";
    externalDomain = "https://${domain}";
    port = 8443;
  };
  jellyfin = rec {
    domain = "jellyfin.maximizzar.org";
    externalDomain = "https://${domain}";
    port = 8920;
  };
  navidrome = rec {
    domain = "navidrome.maximizzar.org";
    BaseUrl = "https://${domain}";
    port = 4533;
  };
  opencloud = rec {
    domain = "cloud.maximizzar.org";
    url = "https://${domain}";
    port = 443;
  };
  prometheus = rec {
    domain = "prometheus.maximizzar.org";
    webExternalUrl = "https://${domain}";
    port = 9443;
  };
}
