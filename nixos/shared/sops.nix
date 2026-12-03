{
  config,
  lib,
  pkgs,
  ...
}:
let
  keyFile = lib.escapeShellArg config.sops.age.keyFile;
in
{
  sops.age.keyFile = lib.mkDefault "/var/lib/sops-nix/key.txt";
  sops.age.sshKeyPaths = [ ];

  system.activationScripts.sops-pq-key = lib.stringAfter [ "specialfs" ] ''
    if [[ ! -f ${keyFile} ]]; then
      mkdir -p "$(dirname ${keyFile})"
      ${lib.getExe' pkgs.age "age-keygen"} -pq -o ${keyFile}
    fi
  '';

  system.activationScripts.setupSecrets = lib.mkIf (config.sops.secrets != { }) {
    deps = [ "sops-pq-key" ];
  };
}
