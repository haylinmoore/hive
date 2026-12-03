{
  config,
  lib,
  pkgs,
  ...
}:

let
  haytop = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHavg+rhFmR2p9wuWiO4VxKaIXpq1gOm17jCoZ9jMxvL haylin@haytop";
  pepper = "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAQmLiuaVryzSMuSCVpELGEQ9gYbI8BCvNBh8+3EwuimZb8QyFaE7lM+oCkubewoI/r5uOgGF9AkOswb5pU38XLKKEC/xSn0upWhwLfIO57XEeiJIUjY8qAq1/TuTGrpVfKhQ8GHzfz//zSbz3pMC5IXd1GbnXLf1kyn6OaWtME7NgT+jCN2s/7d5iM8RhGgLPYTRIYu84Xr6Z3btfzPzcXoQt3Hz3vkrhejt1T5sqmMXSKflbUncVxb1OTQzk2HYYRYkU/h0UpfdfqeJ3GqGHxefxFubuRvCIWc/g6oVEixRXDEs1XRg5W5F1Z173NtHvied60nHQzGIw1ZYI6DFKMCIjOViC3oRzcBaTmvsoEOnDzwtXSIzMC36EDt3kT8VY4GBFEUtm8NQfX5D9jQ5U5f0thuX4gxFPF53KPCNbGbd0lsKCCgkMl7/GKFBTJg9RZa5MFiPqL1h2pRsL6D8zwruHnqNbNucUd5Nz8jNXr2rdcMVmf6r6LeycB8mKxmHvfnto8KZ3Xonc7E2mXznZ1xRt54ZaIJpHRWuhOlUeEloHEalECCfIU1Oh6yh5MlrZyT4IPMPraEKRIxPOz5tdFviMRt81b+5RXFJf+SjFbwSuh//DoRZKbqCng9rHSmbFXmQ5BsDLy5vG2AjSdbvIqlJMeduyhr2ZJVgK1nSLyUgWN3bJ7iU0OYOeu6EPXmPtyCv/66umZ7xkMDW/1NUU8fr9DneTJI0AYi5+xNzkRKf3dAEVkhLCjLAv44m+MZxf6O9ThWATz0cqQ4rjm+dgPZ5rIKh+3MwrwIE0jfaVub5qDEWhgGzAs3ZdhvD7aZbQuzwXRCx9hX0tRvQj4RZEq2jhNpT7Bc3iWD3iPNGqUdwmTFRxH6UsgDveXFt1rtM+BUsoGOD8VkuePyUMU3aIuqFhLRUld8zZ9ZX3AVCJbVYuvdWzkxgZrMmHLT8STeaPEeD2/4pKimhgm0NmQrwA8bCUk8tM21X7LQAICiLWWpY4/WEj5Sd01swHkZpNjn5JtscM0A/LUjr7jeB5gh4X/pp7KapBDuTQ758wyRpv1tr4XXz7t74t/LlIHuLn/nr8HxYPHFIqGFfc0TZJcIJyRlGpoc+Dr7IRI5lzRnI/1NCgTj/IHQCW30aXCRT5/R6G69fxnKSuYkwVmzTvvnfmpmJvwxxHDmx8K32IUSs8FEhd1V4wlZy1rQ60/2OSXwtQ99PAhiDM66mvzpY5YYHZePvksTuagp75T5C+OVCPCUcWT82fO5KBAmQryAyCzWuACjbxoZbq1134K+fKO3yp2vf72UvTqPH093UU/lEhX312ol7o9PHDIb5ox6NskWlRRhm7+PrZQvNC80vOeDfMY7btk8v/0iw6vA9bAzf60IzIFUCtEdVDB/44OWfH6zh8gaROEcF7tuIDUBJ5MhXRWEkt8szpsdPP/8s/pNv+wVN0spfSaXYOAjFzFFlAOy7DjXh0qF3ADL7GYyHA6G8OYJUGnejRSbBSUo9L3sTb+rU9q1igAhABxchNmkV4BRuU7dZCwXfsNhQcVPfxDSgHQLBxCcjCspXwBERrVWuTqWs7SiqqY1vb7bKCwO1Cb2DDSS9EXRqafZrNOq/DACdLOGdeHeVh3CydoK3vGmdGP1lrQZHVoaZ2PwsctR+3rI1KvbsKZu2HArcOhqmDbGCsqs4zUaV7RID4jfOSjxJsfjblixZKBtTZWNd6NoqkG/WUhUuS4gyickRJB8gm1GLu69J/FMl87etkpDW5mH2Y+pP3WPohmTy2npsYA35xAUMH haylin@pepper";
  qumulo = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILXL2etr9int91HoWiyh8P4+UJH/nb2i5KSJ+tBb+BDi hmoore@qumulo.com";
in
{
  options.sshKeys = {
    admin = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = "Keys trusted with a root shell.";
    };

    tunnl = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = ''
        Keys allowed to open a tunnel. Opening a tunnel only exposes a port
        the client already chose to forward, so this can be looser than
        admin, and a key here gets no shell anywhere.
      '';
    };
  };

  config = {
    sshKeys.admin = [
      haytop
      pepper
    ];

    # The work laptop should be able to expose a local port without being
    # trusted with a root shell on the infrastructure.
    sshKeys.tunnl = config.sshKeys.admin ++ [ qumulo ];

    users.users = {
      root = {
        openssh.authorizedKeys.keys = config.sshKeys.admin;
      };
      haylin = {
        isNormalUser = true;
        extraGroups = [ "wheel" ];
        packages = with pkgs; [
          tree
        ];
        openssh.authorizedKeys.keys = [
          haytop
          pepper
        ];
      };
    };

    security.sudo.wheelNeedsPassword = false;
  };
}
