{ config, ... }:
let
  cfg = config.services.adguardhome;
in
{
  # Don't open the web server ports
  networking.firewall = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ];
  };

  # Do not use systemd-resolved stub listener, use adguard
  services.resolved.settings.Resolve = {
    DNSStubListener = false;
    DNS = config.services.adguardhome.host;
    # If adguard is not up, or down for some reason, fallback
    # to quad9
    FallbackDNS = [
      "2620:fe::10#dns10.quad9.net"
      "9.9.9.10#dns10.quad9.net"
    ];
  };

  # Do not use DHCP-provided DNS, use resolved->adguard
  systemd.network.networks."10-wan".dhcpV4Config.UseDNS = false;

  services.adguardhome = {
    enable = true;
    mutableSettings = false;
    settings = {
      http.address = "127.0.0.1:3000";
      filters = [
        {
          name = "Hagezi DNS PRO";
          enabled = true;
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.txt";
          id = 1;
        }
      ];
      filtering.rewrites = [
        {
          domain = "*.rsmyth.net";
          answer = "192.168.1.12";
          enabled = true;
        }
        {
          domain = "jammy.home";
          answer = "192.168.1.12";
          enabled = true;
        }
        {
          domain = "*.jammy.home";
          answer = "192.168.1.12";
          enabled = true;
        }
        {
          domain = "trent.home";
          answer = "192.168.1.11";
          enabled = true;
        }
        {
          domain = "*.trent.home";
          answer = "192.168.1.11";
          enabled = true;
        }
        {
          domain = "desktop.home";
          answer = "192.168.1.10";
          enabled = true;
        }
        {
          domain = "*.desktop.home";
          answer = "192.168.1.10";
          enabled = true;
        }
      ];
      dns = {
        serve_http3 = true;
        use_http3_upstreams = true;
        upstream_dns = [
          "quic://dns10.quad9.net"
          "https://dns10.quad9.net/dns-query"
        ];
        bootstrap_prefer_ipv6 = true;
        bootstrap_dns = [
          # Quad9
          "2620:fe::10"
          "9.9.9.10"
          # Quad9 is down use CF
          "2606:4700:4700::1111"
          "1.1.1.1"
        ];
        fallback_dns = [
          "https://cloudflare-dns.com"
          "https://dns.google/dns-query"
          "https://cloudflare-dns.com"
          "https://dns.google/dns-query"
        ];
      };
    };
  };

  # services.caddy.virtualHosts."dns.rsmyth.net".extraConfig = ''
  #   	@public not remote_ip private_ranges
  #    	abort @public

  #     encode
  #     reverse_proxy ${toString cfg.settings.http.address}
  # '';

  # Doesn't actually work
  # services.tailscale.serve.services.dns.endpoints."tcp:443" = "http://${cfg.settings.http.address}";
}
