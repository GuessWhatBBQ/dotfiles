{
  pkgs,
  ...
}:
let
  tokyo-night-flavor = pkgs.fetchFromGitHub {
    owner = "BennyOe";
    repo = "tokyo-night.yazi";
    rev = "8e6296f14daff24151c736ebd0b9b6cd89b02b03";
    sha256 = "039wyx3q1ws0hr9frc3lby967gl1fxyxd58b0q8y9v43sx3f22ic";
  };

  yp = pkgs.unstable.yaziPlugins;

  # Helper for keymap entries
  key = on: run: desc: { inherit on run desc; };

  # Office documents preview (office.yazi)
  officeRule = {
    mime = "application/{openxmlformats-officedocument.*,oasis.opendocument.*,ms-*,msword}";
    run = "office";
  };

  # Data files preview (duckdb.yazi). json/txt are left to the default code previewer.
  duckdbUrl = "*.{csv,tsv,parquet,xlsx,db,duckdb}";

  # Image thumbnails (allmytoes.yazi), formats it can't handle fall back to magick
  imageRules = [
    {
      mime = "image/{heic,jxl,svg+xml}";
      run = "magick";
    }
    {
      mime = "image/*";
      run = "allmytoes";
    }
  ];
in
{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "y";
    package = pkgs.unstable.yazi;

    # Runtime dependencies used by the plugins
    extraPackages = with pkgs.unstable; [
      allmytoes # allmytoes
      imagemagick # convert, allmytoes fallback
      p7zip # compress
      zip # compress
      ripdrag # drag
      duckdb # duckdb
      jdupes # dupes
      lazygit # lazygit
      udisks # mount
      trash-cli # omni-trash
      glow # piper (markdown)
      rsync # rsync
      sshfs # sshfs
      ripgrep # yafg
      fzf # yafg
      bat # yafg
    ];

    settings = {
      mgr = {
        show_hidden = true;
      };
      preview = {
        max_width = 3840;
        max_height = 2160;
        image_quality = 90;
      };
      plugin = {
        prepend_fetchers = [
          {
            url = "*";
            run = "git";
            group = "git";
          }
          {
            url = "*/";
            run = "git";
            group = "git";
          }
        ];
        # Yazi allows at most 16 preloaders in total, keep these compact
        prepend_preloaders = [
          officeRule
          {
            url = duckdbUrl;
            run = "duckdb";
            multi = false;
          }
        ]
        ++ imageRules;
        prepend_previewers = [
          officeRule
          {
            url = duckdbUrl;
            run = "duckdb";
          }
        ]
        ++ imageRules
        ++ [
          {
            url = "*.md";
            run = ''piper -- CLICOLOR_FORCE=1 glow -w=$w -s=dark "$1"'';
          }
          {
            url = "*.tar*";
            run = ''piper --format=url -- tar tf "$1"'';
          }
        ];
      };
    };

    plugins = {
      inherit (yp)
        allmytoes
        chmod
        close-and-restore-tab
        compress
        convert
        diff
        drag
        duckdb
        dupes
        easyjump
        git
        githead
        kdeconnect-send
        lazygit
        mount
        nav-parent-panel
        office
        omni-trash
        piper
        relative-motions
        rsync
        smart-enter
        smart-filter
        split-tabs
        sshfs
        sudo
        time-travel
        toggle-pane
        yafg
        zoom
        ;
    };

    initLua = ''
      require("allmytoes"):setup({ sizes = { "l", "x", "xx" } })
      require("close-and-restore-tab"):setup()
      require("duckdb"):setup()
      require("dupes"):setup({
        profiles = {
          interactive = { args = { "-r" } },
          apply = { args = { "-r", "-N", "-d" }, save_op = true },
        },
      })
      require("git"):setup({ order = 1500 })
      require("githead"):setup()
      require("nav-parent-panel"):setup({})
      require("relative-motions"):setup({ show_motion = true, enter_mode = "first" })
      require("smart-enter"):setup({ open_multi = true })
      require("sshfs"):setup()
      require("yafg"):setup({ editor = "nvim", file_arg_format = "+{row} {file}" })
    '';

    flavors = {
      tokyo-night = tokyo-night-flavor;
    };

    theme = {
      flavor = {
        dark = "tokyo-night";
        light = "tokyo-night";
      };
    };

    keymap = {
      mgr.prepend_keymap = [
        # relative-motions: vim counts (3j, 10gg, ...). Overrides 1-9 tab switching, use [ ] instead
      ]
      ++ map (n: key (toString n) "plugin relative-motions ${toString n}" "Move in relative steps") (
        builtins.genList (i: i + 1) 9
      )
      ++ [
        # Navigation
        (key "l" "plugin smart-enter" "Enter the child directory, or open the file")
        (key "<Enter>" "plugin smart-enter" "Enter the child directory, or open the file")
        (key "i" "plugin easyjump" "Jump to a visible file")
        (key "<C-k>" "plugin nav-parent-panel prev" "Go to previous sibling directory")
        (key "<C-j>" "plugin nav-parent-panel next" "Go to next sibling directory")

        # Search / filter
        (key "F" "plugin smart-filter" "Smart filter")
        (key [ "g" "r" ] "plugin yafg" "Fuzzy find & grep (rg + fzf)")

        # Tabs & panes
        (key [ "t" "u" ] "plugin close-and-restore-tab restore" "Restore the previously closed tab")
        (key "\\" "plugin split-tabs spl_toggle" "Toggle split tabs mode")
        (key "|" "plugin split-tabs spl_switch_tab" "Switch to the other pane")
        (key "<F5>" [ "escape --visual" "plugin split-tabs spl_copy" ] "Copy to the other pane")
        (key "<F6>" [ "escape --visual" "plugin split-tabs spl_move" ] "Move to the other pane")
        (key [ "T" "p" ] "plugin toggle-pane min-preview" "Show or hide the preview pane")
        (key [ "T" "P" ] "plugin toggle-pane max-preview" "Maximize or restore the preview pane")
        (key [ "T" "c" ] "plugin toggle-pane max-current" "Maximize or restore the current pane")
        (key [ "T" "r" ] "plugin toggle-pane reset" "Reset pane layout")

        # Preview
        (key "+" "plugin zoom 1" "Zoom in hovered file")
        (key "=" "plugin zoom -1" "Zoom out hovered file")
        (key "<A-h>" "plugin duckdb -1" "DuckDB: scroll one column left")
        (key "<A-l>" "plugin duckdb +1" "DuckDB: scroll one column right")
        (key [ "g" "o" ] "plugin duckdb -open" "Open with duckdb")

        # File operations (c prefix)
        (key [ "c" "m" ] "plugin chmod" "Chmod on selected files")
        (key [ "c" "=" ] "plugin diff" "Diff the selected with the hovered file")
        (key [ "c" "r" ] "plugin rsync" "Copy files using rsync")
        (key [ "c" "s" ] "plugin kdeconnect-send" "Send selected files via KDE Connect")
        (key [ "c" "a" "a" ] "plugin compress" "Archive selected files")
        (key [ "c" "a" "p" ] "plugin compress -p" "Archive selected files (password)")
        (key [ "c" "a" "h" ] "plugin compress -ph" "Archive selected files (password+header)")
        (key [ "c" "a" "l" ] "plugin compress -l" "Archive selected files (compression level)")
        (key [ "c" "a" "u" ] "plugin compress -phl" "Archive selected files (password+header+level)")
        (key [ "c" "v" "p" ] "plugin convert -- --extension='png'" "Convert selected images to PNG")
        (key [ "c" "v" "j" ] "plugin convert -- --extension='jpg'" "Convert selected images to JPG")
        (key [ "c" "v" "w" ] "plugin convert -- --extension='webp'" "Convert selected images to WebP")
        (key "<A-d>" "plugin drag" "Drag files (ripdrag)")

        # Duplicates
        (key [ "<A-j>" "i" ] "plugin dupes interactive" "Dupes: interactive")
        (key [ "<A-j>" "o" ] "plugin dupes override" "Dupes: override")
        (key [ "<A-j>" "d" ] "plugin dupes dry" "Dupes: dry run")
        (key [ "<A-j>" "a" ] "plugin dupes apply" "Dupes: apply (delete duplicates)")

        # Trash
        (key "u" "plugin omni-trash" "Open Omni Trash (restore/purge)")

        # Git
        (key [ "g" "i" ] "plugin lazygit" "Run lazygit")

        # Mounts (M prefix)
        (key [ "M" "d" ] "plugin mount" "Mount manager (devices)")
        (key [ "M" "s" ] "plugin sshfs -- menu" "SSHFS menu")
        (key [ "M" "m" ] "plugin sshfs -- mount --jump" "SSHFS mount & jump")
        (key [ "M" "u" ] "plugin sshfs -- unmount" "SSHFS unmount")
        (key [ "M" "t" ] "plugin sshfs -- terminal" "SSH terminal")
        (key [ "M" "a" ] "plugin sshfs -- add" "Add SSH host")
        (key [ "M" "r" ] "plugin sshfs -- remove" "Remove SSH host")
        (key [ "M" "h" ] "plugin sshfs -- home" "Go to SSHFS mount home")
        (key [ "M" "l" ] "plugin sshfs -- hosts" "Open custom host list")

        # Sudo (R prefix)
        (key [ "R" "p" "p" ] "plugin sudo -- paste" "sudo paste")
        (key [ "R" "P" ] "plugin sudo -- paste --force" "sudo paste (force)")
        (key [ "R" "r" ] "plugin sudo -- rename" "sudo rename")
        (key [ "R" "p" "l" ] "plugin sudo -- link" "sudo link")
        (key [ "R" "p" "r" ] "plugin sudo -- link --relative" "sudo link (relative)")
        (key [ "R" "p" "L" ] "plugin sudo -- hardlink" "sudo hardlink")
        (key [ "R" "a" ] "plugin sudo -- create" "sudo create")
        (key [ "R" "d" ] "plugin sudo -- remove" "sudo trash")
        (key [ "R" "D" ] "plugin sudo -- remove --permanently" "sudo delete")
        (key [ "R" "m" ] "plugin sudo -- chmod" "sudo chmod")

        # BTRFS snapshots (B prefix)
        (key [ "B" "h" ] "plugin time-travel prev" "Go to previous snapshot")
        (key [ "B" "l" ] "plugin time-travel next" "Go to next snapshot")
        (key [ "B" "s" ] "plugin time-travel select" "Select a snapshot")
        (key [ "B" "e" ] "plugin time-travel exit" "Exit browsing snapshots")
      ];
    };
  };
}
