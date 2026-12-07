{ config, lib, pkgs, ... }:
let
  cfg = config.pantry.home.utilities.pass;

  # Password prompt for gpg (and so for pass and browserpass).
  # pinentry-bemenu takes bemenu's styling options on its command line, but
  # gpg-agent can't pass arguments to a pinentry, so wrap it in a script that
  # adds them. Colours are the Catppuccin Mocha ones the wayprompt setup used.
  pinentry = pkgs.writeShellScriptBin "pinentry-bemenu-themed" ''
    exec ${lib.getExe pkgs.pinentry-bemenu} \
      --center \
      --monitor focused \
      --password indicator \
      --fn "FiraCode Nerd Font 13" \
      --line-height 32 \
      --tb "#1E1E2EF2" --tf "#89B4FA" \
      --fb "#1E1E2EF2" --ff "#CDD6F4" \
      --nb "#1E1E2EF2" --nf "#CDD6F4" \
      --ab "#1E1E2EF2" --af "#CDD6F4" \
      --hb "#313244"   --hf "#89B4FA" \
      --sb "#313244"   --sf "#CDD6F4" \
      --cb "#CDD6F4"   --cf "#1E1E2E" \
      "$@"
  '';
in
{
  options.pantry.home.utilities.pass = {
    enable = lib.mkEnableOption "enable password-store";
  };

  config = lib.mkIf cfg.enable {
    programs.gpg = {
      enable = true;
    };

    services.gpg-agent = {
      enable = true;
      pinentry = {
        package = pinentry;
        program = "pinentry-bemenu-themed";
      };
      defaultCacheTtl = 3600; #s
      maxCacheTtl = 86400; #s
    };

    programs.password-store = {
      enable = true;
      package = pkgs.pass-wayland.withExtensions (exts: with exts; [
        pass-otp
        pass-import
        pass-update
      ]);
      settings = {
        PASSWORD_STORE_DIR = "${config.home.homeDirectory}/.password-store";
        PASSWORD_STORE_CLIP_TIME = "30";
        PASSWORD_STORE_GENERATED_LENGTH = "32";
      };
    };

    home.packages = with pkgs; [
      cryptsetup
      gptfdisk
      e2fsprogs
    ];
  };
}
