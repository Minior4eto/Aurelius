{
  networking.hostName = "aurelius-vm";
  services.qemuGuest.enable = true;
  boot.initrd.availableKernelModules = [ "virtio_pci" "virtio_blk" "virtio_scsi" "ahci" "sd_mod" "sr_mod" "usbhid" "xhci_pci" ];
  # Keep the local display and allow password login on the QEMU serial console.
  boot.kernelParams = [ "console=tty0" "console=ttyS0,115200" ];
  boot.loader.systemd-boot.enable = true;
  boot.loader.timeout = 5;
  boot.loader.efi.canTouchEfiVariables = false;

  # Labels to create on a new guest disk only. No physical device mapping.
  fileSystems."/" = { device = "/dev/disk/by-label/AUR_ROOT"; fsType = "ext4"; };
  fileSystems."/boot" = { device = "/dev/disk/by-label/AUR_EFI"; fsType = "vfat"; options = [ "umask=0077" ]; };

  # Set a password interactively in the installer before first boot.
  users.users.operator = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };
  system.stateVersion = "26.05";
}
