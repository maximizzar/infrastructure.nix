# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ config, ... }:
let
  domain = "maximizzar.org";
in
{
  services.authelia.instances."${domain}" = {
    settings.identity_providers.oidc = {
      claims_policies.opencloud = {
        id_token = [
          "groups"
          "email"
          "name"
          "preferred_username"
        ];
      };

      cors = {
        endpoints = [
          "authorization"
          "token"
          "revocation"
          "introspection"
          "userinfo"
        ];
        allowed_origins = [ "https://cloud.${domain}" ];
        allowed_origins_from_client_redirect_uris = true;
      };

      clients = [
        # Web Application
        (
          config.autheliaClientDefaults
          // {
            client_id = "opencloud";
            client_name = "OpenCloud";
            public = true;
            require_pkce = true;
            pkce_challenge_method = "S256";
            scopes = [
              "openid"
              "offline_access"
              "groups"
              "profile"
              "email"
            ];
            redirect_uris = [
              "https://cloud.${domain}/"
              "https://cloud.${domain}/oidc-callback.html"
              "https://cloud.${domain}/oidc-silent-redirect.html"
            ];
            response_types = [ "code" ];
            grant_types = [
              "authorization_code"
              "refresh_token"
            ];
            access_token_signed_response_alg = "RS256";
            userinfo_signed_response_alg = "none";
            token_endpoint_auth_method = "none";
          }
        )

        # Android App
        (
          config.autheliaClientDefaults
          // {
            client_id = "opencloud-android";
            client_name = "OpenCloud";
            public = true;
            require_pkce = true;
            pkce_challenge_method = "S256";
            redirect_uris = [
              "oc://android.opencloud.eu"
            ];
            scopes = [
              "openid"
              "offline_access"
              "groups"
              "profile"
              "email"
            ];
            response_types = [ "code" ];
            grant_types = [
              "authorization_code"
              "refresh_token"
            ];
            access_token_signed_response_alg = "RS256";
            userinfo_signed_response_alg = "none";
            token_endpoint_auth_method = "none";
          }
        )

        # Desktop Client
        (
          config.autheliaClientDefaults
          // {
            client_id = "opencloud-desktop";
            client_name = "OpenCloud";
            public = true;
            require_pkce = true;
            pkce_challenge_method = "S256";
            redirect_uris = [
              "http://127.0.0.1"
              "http://[::1]"
              "http://localhost"
            ];
            scopes = [
              "openid"
              "offline_access"
              "groups"
              "profile"
              "email"
            ];
            response_types = [ "code" ];
            grant_types = [
              "authorization_code"
              "refresh_token"
            ];
            access_token_signed_response_alg = "RS256";
            userinfo_signed_response_alg = "none";
            token_endpoint_auth_method = "none";
          }
        )

        # iOS App
        (
          config.autheliaClientDefaults
          // {
            client_id = "opencloud-ios";
            client_name = "OpenCloud";
            public = true;
            require_pkce = true;
            pkce_challenge_method = "S256";
            redirect_uris = [
              "oc://ios.opencloud.eu"
              "oc.ios://ios.opencloud.eu"
            ];
            scopes = [
              "openid"
              "offline_access"
              "groups"
              "profile"
              "email"
            ];
            grant_types = [
              "authorization_code"
              "refresh_token"
            ];
            access_token_signed_response_alg = "RS256";
            userinfo_signed_response_alg = "none";
            token_endpoint_auth_method = "none";
          }
        )
      ];
    };
  };
}
