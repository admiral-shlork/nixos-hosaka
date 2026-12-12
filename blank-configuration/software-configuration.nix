{ config, lib, pkgs, pkgsUnstable, ... }:

let
  # Cherry Studio downloads its sherpa-onnx TTS/STT bindings at runtime and starts
  # them in a utility process that only inherits LD_LIBRARY_PATH. Without this the
  # binding cannot find libstdc++ and every local voice request fails.
  cherryStudio = pkgs.symlinkJoin {
    name = "cherry-studio-wrapped";
    paths = [ pkgs.cherry-studio ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/cherry-studio \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ]}
    '';
  };
in
{
  services = {
    xserver = {
      enable = true;
      xkb = {
        layout = "pl";
        variant = "";
      };
    };
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
    udev.packages = with pkgs; [ gnome-settings-daemon ];
    fprintd.enable = true;
    power-profiles-daemon.enable = true;
    prometheus.exporters.node = {
      enable = true;
      port = 9000;
      enabledCollectors = [
        "cpu"
        "cpufreq"
        "diskstats"
        "ethtool"
        "filesystem"
        "hwmon"
        "loadavg"
        "meminfo"
        "nvme"
        "os"
        "softirqs"
        "systemd"
        "vmstat"
        "wifi"
      ];
      extraFlags = [ "--collector.ntp.protocol-version=4" "--no-collector.mdadm" ];
    };
  };

  gtk.iconCache.enable = false;

  programs = {
    firefox.enable = true;
    chromium.enable = true;
    direnv.enable = true;
    appimage = {
      enable = true;
      binfmt = true;
    };
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
    };
  };

  environment = {
    systemPackages = with pkgs; [
      adwaita-icon-theme
      aisleriot
      alsa-utils
      android-tools
      antigravity-ide-fhs
      appimage-run
      # audacity
      pkgsUnstable.bitwarden-desktop
      brave
      pkgsUnstable.brave-origin
      brlaser
      pkgsUnstable.calibre
      cheese
      cherryStudio
      chromium
      pkgsUnstable.dbeaver-bin
      dconf-editor
      # deadbeef-with-plugins
      direnv
      discord
      docker
      dropbox
      easytag
      ffmpeg
      firefox-devedition
      # floorp-bin
      pkgsUnstable.fooyin
      pkgsUnstable.gajim
      gcc
      pkgsUnstable.ghostty
      gimp
      git
      gh
      gnome-mahjongg
      gnomeExtensions.appindicator
      gnomeExtensions.burn-my-windows
      gnomeExtensions.caffeine
      gnomeExtensions.dash-to-panel
      gnomeExtensions.date-menu-formatter
      gnomeExtensions.night-theme-switcher
      # gnomeExtensions.simpleweather
      hamster
      pkgsUnstable.handy
      hicolor-icon-theme
      home-manager
      ibm-plex
      jdk
      # jetbrains.pycharm-community
      keepassxc
      kubectl
      pkgsUnstable.libreoffice
      librewolf
      pkgsUnstable.lmstudio
      losslesscut-bin
      pkgsUnstable.lutris
      mangohud
      # megasync
      mono
      pkgsUnstable.moonlight-qt
      nh
      pkgsUnstable.nicotine-plus
      nodejs
      pkgsUnstable.obsidian
      pkgsUnstable.omp
      pkgsUnstable.opencode
      pandoc
      # parsec-bin
      piper-tts
      pkgsUnstable.plezy
      pkgsUnstable.postman
      proton-vpn
      python3
      # pkgsUnstable.remmina
      signal-desktop
      simplex-chat-desktop
      soundconverter
      steam
      telegram-desktop
      terminator
      textpieces
      thunderbird
      veracrypt
      vim
      virtiofsd
      vivaldi
      vlc
      pkgsUnstable.vscodium-fhs
      wget
      waydroid
      waydroid-helper
      winbox4
      wine
      winetricks
      wl-clipboard
      ydotool
      xdg-utils
      # yacreader
    ];
    gnome.excludePackages = (with pkgs; [
      atomix
      cheese
      decibels
      epiphany
      evince
      geary
      gedit
      gnome-calendar
      # gnome-connections
      gnome-console
      gnome-contacts
      gnome-maps
      gnome-music
      gnome-software
      gnome-terminal
      gnome-tour
      # gnome-weather
      hitori
      iagno
      simple-scan
      showtime
      snapshot
      tali
      totem
      virt-manager
      yelp
    ]);
  };

  fonts.packages = [
    pkgs.nerd-fonts.fira-code
    pkgs.nerd-fonts.droid-sans-mono
  ];

  systemd.services.prometheus-node-exporter.serviceConfig = {
    RestrictNamespaces = lib.mkForce false;
    ProtectHome = lib.mkForce false;
  };
}
