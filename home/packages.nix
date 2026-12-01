{
  pkgs,
  osConfig,
  ...
}: let
  isDesktop = osConfig.myConfig.desktop.enable or false;
  isLaptop = osConfig.myConfig.laptop.emable or false;
in {
  home.packages = with pkgs;
    [
      alejandra
      attic-client
      gitu
      just
      nil
      nix-output-monitor
      testdisk
      trash-cli
      treefmt
    ]
    ++ lib.optionals (isDesktop || isLaptop) [
      pkgs.winbox
    ];
}
