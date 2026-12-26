# Session picker, a script rather than a zellij plugin
{ config, pkgs, ... }:
let
  # claude-zellij is left out on purpose: it saves its own store path in the
  # session, which stops working once that path is garbage collected.
  zellij-jolt = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "zellij-jolt";
    version = "2.0.0";
    src = pkgs.fetchFromGitHub {
      owner = "AjayVasan";
      repo = "Zellij-Jolt";
      tag = "v${finalAttrs.version}";
      hash = "sha256-9ph3TvDumpV3XLA1GzHN/M25ei7zk0to1wDXjfVzUZ4=";
    };
    buildInputs = [ pkgs.bash ]; # for the shebang, macOS ships a too old bash
    installPhase = ''
      runHook preInstall
      install -Dm755 zellij-jolt.sh $out/bin/zellij-jolt
      runHook postInstall
    '';
    meta.mainProgram = "zellij-jolt";
  });
in
{
  home.packages = [ zellij-jolt ];

  # The default keys for these are taken by config.kdl
  xdg.configFile."zellij-jolt/config".text = ''
    PROJECT_ROOTS=~/Projects
    DEFAULT_LAYOUT=${config.xdg.configHome}/zellij/layouts/project.kdl
    KEY_LAYOUT=alt-y
    KEY_PIN=alt-m
    KEY_PROJECT=ctrl-f
    KEY_PURGE=alt-x
  '';
}
