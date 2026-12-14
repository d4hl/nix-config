{
  config,
  lib,
  flakePath,
  ...
}:
let
  terminal = "com.mitchellh.ghostty.desktop";
in
{
  options.localModules.xdg.enable = lib.mkEnableOption "";

  config = lib.mkIf config.localModules.xdg.enable {
    xdg = {
      enable = true;

      userDirs = {
        enable = true;
        createDirectories = true;
      };

      terminal-exec = {
        enable = true;
        settings.default = [ terminal ];
      };
    };

    xdg.configFile."mimeapps.list".source =
      config.lib.file.mkOutOfStoreSymlink "${flakePath}/home/modules/xdg/mimeapps.list";

    home.sessionVariables = {
      TERMINAL = "ghostty";
      BROWSER = "helium";
      XCURSOR_THEME = "Bibata-Modern-Classic";
    };
    systemd.user.sessionVariables = {
      TERMINAL = "ghostty";
      BROWSER = "helium";
      XCURSOR_THEME = "Bibata-Modern-Classic";
    };
  };
}
