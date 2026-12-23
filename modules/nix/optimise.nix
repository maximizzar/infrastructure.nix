# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.nix = {

    nix.optimise = {
      automatic = true;
      dates = [
        "04:45"
      ];

      persistent = true;
      randomizedDelaySec = "1800";
    };

    systemd.services.nix-optimise.serviceConfig = {
      # File system: everything read-only, except Store and Nix State
      ProtectSystem = "strict";
      ReadWritePaths = [
        "/nix/store"
        "/nix/var/nix"
      ];
      ProtectHome = true;
      PrivateTmp = true;
      PrivateDevices = true;

      # No network
      PrivateNetwork = true;
      RestrictAddressFamilies = [ "AF_UNIX" ];
      IPAddressDeny = "any";

      # Privileges
      NoNewPrivileges = true;
      CapabilityBoundingSet = [
        "CAP_SYS_ADMIN"
        "CAP_DAC_OVERRIDE"
        "CAP_FOWNER"
      ];
      RestrictSUIDSGID = true;

      # Kernel and System
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;
      ProtectProc = "invisible";
      RestrictNamespaces = "mnt";
      RestrictRealtime = true;
      LockPersonality = true;
      MemoryDenyWriteExecute = true;

      # Syscalls
      SystemCallArchitectures = "native";
      SystemCallFilter = [
        "@system-service"
        "@mount"
      ];
    };
  };
}
