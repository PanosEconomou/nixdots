{ config, configDir, inputs, lib, pkgs, ... }:
let
  cfg    = config.pantry.home.browsers.firefox;
  repo   = "${configDir}/modules/home/browsers/firefox/config";
  link   = name: config.lib.file.mkOutOfStoreSymlink "${repo}/${name}";
  addons = inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system};

  # Search engines. The alias is what you type before the query in the URL bar,
  # e.g. "np ripgrep".
  engine = name: alias: template: {
    inherit name;
    urls = [{ inherit template; }];
    definedAliases = [ alias ];
  };

  engines = {
    nix-packages = engine "Nix Packages" "np" "https://search.nixos.org/packages?query={searchTerms}";
    arch-wiki    = engine "Arch Wiki"    "aw" "https://wiki.archlinux.org/?search={searchTerms}";
    youtube      = engine "YouTube"      "you" "https://www.youtube.com/results?search_query={searchTerms}";
  };

in
{
  options.pantry.home.browsers.firefox = {
    enable  = lib.mkEnableOption "enable firefox";
    default = lib.mkEnableOption "set default browser";
  };

  config = lib.mkIf cfg.enable {
    programs.firefox = {
      enable = true;

      # Lets Tridactyl read tridactylrc, open nvim, and run shell commands
      nativeMessagingHosts = [ pkgs.tridactyl-native ];

      # Per-site permissions carried over from qutebrowser's autoconfig.yml.
      # Screen sharing has no policy, so Firefox asks each time.
      policies.Permissions = {
        Camera.Allow = [
          "https://app.zoom.us"
          "https://app.slack.com"
          "https://video.simplepractice.com"
          "https://diagnostics.simplepractice.com"
        ];

        Microphone.Allow = [
          "https://app.zoom.us"
          "https://app.slack.com"
          "https://chatgpt.com"
          "https://claude.ai"
          "https://video.simplepractice.com"
          "https://diagnostics.simplepractice.com"
        ];

        Location = {
          Allow = [ "https://apps.docusign.com" ];
          Block = [ "https://www.speedtest.net" ];
        };

        Notifications = {
          Allow = [
            "https://aistudio.google.com"
            "https://app.zoom.us"
          ];
          Block = [
            "https://calendar.google.com"
            "https://meet.google.com"
            "https://www.exchangetuts.com"
            "https://www.netflix.com"
            "https://www.youtube.com"
          ];
        };
      };

      profiles.pano = {
        id        = 0;
        isDefault = true;

        extensions.packages = with addons; [
          ublock-origin
          tridactyl
          browserpass
        ];

        settings = {
          # Without this, extensions installed by Home Manager start out disabled
          "extensions.autoDisableScopes"   = 0;

          # Start on the home page, no session restore
          "browser.startup.page"           = 1;
          "browser.startup.homepage"       = "https://home.panos.wiki";

          "browser.aboutConfig.showWarning" = false;

          # Load chrome/userChrome.css
          "toolkit.legacyUserProfileCustomizations.stylesheets" = true;

          # Hyprland manages the window: no window buttons in the title bar
          "browser.tabs.inTitlebar"          = 0;

          # Browser Toolbox (Ctrl+Alt+Shift+I) for inspecting Firefox's own UI
          "devtools.chrome.enabled"          = true;
          "devtools.debugger.remote-enabled" = true;
        };

        search = {
          force   = true;
          default = "ddg";
          privateDefault = "ddg";
          inherit engines;
        };
      };
    };

    # Fill logins from pass; decrypts through the existing gpg-agent
    programs.browserpass = {
      enable   = true;
      browsers = [ "firefox" ];
    };

    # Edit tridactylrc in the repo, reload in the browser with :source.
    # Quickmarks are seeded there and saved from the browser with M.
    xdg.configFile."tridactyl/tridactylrc".source = link "tridactylrc";

    # Edit userChrome.css in the repo, restart Firefox to apply
    home.file."${config.programs.firefox.configPath}/pano/chrome/userChrome.css".source =
      link "userChrome.css";

    xdg.mimeApps = lib.mkIf cfg.default {
      enable = true;
      defaultApplications = lib.genAttrs [
        "text/html"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "x-scheme-handler/about"
        "x-scheme-handler/unknown"
      ] ( _: [ "firefox.desktop" ]);
    };
  };
}
