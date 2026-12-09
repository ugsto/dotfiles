{
  lib,
  writeShellApplication,
  makeDesktopItem,
  symlinkJoin,
  t3code,
  curl,
  xdg-utils,
  coreutils,
  gnugrep,
  gnused,
}:
let
  script = writeShellApplication {
    name = "t3-browser";
    runtimeInputs = [
      t3code
      curl
      xdg-utils
      coreutils
      gnugrep
      gnused
    ];
    text = ''
      HOST="127.0.0.1"
      PORT="3773"
      URL="http://''${HOST}:''${PORT}"

      is_server_running() {
        curl -fsS --max-time 1 "$URL" >/dev/null 2>&1
      }

      if ! is_server_running; then
        log_file="''${XDG_RUNTIME_DIR:-/tmp}/t3-serve.log"
        nohup t3 serve --host "$HOST" --port "$PORT" --no-browser >"$log_file" 2>&1 &
        for ((i = 0; i < 60; i++)); do
          if is_server_running; then
            break
          fi
          sleep 0.25
        done
        if ! is_server_running; then
          echo "t3-browser: timed out waiting for t3 server at $URL (see $log_file)" >&2
          exit 1
        fi
      fi

      pair_url="$(t3 pair 2>/dev/null | grep -Eo 'https?://[^[:space:]]*token=[^[:space:])"]+' | head -n1 || true)"
      if [ -n "$pair_url" ]; then
        URL="$pair_url"
      fi

      find_desktop_file() {
        local desktop_id="$1"
        local dirs="''${XDG_DATA_HOME:-$HOME/.local/share}:''${XDG_DATA_DIRS:-}:''${HOME}/.nix-profile/share:/etc/profiles/per-user/''${USER:-kurisu}/share:/run/current-system/sw/share:/usr/local/share:/usr/share"
        local dir_array
        IFS=':' read -r -a dir_array <<< "$dirs"
        for dir in "''${dir_array[@]}"; do
          if [ -n "$dir" ] && [ -f "$dir/applications/$desktop_id" ]; then
            printf '%s\n' "$dir/applications/$desktop_id"
            return 0
          fi
        done
        return 1
      }

      setup_mozilla_app_profile() {
        local profile_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/t3-browser/mozilla-profile"
        mkdir -p "$profile_dir/chrome"
        cat > "$profile_dir/user.js" << 'EOF'
      user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
      user_pref("browser.tabs.inTitlebar", 0);
      EOF
        cat > "$profile_dir/chrome/userChrome.css" << 'EOF'
      #navigator-toolbox {
        visibility: collapse !important;
      }
      EOF
        printf '%s\n' "$profile_dir"
      }

      default_desktop="$(xdg-settings get default-web-browser 2>/dev/null || true)"
      if [ -z "$default_desktop" ]; then
        default_desktop="$(xdg-mime query default x-scheme-handler/https 2>/dev/null || true)"
      fi
      if [ -z "$default_desktop" ]; then
        default_desktop="$(xdg-mime query default x-scheme-handler/http 2>/dev/null || true)"
      fi

      if [ -n "$default_desktop" ] && desktop_file="$(find_desktop_file "$default_desktop")"; then
        exec_line="$(grep -m1 '^Exec=' "$desktop_file" | cut -d= -f2- || true)"
        # Strip freedesktop %field codes (%u, %U, %f, %F, %i, %c, %k) and quotes
        cleaned_exec="$(printf '%s' "$exec_line" | sed -E 's/%[uUfFick]//g; s/"//g')"
        read -r -a cmd_args <<< "$cleaned_exec"

        if [ "''${#cmd_args[@]}" -gt 0 ]; then
          browser_log="''${XDG_RUNTIME_DIR:-/tmp}/t3-browser.log"
          case "''${default_desktop,,} ''${cleaned_exec,,}" in
            *helium*|*chromium*|*chrome*|*brave*|*vivaldi*|*edge*|*opera*)
              printf 'launching: %s --class=t3-browser --app=%s\n' "''${cmd_args[*]}" "$URL" >"$browser_log"
              exec "''${cmd_args[@]}" --class=t3-browser --app="$URL"
              ;;
            *librewolf*|*firefox*|*floorp*|*zen*)
              profile_dir="$(setup_mozilla_app_profile)"
              printf 'launching: %s --no-remote --profile %s --new-window %s\n' "''${cmd_args[*]}" "$profile_dir" "$URL" >"$browser_log"
              exec "''${cmd_args[@]}" --no-remote --profile "$profile_dir" --new-window "$URL"
              ;;
          esac
        fi
      fi

      printf 'fallback xdg-open: default_desktop=%s url=%s\n' "$default_desktop" "$URL" >"''${XDG_RUNTIME_DIR:-/tmp}/t3-browser.log"
      exec xdg-open "$URL"
    '';
  };

  desktopItem = makeDesktopItem {
    name = "t3-browser";
    desktopName = "T3 Code (Browser)";
    genericName = "AI Coding Agent Control Center";
    comment = "Launch T3 Code server and open it in a borderless browser window";
    exec = "t3-browser";
    icon = "t3code";
    terminal = false;
    categories = [
      "Development"
      "IDE"
    ];
    keywords = [
      "t3"
      "t3code"
      "ai"
      "agent"
      "browser"
    ];
  };
in
symlinkJoin {
  name = "t3-browser";
  paths = [
    script
    desktopItem
  ];
  meta = {
    description = "Launch T3 Code server on 127.0.0.1 and open it in a borderless browser window";
    mainProgram = "t3-browser";
    platforms = lib.platforms.linux;
  };
}
