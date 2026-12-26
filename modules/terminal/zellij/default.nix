{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Each file returns the plugin's wasm file (src) and its settings
  plugins = lib.mapAttrs (_: file: import file { inherit config lib pkgs; }) {
    autolock = ./plugins/autolock.nix;
    navigator = ./plugins/navigator.nix;
    smart-tabs = ./plugins/smart-tabs.nix;
  };
  pluginPath = name: "zellij/plugins/${name}.wasm";
  # Nested attribute sets become nested blocks
  settingsToKdl = lib.mapAttrsToList (
    key: value:
    if lib.isAttrs value then
      "${key} {\n${lib.concatLines (settingsToKdl value)}}"
    else
      "${key} ${builtins.toJSON value}"
  );
  toKdl = name: plugin: ''
    ${name} location="file:${config.xdg.configHome}/${pluginPath name}" {
    ${lib.concatLines (settingsToKdl plugin.settings)}}
  '';
in
{
  imports = [
    ./theme.nix
  ];

  programs.zellij = {
    enable = lib.mkDefault true;
  };

  home.shellAliases.zj = "zellij";

  xdg.configFile = {
    "zellij/config.kdl".source = pkgs.replaceVars ./config.kdl {
      plugins = lib.concatStrings (lib.mapAttrsToList toKdl plugins);
    };
    "zellij/layouts" = {
      source = ./layouts;
      recursive = true;
    };
  }
  # Linked to fixed paths, as zellij asks for plugin permissions again when the path changes
  // lib.mapAttrs' (
    name: plugin: lib.nameValuePair (pluginPath name) { source = plugin.src; }
  ) plugins;
}
