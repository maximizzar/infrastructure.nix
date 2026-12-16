# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { inventory, pkgs, ... }: {
    services.opencloud = {
      environment.PROXY_TLS = "false";
      package = pkgs.opencloud;
      settings = {
        proxy = {
          auto_provision_accounts = true;
          oidc.rewrite_well_known = true;
          role_assignment = {
            driver = "oidc";
            oidc_role_mapper.role_claim = "opencloud_roles";
          };
        };
        web.web.config.oidc.scope = "openid profile email opencloud_roles";
      };

      url = inventory.services.opencloud.url;
    };
  };
}
