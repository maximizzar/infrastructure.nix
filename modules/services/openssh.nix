# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{

  flake.nixosModules.services = { config, lib, ... }: {
    services.openssh = {
      enable = lib.mkDefault (!config.boot.isContainer);
      enableRecommendedAlgorithms = true;
      settings = {
        X11Forwarding = false;
        UsePAM = true;
        UseDns = false;
        StrictModes = true;
        PrintMotd = false;
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        LogLevel = "ERROR";
      };
      allowSFTP = lib.mkDefault false;
      knownHosts = { };
      extraConfig = ''
        MaxAuthTries 3
        MaxSessions 2
        PubkeyAuthentication yes
        AllowAgentForwarding no
        AllowTcpForwarding no
        TCPKeepAlive no
        ClientAliveCountMax 2
      '';
      openFirewall = lib.mkDefault (!config.features.desktop.enable);
    };

  };
}
