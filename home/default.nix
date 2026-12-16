{
  home.stateVersion = "26.05";
  programs.foot.enable = true;

  # Home Manager owns the complete Lua file. No runtime edits to the symlink.
  xdg.configFile."hypr/hyprland.lua".text = ''
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
    hl.config({
      general = {
        gaps_in = 5, gaps_out = 12, border_size = 2,
        col = { active_border = "rgba(e7bf82ff)", inactive_border = "rgba(414450ff)" },
      },
      decoration = { rounding = 10 },
    })

    hl.bind("SUPER + Return", hl.dsp.exec_cmd("foot"))
    hl.bind("SUPER + Q", hl.dsp.window.close())
    hl.bind("SUPER + A", hl.dsp.window.float({ action = "toggle" }))
    hl.bind("SUPER + SHIFT + E", hl.dsp.exit())
    for _, direction in ipairs({ "left", "right", "up", "down" }) do
      hl.bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }))
    end
    for i = 1, 10 do
      local key = i % 10
      hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
      hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
    end
    hl.bind("SUPER + H", hl.dsp.window.move({ workspace = "special:scratch", follow = false }))
    hl.bind("ALT + H", hl.dsp.workspace.toggle_special("scratch"))
  '';
}
