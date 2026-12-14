{
  config,
  pkgs,
  lib,
  modulesPath,
  ...
}:
let
  basic_mounting_params = [
    "defaults"
    "nofail"
  ];
  fs_mask = [
    "dmask=027"
    "fmask=027"
  ];
  user_mask = [
    "uid=1000"
    "gid=1000"
  ];

  ntfs_mounting_params = basic_mounting_params ++ fs_mask ++ user_mask;
in
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  environment.systemPackages = with pkgs; [ mergerfs ];

  boot = {
    loader = {
      grub = {
        enable = true;
        efiSupport = true;
        devices = [ "nodev" ]; # efi only
        milk-theme.enable = true;
      };
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot/efi";
      };
    };
    supportedFilesystems = {
      exfat = true;
    };

    initrd = {
      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      kernelModules = [ ];
    };
    kernelPackages = pkgs.linuxPackages_zen;
    kernelModules = [
      "kvm-amd"
      # "vfio_pci"
      # "vfio"
      # "vfio_iommu_typ1"
      # "vfio_virqfd"
    ];
    extraModulePackages = [ ];
    extraModprobeConfig = ''
      options snd_hda_intel power_save=0 power_save_controller=N
    '';

    resumeDevice = "/dev/nvme0n1p4";
    kernelParams = [
      "resume=/dev/sda7"
      "resume_offset=24481792"
      # "amd_iommu=on"
      # "iommu=pt"
      # "vfio-pci.ids=1002:73ff,1002:ab28"
    ];
    # blacklistedKernelModules = [ "amdgpu" ];
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 16384;
    }
  ];

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/73fc163e-2810-4ffc-a977-4e9af4b0000e";
      fsType = "ext4";
    };

    "/boot/efi" = {
      device = "/dev/disk/by-uuid/CE00-4ED0";
      fsType = "vfat";
    };

    "/mnt/windows" = {
      device = "/dev/disk/by-uuid/78A0B51EA0B4E3B2";
      fsType = "ntfs";
      options = ntfs_mounting_params;
    };

    "/mnt/ssd" = {
      device = "/dev/disk/by-uuid/AE3E3B8A3E3B4B1B";
      fsType = "ntfs";
      options = ntfs_mounting_params;
    };

    "/mnt/hdd" = {
      device = "/dev/disk/by-uuid/C252CF0B52CF0361";
      fsType = "ntfs";
      options = ntfs_mounting_params;
    };
  };

  # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
  # (the default) this is the recommended approach. When using systemd-networkd it's
  # still possible to use this option, but it's recommended to use it in conjunction
  # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
  networking.useDHCP = lib.mkDefault true;
  # networking.interfaces.enp4s0.useDHCP = lib.mkDefault true;

  services.hardware.openrgb = {
    enable = true;
    package = pkgs.openrgb-with-all-plugins;
  };

  # Профиль "off" (все 17 LED в Static/000000), снятый из GUI OpenRGB,
  # кладём в StateDirectory сервера... и применяем отдельным юнитом.
  systemd.services.openrgb.preStart = ''
    install -Dm444 ${./openrgb/off.json} /var/lib/OpenRGB/profiles/off.json
  '';

  # Через SDK-сервер (--client) профиль не применяется (0 ioctl в hidraw),
  # поэтому гасим напрямую --noautoconnect и с конфигом из /var/lib/OpenRGB.
  systemd.services.rgb-off = {
    description = "Apply OpenRGB 'off' profile to motherboard RGB";
    after = [ "openrgb.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${lib.getExe pkgs.openrgb-with-all-plugins} --noautoconnect --config /var/lib/OpenRGB -p off";
    };
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware = {
    cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    enableAllFirmware = true;

    amdgpu = {
      initrd.enable = true;
      opencl.enable = true;
    };
  };
}
