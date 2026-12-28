# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ config, ... }:
let
  domain = "maximizzar.org";
in
{
  services.authelia.instances."${domain}" = {
    settings.identity_providers.oidc.clients = [
      (
        config.autheliaClientDefaults
        // {
          client_id = "immich";
          client_name = "Immich";
          client_secret = "$pbkdf2-sha512$310000$iiP3jch9JvQQan46B9jLiw$fdkTd8AAoOMb09hgpCIRdd5dbXNsPZxgQhF3tcrV21SQRxwPo23iS1L54lbWOuj7BchUA.7CD679gVivOQREcA";
          public = false;
          require_pkce = false;
          pkce_challenge_method = "S256";
          redirect_uris = [
            "https://immich.${domain}/auth/login"
            "https://immich.${domain}/user-settings"
            "app.immich:///oauth-callback"
          ];
          scopes = [
            "openid"
            "profile"
            "email"
          ];

          response_types = [ "code" ];
          grant_types = [ "authorization_code" ];
          access_token_signed_response_alg = "none";
          userinfo_signed_response_alg = "none";
          token_endpoint_auth_method = "client_secret_basic";
        }
      )
    ];
  };
}
