{ lib, ... }:
{
  # Required for Run0 & Sway
  security = {
    # Essentially disable kexec.
    # I never use kexec and do not plan on it.
    protectKernelImage = true;

    # TODO: Experiment with this
    # Disable loading kernel modules.
    # This works by essentially just waiting until userspace is fully loaded,
    # then disabling loading them. So any more needed must be declared.
    # lockKernelModules = true;

    polkit.enable = true;

    # Another SUID bites the dust
    # Only thing left is gnome-keyring-daemon
    wrappers = {
      umount.enable = false;
      mount.enable = false;
      pkexec.enable = false;
    };

    # For this to be false, greetd must be used.
    # This is true everywhere except WSL.
    # shadow.enable = false
    account-utils.enable = true;
  };

  programs.fuse.enable = lib.mkForce false;

  # Only use the good stuff
  programs.ssh.ciphers = [
    "chacha20-poly1305@openssh.com"
    "aes256-gcm@openssh.com"
  ];
  programs.ssh.kexAlgorithms = [
    "mlkem768x25519-sha256"
    "mlkem768x25519-sha256"
    "sntrup761x25519-sha512@openssh.com"
    "curve25519-sha256@libssh.org"
    "curve25519-sha256"
  ];
}
