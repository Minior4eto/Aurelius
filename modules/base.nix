{
  programs.hyprland.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  networking.useDHCP = true;
  networking.firewall.enable = true;
  services.openssh.enable = false;
}
