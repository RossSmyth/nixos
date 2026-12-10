{ config, ... }:
let
  cfg = config.services.tailscale;
in
{
  services.tailscale.enable = true;
  networking.firewall.trustedInterfaces = [ cfg.interfaceName ];
  systemd.network.wait-online.ignoredInterfaces = [ cfg.interfaceName ];

  # This avoids the "iptables-compat" translation layer issues.
  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];
}
