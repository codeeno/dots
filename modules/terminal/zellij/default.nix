{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Each file returns the plugin's wasm file (src), its settings and optionally the
  # packages these need
  plugins = lib.mapAttrs (_: file: import file { inherit config lib pkgs; }) {
    autolock = ./plugins/autolock.nix;
    navigator = ./plugins/navigator.nix;
    zjstatus = ./plugins/zjstatus.nix;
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

  # The agent is not listed, Alt o opens it when needed, see scripts/agent.nix
  projectTabs = [
    "tab" # shell
    "tab { pane name=\" nvim\" command=\"nvim\"; }"
  ];
  layout =
    tabs:
    pkgs.replaceVars ./layouts/default.kdl {
      tabs = lib.concatMapStrings (tab: "  ${tab}\n") tabs;
    };

  zj-cleanup = pkgs.writeShellApplication {
    name = "zj-cleanup";
    runtimeInputs = [ config.programs.zellij.package ];
    text = builtins.readFile ./scripts/zj-cleanup.sh;
  };

  # A custom default layout drops the stock swap layouts (Alt [ and Alt ]), so
  # take them from zellij and replace its tab bar with zjstatus
  swapLayouts = pkgs.runCommand "zellij-default.swap.kdl" { } ''
    export HOME=$TMPDIR
    ${lib.getExe config.programs.zellij.package} setup --dump-swap-layout default > stock.kdl
    sed '/pane size=1 borderless=true {/{N;/"tab-bar"/{s/size=1/size=2/;s/"tab-bar"/"zjstatus"/}}' stock.kdl > $out
    grep -q '"zjstatus"' $out
    if grep '"tab-bar"' $out; then exit 1; fi
  '';
in
{
  imports = [
    ./scripts/agent.nix
    ./scripts/pane-titles.nix
    ./scripts/sessions.nix
    ./scripts/side-terminal.nix
    ./theme.nix
  ];

  options.custom.zellij.modifier = lib.mkOption {
    type = lib.types.str;
    default = "Alt";
    description = "Modifier of the keybinds in config.kdl and the stock ones on Alt";
  };

  config = {
    programs.zellij = {
      enable = lib.mkDefault true;
    };

    home.packages = [
      zj-cleanup
    ]
    ++ lib.concatMap (plugin: plugin.packages or [ ]) (lib.attrValues plugins);

    home.shellAliases.zj = "zellij";

    xdg.configFile = {
      "zellij/config.kdl".source = pkgs.replaceVars ./config.kdl {
        inherit (config.custom.zellij) modifier;
        plugins = lib.concatStrings (lib.mapAttrsToList toKdl plugins);
      };
      "zellij/layouts/default.kdl".source = layout [ ];
      "zellij/layouts/default.swap.kdl".source = swapLayouts;
      # For new project sessions, see scripts/sessions.nix
      "zellij/layouts/project.kdl".source = layout projectTabs;
      "zellij/layouts/project.swap.kdl".source = swapLayouts;
    }
    # Linked to fixed paths, as zellij asks for plugin permissions again when the path changes
    // lib.mapAttrs' (
      name: plugin: lib.nameValuePair (pluginPath name) { source = plugin.src; }
    ) plugins;
  };
}
