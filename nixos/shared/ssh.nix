{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.openssh;
in
{
  services.openssh.hostKeys = [
    {
      type = "mldsa44-ed25519";
      path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
    }
    {
      type = "ed25519";
      path = "/etc/ssh/ssh_host_ed25519_key";
    }
  ];

  # Builders still log in with the host key when sshd is off.
  system.activationScripts.ssh-host-keys = lib.mkIf (!cfg.enable) (
    lib.concatMapStrings (k: ''
      if [ ! -s ${k.path} ]; then
        mkdir -p "$(dirname ${k.path})"
        ${lib.getExe' cfg.package "ssh-keygen"} -q -t ${k.type} -N "" -f ${k.path}
      fi
    '') cfg.hostKeys
  );
}
