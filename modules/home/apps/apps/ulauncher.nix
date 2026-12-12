{ pkgs, lib, ... }:
# Ulauncher: the $mod+d app launcher (i3 starts it and binds the key; see
# dotfiles/i3/config). Rosé Pine theme in dotfiles/ulauncher, extensions
# pinned below. Built in already: apps, calculator, file browser (~ or /),
# web-search shortcuts.
let
  # Ulauncher runs every extension as `python3 main.py` with Ulauncher's own
  # sys.path as PYTHONPATH, so the extensions' Python deps and tools go on
  # Ulauncher's paths. Must be the interpreter Ulauncher is built with (the
  # default python3; see the python3-3.x in its wrapper).
  python = pkgs.python3;
  extensionPython = python.withPackages (
    ps: with ps; [
      # calculate-anything
      babel
      parsedatetime
      pint
      pytz
      simpleeval
      # vscode-lookup
      rapidfuzz
    ]
  );
  extensionTools = with pkgs; [
    clipster # clipboard history
    fd # fzf
    fzf # fzf
    pwgen # pwgen
    translate-shell # translate
  ];

  ulauncher = pkgs.symlinkJoin {
    name = "ulauncher-${pkgs.ulauncher.version}";
    paths = [ pkgs.ulauncher ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/ulauncher \
        --prefix PYTHONPATH : ${extensionPython}/${python.sitePackages} \
        --prefix PATH : ${lib.makeBinPath extensionTools}
    '';
  };

  # A pinned extension, linked read-only. `prefs` replaces manifest
  # default_values by preference id; the preferences UI can still change them
  # (Ulauncher stores those in ~/.config/ulauncher/ext_preferences).
  extension =
    {
      owner,
      repo,
      rev,
      hash,
      prefs ? { },
      postPatch ? "",
    }:
    pkgs.stdenvNoCC.mkDerivation {
      pname = "ulauncher-${lib.toLower repo}";
      version = lib.substring 0 7 rev;
      src = pkgs.fetchFromGitHub {
        inherit
          owner
          repo
          rev
          hash
          ;
      };
      nativeBuildInputs = [ pkgs.jq ];
      postPatch = postPatch + ''
        jq --argjson prefs ${lib.escapeShellArg (builtins.toJSON prefs)} \
          '.preferences |= map((.id // "") as $id | if ($prefs | has($id)) then .default_value = $prefs[$id] else . end)' \
          manifest.json > manifest.json.new
        mv manifest.json.new manifest.json
      '';
      dontConfigure = true;
      dontBuild = true;
      installPhase = "cp -r . $out";
      dontFixup = true;
    };

  # Directory name = extension id. Keywords in comments are the defaults.
  extensions = {
    # `em heart`: emoji, copied to the clipboard.
    "com.github.ulauncher.ulauncher-emoji" = extension {
      owner = "Ulauncher";
      repo = "ulauncher-emoji";
      rev = "3ea26a6c07195c9e954ca254133aa56b608e6e53";
      hash = "sha256-AaO9qPkVTWlFSFg9wSEGqJrM34/yTAqFMRx6h7kUp/U=";
    };
    # `kill fire`: processes by CPU; Enter sends TERM, Alt+Enter picks a signal.
    "com.github.ulauncher.ulauncher-kill" = extension {
      owner = "Ulauncher";
      repo = "ulauncher-kill";
      rev = "00ffe8266dbb6c2aea7d86a6363e51cec4b1981f";
      hash = "sha256-37XvKa+aD7W9yHxXQng0gtW87YDIDybRQEX5Tw426QQ=";
    };
    # `ti 10m tea`: countdown timers with a notification and sound.
    "com.github.ulauncher.ulauncher-timer" = extension {
      owner = "Ulauncher";
      repo = "ulauncher-timer";
      rev = "2d3fe82fe1e38670e6eb8887cd2a4b4d1c2baa79";
      hash = "sha256-ZAb5qMstqNdvTwof0SLq5zUIXUT6Nj2wzmEUEsB5Ffg=";
      # Hardcodes /usr/share and paplay; play through PipeWire instead.
      postPatch = ''
        substituteInPlace timer/media.py \
          --replace-fail '"/usr/share/sounds/freedesktop/stereo/complete.oga"' \
            '"${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/complete.oga"' \
          --replace-fail '("paplay", SOUND_FILE)' '("${pkgs.pipewire}/bin/pw-play", SOUND_FILE)'
      '';
    };
    # `sys`: lock, suspend, log out, restart, shut down, restart to firmware.
    # Entries are adjusted in ~/.config/ulauncher-system (below).
    "com.github.tjquillan.ulauncher-system" = extension {
      owner = "tjquillan";
      repo = "ulauncher-system";
      rev = "7dedd992709fa2297735cddf852404144d4da47c";
      hash = "sha256-joaR6B84XTSOoZ/YXFF0UkSHEECVXI3yRtx2M0DrzkU=";
    };
    # `c`: clipboard history, kept by the clipster daemon (i3 starts it).
    "com.github.friday.ulauncher-clipboard" = extension {
      owner = "friday";
      repo = "ulauncher-clipboard";
      rev = "73420cf4816f925321db15379c9c981c8f28c6fe"; # apiv2 branch
      hash = "sha256-8T2Cf1x6Iaru5dCYdkakAfRo81Aw8635LKJXK1WJ1GU=";
      prefs.manager = "Clipster";
      # It looks for the daemon with `pidof -x clipster`, which can't see
      # nixpkgs' wrapped one (python3 .../.clipster-wrapped -d), and would
      # start a second daemon. Match the command line instead.
      postPatch = ''
        substituteInPlace managers/Clipster.py \
          --replace-fail "return bool(pid_of('clipster') or pid_of('clipster_bin'))" \
            "return subprocess.run(['${pkgs.procps}/bin/pgrep', '-f', r'clipster(-wrapped|_bin)? -d'], stdout=subprocess.DEVNULL).returncode == 0"
      '';
    };
    # `r cmd`: run a command in the background; `t cmd`: in kitty.
    "com.github.ikorjefocur.ulauncher-commandrunner" = extension {
      owner = "IkorJefocur";
      repo = "ulauncher-commandrunner";
      rev = "c306301468cbaba23625bf0ef0639b7ad6602783";
      hash = "sha256-H94FjWbuL48M7GW0LEt/6c8VifQZ5JQjWqlUSGfwVpg=";
      # %% = the command as one quoted argument, so pipes stay inside kitty.
      prefs.terminal = "kitty --hold sh -c %%";
    };
    # `code`: recent VS Code folders, files and workspaces.
    "com.github.konscanner.ulauncher-vscode-lookup" = extension {
      owner = "KonScanner";
      repo = "ulauncher-vscode-lookup";
      rev = "cca3f00d8cb9e9af691295d5a9d91bda0848041b";
      hash = "sha256-3e9LO+7zXz206BL0bM1Y+Ey+AtK3+TXtyugiWiUG8Uk=";
    };
    # `= 10 km to mi`, `= 100 usd to eur`, `time london`, `hex 255`, `bin 10`.
    "com.github.no-faff.ulauncher-calculate-anything" = extension {
      owner = "no-faff";
      repo = "ulauncher-calculate-anything";
      rev = "66366aba81b032907895f07c25b0e58272e0d545";
      hash = "sha256-8OwvYwWM6U8mOQwiN328ny6C3ZfzuPiDuH9+kkSsCiI=";
      # The default fixer.io provider needs an API key.
      prefs = {
        currency_provider = "internal";
        currency_provider_protocol = "https";
      };
    };
    # `cc 100 usd brl`, `cc 100` (USD→BRL), `cc 1 btc`: fiat (Frankfurter /
    # ECB) and crypto (CoinGecko) rates, no API key. Caches to
    # ~/.cache/ulauncher-currency.json. calculate-anything's `=` also converts.
    "com.github.danielbemvindo.ulauncher-currency-converter" = extension {
      owner = "danielbemvindo";
      repo = "ulauncher-currency-converter";
      rev = "4715d03627071f8c7758bbb7a916f5a7b0e72b5c";
      hash = "sha256-V3U+PSSL803bF5Bzi6ehGslfPw+PvKw342ksBBtFvuA=";
      prefs.default_to = "BRL";
    };
    # `trans hello`, `trans en:pt hello`: translate-shell.
    "com.github.nastuzzisamy.ulauncher-translate" = extension {
      owner = "NastuzziSamy";
      repo = "ulauncher-translate";
      rev = "f16b6eed05923e604bacafefdc40b7b7290e21da";
      hash = "sha256-SuIva5XtQ3AWiDnrJakRSTMrG1eMzWvPWdG48/e5M0g=";
    };
    # `nix ripgrep`: search.nixos.org (Enter opens, Alt+Enter copies the
    # attribute); `, cowsay`: nix shell nixpkgs#<pkg> -c <exe>.
    "com.github.daste745.ulauncher-nix" = extension {
      owner = "Daste745";
      repo = "ulauncher-nix";
      rev = "7147fc103707245bbe2733733e4d5274835a0d0e";
      hash = "sha256-aRf5dFpMjQJHLxrcFfXyabThX4hYRPm9Nmg9QsYO7Xs=";
    };
    # `color #ebbcba`, `rgb 235 188 186`, `hsl …`, `hsv …`, `cmyk …`.
    "com.github.sergius02.ulauncher-colorconverter" = extension {
      owner = "sergius02";
      repo = "ulauncher-colorconverter";
      rev = "2d5e2bc17e89f1f1dc561f73e68ea574e0be844a";
      hash = "sha256-UfRU7BpQUj26THzE8kYLIRUfe7voGvAcGDBTsl+yCwU=";
      # `hex` belongs to calculate-anything (number base conversion).
      prefs.color_converter_hex = "color";
    };
    # `pwgen 24`: random passwords.
    "com.github.brpaz.ulauncher-pwgen" = extension {
      owner = "brpaz";
      repo = "ulauncher-pwgen";
      rev = "96880bb135720cae1ad039b6635062a9e285ca71";
      hash = "sha256-oqPXrMzOXHvbN1ZKZBr2PP+2liD76x71p6hLtLwXYOQ=";
    };
    # `fzf name`: fuzzy file/directory search under ~ (fd | fzf).
    "com.github.hillaryychan.ulauncher-fzf" = extension {
      owner = "hillaryychan";
      repo = "ulauncher-fzf";
      rev = "899bd5113a0cdcbe64cb70de9f67897e23e5573f";
      hash = "sha256-c4neKxzLfVg4NuKb36thYxIVG7NfZDCSH8M/I8LC2FI=";
    };
    # `sha256 text`, `md5 text`, `hash text`.
    "com.github.ulauncher.ulauncher-hash" = extension {
      owner = "Ulauncher";
      repo = "ulauncher-hash";
      rev = "237dbb3610ff04df993c3223b12df42cb7df221f"; # apiv2 branch
      hash = "sha256-ax+4cwzDaHXarrD3YpD45dcJDDiDJ6lpQsO4tUsuhio=";
    };
  };
in
{
  home.packages = [
    ulauncher
    pkgs.clipster # i3 starts its daemon for the clipboard extension
  ];

  # Read-only: Ulauncher only writes this from its preferences window, where
  # general settings therefore won't save. Extension preferences still do.
  xdg.configFile."ulauncher/settings.json" = {
    force = true;
    text = builtins.toJSON {
      theme-name = "rose-pine";
      # No global grab (the default is Ctrl+Space, which editors need); i3
      # binds $mod+d to ulauncher-toggle.
      hotkey-show-app = "";
      show-indicator-icon = false;
      show-recent-apps = "5"; # most-used apps on an empty query
      clear-previous-query = true;
      render-on-screen = "mouse-pointer-monitor";
      # Ulauncher appends the whole Exec line as one argument.
      terminal-command = "kitty -e sh -c";
      grab-mouse-pointer = false;
      disable-desktop-filters = false;
    };
  };

  # Ulauncher writes generated.css into the theme directory, so link it file
  # by file rather than as one read-only directory.
  xdg.configFile."ulauncher/user-themes/rose-pine" = {
    source = ../../../../dotfiles/ulauncher/user-themes/rose-pine;
    recursive = true;
  };

  # ulauncher-system doesn't know i3: give "Log out" a command, and hide
  # Hibernate (no boot.resumeDevice is configured).
  xdg.configFile."ulauncher-system/entries/default.json".text = builtins.toJSON {
    log-out.command = "i3-msg exit";
    hibernate = null;
  };

  xdg.dataFile = lib.mapAttrs' (
    id: src: lib.nameValuePair "ulauncher/extensions/${id}" { source = src; }
  ) extensions;
}
