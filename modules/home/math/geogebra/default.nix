# module template
{ config, configDir, lib, pkgs, ... }:
let
  cfg = config.pantry.home.math.geogebra;
  repo = "${configDir}/modules/home/math/geogebra/config";
  link = name: config.lib.file.mkOutOfStoreSymlink "${repo}/${name}";
in
{
  options.pantry.home.math.geogebra = {
    enable = lib.mkEnableOption "enable GeoGebra";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.geogebra ];
  };
}
