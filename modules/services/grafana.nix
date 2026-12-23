# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, myLib, ... }: {
    services.grafana = {
      provision = {
        enable = config.grafana.enable;
        datasources.settings = {
          prune = true;
          datasources = [
            {
              name = "Prometheus";
              uid = "prometheus";
              type = "prometheus";
              url = "http://${config.services.prometheus.listenAddress}:${toString config.services.prometheus.port}";
              isDefault = true;
              editable = false;
            }
          ];
        };
        dashboards.settings.providers = [
          {
            name = "NixOS Dashboards";
            type = "file";
            disableDeletion = true;
            allowUiUpdates = false;

            options.path =
              let
                dashboards = {
                  navidrome = {
                    id = 18038;
                    revision = 1;
                    hash = "sha256-MU890UAEI9wrnVIC/R0HkYwFa6mJ8Y7ESAWuaSQ8FQ8=";
                  };

                  navidrome-observability = {
                    id = 24397;
                    revision = 1;
                    hash = "sha256-o6AqhoriOc5KXziuMhFdq8G3DdG8zfaouFSJpdz+Hwg=";
                  };

                  node-exporter = {
                    id = 1860;
                    revision = 45;
                    hash = "sha256-GExrdAnzBtp1Ul13cvcZRbEM6iOtFrXXjEaY6g6lGYY=";
                  };

                  nginx-exporter = {
                    id = 17452;
                    revision = 1;
                    hash = "sha256-r2g9T6kx0USLd8zjUwakzs9vbS26Nj/C+6HwuNJFzJs=";
                  };

                  prometheus = {
                    id = 3662;
                    revision = 2;
                    hash = "sha256-+nsi8/dYNvGVGV+ftfO1gSAQbO5GpZwW480T5mHMM4Q=";
                  };

                  fritz-exporter = {
                    id = 17751;
                    revision = 1;
                    hash = "sha256-foc00LtcBTXOzvwyddJO0QJkCP82bUXa5iMuQmHqKcg=";
                  };
                };

              in
              myLib.mkGrafanaDashboardsBundle (myLib.fetchGrafanaDashboards dashboards);
          }
        ];
      };

      settings = {
        "auth.generic_oauth" = {
          enabled = true;
          name = "Authelia";
          icon = "signin";
          client_id = "grafana";
          client_secret = "$file__{${myLib.getSecretPath "grafana/auth/generic_oauth/client_secret"}}";
          scopes = [
            "openid"
            "profile"
            "email"
            "groups"
          ];
          empty_scopes = false;
          auth_url = "https://auth.maximizzar.org/api/oidc/authorization";
          token_url = "https://auth.maximizzar.org/api/oidc/token";
          api_url = "https://auth.maximizzar.org/api/oidc/userinfo";
          login_attribute_path = "preferred_username";
          groups_attribute_path = "groups";
          name_attribute_path = "name";
          use_pkce = true;
          # role_attribute_path = (allows to map Authelia groups with Grafana groups
          auth_style = "InHeader";
        };

        database = {
          host = "/run/postgresql";
          type = "postgres";
          user = config.services.grafana.settings.database.name;
          password = "$__file{${myLib.getSecretPath "grafana/database/password"}}";
        };

        security = {
          cookie_secure = true;
          secret_key = "$__file{${myLib.getSecretPath "grafana/security/secret_key"}}";
        };

        server = {
          protocol = "socket";
          root_url = "https://grafana.maximizzar.org/";
          enforce_domain = false;
        };

        users = {
          default_theme = "system";

          # Viewers can access and use Explore and perform temporary edits on panels in dashboards they have
          # access to. They cannot save their changes.
          viewers_can_edit = false;
        };

        analytics.reporting_enabled = false;
      };

    };
  };
}
