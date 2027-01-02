{ self, inputs, ... }:
{
  flake.modules.nixos.obunny-options =
    { config, lib, pkgs, ... }:
    let
      inherit (lib) mkOption types;

      webappModule = types.submodule {
        options = {
          enable = mkOption {
            type = types.bool;
            default = true;
          };
          name = mkOption {
            type = types.str;
          };
          url = mkOption {
            type = types.str;
          };
          icon = mkOption {
            type = types.nullOr types.path;
            default = null;
          };
        };
      };

      appLimitModule = types.submodule {
        options = {
          appId = mkOption { type = types.str; };
          minutes = mkOption { type = types.int; default = 30; };
        };
      };

      appEntryModule = types.submodule {
        options = {
          package = mkOption { type = types.package; };
          desktop = mkOption { type = types.str; };
          icon = mkOption { type = types.str; };
          category = mkOption {
            type = types.enum [
              "stop"
              "session"
              "learn"
              "view"
              "tools"
              "edit"
              "play"
              "other"
            ];
          };
          users = mkOption {
            type = types.listOf types.str;
            default = [ ];
            description = "Usernames allowed to see this application. Empty means unrestricted unless groups is set.";
          };
          groups = mkOption {
            type = types.listOf types.str;
            default = [ ];
            description = "Unix groups allowed to see this application. Empty means unrestricted unless users is set.";
          };
        };
      };
    in
    {
      options.ojuny = {
        primaryUser = mkOption {
          type = types.str;
          default = "parent";
          description = "Primary parent, admin and management account.";
        };

        childUser = mkOption {
          type = types.str;
          default = "child";
          description = "Child account without wheel access and with passwordless login.";
        };

        childAutoLogin = mkOption {
          type = types.bool;
          default = true;
          description = "Log the child account in automatically.";
        };

        management.repositoryUrl = mkOption {
          type = types.str;
          default = "";
          description = "Git URL of the fork for nix-connect registration and remote settings.";
        };

        repoPath = mkOption {
          type = types.str;
          default = "repos/nix-flake";
          description = "Installed flake path, absolute or relative to the primary user's home.";
        };

        flakeUpstream = mkOption {
          type = types.str;
          default = "";
          description = "Upstream repository URL declared by this template. Projected to /etc/ojuny/flake-upstream when non-empty; every template sets its own value in its generated configuration module.";
        };

        backup.enable = mkOption {
          type = types.bool;
          default = true;
        };

        patches = mkOption {
          type = types.bool;
          default = false;
          description = "Automatically import patch modules placed under modules/patches.";
        };

        kernel = mkOption {
          type = types.enum [ "lts" "latest" "facter" ];
          default = "lts";
        };

        time.auto = mkOption {
          type = types.bool;
          default = false;
        };

        power.lidPolicy = mkOption {
          type = types.enum [ "suspend" "ignore" "clamshell" ];
          default = "suspend";
        };

        hardware.profile = mkOption {
          type = types.str;
          default = "auto";
        };

        gpu = mkOption {
          type = types.enum [ "auto" "intel" "amd" "nvidia" "generic" "none" ];
          default = "auto";
        };

        systemHost = mkOption {
          type = types.str;
          default = "ojuny";
          description = "nixosConfigurations host attribute for generated commands and auto update.";
        };

        autoupdate = {
          enable = mkOption {
            type = types.bool;
            default = true;
          };
          remote = mkOption {
            type = types.str;
            default = "origin";
          };
          branch = mkOption {
            type = types.str;
            default = "";
          };
        };

        obunny = {
          screensaver = {
            enable = mkOption {
              type = types.bool;
              default = true;
            };
            idleMinutes = mkOption {
              type = types.int;
              default = 10;
            };
          };

          drawer = {
            allow = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "Application ids allowed in the Obunny drawer. Applications enabled by their own toggles add themselves automatically; applications installed on the Applications page stay out unless added here.";
            };
            apps = {
              browser = mkOption { type = types.bool; default = false; };
              media = mkOption { type = types.bool; default = true; };
              art = mkOption { type = types.bool; default = false; };
              reference = mkOption { type = types.bool; default = false; };
            };
          };

          appEntries = mkOption {
            type = types.attrsOf appEntryModule;
            default = { };
            description = "Keyed allowlist of applications installed and shown in the Obunny drawer.";
          };

          adminDesktop = {
            enable = mkOption {
              type = types.bool;
              default = false;
            };
            group = mkOption {
              type = types.str;
              default = "wheel";
            };
            nixSettingsGui = mkOption {
              type = types.bool;
              default = true;
            };
          };

          office.enable = mkOption {
            type = types.bool;
            default = true;
          };

          terminal = {
            enable = mkOption {
              type = types.bool;
              default = false;
            };
            distribution = mkOption {
              type = types.enum [ "debian" "ubuntu" "fedora" "arch" ];
              default = "debian";
            };
          };

          flatpak = {
            enable = mkOption {
              type = types.bool;
              default = false;
            };
            apps = mkOption {
              type = types.attrsOf (
                types.submodule {
                  options = {
                    enable = mkOption { type = types.bool; default = true; };
                    appId = mkOption {
                      type = types.str;
                      default = "";
                      description = "Fully qualified Flatpak application id, for example org.kde.krita.";
                    };
                    name = mkOption { type = types.str; };
                    icon = mkOption { type = types.str; default = "application-x-executable"; };
                    category = mkOption {
                      type = types.enum [
                        "stop"
                        "session"
                        "learn"
                        "view"
                        "tools"
                        "edit"
                        "play"
                        "other"
                      ];
                      default = "other";
                    };
                  };
                }
              );
              default = { };
              description = "Declarative Flatpak applications keyed by full application id.";
            };
          };

          educational.bundles = {
            age6to8.enable = mkOption {
              type = types.bool;
              default = true;
            };
            age9to11.enable = mkOption {
              type = types.bool;
              default = false;
            };
            age12to14.enable = mkOption {
              type = types.bool;
              default = false;
            };
          };

          webappsEnable = mkOption {
            type = types.bool;
            default = true;
            description = "Enable generated Chromium web apps governed by the shared browser policy.";
          };

          webapps = mkOption {
            type = types.attrsOf webappModule;
            default = {
              youtube = {
                enable = false;
                name = "YouTube";
                url = "https://www.youtube.com";
                icon = null;
              };
            };
            description = "Web applications managed by the shared browser policy.";
          };

          browser = {
            enable = mkOption {
              type = types.bool;
              default = true;
            };
            default = mkOption {
              type = types.enum [ "firefox" "chromium" ];
              default = "chromium";
            };
            allow = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "URL, IP and wildcard patterns allowed by the shared browser policy. A non-empty explicit list activates default-deny mode.";
            };
            deny = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "URL, IP and wildcard patterns blocked by the shared browser policy.";
            };
            dnsFilter = mkOption {
              type = types.bool;
              default = true;
              description = "Enable local Blocky DNS ad and family filtering with local resolver wiring.";
            };
          };

          timelock = {
            enable = mkOption {
              type = types.bool;
              default = true;
            };
            dailyMinutes = mkOption {
              type = types.int;
              default = 120;
            };
            perApp = mkOption {
              type = types.listOf appLimitModule;
              default = [ ];
            };
            strictness = mkOption {
              type = types.enum [ "gentle" "balanced" "strict" ];
              default = "balanced";
            };
            warnBeforeMinutes = mkOption {
              type = types.int;
              default = 10;
            };
            graceMinutes = mkOption {
              type = types.int;
              default = 5;
            };
          };
        };
      };

      config = {
        environment.variables.OJUNY_REPO_PATH =
          if lib.hasPrefix "/" config.ojuny.repoPath then
            config.ojuny.repoPath
          else
            "/home/${config.ojuny.primaryUser}/${config.ojuny.repoPath}";

        environment.etc."ojuny/flake-path".text =
          if lib.hasPrefix "/" config.ojuny.repoPath then
            config.ojuny.repoPath + "\n"
          else
            "/home/${config.ojuny.primaryUser}/${config.ojuny.repoPath}\n";
      };
    };
}
