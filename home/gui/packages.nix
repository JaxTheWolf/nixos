{
  pkgs,
  lib,
  osConfig,
  ...
}: let
  isx86 = pkgs.stdenv.hostPlatform.isx86_64;
  role = osConfig.myConfig.role or "";

  prusaSlicerX11 = pkgs.symlinkJoin {
    name = "prusa-slicer-x11";
    paths = [pkgs.prusa-slicer];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/prusa-slicer \
        --set GDK_BACKEND x11
    '';
  };
in {
  home.packages = with pkgs;
    [
      bubblemail
      czkawka-full
      element-desktop
      freerdp
      libreoffice-stable
      prusaSlicerX11
      rquickshare
      seafile-client
      solaar
      sone
      telegram-desktop
      vlc
    ]
    ++ lib.optionals (builtins.elem role ["desktop" "laptop"] && isx86) [
      binwalk
      gimp
      mission-center
      prismlauncher
      protonup-qt
      scrcpy
      vkbasalt
      wineWow64Packages.waylandFull
      pkgs.winbox
    ];
}
