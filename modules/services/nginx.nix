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
    let
      monitoring = inventory.overlay.sites.genesis.hosts.monitoring;
      gw = inventory.overlay.sites.genesis.hosts.gw;
    in
    {
      services.nginx = {
        enableReload = false;
        clientMaxBodySize = "150m";
        commonHttpConfig = ''
          set_real_ip_from ${gw.bridges.exec.Ipv6Address};
          set_real_ip_from ${gw.bridges.dmz.Ipv6Address};
          set_real_ip_from ${gw.bridges.srv.Ipv6Address};
          real_ip_header X-Forwarded-For;
        '';

        package = pkgs.nginxMainline;
        sslProtocols = lib.mkDefault "TLSv1.3";
        enableQuicBPF = lib.mkDefault true;
        recommendedBrotliSettings = lib.mkDefault true;
        recommendedTlsSettings = lib.mkDefault true;
        recommendedGzipSettings = lib.mkDefault true;
        recommendedOptimisation = lib.mkDefault true;
        recommendedProxySettings = lib.mkDefault true;
        recommendedUwsgiSettings = lib.mkDefault true;

        virtualHosts."_" = {
          default = true;
          rejectSSL = true;
          locations."/".return = "444";
        };

        virtualHosts."${config.networking.hostName}" = lib.mkIf (!config.boot.isContainer) {
          serverName = config.networking.fqdn;

          sslCertificate = "/var/lib/acme/${config.networking.fqdn}/fullchain.pem";
          sslCertificateKey = "/var/lib/acme/${config.networking.fqdn}/key.pem";
          sslTrustedCertificate = "/var/lib/acme/${config.networking.fqdn}/chain.pem";

          forceSSL = true;
          kTLS = true;
          enableACME = true;

          quic = true;
          extraConfig = ''
            add_header Alt-Svc 'h3=":443"; ma=86400' always;
          '';

          # rules for /merics/ endpoints
          locations =
            let
              mkMetricsLocations =
                names:
                lib.listToAttrs (
                  map (
                    name:
                    lib.nameValuePair "= /metrics/${name}" {
                      extraConfig = ''
                        allow ${monitoring.Ipv6Address};
                        deny all;
                      '';
                    }
                  ) names
                );
            in
            mkMetricsLocations [
              "navidrome"
              "node"
              "nginx"
            ]
            // {
              "/".proxyWebsockets = true;
            };
        };
      };

      networking.firewall = lib.mkIf config.services.nginx.enable {
        allowedTCPPorts = [
          80
          443
        ];
        allowedUDPPorts = [ 443 ];

      };
    };
}
