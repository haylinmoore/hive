{
  config,
  pkgs,
  lib,
  hive,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ./platform.nix
    ./wm.nix
    ./fonts.nix
    ./services.nix
    ./disk.nix
    ./wemux.nix
    ../../nixos/shared/nix.nix
    ../../nixos/shared/sops.nix
    ../../nixos/shared/ssh.nix
    ../../nixos/shared/mitigations.nix
    ../../nixos/mesh
    ../../nixos/modules/hived.nix
  ];

  system.stateVersion = "25.11";

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [
    "video=HDMI-A-1:3840x2160@60e"
    # Let the iGPU map up to 108 GiB of the 128 GiB unified RAM (default is half)
    # so ~94 GB local models fit; see home/profiles/astrid/llm.nix.
    # 108 GiB / 4 KiB pages = 28311552.
    "ttm.pages_limit=28311552"
    "ttm.page_pool_size=28311552"
  ];

  security.sudo.wheelNeedsPassword = false;

  networking.hostName = "astrid";

  mesh.enable = true;
  services.hived.enable = true;

  nix.sshServe = {
    enable = true;
    protocol = "ssh-ng";
    write = true;
    trusted = true;
    keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGz5iumm3I3gRA308lyB5WPL5cfHW/gUw7aA0u2nPFfa root@zoe"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKcRsnms+mvAV1xLTjQBkOrH52O89RnSWwvk1Q4MCg7X root@pepper"
    ];
  };

  networking.networkmanager = {
    enable = true;
    plugins = [
      pkgs.networkmanager-l2tp
      pkgs.networkmanager_strongswan
    ];
  };

  time.timeZone = "US/Pacific";

  # Locale settings
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Hardware
  hardware = {
    graphics.enable = true;
    bluetooth.enable = true;
  };

  # System packages
  environment.systemPackages = with pkgs; [
    hello
    vim
    wget
    curl
    networkmanager-l2tp
    networkmanagerapplet
    podman-compose
    nfs-utils
  ];

  # Networking/Firewall
  networking.firewall.enable = false;

  # Virtualization
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  # Programs
  programs.wireshark = {
    enable = true;
    usbmon.enable = true;
    dumpcap.enable = true;
  };
  programs.zsh.enable = true;
  programs.ssh.startAgent = true;
  programs.nix-ld.enable = true;

  # User configuration
  users.users.haylin = {
    isNormalUser = true;
    description = "haylin";
    extraGroups = [
      "dialout"
      "audio"
      "networkmanager"
      "wheel"
      "podman"
      "wireshark"
    ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHavg+rhFmR2p9wuWiO4VxKaIXpq1gOm17jCoZ9jMxvL haylin@haytop"
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAQmLiuaVryzSMuSCVpELGEQ9gYbI8BCvNBh8+3EwuimZb8QyFaE7lM+oCkubewoI/r5uOgGF9AkOswb5pU38XLKKEC/xSn0upWhwLfIO57XEeiJIUjY8qAq1/TuTGrpVfKhQ8GHzfz//zSbz3pMC5IXd1GbnXLf1kyn6OaWtME7NgT+jCN2s/7d5iM8RhGgLPYTRIYu84Xr6Z3btfzPzcXoQt3Hz3vkrhejt1T5sqmMXSKflbUncVxb1OTQzk2HYYRYkU/h0UpfdfqeJ3GqGHxefxFubuRvCIWc/g6oVEixRXDEs1XRg5W5F1Z173NtHvied60nHQzGIw1ZYI6DFKMCIjOViC3oRzcBaTmvsoEOnDzwtXSIzMC36EDt3kT8VY4GBFEUtm8NQfX5D9jQ5U5f0thuX4gxFPF53KPCNbGbd0lsKCCgkMl7/GKFBTJg9RZa5MFiPqL1h2pRsL6D8zwruHnqNbNucUd5Nz8jNXr2rdcMVmf6r6LeycB8mKxmHvfnto8KZ3Xonc7E2mXznZ1xRt54ZaIJpHRWuhOlUeEloHEalECCfIU1Oh6yh5MlrZyT4IPMPraEKRIxPOz5tdFviMRt81b+5RXFJf+SjFbwSuh//DoRZKbqCng9rHSmbFXmQ5BsDLy5vG2AjSdbvIqlJMeduyhr2ZJVgK1nSLyUgWN3bJ7iU0OYOeu6EPXmPtyCv/66umZ7xkMDW/1NUU8fr9DneTJI0AYi5+xNzkRKf3dAEVkhLCjLAv44m+MZxf6O9ThWATz0cqQ4rjm+dgPZ5rIKh+3MwrwIE0jfaVub5qDEWhgGzAs3ZdhvD7aZbQuzwXRCx9hX0tRvQj4RZEq2jhNpT7Bc3iWD3iPNGqUdwmTFRxH6UsgDveXFt1rtM+BUsoGOD8VkuePyUMU3aIuqFhLRUld8zZ9ZX3AVCJbVYuvdWzkxgZrMmHLT8STeaPEeD2/4pKimhgm0NmQrwA8bCUk8tM21X7LQAICiLWWpY4/WEj5Sd01swHkZpNjn5JtscM0A/LUjr7jeB5gh4X/pp7KapBDuTQ758wyRpv1tr4XXz7t74t/LlIHuLn/nr8HxYPHFIqGFfc0TZJcIJyRlGpoc+Dr7IRI5lzRnI/1NCgTj/IHQCW30aXCRT5/R6G69fxnKSuYkwVmzTvvnfmpmJvwxxHDmx8K32IUSs8FEhd1V4wlZy1rQ60/2OSXwtQ99PAhiDM66mvzpY5YYHZePvksTuagp75T5C+OVCPCUcWT82fO5KBAmQryAyCzWuACjbxoZbq1134K+fKO3yp2vf72UvTqPH093UU/lEhX312ol7o9PHDIb5ox6NskWlRRhm7+PrZQvNC80vOeDfMY7btk8v/0iw6vA9bAzf60IzIFUCtEdVDB/44OWfH6zh8gaROEcF7tuIDUBJ5MhXRWEkt8szpsdPP/8s/pNv+wVN0spfSaXYOAjFzFFlAOy7DjXh0qF3ADL7GYyHA6G8OYJUGnejRSbBSUo9L3sTb+rU9q1igAhABxchNmkV4BRuU7dZCwXfsNhQcVPfxDSgHQLBxCcjCspXwBERrVWuTqWs7SiqqY1vb7bKCwO1Cb2DDSS9EXRqafZrNOq/DACdLOGdeHeVh3CydoK3vGmdGP1lrQZHVoaZ2PwsctR+3rI1KvbsKZu2HArcOhqmDbGCsqs4zUaV7RID4jfOSjxJsfjblixZKBtTZWNd6NoqkG/WUhUuS4gyickRJB8gm1GLu69J/FMl87etkpDW5mH2Y+pP3WPohmTy2npsYA35xAUMH haylin@pepper"
    ];
  };

  users.users.hmoore = {
    isNormalUser = true;
    description = "hmoore";
    extraGroups = [
      "wheel"
      "podman"
    ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHavg+rhFmR2p9wuWiO4VxKaIXpq1gOm17jCoZ9jMxvL haylin@haytop"
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAQmLiuaVryzSMuSCVpELGEQ9gYbI8BCvNBh8+3EwuimZb8QyFaE7lM+oCkubewoI/r5uOgGF9AkOswb5pU38XLKKEC/xSn0upWhwLfIO57XEeiJIUjY8qAq1/TuTGrpVfKhQ8GHzfz//zSbz3pMC5IXd1GbnXLf1kyn6OaWtME7NgT+jCN2s/7d5iM8RhGgLPYTRIYu84Xr6Z3btfzPzcXoQt3Hz3vkrhejt1T5sqmMXSKflbUncVxb1OTQzk2HYYRYkU/h0UpfdfqeJ3GqGHxefxFubuRvCIWc/g6oVEixRXDEs1XRg5W5F1Z173NtHvied60nHQzGIw1ZYI6DFKMCIjOViC3oRzcBaTmvsoEOnDzwtXSIzMC36EDt3kT8VY4GBFEUtm8NQfX5D9jQ5U5f0thuX4gxFPF53KPCNbGbd0lsKCCgkMl7/GKFBTJg9RZa5MFiPqL1h2pRsL6D8zwruHnqNbNucUd5Nz8jNXr2rdcMVmf6r6LeycB8mKxmHvfnto8KZ3Xonc7E2mXznZ1xRt54ZaIJpHRWuhOlUeEloHEalECCfIU1Oh6yh5MlrZyT4IPMPraEKRIxPOz5tdFviMRt81b+5RXFJf+SjFbwSuh//DoRZKbqCng9rHSmbFXmQ5BsDLy5vG2AjSdbvIqlJMeduyhr2ZJVgK1nSLyUgWN3bJ7iU0OYOeu6EPXmPtyCv/66umZ7xkMDW/1NUU8fr9DneTJI0AYi5+xNzkRKf3dAEVkhLCjLAv44m+MZxf6O9ThWATz0cqQ4rjm+dgPZ5rIKh+3MwrwIE0jfaVub5qDEWhgGzAs3ZdhvD7aZbQuzwXRCx9hX0tRvQj4RZEq2jhNpT7Bc3iWD3iPNGqUdwmTFRxH6UsgDveXFt1rtM+BUsoGOD8VkuePyUMU3aIuqFhLRUld8zZ9ZX3AVCJbVYuvdWzkxgZrMmHLT8STeaPEeD2/4pKimhgm0NmQrwA8bCUk8tM21X7LQAICiLWWpY4/WEj5Sd01swHkZpNjn5JtscM0A/LUjr7jeB5gh4X/pp7KapBDuTQ758wyRpv1tr4XXz7t74t/LlIHuLn/nr8HxYPHFIqGFfc0TZJcIJyRlGpoc+Dr7IRI5lzRnI/1NCgTj/IHQCW30aXCRT5/R6G69fxnKSuYkwVmzTvvnfmpmJvwxxHDmx8K32IUSs8FEhd1V4wlZy1rQ60/2OSXwtQ99PAhiDM66mvzpY5YYHZePvksTuagp75T5C+OVCPCUcWT82fO5KBAmQryAyCzWuACjbxoZbq1134K+fKO3yp2vf72UvTqPH093UU/lEhX312ol7o9PHDIb5ox6NskWlRRhm7+PrZQvNC80vOeDfMY7btk8v/0iw6vA9bAzf60IzIFUCtEdVDB/44OWfH6zh8gaROEcF7tuIDUBJ5MhXRWEkt8szpsdPP/8s/pNv+wVN0spfSaXYOAjFzFFlAOy7DjXh0qF3ADL7GYyHA6G8OYJUGnejRSbBSUo9L3sTb+rU9q1igAhABxchNmkV4BRuU7dZCwXfsNhQcVPfxDSgHQLBxCcjCspXwBERrVWuTqWs7SiqqY1vb7bKCwO1Cb2DDSS9EXRqafZrNOq/DACdLOGdeHeVh3CydoK3vGmdGP1lrQZHVoaZ2PwsctR+3rI1KvbsKZu2HArcOhqmDbGCsqs4zUaV7RID4jfOSjxJsfjblixZKBtTZWNd6NoqkG/WUhUuS4gyickRJB8gm1GLu69J/FMl87etkpDW5mH2Y+pP3WPohmTy2npsYA35xAUMH haylin@pepper"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILXL2etr9int91HoWiyh8P4+UJH/nb2i5KSJ+tBb+BDi hmoore@qumulo.com"
    ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit hive; };
    users.haylin = import ../../home/profiles/astrid;
    users.hmoore = import ../../home/profiles/astrid-hmoore;
  };

  # Environment variables
  environment.sessionVariables.TERMINAL = [ "kitty" ];
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Documentation
  documentation.enable = true;
  documentation.man.enable = true;
  documentation.dev.enable = true;

  # Flatpak
  services.flatpak.enable = true;
}
