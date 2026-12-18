# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.monitoringConfiguration =
    {
      config,
      inventory,
      myLib,
      ...
    }:
    let
      host = inventory.overlay.sites.genesis.hosts.monitoring;
      modules = with self.nixosModules; [
        qemuVm
        monitoringSecrets

        webServer
      ];
    in
    {
      imports = modules;
      networking = {
        inherit (host) hostName domain;
        nftables.enable = true;
        firewall = {
          allowedTCPPorts = [
            inventory.services.grafana.port
            inventory.services.prometheus.port
          ];
          allowedUDPPorts = [
            inventory.services.grafana.port
            inventory.services.prometheus.port
          ];
        };
      };

      users.users."${config.services.nginx.user}".extraGroups = [
        "grafana"
      ];

      services = {
        postgresql = {
          enable = true;
          enableTCPIP = false;
          ensureDatabases = [
            config.services.grafana.settings.database.name
          ];

          ensureUsers = [
            {
              name = config.services.grafana.settings.database.user;
              ensureDBOwnership = true;
            }
          ];
        };

        grafana.enable = true;
        prometheus.enable = true;

        nginx = {
          serverNamesHashBucketSize = 256;

          # Grafana vHost
          virtualHosts."${config.networking.hostName}-grafana" = {
            serverName = config.networking.fqdn;
            listen = [
              {
                addr = "[::]";
                port = inventory.services.grafana.port;
                ssl = true;
              }
            ];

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

            locations."/" = {
              proxyPass = "http://unix:${config.services.grafana.settings.server.socket}";
              proxyWebsockets = true;
            };
          };

          # Prometheus vHost
          virtualHosts."${config.networking.hostName}-prometheus" = {
            serverName = config.networking.fqdn;
            listen = [
              {
                addr = "[::]";
                port = inventory.services.prometheus.port;
                ssl = true;
              }
            ];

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
            locations."/" = {
              proxyPass = "http://${config.services.prometheus.listenAddress}:${toString config.services.prometheus.port}";
              proxyWebsockets = true;
            };

          };
        };

        prometheus.exporters = {
          fritz = {
            enable = true;
            settings = {
              devices = [
                {
                  name = "Fritz!Box 7530 AX";
                  hostname = "[64:ff9b::192.168.178.1]";
                  username = "prometheus";
                  password_file = myLib.getSecretPath "prometheus/exporters/fritz";
                  host_info = true;
                }
              ];
              log_level = "WARNING";
            };
            # Because python sucks no []
            listenAddress = "::1";
          };
          node = {
            enable = false;
            enabledCollectors = [
              "systemd"
              "processes"
            ];
            listenAddress = "[::1]";
          };
          snmp = {
            enable = false;
            configuration = {
            };
            listenAddress = "[::1]";
            environmentFile = myLib.getSecretPath "prometheus/exporters/snmp";
          };
        };

      };

      # Own custom Modules
      maximizzar.networking.default.MACAddress = host.MACAddress;
    };
}
