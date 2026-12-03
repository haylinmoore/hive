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
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVATohztmrMCMgdq/AJ+rHWKfhRdoNbUzP/GIrY8vopDTYAK4ngSm1TtSiBvDGuJNVxu8ZhStl7ufaOs9cUGCKFjJ1lcLm0KagUIOQHQcPItOcV5pJMGPcdVGICfn5H6YRAiFvrCYLSD44jZr39JcKiWVXYFayP+nu9V8pjGkkrpkpY+yP4OeHERg+14GO92L4OB4zbK4czCF0UWWHoAjVro41yPgp+ZYYq6TT3dEfEvYnnCDyz3Ax8TE8M2tPbdN9Dq+wcNCe0sWYb0y0zCq1BOupY780kbv/SQJYV6Vl8CWTJq8SBlynz+m7PCkghzbA02GpP95hGGfuMWLBBYUnB2qM4s5AzXrq0waVOLXBI2HU/Az98TB1OxOBYanIgVmHQ537g17Nk/T7RX2aZhWbYc5ULB6G5f8oDfYHKpBsb+KceOhgwQ4qm9a4FmeTJHseCRdvz6qqtNUqbxaV7YPIwSWt8NDeTafnAa+7gfjX4+vgEct7Y2MtnqRCOtm7g8sDa3JI/vCaszIvRzcJ/4SAj6eUfd5RtuZXElST9RskbzzcmR8MRGhCdfCDxs8Zozlwcup9atuPyNvmllpn1xnFJ46Bw2bd82ychv67+1xHpW//KmryRSSvVpBirH0jOjSqz79OqYcnzYeDlD9+HDJy8Qv8ZKvL3w4638EBvV2DYgB2pODEDLWbdjbmqfv+joeXtjrfuUIaniHUirgtZOG4sabQItVkiFOHiLCkC7F2KAKhdOnAqCg5//NRrxuJYUhpsBPdWwIGYTl7fe2SfUneJzmHo1sY2N+2K0pSz2P4GqkWgdbjP9eGiTslEDbUP2C71H7jJZOUL9g8C2kx9+2YupjEHNzwS2ftGwYsUQ4ScRqn3wMLY2CUk3fvKx7QT/ZfV5yLuK6U+0sa1Jdh4H6no7QirUAo26AJeqlcQuLm+8Xe/p0AIugDIVzlRqeCdDY6Sy1CxO41qjMFX9C42W9KV+2dYpGxBVi7SnMaf5ez1t/6zsGnDzmTxm23DUbSk5L58AeE2/S5r3+LGUVpPC2QbjLNTBB8/5iFPi3DK9afUYiWLivUja2/PaNE+zkvpZBa0mcAFWvgRu0wos9wMQ0mushwUs8KtsQwQkIsTVf5lAS8UHxh9iaFUEa81WkXeCX82mW+Wzynw+WlLKU+9cLHZMu5RdmvABX03ZQ3QINwrEiY4HupmiXRkeArXNnnzwYoRluIXO6z0mB7O/BSjLJznDRuVs59n/l6H7QRIB4FgnwKTYw0jw6QNzcnD3cAdq43Yd+LTtCIXd7ZHpcuOZxmOvEoXDzMOdWVWhBktbX5YtylbgdbJif5KasH9IM+qeyxy1FtsNrnEUcIAi6ITux6vwqZFWFMiAV1VUidTdgtYJDOiDv+CIu8MIXP7HSWtc1VENuyIyGIomEZlf/4x6I6RtExWDaFRroWUtgEGgWBrKClazVu0oIaK1Qg3rBJ8rvBV7ZPuu7rtmVE/HX5+rYZXIUYIHIsgsxmABOsfPZ3TAgV+aD0Pk3uaOQFPgoozaJyddSO7LLFFoCc4T1UaNt0u2u2qsGE/xt1NZ2uf4KrFREydOM3Xm7/nNezm9YIYmwhgpTpXluqKw5iVfKAzibCONbG6P96mrfgmsFSxSpJAGide2sSU5RoUz5z0lNcjAKfAmGkC0/hNZaCayje3FuQqZcKkJpV/8HheFkkYqbxJGJzKkUomh6peQu0x8yLC5o63sxlg62pB4Y+R1u/lVLONFrxBBuUV36EZeNVTfiY6bw9Jc82216ck8XCTHb1W4yOv root@zoe"
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA0hn6Fzt2OyFE/QY8LWHkmoG8tp1MAgFHoJ7Pbyts49HYPziFCJPQtmwR1wP4Unmt5aZ3XyES7zkOHc+5V2jbrby6rBUwEV7esJapZvjql5xeQXDAx7IkYVNyy9mWEznAXnTEjbN+jNg4kR0WfViledpPtQuc+Uahx5Z04SRgBYv5NTzVmGkPqNW94bQwL2WmdT1xoTlgZjl/t4ppI1PUaExs3mhIRt6MqSG2Sifuclnb7kuwq7BB2olm2JDnK7L2W9nMPDWUnjIEN6h5PA/kvmZXii9tqGlWHxBFsNymBtf+mMkNUbmNySUftqoaGwBV3mYe9y4F76TJZ/7NqEL063SjCv0wWA56EplA0ul3E6WHiodRSrmx1pW9TehuyCuyyBcuugt11gVSdg2Ngmt4oEJoc9ICbqYyoE+F3EIV28oCuM1jXFUCi+D6elRF5aQhsNLUYq8F6NmM9yRusd5BXfd234GikJGtFQkiYHwP+iMTL0WhLQW14isxjG93uIVAL2kWy5RmBkf6y9UouOvGbdVOJiqmrEbkDWhRbg3inR6Wl0Fi5lh60EeUns/sqvIYu0JitTtq1urVHM7xghE3mUek/7TLqT1DLglRJjhBLVxdisw6ri3uLWQ5KHGdXKXAQD1FA3eAglNLpo+trlZBhjZI3jw6UQiXMMJX0MuB7VALt0a2j3z+DtPoGDvpeUW3x8byw2FUjx5/PcHBleGH42e0iypuQ3rKC2vNloPlP04KN0F+xWYeeRmgzai6oJ5U8g1Qvn/n0lf6q320VfKN7JQD3Vnljod3J61+cxS+Tc3lW628hEqPPtQsYPg7VQqu9yDMS/ZwcWKL8yKa2rBAsUPHBQRrBwDQgwbmqm5N9bdp+xIo8siunmoDkZdptQqiEMKWrnmdEdk/wp6lFZ7TL4TTMyWiacCV0IdFeVzY24VBUfCCyCeQ/Io+KuYfek6T04QLODDUES+TYoo89J0/r/hDeqofFZUtUoEhW0Z7Sl+RQMs3fKfroeh8veGriFHcLCQXRLVSdxN9ll4A+dGlR8NmxnvIl2XCLcGZWsSsDCpR2Q2pB8lOFAk71hSoGLoF5/Kv1PmTmrs+7rx8hgO2YuCdub3Etk+eopTrX9yZRo7l+WboBEBKRqOG/JO3tMBafF5FUciJ+xu49C1qtfun8iz5cMcym0jGyLUyoO1a+wUyYTghfs4ubjoDtrBK10Yer3Krp6PDYrUXs5ou/HB0zQ44Xciatp47P6u9rwiqAffS0euj8dBAhnhbD80aS6uoyYKw9Hgz3oxB/4pXwXk6RekUQ+eadToHaUHzKS472yqHq0c6Upzki4R6ijF/TufWwKiDPaBHUAye7K+PgG9oxHLVh7ZMCgYiFupo/cyN3l0V6t9UZl0ihIwaFP+O7/cGjUtENC1LscwrntegRJwWF4b1aJi2nnQG8OwGOK0hcR9+NgACFQShZjH7dWMU9krQyLbJ1Y06W8jEjHG1VWJWrt49Nagsa6o8nbxrt5Fa41CH9AKnPQxA+IN7D76fvFzaguLX5EQHoN3zsqM3wf1AATNkVQetJkCC5O1LFqjR1Px37J/55Xo7rjdDws9sfqINvEafZF84OmEPhUQBbfH64Pj3Md+ESZmyY9qVZdGfzGfg1eZNrwaccscNf3UvA37HTty1th8O1sFfEt+MKNeQehuwwwI0gKPzlyd86zoz4YI2RZw5LbTU48RKEuY386sbA60PeIyWSa8qdW74gqUgau5NIUSlAuieP5IBtTEh5mAznjDmX8U5cDUYLZjZOgCX root@pepper"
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
