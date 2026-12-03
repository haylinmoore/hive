let
  hive = import ./default.nix;
  sops = hive.sources.sops.outPath;
in
{
  meta = {
    nixpkgs = hive.nixpkgs;
    specialArgs = { inherit hive; };
  };

  defaults = {
    imports = [
      ./nixos/modules # Pull in all nixos module
      ./nixos/shared/users.nix
      ./nixos/shared/default.nix
      ./nixos/shared/ssh.nix
      ./nixos/shared/mitigations.nix
      ./nixos/shared/nix.nix
      ./nixos/shared/sops.nix
      "${sops}/modules/sops"
    ];

    deployment.buildOnTarget = true;
  };

  zoe = import ./hosts/zoe;

  athena = import ./hosts/athena;

  sasha = import ./hosts/sasha;
}
