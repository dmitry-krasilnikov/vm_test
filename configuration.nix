{
  modulesPath,
  lib,
  pkgs,
  ...
}:
  let
    test-db = "test-db";
  in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
  ];

  time.timeZone = "Europe/Stockholm";

  boot.loader.grub = {
    # no need to set devices, disko will add all devices that have a EF02 partition to the list already
    # devices = [ ];
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  services = {
    postgresql = {
      enable = true;
      ensureDatabases = [ test-db ];
      authentication = pkgs.lib.mkOverride 10 ''
        #type database  DBuser  auth-method
        local all       all     trust
      '';
    };
  };

  environment.systemPackages = map lib.lowPrio [
    pkgs.curl
    pkgs.gitMinimal
    pkgs.helix
  ];

  networking.hostName = "test";

  virtualisation.vmVariant = {
    users = {
      mutableUsers = false;
      users.root = {
        password = "root";
      };
    };

    virtualisation = {
      useEFIBoot = true;
      memorySize = 4096;
      cores = 4;
      graphics = false;
    };
  };

  system.stateVersion = "24.05";
}
