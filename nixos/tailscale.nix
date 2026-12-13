{ config, lib, ... }:
let
  cfg = config.services.tailscale;
in
{
  services.tailscale.enable = true;
  networking.firewall.trustedInterfaces = [ cfg.interfaceName ];
  systemd.network.wait-online.ignoredInterfaces = [ cfg.interfaceName ];
  networking.networkmanager.unmanaged = [ cfg.interfaceName ];

  # This avoids the "iptables-compat" translation layer issues.
  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  # This doesn't terminate TLS and is basically useless.
  # There's an undocumented format you can use instead but I will not.
  # services.tailscale.serve.enable = lib.mkIf (cfg.serve.services != { }) true;
}
