{ ... }:

let
  astrid = "astrid.hive.hayl.in";
in
{
  nix.distributedBuilds = true;
  nix.settings.builders-use-substitutes = true;
  nix.buildMachines = [
    {
      hostName = astrid;
      protocol = "ssh-ng";
      sshUser = "nix-ssh";
      sshKey = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
      systems = [ "x86_64-linux" ];
      maxJobs = 24;
      speedFactor = 8;
      supportedFeatures = [
        "nixos-test"
        "benchmark"
        "big-parallel"
        "kvm"
      ];
    }
  ];

  programs.ssh.knownHosts.${astrid}.publicKey =
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA6N8PHhUyswVH5T5cmg4GvuVAam6RiUSx0Z/aBEfJ3u/EIZ7VR27GSDGqoI542oeSdtaHbFsc8geQybgYugM6fvkSaWpn0HQL1VhCxt9LWQlo4yx1uY0XoWt9im2SXIMI3kBGTjuRObSd8lPQ2wAXlSyXfBKO17zb6qkIViJAlIF/u5/Rf37F5yimO6UJZH5yc0W+FsTmd7LpsbHfmOQmkI6LmWk7eX+R5sUqQl9GiNG+03V/fFtJyd9XDH7cOnrDCY4dcRXhsRNnb4ymN91BdW5RvVaYfC64Nl6lfPOE18KIHGQGpH4fiqevQaNmdFegzN68t0l20CSGkz+GE5eJhwrSOpUjPMWlUTBElkUPgB9/LI6r+rxycM6GFmVtF6wpbpslOvFPjJ7DtTABkBlh1Lblz+eUMKKbPfBKfDVYjVwErjJmjA3cfWvIdJo2xPxNOq0OAmlBxKjBKx2sV3v8lPseyuOmp/eEjnH+V926Kkjw/cxfRm1ull6uG23HmOFHkQjhY6ciJXtd1uZMrP4Qf/RLfVqxTnXmDYs2ba4m+/oazaaLIINcxZxyY5B/hO1hSGKLfpJe0ymtlWLTO6BSGjwpYvD2ijik+USKjyvVh7no0zC8f6mi3jXzEsesg0zLMrpvLUJZFnuy1A007cDoRQmbnc9iATkYsbDgSlwLaTH+5Lu7HhSBvBQE4TIs2aBv8hbAt49XobrO2mo7JISpAIxIBXKZr+SvFdIUsYdvWFYqCOep+Gn6rO8gp0XQEQSBFoUj+mAVuj7BrNwFoSrIpATQI11rPo0i7ecgbnRCtdB7BbZ3keJ3vd9+ajMW3yMrkEHv2CVin2UBk6343YP6zEbC5bRYu/pWmTOfLUDq0JfngBFAm0Q1nnK5FY9LvJjSPy9sc9VSwDuKr9D5tUkCtk2W0HZhHLovHIGq++nWza9pOjEdVkl4z4cYDViQuqQiQv2zu4UwOtyMNRZXgHF5cgvg9OrhY26iKvBYefeMhiCyHo6VNUn/EzD6VGAFoeSG4SqBQkBbgzMBmWPVKB11cl8MkqIPgrs7tCqtHQwW5CLxYJh9nGKJva6opooMvqCYEEfKRdPZU56+BB52i25cgGBB0a1xLXBqsCtIELbSOGyEPwBnRZ2Vt8DBQB98iLyKSTHPQLd7/4xddcG4Zewc59gS9C6HHBwddSfZFkNgu6gAeZyRLRqNVlGJ0zxGCvNhxiHOUs7bmxtjYAECx88FrF5BPvMpLV+ftb72J3+KKhyHH+FkrzZelJ5Hcv8cvsBhOEl447aLEw9lG5QU+5tRl1N9d97vchGFwNV3TFuRgpoTI1jmcwXOvKkL6jdttrAIX9c1wNBoAy3/aJwxiu/riRvY2TY80BWpDIjXiSEm/I/akQyu0DPcOIJJHjisRObQ0TiA+LpurvgI8TeRVPbXIN9NvbJK5xZoeUkZ2WBoJlrYqnBa1PGw3roJ1Dxldq3OZPXPK+XzgUOYEWKAtZLkEXHNqfuuRNWovgQpNUcmOSTbP8qijUDTASduuHmPhHlF3aIogkTLbvdQsgoJhvT0jiQH3mBOlIjfcD93GfNZXU0yn6XJDeUecGNmqKjssD7pYXRUJqqy8CTPph8InfgLv+XmNfAVS+bYtaHAakd7l6kBGJR3P+xQwqceTliilPGmAJknazIhRYWvfSCrbsBwnZ6FRMrpflQji+CHh/33XvGgMoGtIuE31d/o6vEQMQojpfXLZnQ65LYZlWjdioUQjoWKhwLkiwptOthYHjCrCZaIZfKkLndW0xPwCGtA9/ei";

  # A switched off or unreachable astrid would otherwise stall builds for a full TCP timeout.
  programs.ssh.extraConfig = ''
    Host ${astrid}
      ConnectTimeout 5
  '';
}
