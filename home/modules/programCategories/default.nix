{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  selectedCategories = config.localModules.programCategories;

  categoryPackages = {
    cli = with pkgs; [
      bat
      cava
      cloc
      fastfetch
      file
      jq
      lsof
      matugen
      tldr
      tree
      yazi

      #archiving
      bzip2
      gnutar
      gzip
      unzip
      xz
      zip

      #monitoring
      btop-rocm
      conntrack-tools
      sysstat
      iotop
      powertop
      smartmontools

      #encryption
      age
      sops

      #nix
      comma
      nix-index
      nix-search-cli
      nix-output-monitor
    ];

    programming = with pkgs; [
      # guess it
      android-tools
      android-studio

      dbeaver-bin

      nodejs
      python3
      uv

      #devops
      ansible
      terraform
      vault-bin

      #kubernetes
      k9s
      kubectl
      kubernetes-helm

      #ai
      opencode
      pi-coding-agent
      codex
    ];

    networking = with pkgs; [
      dig
      inetutils
      nftables
      nmap
      openssl
      tcpdump
      traceroute
      wget
      wireguard-tools

      mtr
      bandwhich
      iperf3
      termshark
    ];

    desktop-essentials = with pkgs; [
      file-roller
      gthumb
      imv
      inputs.helium.packages.${stdenv.hostPlatform.system}.default
      kdePackages.filelight
      localsend
      mission-center
      qalculate-qt
      rhythmbox
      sioyek
      thunar
      vlc
      wireshark
    ];

    desktop = with pkgs; [
      anki
      audacity
      discord
      google-chrome
      libreoffice-qt6
      onlyoffice-desktopeditors
      moonlight-qt
      obsidian
      qbittorrent
      super-productivity
      telegram-desktop
      thunderbird
      vesktop
      vscode

      inputs.pw-looper.packages.${stdenv.hostPlatform.system}.default
    ];

    creation = with pkgs; [
      blender
      gimp
      godot
      inkscape
      kdePackages.kdenlive
      krita
      obs-studio
      # affinity-v3
    ];

    games = with pkgs; [
      wineWow64Packages.waylandFull
      winetricks
      lutris
      hydralauncher
      inputs.polyMc.packages.${stdenv.hostPlatform.system}.default
    ];

    virtualization = with pkgs; [
      qemu
      virt-manager
      virt-viewer
      virtio-win
      spice
      spice-gtk
      spice-protocol
      win-spice
    ];

    mandatory = with pkgs; [
      # fonts
      iosevka-bin
      ipafont
      jetbrains-mono
      kochi-substitute
      material-icons

      nordic
      nordzy-icon-theme
      nwg-look
    ];
  };
in
{
  options.localModules.programCategories = lib.mkOption {
    type = lib.types.listOf (lib.types.enum (builtins.attrNames categoryPackages));
    default = [ ];
    description = "List of enabled program categories";
  };

  config = lib.mkIf (selectedCategories != [ ]) {
    home.packages = lib.mkMerge (
      map (name: categoryPackages.${name}) (selectedCategories ++ [ "mandatory" ])
    );
  };
}
