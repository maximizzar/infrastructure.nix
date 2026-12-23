# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, lib, ... }: {
    services.radicale = {
      enable = lib.mkDefault config.services.opencloud.enable;
      settings = {
        server = {
          hosts = [ "127.0.0.1:5232" ];
          ssl = false; # disable SSL, only use when behind reverse proxy
        };
        # disable authentication, and use the username that OpenCloud provides
        auth.type = "http_x_remote_user";
        web.type = "none";
        storage = {
          filesystem_folder = "/var/lib/radicale/collections";
          predefined_collections = builtins.toJSON {
            def-addressbook = {
              "D:displayname" = "OpenCloud Address Book";
              tag = "VADDRESSBOOK";
            };
            def-calendar = {
              "C:supported-calendar-component-set" = "VEVENT,VJOURNAL,VTODO";
              "D:displayname" = "OpenCloud Calendar";
              tag = "VCALENDAR";
            };
          };
        };
        logging = {
          level = "debug"; # optional, enable debug logging
          bad_put_request_content = true; # only if level=debug
          request_header_on_debug = true; # only if level=debug
          request_content_on_debug = true; # only if level=debug
          response_content_on_debug = true; # only if level=debug
        };
      };
    };
  };
}
