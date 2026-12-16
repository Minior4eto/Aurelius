# Evaluate the local configuration without downloading or emulating nixpkgs.
# Capture the arguments to nixosSystem before the NixOS module system runs.
let
  flake = import ../flake.nix;
  lock = builtins.fromJSON (builtins.readFile ../flake.lock);
  outputs = flake.outputs {
    nixpkgs.lib.nixosSystem = args: args;
    home-manager.nixosModules.home-manager = "home-manager-module";
  };
  machine = outputs.nixosConfigurations.qemu;
  guest = import ../hosts/qemu;
  base = import ../modules/base.nix {
    pkgs = {
      python3 = "python3";
      writeShellScriptBin = name: text: { inherit name text; };
    };
  };
  hm = (builtins.elemAt machine.modules 3).home-manager;
  lua = hm.users.operator.xdg.configFile."hypr/hyprland.lua".text;
  release = guest.system.stateVersion;
in
assert builtins.attrNames outputs.nixosConfigurations == [ "qemu" ];
assert machine.system == "x86_64-linux";
assert builtins.elemAt machine.modules 0 == ../hosts/qemu;
assert builtins.elemAt machine.modules 1 == ../modules/base.nix;
assert builtins.elemAt machine.modules 2 == "home-manager-module";
assert hm.useGlobalPkgs && hm.useUserPackages;
assert hm.users.operator.home.stateVersion == release;
assert base.programs.hyprland.enable;
assert base.services.pipewire.enable && base.services.pipewire.pulse.enable;
assert base.services.upower.enable;
assert base.security.pam.services ? swaylock;
assert (builtins.head base.environment.systemPackages).name == "aurelius-settings";
assert hm.users.operator.programs.swaylock.enable;
assert hm.users.operator.programs.foot.enable;
assert hm.users.operator.programs.quickshell.activeConfig == "aurelius";
assert hm.users.operator.programs.quickshell.configs.aurelius == ../desktop/quickshell;
assert hm.users.operator.programs.quickshell.systemd.target == "aurelius-session.target";
assert hm.users.operator.systemd.user.services.quickshell.Unit.PartOf == [ "aurelius-session.target" ];
assert builtins.replaceStrings [ ''hl.bind("SUPER + Return", hl.dsp.exec_cmd("foot"))'' ] [ "" ] lua != lua;
assert guest.users.users.operator.isNormalUser;
assert flake.inputs.home-manager.inputs.nixpkgs.follows == "nixpkgs";
assert lock.nodes.home-manager.inputs.nixpkgs == [ "nixpkgs" ];
assert lock.nodes.nixpkgs.original.ref == "nixos-26.05";
assert lock.nodes.home-manager.original.ref == "release-26.05";
assert guest.boot.kernelParams == [ "console=tty0" "console=ttyS0,115200" ];
assert guest.boot.loader.systemd-boot.enable;
assert !guest.boot.loader.efi.canTouchEfiVariables;
assert guest.services.qemuGuest.enable;
assert builtins.elem "virtio_blk" guest.boot.initrd.availableKernelModules;
assert builtins.attrNames guest.fileSystems == [ "/" "/boot" ];
assert guest.fileSystems."/" == { device = "/dev/disk/by-label/AUR_ROOT"; fsType = "ext4"; };
assert guest.fileSystems."/boot" == { device = "/dev/disk/by-label/AUR_EFI"; fsType = "vfat"; options = [ "umask=0077" ]; };
assert base.networking.firewall.enable && !base.services.openssh.enable;
assert base.networking.useDHCP;
builtins.deepSeq machine "Aurelius local configuration passed"
