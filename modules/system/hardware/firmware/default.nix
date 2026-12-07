{ config, lib, ... }:
let
  cfg = config.pantry.system.hardware.firmware;
in
{
  options.pantry.system.hardware.firmware = {
    enable = lib.mkEnableOption "firmware updates through fwupd (LVFS)";
  };

  config = lib.mkIf cfg.enable {
    # Check with `fwupdmgr get-updates`, install with `fwupdmgr update`
    services.fwupd.enable = true;
  };
}
