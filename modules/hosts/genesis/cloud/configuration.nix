# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.cloudConfiguration =
    {
      config,
      inventory,
      ...
    }:
    let
      host = inventory.overlay.sites.genesis.hosts.cloud;
    in
    {
      imports = with self.nixosModules; [
        qemuVm
        webServer
      ];

      networking = {
        inherit (host) hostName domain;
        nftables.enable = true;
        firewall = {
          enable = true;

        };
      };

      fileSystems."${config.services.opencloud.stateDir}" = {
        device = "cloud";
        fsType = "virtiofs";
        options = [ "nofail" ];
      };

      # ACME
      security.acme.certs.${config.networking.fqdn} = {
        domain = config.networking.fqdn;
        webroot = "/var/lib/acme/acme-challenge";
        postRun = "systemctl reload nginx";
      };

      services = {
        opencloud.enable = true;
        # VHost configuration
        nginx.virtualHosts."cloud" = {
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

          locations."/".proxyPass =
            "http://${config.services.opencloud.address}:${toString config.services.opencloud.port}";
        };

      };

      # Own custom Modules
      maximizzar.networking.default.MACAddress = host.MACAddress;
    };
}
