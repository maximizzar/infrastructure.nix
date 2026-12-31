# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ inputs, inventory, ... }: {
  flake.nixosModules.nameserver =
    {
      self,
      lib,
      pkgs,
      ...
    }:
    let
      dns = inputs.dns;
      domain = "maximizzar.org";
      hosts = inventory.overlay.sites.genesis.hosts;
      nbg_hosts = inventory.overlay.sites.nbg.hosts;

      # Convert the inventory FQDN into a zone-relative record name
      recordName =
        host:
        let
          relativeDomain =
            if host.domain == domain then
              ""
            else if lib.hasSuffix ".${domain}" host.domain then
              lib.removeSuffix ".${domain}" host.domain
            else
              throw "Host ${host.hostName}: domain ${host.domain} is outside DNS zone ${domain}";
        in
        lib.concatStringsSep "." (
          lib.filter (part: part != "") [
            host.hostName
            relativeDomain
          ]
        );

      zone = with dns.lib.combinators; {
        SOA = {
          nameServer = "ns.${domain}.";
          adminEmail = "hostmaster.${domain}";
          serial = self.lastModified;
        };

        useOrigin = true;
        TTL = 300;
        NS = [ "ns.${domain}." ];

        A = [ { address = hosts.gw.Ipv4Address; } ];
        AAAA = [ { address = hosts.gw.Ipv6Address; } ];

        subdomains = {
          ns.AAAA = [ hosts.resolver.containers.nameserver.Ipv6Address ];
          ca.subdomains.root.AAAA = [ "fd80:3aa8:691a:ff01:be24:11ff:fe6c:5622" ];

          auth.AAAA = [ hosts.gw.Ipv6Address ];
          cdn.AAAA = [ nbg_hosts.gw.public.Ipv6Address ];
          cloud.AAAA = [ hosts.gw.Ipv6Address ];
          forgejo = {
            # Catchall does not work with subdomains that have subdomains.
            # so we set an AAAA for forgejo as well
            AAAA = [ hosts.gw.Ipv6Address ];
            subdomains = {
              ssh.AAAA = [ hosts.forgejo.Ipv6Address ];
            };
          };
          grafana.AAAA = [ hosts.gw.Ipv6Address ];
          immich.AAAA = [ hosts.gw.Ipv6Address ];
          jellyfin.AAAA = [ hosts.gw.Ipv6Address ];
          prometheus.AAAA = [ hosts.gw.Ipv6Address ];
          navidrome.AAAA = [ hosts.gw.Ipv6Address ];
        }
        # Site genesis
        // lib.mapAttrs' (
          _name: host:
          lib.nameValuePair (recordName host) {
            AAAA = [ host.Ipv6Address ];
            subdomains = {
              "*".CNAME = [ "${recordName host}" ];
            };
          }
        ) (lib.filterAttrs (_: host: host.network != "lan") hosts)
        # Site nbg
        // lib.mapAttrs' (
          _name: host:
          lib.nameValuePair (recordName host) {
            AAAA = [ host.Ipv6Address ];
            subdomains = {
              "*".CNAME = [ "${recordName host}" ];
            };
          }
        ) (lib.filterAttrs (_: host: host.network != "lan") nbg_hosts);
      };

      zoneFile = dns.lib.toString domain zone;
    in
    {
      environment.systemPackages = with pkgs; [
        dnsutils
        dig
      ];

      services.bind = {
        enable = true;
        zones.${domain} = {
          master = true;
          file = pkgs.writeText "${domain}.zone" zoneFile;
        };
      };

      networking.firewall = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 ];
      };
    };
}
