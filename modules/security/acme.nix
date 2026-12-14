# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.security = {
    security.acme = {
      acceptTerms = true;
      defaults = {
        dnsAuthoritativePropagationCheck = false;
        dnsProvider = "ionos";
        dnsResolver = "[2620:fe::fe]:53";
        email = "mail@maximizzar.de";
        enableDebugLogs = false;
        reloadServices = [ "nginx.service" ];
        server = "https://root.ca.maximizzar.org/acme/acme/directory";

        # set acme.<name>.webroot = null; to use other challenge types
        webroot = "/var/lib/acme/acme-challenge";

      };
    };
  };
}
