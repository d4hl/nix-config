{
  config,
  lib,
  flakePath,
  ...
}:
let
  theme = config.localModules.soundTheme.name;
in
{
  options.localModules.soundTheme.name = lib.mkOption {
    type = lib.types.nullOr (lib.types.enum [
      "win95"
      "keysounds"
    ]);
    default = null;
    description = "Bundled XDG sound theme to install and select as the system event sound theme.";
  };

  config = lib.mkIf (theme != null) {
    xdg.dataFile."sounds/${theme}".source =
      config.lib.file.mkOutOfStoreSymlink "${flakePath}/home/modules/sound-theme/themes/${theme}";

    dconf.settings."org/gnome/desktop/sound" = {
      theme-name = theme;
      event-sounds = true;
    };
  };
}
