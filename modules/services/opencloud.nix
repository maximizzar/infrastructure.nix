# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services =
    {
      config,
      inventory,
      lib,
      pkgs,
      ...
    }:
    {
      services.opencloud = {
        environment = {
          OC_LOG_LEVEL = "error";
          PROXY_TLS = "false";
          SSE_KEEPALIVE_INTERVAL = "25s";

          # oauth
          OC_OIDC_ISSUER = "https://auth.maximizzar.org";

          PROXY_OIDC_ACCESS_TOKEN_VERIFY_METHOD = "none";
          PROXY_ROLE_ASSIGNMENT_OIDC_CLAIM = "groups";
          PROXY_USER_OIDC_CLAIM = "preferred_username";
          PROXY_USER_CS3_CLAIM = "username";

          PROXY_OIDC_REWRITE_WELLKNOWN = "true";
          PROXY_AUTOPROVISION_ACCOUNTS = "true";
          PROXY_AUTOPROVISION_CLAIM_USERNAME = "preferred_username";
          PROXY_AUTOPROVISION_CLAIM_EMAIL = "email";
          PROXY_AUTOPROVISION_CLAIM_DISPLAYNAME = "name";
          PROXY_AUTOPROVISION_CLAIM_GROUPS = "groups";
          PROXY_CSP_CONFIG_FILE_LOCATION = "/etc/opencloud/csp.yaml";

          WEBFINGER_WEB_OIDC_CLIENT_ID = "opencloud";
          WEBFINGER_WEB_OIDC_CLIENT_SCOPES = "openid profile email groups offline_access";
          WEBFINGER_ANDROID_OIDC_CLIENT_ID = "opencloud-android";
          WEBFINGER_ANDROID_OIDC_CLIENT_SCOPES = "openid profile email groups offline_access";
          WEBFINGER_IOS_OIDC_CLIENT_ID = "opencloud-ios";
          WEBFINGER_IOS_OIDC_CLIENT_SCOPES = "openid profile email groups offline_access";
          WEBFINGER_DESKTOP_OIDC_CLIENT_ID = "opencloud-desktop";
          WEBFINGER_DESKTOP_OIDC_CLIENT_SCOPES = "openid profile email groups offline_access";

          OC_EXCLUDE_RUN_SERVICES = "idp";
          PROXY_ROLE_ASSIGNMENT_DRIVER = "oidc";
          GRAPH_ASSIGN_DEFAULT_USER_ROLE = "false";
        };
        # package = pkgs.opencloud-production;
        package = pkgs.opencloud;
        settings = {

          proxy = {
            additional_policies = lib.mkIf config.services.radicale.enable [
              {
                name = "default";
                routes = [
                  {
                    endpoint = "/caldav/";
                    backend = "http://127.0.0.1:5232";
                    remote_user_header = "X-Remote-User";
                    skip_x_access_token = true;
                    additional_headers = [ { "X-Script-Name" = "/caldav"; } ];
                  }
                  {
                    endpoint = "/.well-known/caldav";
                    backend = "http://127.0.0.1:5232";
                    remote_user_header = "X-Remote-User";
                    skip_x_access_token = true;
                    additional_headers = [ { "X-Script-Name" = "/caldav"; } ];
                  }
                  {
                    endpoint = "/carddav/";
                    backend = "http://127.0.0.1:5232";
                    remote_user_header = "X-Remote-User";
                    skip_x_access_token = true;
                    additional_headers = [ { "X-Script-Name" = "/carddav"; } ];
                  }
                  {
                    endpoint = "/.well-known/carddav";
                    backend = "http://127.0.0.1:5232";
                    remote_user_header = "X-Remote-User";
                    skip_x_access_token = true;
                    additional_headers = [ { "X-Script-Name" = "/carddav"; } ];
                  }
                ];
              }
            ];

            role_assignment = {
              driver = "oidc";
              oidc_role_mapper = {
                role_claim = "groups";
                role_mapping = [
                  {
                    role_name = "admin";
                    claim_value = "admins";
                  }
                  {
                    role_name = "spaceadmin";
                    claim_value = "opencloud-space-admins";
                  }
                  {
                    role_name = "user";
                    claim_value = "users";
                  }
                  {
                    role_name = "user-light";
                    claim_value = "opencloud-guests";
                  }
                ];
              };
            };
          };

          csp =
            let
              authUrl = "https://auth.maximizzar.org";
            in
            {
              directives = {
                child-src = [ "'self'" ];
                connect-src = [
                  "'self'"
                  "blob:"
                  authUrl
                  "https://raw.githubusercontent.com/opencloud-eu/awesome-apps/"
                  "https://update.opencloud.eu/"
                  "https://tile.openstreetmap.org/"
                ];
                default-src = [ "'none'" ];
                font-src = [ "'self'" ];
                frame-ancestors = [ "'self'" ];
                frame-src = [
                  "'self'"
                  "blob:"
                  "https://embed.diagrams.net/"
                  "https://docs.opencloud.eu"
                  authUrl
                ];
                img-src = [
                  "'self'"
                  "data:"
                  "blob:"
                  "https://raw.githubusercontent.com/opencloud-eu/awesome-apps/"
                  "https://tile.openstreetmap.org/"
                ];
                manifest-src = [ "'self'" ];
                media-src = [
                  "'self'"
                  "blob:"
                ];
                object-src = [
                  "'self'"
                  "blob:"
                ];
                script-src = [
                  "'self'"
                  "'unsafe-inline'"
                  authUrl
                ];
                style-src = [
                  "'self'"
                  "'unsafe-inline'"
                ];
                worker-src = [
                  "'self'"
                  "blob:"
                ];
              };
            };

        };

        url = inventory.services.opencloud.url;
      };
    };
}
