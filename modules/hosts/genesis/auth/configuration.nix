# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, inventory, ... }: {
  flake.nixosModules.authConfiguration =
    {
      config,
      lib,
      ...
    }:
    let
      host = inventory.overlay.sites.genesis.hosts.auth;
    in
    {
      imports = with self.nixosModules; [
        qemuVm
        authSecrets
      ];

      disko.devices.disk.main = {
        imageSize = "10G";
      };

      networking = {
        inherit (host) hostName domain;
        nftables.enable = true;
        firewall = {
          enable = true;

        };
      };

      # Override default cert due to missing webserver
      security.acme.certs."${config.networking.fqdn}" = {
        domain = config.networking.fqdn;
        # open port 80 on it self.
        webroot = lib.mkForce null;
        listenHTTP = "[::]:80";
        group = "authelia-maximizzar.org";
        postRun = "systemctl reload authelia-maximizzar.org.service";
      };

      services.authelia.instances."maximizzar.org" =
        let
          jwtSecretFile = config.sops.secrets."authelia/jwtSecret".path;
          oidcHmacSecretFile = config.sops.secrets."authelia/oidcHmacSecret".path;
          oidcIssuerPrivateKeyFile = config.sops.secrets."authelia/oidcIssuerPrivateKey".path;
          sessionSecretFile = config.sops.secrets."authelia/sessionSecret".path;
          storageEncryptionKeyFile = config.sops.secrets."authelia/storageEncryptionKey".path;

          usersDatabase = config.sops.secrets."authelia/usersDatabase".path;
        in
        {
          enable = true;
          settings = {
            authentication_backend.file.path = usersDatabase;
            identity_providers.oidc.jwks = [
              { key = oidcIssuerPrivateKeyFile; }
            ];
          };

          secrets = {
            manual = !config.services.authelia.instances."maximizzar.org".enable;
            inherit
              jwtSecretFile
              oidcHmacSecretFile
              oidcIssuerPrivateKeyFile
              sessionSecretFile
              storageEncryptionKeyFile
              ;
          };

        };

      # Own custom Modules
      maximizzar.networking.default.MACAddress = host.MACAddress;
    };
}
