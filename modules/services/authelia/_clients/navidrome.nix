# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
let
  domain = "maximizzar.org";
in
{
  services.authelia.instances."${domain}" = {
    settings.identity_providers.oidc.clients = [
      {
        client_id = "navidrome";
        client_name = "Navidrome";
        client_secret = "$pbkdf2-sha512$310000$Qpk/gcLSqjWup7KnhTzeIQ$vSPdj8j5oRE5xS3gxc79uq1oQCIwPbxFPHEl7R13PvoIjRpmu.IrhLJferDHG/..1IVFSdvwuQC.20syHZaiwA";
        public = false;
        authorization_policy = "two_factor";
        consent_mode = "pre-configured";
        pre_configured_consent_duration = "1 month";
        require_pkce = true;
        pkce_challenge_method = "S256";
        redirect_uris = [ "https://navidrome.${domain}/auth/plugin/oidc-login/authelia/callback" ];
        scopes = [
          "openid"
          "email"
          "profile"
        ];

        response_types = [ "code" ];
        grant_types = [ "authorization_code" ];
        access_token_signed_response_alg = "none";
        userinfo_signed_response_alg = "none";
        token_endpoint_auth_method = "client_secret_basic";
      }
    ];
  };
}
