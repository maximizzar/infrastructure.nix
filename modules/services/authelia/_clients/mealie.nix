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
          client_id = "mealie";
          client_name = "Mealie";
          client_secret = "$pbkdf2-sha512$310000$xDiA5h87Fzio330XXkcaAw$6oZDGgxQEUdVJG/y.aJ0CV6n65EmisI9iP6TT/3urFeG3ccgxaGi0Jnwee6Jy47tEAibpB425aZ0EQyFtFylIA";
          public = false;
          require_pkce = true;
          pkce_challenge_method = "S256";
          redirect_uris = [ "https://mealie.${domain}/login" ];
          scopes = [
            "openid"
            "email"
            "profile"
            "groups"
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
