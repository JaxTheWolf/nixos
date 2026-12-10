{lib, ...}: {
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        ServerAliveInterval = 300;
        ServerAliveCountMax = 2;
      };

      "lenovo-server" = {
        User = "jax";
        HostName = "192.168.0.10";
      };

      "dalaptop" = {
        User = "jax";
        HostName = "192.168.0.141";
      };

      "pipa" = {
        User = "jax";
        HostName = "192.168.0.58";
      };

      "epiquev2" = {
        User = "jax";
        HostName = "192.168.0.109";
      };

      "gt.awruff.fun" = {
        Port = 2220;
      };

      "BW" = {
        User = "root";
        HostName = "194.163.134.27";
      };

      "TM" = {
        User = "jax";
        HostName = "10.2.0.2";
      };

      "vojta-vm" = {
        User = "jax";
        HostName = "10.30.30.4";
      };

      "asterisk" = {
        User = "debian";
        HostName = "asterisk.prestiz.local";
      };

      "hd" = {
        User = "debian";
        HostName = "hd.prestiz.local";
      };
    };
  };

  home.activation.fixSshConfigPermissions = lib.hm.dag.entryAfter ["writeBoundary"] ''
    run mkdir -p "$HOME/.ssh"
    run chmod 700 "$HOME/.ssh"
    if [ -L "$HOME/.ssh/config" ]; then
      src="$(readlink -f "$HOME/.ssh/config")"
      if [ -f "$src" ]; then
        run rm -f "$HOME/.ssh/config"
        run install -m 600 -D "$src" "$HOME/.ssh/config"
      fi
    fi
  '';
}
