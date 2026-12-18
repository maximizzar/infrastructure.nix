# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.proxy =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.maximizzar.proxy;
    in
    {
      imports = with self.nixosModules; [ webServer ];
      options.maximizzar.proxy = {
        package = lib.mkOption {
          default = pkgs.nginxMainline;
          defaultText = lib.literalExpression "pkgs.nginxMainline";
          type = lib.types.package;
        };

        domain = lib.mkOption {
          type = lib.types.str;
          example = "example.org";
          description = "Public base domain of the vhosts (also the ACME host).";
        };

        environmentFile = lib.mkOption {
          type = lib.types.str;
          description = "EnvironmentFile which contains api key";
        };

        hosts = lib.mkOption {
          default = { };
          description = "Reverse-proxied services, key = service name.";
          # `config` here is the submodule's own config and shadows the outer one;
          # that is why `cfg` is bound above.
          type = lib.types.attrsOf (
            lib.types.submodule (
              { name, config, ... }: {
                options = {
                  enable = lib.mkOption {
                    type = lib.types.bool;
                    default = true;
                  };

                  subdomain = lib.mkOption {
                    type = lib.types.str;
                    default = name;
                  };

                  backend = {
                    name = lib.mkOption {
                      type = lib.types.str;
                      default = config.subdomain;
                      description = "Hostname of the backend (the part before the domain).";
                    };

                    domain = lib.mkOption {
                      type = lib.types.str;
                      default = cfg.domain;
                      description = "Domain of the backend.";
                    };

                    path = lib.mkOption {
                      type = lib.types.str;
                      default = "";
                      description = "Path-prefix of the backend.";
                    };

                    port = lib.mkOption {
                      type = lib.types.port;
                      default = 443;
                    };
                  };

                  extra = lib.mkOption {
                    type = lib.types.attrs;
                    default = { };
                    description = "Merged over the generated vhost via recursiveUpdate.";
                  };

                };

              }
            )
          );

        };

      };

      config =
        let
          active = lib.filterAttrs (_: host: host.enable) cfg.hosts;
          sslCertificate = "/var/lib/acme/${cfg.domain}/fullchain.pem";
          sslCertificateKey = "/var/lib/acme/${cfg.domain}/key.pem";
          sslTrustedCertificate = "/var/lib/acme/${cfg.domain}/chain.pem";
        in
        {
          security.acme.certs."${cfg.domain}" = {
            inherit (cfg) environmentFile domain;
            dnsProvider = "ionos";
            dnsResolver = "[2620:fe::fe]:53";
            dnsAuthoritativePropagationCheck = false;

            extraDomainNames = [ "*.${cfg.domain}" ];
            group = config.services.nginx.group;

            email = "mail@maximizzar.de";
            server = "https://acme-v02.api.letsencrypt.org/directory";
            webroot = null;
          };

          services.nginx.upstreams = lib.mapAttrs' (
            name: host:
            lib.nameValuePair "${name}-backend" {
              servers."${host.backend.name}.${host.backend.domain}:${toString host.backend.port}" = { };
            }
          ) active;

          services.nginx.virtualHosts = lib.mapAttrs' (
            name: host:
            lib.nameValuePair "${name}-vhost" (
              lib.recursiveUpdate {
                serverName = "${host.subdomain}.${cfg.domain}";

                forceSSL = true;
                useACMEHost = cfg.domain;
                inherit sslCertificate sslCertificateKey sslTrustedCertificate;

                kTLS = true;
                quic = true;
                http3_hq = true;

                locations."/" = {
                  proxyPass = "https://${name}-backend/${host.backend.path}";
                  proxyWebsockets = true;
                };
              } host.extra
            )
          ) active;
        };

    };
}
