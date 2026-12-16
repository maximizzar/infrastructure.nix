# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  immich = rec {
    domain = "immich.maximizzar.org";
    externalDomain = "https://${domain}";
  };
  navidrome = rec {
    domain = "navidrome.maximizzar.org";
    BaseUrl = "https://${domain}";
  };
  opencloud = rec {
    domain = "cloud.maximizzar.org";
    url = "https://${domain}";
  };
}
