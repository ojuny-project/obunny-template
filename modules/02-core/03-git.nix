/*
  @menu
  displayname = "Git";
  icon = "folder-git-symbolic";
  order = 30;
  description = "Git defaults";
  category = "02-Core";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-git =
    { ... }:
    {
      imports = [ inputs.vgit.nixosModules.default ];

      config = {
        programs.git.enable = true;

        # @option widget = "switch"; label = "vgit"; group = "Git manager";
        services.vgit.enable = true;

        # @option widget = "text"; label = "Default branch"; group = "Git";
        programs.git.config.init.defaultBranch = "main";

        # @option widget = "text"; label = "Commit name"; group = "Git"; description = "Empty leaves git asking for an identity.";
        programs.git.config.user.name = "";

        # @option widget = "text"; label = "Commit email"; group = "Git"; description = "Empty leaves git asking for an identity.";
        programs.git.config.user.email = "";
      };
    };
}
