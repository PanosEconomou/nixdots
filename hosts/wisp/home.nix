{ ... }:
{
  imports = [ ../../modules/home ];

  home.username = "pano";
  home.homeDirectory = "/home/pano";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;

  pantry.home = {
    utilities = {
      git.enable                = true;
      kitty.enable              = true;
      shell.enable              = true;
      hyprutils.enable          = true;
      pass.enable               = true;
      nnn.enable                = true;
      quickshell.enable         = true;
      btop.enable               = true;
      wofi.enable               = true;
      matugen.enable            = true;
      cursors.google_dot.enable = false;
      cursors.bibata.enable     = true;
      tldrxiv.enable            = true;
      espanso.enable            = false;
      qmk.enable                = false;
      unzip.enable              = true;
      stk.enable                = true;
    };

    editors = {
      neovim.enable             = true;
      typora.enable             = true;
    };

    cad = {
      freecad.enable            = true;
      kicad.enable              = true;
    };

    browsers = {
      qutebrowser.enable        = false;
      luakit.enable             = false;
      firefox.enable            = true;
      firefox.default           = true;
    };

    communication = {
      slack.enable              = true;
      signal.enable             = true;
      discord.enable            = true;
      proton.enable             = false;
    };

    media = {
      pdf.zathura.enable        = true;
      img.swayimg.enable        = true;
    };

    math = {
      latex.enable              = true;
      _4ti2.enable              = true;
      gap.enable                = true;
      geogebra.enable           = true;
      mathematica = {
        enable    = true;
        version   = "15.0.1";
        hash    = "sha256-zeKLbURDBNYC+SNyrpTWScptBa2OrTkRGsYMB0nCcZU=";
      };
    };

    languages = {
      c.enable                  = true;
      lua.enable                = true;
      python.enable             = true;
      nix.enable                = true;
      web.enable                = true;
      julia.enable              = true;
      js.enable                 = true;
      codex.enable              = true;
    };
  };
}
