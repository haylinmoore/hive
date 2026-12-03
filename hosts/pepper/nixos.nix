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
    ./unbound.nix
    ./fonts.nix
    ./services.nix
    ./rebuild.nix
    ./builders.nix
    ./power.nix
    ../../nixos/shared/nix.nix
    ../../nixos/shared/sops.nix
    ../../nixos/shared/ssh.nix
    ../../nixos/shared/mitigations.nix
    ../../nixos/mesh
    ../../nixos/modules/hived.nix
  ];

  # allowUnfree is already set in default.nix when creating pkgs
  # nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.05";

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 0;

  security.sudo.wheelNeedsPassword = true;

  networking.hostName = "pepper";

  mesh.enable = true;
  services.hived.enable = true;
  services.hived.autoDeploy = false;

  networking.nameservers = [ "127.0.0.1" ];

  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.backend = "iwd";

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
    graphics.extraPackages = with pkgs; [
      intel-media-driver
      libvdpau-va-gl
    ];
    bluetooth.enable = true;
  };

  # System packages
  environment.systemPackages = with pkgs; [
    hello
    vim
    wget
    curl
    libva
    libva-utils
    networkmanagerapplet
    podman-compose
  ];

  # Networking/Firewall
  networking.firewall.enable = true;
  networking.firewall.allowPing = true;
  networking.firewall.allowedTCPPorts = [
    8000
    8080
    3000
  ];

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
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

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
  };
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit hive; };
    users.haylin = import ../../home/profiles/pepper;
  };

  # Environment variables
  environment.sessionVariables.TERMINAL = [ "kitty" ];
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  # Documentation
  documentation.enable = true;
  documentation.man.enable = true;
  documentation.dev.enable = true;
}
