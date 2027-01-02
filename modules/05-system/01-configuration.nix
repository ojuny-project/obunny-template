/*
  @menu
  displayname = "System";
  icon = "computer-symbolic";
  order = 10;
  description = "Hostname, locale, time and keyboard";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-configuration =
    { ... }:
    {
      imports = [
        self.modules.nixos.patches
        self.modules.nixos.system-configuration-backend
      ];

      config = {
        # @option widget = "dropdown"; label = "Kernel"; group = "Kernel"; choices = [ "lts" "latest" "facter" ]; description = "LTS is the nixpkgs default LTS kernel. Facter uses the kernel supplied by the detected nixos-hardware profile and falls back to LTS when the profile supplies none.";
        ojuny.kernel = "lts";

        # @option widget = "switch"; label = "Enable patches"; group = "Patches"; description = "Automatically import patch modules placed in modules/patches.";
        ojuny.patches = false;

        # @option widget = "text"; label = "Repository path"; group = "Paths"; description = "Absolute path, or a path relative to the primary user's home.";
        ojuny.repoPath = "repos/nix-flake";

        ojuny.flakeUpstream = "https://github.com/ojuny-project/obunny-template";

        # @option widget = "text"; label = "Hostname"; group = "Identity";
        networking.hostName = "ojuny";

        # @option widget = "switch"; label = "Automatic time zone"; group = "Time and locale";
        ojuny.time.auto = false;

        # @option widget = "dropdown"; label = "Time zone"; group = "Time and locale"; choices = [ "Europe/Amsterdam" "Europe/London" "Europe/Berlin" "UTC" "America/New_York" "America/Los_Angeles" "Asia/Tokyo" "Asia/Shanghai" "Australia/Sydney" ]; visibleWhen.path = "ojuny.time.auto"; visibleWhen.equals = false;
        time.timeZone = "Europe/Amsterdam";

        # @option widget = "dropdown"; label = "Default locale"; group = "Time and locale"; choices = [ "en_US.UTF-8" "en_GB.UTF-8" "de_DE.UTF-8" "nl_NL.UTF-8" "fr_FR.UTF-8" "es_ES.UTF-8" ];
        i18n.defaultLocale = "en_US.UTF-8";

        # @option widget = "dropdown"; label = "Console keymap"; group = "Keyboard"; choices = [ "us" "uk" "de" "fr" "latam" "es" "nl" "dvorak" ];
        console.keyMap = "us";

        system.stateVersion = "26.11";
      };
    };
}
