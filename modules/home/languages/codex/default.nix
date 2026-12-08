{ config, configDir, lib, pkgs, ... }:
let
  cfg = config.pantry.home.languages.codex;
  repo = "${configDir}/modules/home/languages/codex/config";
  link = name: config.lib.file.mkOutOfStoreSymlink "${repo}/${name}";
in
{
  options.pantry.home.languages.codex = {
    enable = lib.mkEnableOption "enable codex";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ 
      pkgs.codex

      pkgs.bubblewrap
      pkgs.ripgrep
      pkgs.fd
      pkgs.jq
    ];
  };
}
