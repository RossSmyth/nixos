{
  security.sudo.enable = false;
  security.wrappers = {
    sg.enable = false;
    su.enable = false;
    newgrp.enable = false;
  };
  system.tools.nixos-rebuild.enableRun0Elevation = true;
  security.pam.services.systemd-run0 = {
    setEnvironment = true;
    pamMount = false;
  };
}
