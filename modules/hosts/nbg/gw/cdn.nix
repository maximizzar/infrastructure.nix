# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.gw-nbgConfiguration =
    let
      domain = "maximizzar.org";
      cdn = "cdn.${domain}";
      sslCertificate = "/var/lib/acme/${domain}/fullchain.pem";
      sslCertificateKey = "/var/lib/acme/${domain}/key.pem";
      sslTrustedCertificate = "/var/lib/acme/${domain}/chain.pem";
    in
    {
      services.nginx.virtualHosts."cdn-vHost" = {
        serverName = cdn;
        root = "/srv/files";

        forceSSL = true;
        useACMEHost = domain;
        inherit sslCertificate sslCertificateKey sslTrustedCertificate;

        kTLS = true;
        quic = true;
        http3_hq = true;

        locations."/".extraConfig = ''
          autoindex off;
        '';

        locations."~ [^/]$".extraConfig = ''
          add_header Content-Disposition "attachment";
        '';
      };
    };
}
