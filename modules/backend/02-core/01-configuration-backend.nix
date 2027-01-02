{ self, ... }:
{
  flake.modules.nixos.system-configuration-backend =
    { config, lib, pkgs, ... }:
    let
      primary = config.ojuny.primaryUser;
      repoPath =
        if lib.hasPrefix "/" config.ojuny.repoPath then
          config.ojuny.repoPath
        else
          "/home/${primary}/${config.ojuny.repoPath}";
    in
    {
      config = {
        programs.zsh.enable = true;

        boot.kernelPackages =
          if config.ojuny.kernel == "latest" then
            lib.mkOverride 99 pkgs.linuxPackages_latest
          else if config.ojuny.kernel == "facter" then
            lib.mkDefault pkgs.linuxPackages
          else
            lib.mkOverride 99 pkgs.linuxPackages;

        services.automatic-timezoned.enable = config.ojuny.time.auto;
        services.geoclue2.enable = config.ojuny.time.auto;

        system.nixos.distroName = "Obunny";
        system.nixos.distroId = "obunny";

        environment.variables.OJUNY_FLAKE = "path:${repoPath}";
        environment.etc."ojuny/flake-source".text = "${self.outPath}\n";
        environment.etc."ojuny/flake-upstream" = lib.mkIf (config.ojuny.flakeUpstream != "") {
          text = config.ojuny.flakeUpstream + "\n";
          mode = "0644";
        };
      };
    };
}
