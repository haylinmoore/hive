{
  config,
  lib,
  pkgs,
  hive,
  ...
}:

let
  impermanence = hive.sources.impermanence.outPath;
in
{
  imports = [
    "${impermanence}/nixos.nix"
  ];

  sops.age.keyFile = "/persistent/var/lib/sops-nix/key.txt";

  environment.persistence."/persistent" = {
    hideMounts = true;
    directories = [
      "/var/log"
      "/var/lib/nixos"
      "/var/lib/systemd/coredump"
      "/etc/NetworkManager/system-connections"
      "/var/lib/acme"
    ]
    ++ config.persist.directories;
    files = [
      "/etc/machine-id"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
      "/etc/ssh/ssh_host_mldsa44_ed25519_key"
      "/etc/ssh/ssh_host_mldsa44_ed25519_key.pub"
    ]
    ++ config.persist.files;
  };
}
