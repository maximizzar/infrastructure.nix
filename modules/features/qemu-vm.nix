# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.qemuVm = { lib, ... }: {
    imports = with self.nixosModules; [
      qemuVmHardware
      host

      kernelLockdown
      nixHardened
      networkingDefault
      cliTooling
    ];

    features = {
      command-line.enable = true;
      qemu-guest.enable = true;
      server.enable = true;
    };

    maximizzar.networking.default.enable = lib.mkDefault true;

    systemd.services.qemu-guest-agent.serviceConfig = {
      DynamicUser = false;
      ReadWritePaths = [ "/run" ];
      ProtectSystem = "strict";
      RestrictSUIDSGID = true;
      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
        "AF_NETLINK"
      ];
      SystemCallArchitectures = "native";
      LockPersonality = true;
      NoNewPrivleges = true;

      ProtectHome = true;
      PrivateTmp = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      RestrictRealtime = true;

    };
  };
}
