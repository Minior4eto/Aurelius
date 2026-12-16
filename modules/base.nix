{ pkgs, ... }:
{
  programs.hyprland.enable = true;

  # Session basics for the future bar. Nothing here sets an appearance.
  services.pipewire = { enable = true; alsa.enable = true; pulse.enable = true; };
  security.rtkit.enable = true;
  services.upower.enable = true;
  # swaylock needs a PAM service to check the password.
  security.pam.services.swaylock = { };
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "aurelius-settings"
      ''exec ${pkgs.python3}/bin/python3 -I ${../tools/settings.py} "$@"'')
  ];
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  networking.useDHCP = true;
  networking.firewall.enable = true;
  services.openssh.enable = false;
}
