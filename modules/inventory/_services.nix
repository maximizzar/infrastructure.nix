# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  navidrome = rec {
    domain = "navidrome.maximizzar.org";
    BaseUrl = "https://${domain}";
  };
  immich = rec {
    domain = "immich.maximizzar.org";
    externalDomain = "https://${domain}";
  };
}
