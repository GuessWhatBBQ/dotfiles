{ lib, ... }:
{
  programs.starship = {
    enable = true;
    settings = {
      format = lib.concatStrings [
        "[ $directory ](bg:053)"
        "([](fg:prev_bg bg:018)[ $git_branch$git_commit $git_status ](bg:018))"
        "[](fg:prev_bg)"
        "$fill"
        "([ $cmd_duration ]())"
        "([](fg:052 bg:prev_bg)[ $status](bg:052))"
        "([](fg:088 bg:prev_bg)[ $shlvl](bg:088))"
        "([](fg:166 bg:prev_bg)[ $bun$c$golang$haskell$java$nix_shell$nodejs$python$rust$terraform](bg:166))"
        "([](fg:003 bg:prev_bg)[ $username](bg:003))"
        "\n$character\n"
      ];

      add_newline = false;
      continuation_prompt = "[ ](fg:012)";
      username = {
        show_always = false;
        style_user = "bg:003 fg:052";
        style_root = "bg:003 fg:052 bold";
        format = "[$user]($style) ";
      };
      character = {
        success_symbol = "[](fg:012)";
        error_symbol = "[](fg:red)";
      };
      directory = {
        style = "bg:053";
        format = "[$path]($style)";
        truncation_length = 6;
        truncation_symbol = "…/";
        home_symbol = "";
        substitutions = {
          Documents = "󰈙";
          Downloads = "";
          Music = "";
          Pictures = "";
          DATA = "";
          Dropbox = "";
          Code = "";
        };
      };
      bun = {
        symbol = "";
        style = "bg:166 fg:052";
        format = "[$symbol( $version)]($style) ";
      };
      c = {
        symbol = "󰙱";
        style = "bg:166 fg:052";
        format = "[$symbol( $version)]($style) ";
      };
      cmd_duration = {
        format = "[$duration](bold yellow)";
      };
      fill = {
        style = "fg:236";
        symbol = "·";
      };
      git_branch = {
        symbol = "";
        style = "bg:018";
        format = "[$symbol $branch]($style)";
      };
      git_status = {
        style = "bg:018";
        format = "[$all_status$ahead_behind]($style)";
      };
      git_commit = {
        style = "bg:018";
        format = "[$hash$tag]($style)";
      };
      golang = {
        symbol = "󰟓";
        style = "bg:166 fg:052";
        format = "[$symbol( $version)($mod_version)]($style) ";
      };
      haskell = {
        symbol = "󰲒";
        style = "bg:166 fg:052";
        format = "[$symbol( $version)]($style) ";
      };
      java = {
        symbol = "󰬷";
        style = "bg:166 fg:052";
        format = "[$symbol( $version)]($style) ";
      };
      line_break = {
        disabled = false;
      };
      nix_shell = {
        symbol = "󱄅";
        style = "bg:166 fg:052";
        unknown_msg = "[unknown]($style)";
        format = "[$symbol( $state)( \\($name\\))]($style) ";
      };
      nodejs = {
        symbol = "󰎙";
        style = "bg:166 fg:052";
        format = "[$symbol( $version)]($style) ";
      };
      python = {
        symbol = "󰌠";
        style = "bg:166 fg:052";
        format = "[$symbol( $version)]($style) ";
      };
      rust = {
        symbol = "󱘗";
        style = "bg:166 fg:052";
        format = "[$symbol( $version)]($style) ";
      };
      shlvl = {
        disabled = false;
        symbol = "󰌨";
        style = "bg:088 fg:216";
        format = "[$symbol $shlvl]($style) ";
      };
      status = {
        disabled = false;
        map_symbol = true;
        symbol = "󰅙";
        not_executable_symbol = "󰌾";
        not_found_symbol = "󰍉";
        sigint_symbol = "󰅜";
        signal_symbol = "󱐋";
        style = "bg:052 fg:210";
        format = "[$symbol $common_meaning$signal_name$maybe_int]($style) ";
      };
      terraform = {
        symbol = "󱁢";
        style = "bg:166 fg:052";
        format = "[$symbol $workspace( $version)]($style) ";
      };
    };
  };
}
