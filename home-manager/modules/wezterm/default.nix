{ lib, ... }:
{
  programs.wezterm = {
    enable = true;
    # Rendered to wezterm.lua with lib.generators.toLua. Hosts override single
    # keys the normal Nix way, e.g. `settings.window_decorations = lib.mkForce …`.
    settings = {
      scrollback_lines = 100000;

      font = lib.generators.mkLuaInline ''
        wezterm.font_with_fallback {
          'FiraMono Nerd Font Mono',
          'DejaVu Sans Mono',
          'Noto Sans Bengali',
          'Symbols Nerd Font',
        }
      '';
      font_size = 14;
      line_height = 1;

      freetype_load_flags = "FORCE_AUTOHINT";
      freetype_load_target = "Light";
      allow_square_glyphs_to_overflow_width = "Never";
      warn_about_missing_glyphs = false;

      default_cursor_style = "BlinkingBar";
      cursor_blink_ease_in = "Ease";
      cursor_blink_ease_out = "Linear";
      cursor_blink_rate = 400;

      enable_tab_bar = false;
      window_decorations = "NONE";
      window_background_opacity = 0.8;

      colors = {
        foreground = "#0abdc6";
        background = "#000b1e";

        selection_fg = "#000b1e";
        selection_bg = "#0abdc6";

        quick_select_match_fg = {
          Color = "#000b1e";
        };
        quick_select_match_bg = {
          Color = "#0abdc6";
        };

        copy_mode_inactive_highlight_bg = {
          AnsiColor = "Yellow";
        };

        cursor_bg = "#0abdc6";
        cursor_border = "#0abdc6";

        ansi = [
          "#123e7c" # color0
          "#ff0000" # color1
          "#d300c4" # color2
          "#f57800" # color3
          "#123e7c" # color4
          "#711c91" # color5
          "#0abdc6" # color6
          "#d7d7d5" # color7
        ];
        brights = [
          "#1c61c2" # color8
          "#ff0000" # color9
          "#d300c4" # color10
          "#f57800" # color11
          "#00ff00" # color12
          "#711c91" # color13
          "#0abdc6" # color14
          "#d7d7d5" # color15
        ];
      };
    };
  };
}
