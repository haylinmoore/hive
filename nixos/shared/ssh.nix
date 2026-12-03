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
}
