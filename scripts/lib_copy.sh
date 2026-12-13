#!/usr/bin/env bash
# Copy helpers split into phases to keep copy.sh lean.

copy_phase1() {
  local log="$1"
  local dirs="fastfetch kitty rofi swaync"
  for DIR2 in $dirs; do
    local DIRPATH="$HOME/.config/$DIR2"
    if [ -d "$DIRPATH" ]; then
      while true; do
        printf "\n${INFO:-[INFO]} Found ${YELLOW:-}$DIR2${RESET:-} config found in ~/.config/\n"
        echo -n "${CAT:-[ACTION]} Do you want to replace ${YELLOW:-}$DIR2${RESET:-} config? (y/n): "
        read DIR1_CHOICE
        case "$DIR1_CHOICE" in
        [Yy]*)
          BACKUP_DIR=$(get_backup_dirname)
          mv "$DIRPATH" "$DIRPATH-backup-$BACKUP_DIR" 2>&1 | tee -a "$log"
          echo -e "${NOTE:-[NOTE]} - Backed up $DIR2 to $DIRPATH-backup-$BACKUP_DIR." 2>&1 | tee -a "$log"
          cp -r "config/$DIR2" "$HOME/.config/$DIR2" 2>&1 | tee -a "$log"
          echo -e "${OK:-[OK]} - Replaced $DIR2 with new configuration." 2>&1 | tee -a "$log"
          if [ "$DIR2" = "rofi" ]; then
            if [ -d "$DIRPATH-backup-$BACKUP_DIR/themes" ]; then
              for file in "$DIRPATH-backup-$BACKUP_DIR/themes"/*; do
                [ -e "$file" ] || continue
                cp -n "$file" "$HOME/.config/rofi/themes/" >>"$log" 2>&1 || true
              done || true
            fi
            if [ -f "$DIRPATH-backup-$BACKUP_DIR/0-shared-fonts.rasi" ]; then
              cp "$DIRPATH-backup-$BACKUP_DIR/0-shared-fonts.rasi" "$HOME/.config/rofi/0-shared-fonts.rasi" >>"$log" 2>&1
            fi
          fi
          break
          ;;
        [Nn]*)
          echo -e "${NOTE:-[NOTE]} - Skipping ${YELLOW:-}$DIR2${RESET:-}" 2>&1 | tee -a "$log"
          break
          ;;
        *) echo -e "${WARN:-[WARN]} - Invalid choice. Please enter Y or N." ;;
        esac
      done
    else
      cp -r "config/$DIR2" "$HOME/.config/$DIR2" 2>&1 | tee -a "$log"
      echo -e "${OK:-[OK]} - Copy completed for ${YELLOW:-}$DIR2${RESET:-}" 2>&1 | tee -a "$log"
    fi
  done
}

copy_waybar() {
  local log="$1"
  local source="config/waybar"
  local destination="$HOME/.config/waybar"
  local entry link answer directory path name old_root target relative backup previous_entry

  for entry in config style.css; do
    if [[ ! -L "$source/$entry" || ! -f "$source/$entry" ]]; then
      printf '%s Waybar default %s has no valid target.\n' "$ERROR" "$source/$entry" | tee -a "$log" >&2
      return 1
    fi
    link=$(readlink -- "$source/$entry")
    if [[ "$link" = /* ]]; then
      printf '%s Waybar default %s must have a relative target.\n' "$ERROR" "$source/$entry" | tee -a "$log" >&2
      return 1
    fi
  done

  if [[ -d "$destination" ]]; then
    while true; do
      read -r -p "$CAT Do you want to replace Waybar config files? (y/n): " answer || return 1
      case "$answer" in
        [Yy]*) break ;;
        [Nn]*)
          for entry in config style.css; do
            [[ -f "$destination/$entry" ]] && continue
            if [[ "$entry" = config && -f "$destination/config.jsonc" ]]; then
              ln -sfnT -- config.jsonc "$destination/config"
              continue
            fi
            link=$(readlink -- "$source/$entry")
            if [[ ! -f "$destination/$link" ]]; then
              mkdir -p -- "$(dirname -- "$destination/$link")"
              cp -p --remove-destination -- "$source/$link" "$destination/$link"
            fi
            ln -sfnT -- "$link" "$destination/$entry"
            printf '%s Restored the default target for Waybar %s.\n' "$WARN" "$entry" | tee -a "$log"
          done
          return 0
          ;;
        *) printf '%s Enter y or n.\n' "$WARN" ;;
      esac
    done

    for directory in configs style; do
      for path in "$destination/$directory/"*; do
        [[ -e "$path" ]] || continue
        name=${path##*/}
        if [[ ! -e "$source/$directory/$name" && ! -L "$source/$directory/$name" ]]; then
          cp -a -- "$path" "$source/$directory/"
        fi
      done
    done
    if [[ -f "$destination/UserModules" ]]; then
      cp -p -- "$destination/UserModules" "$source/UserModules"
    fi

    old_root=$(realpath -e -- "$destination")
    for entry in config style.css; do
      previous_entry="$destination/$entry"
      if [[ "$entry" = config && ! -f "$previous_entry" && -f "$destination/config.jsonc" ]]; then
        cp -p --remove-destination -- "$destination/config.jsonc" "$source/config.jsonc"
        ln -sfnT -- config.jsonc "$source/config"
        continue
      fi
      [[ -f "$previous_entry" ]] || continue
      target=$(realpath -e -- "$previous_entry")
      if [[ ! -L "$previous_entry" ]]; then
        cp -p --remove-destination -- "$target" "$source/$entry"
      elif [[ "$target" != "$old_root/"* ]]; then
        link=$(readlink -- "$previous_entry")
        ln -sfnT -- "$link" "$source/$entry"
      else
        relative=${target#"$old_root"/}
        if [[ "$relative" = config || "$relative" = style.css ]]; then
          cp -p --remove-destination -- "$target" "$source/$entry"
        else
          mkdir -p -- "$(dirname -- "$source/$relative")"
          cp -p --remove-destination -- "$target" "$source/$relative"
          ln -sfnT -- "$relative" "$source/$entry"
        fi
      fi
    done

    backup="$destination-backup-$(get_backup_dirname)"
    mv -T -- "$destination" "$backup" 2>&1 | tee -a "$log"
    printf '%s Backed up Waybar to %s.\n' "$NOTE" "$backup" | tee -a "$log"
  fi

  cp -a -- "$source" "$destination" 2>&1 | tee -a "$log"
  if [[ ! -f "$destination/config" || ! -f "$destination/style.css" ]]; then
    printf '%s Installed Waybar config or style has no valid target.\n' "$ERROR" | tee -a "$log" >&2
    return 1
  fi
}

copy_phase2() {
  local log="$1"
  local DIR="btop cava hypr Kvantum qt5ct qt6ct swappy wallust wlogout"
  for DIR_NAME in $DIR; do
    local DIRPATH="$HOME/.config/$DIR_NAME"
    if [ ! -d "config/$DIR_NAME" ]; then
      echo "${ERROR:-[ERROR]} - Directory config/$DIR_NAME does not exist to copy." 2>&1 | tee -a "$log"
      return 1
    fi
    if [ -d "$DIRPATH" ]; then
      echo -e "\n${NOTE:-[NOTE]} - Config for ${YELLOW:-}$DIR_NAME${RESET:-} found, attempting to back up."
      BACKUP_DIR=$(get_backup_dirname)
      mv "$DIRPATH" "$DIRPATH-backup-$BACKUP_DIR" 2>&1 | tee -a "$log"
    fi
    cp -r "config/$DIR_NAME/" "$HOME/.config/$DIR_NAME" 2>&1 | tee -a "$log"
    echo "${OK:-[OK]} - Copy of config for ${YELLOW:-}$DIR_NAME${RESET:-} completed!" 2>&1 | tee -a "$log"
  done
  install_terminal_configs "$log"
}

# Retain compatible assets from the backup created by this run.
restore_hypr_assets() {
  local log="$1"
  local express_mode="$2"
  local hypr_dir="$HOME/.config/hypr"
  local backup="$hypr_dir-backup-$(get_backup_dirname)"
  local asset

  [[ -d "$backup" ]] || return 0
  if [[ -f "$backup/.initial_startup_done" && -f "$backup/hyprland.lua" ]]; then
    cp -p -- "$backup/.initial_startup_done" "$hypr_dir/" 2>&1 | tee -a "$log"
  fi
  [[ "$express_mode" -eq 0 ]] || return 0

  for asset in animations wallpaper_effects; do
    if [[ -d "$backup/$asset" ]]; then
      cp -a -- "$backup/$asset/." "$hypr_dir/$asset/" 2>&1 | tee -a "$log"
    fi
  done
}

cleanup_duplicate_userconfigs() {
  local current_version="$1"
  local log="$2"

  if [ -z "$current_version" ]; then
    return
  fi

  # Run de-dupe only for existing installs up to and including v2.3.19.
  # For v2.3.20 and newer, the underlying duplication bug is fixed and
  # this cleanup is no longer needed (and might mask future issues).
  if version_gte "$current_version" "2.3.20"; then
    echo "${INFO:-[INFO]} Skipping UserConfigs duplicate cleanup for detected version v$current_version (>= 2.3.20)." 2>&1 | tee -a "$log"
    return
  fi

  echo "${INFO:-[INFO]} Running UserConfigs duplicate cleanup for detected version v$current_version (<= 2.3.19)." 2>&1 | tee -a "$log"

  local HYPR_DIR="$HOME/.config/hypr"
  local BASE_DIR="$HYPR_DIR/configs"
  local USER_DIR="$HYPR_DIR/UserConfigs"

  local STARTUP_BASE="$BASE_DIR/Startup_Apps.conf"
  local STARTUP_USER="$USER_DIR/Startup_Apps.conf"
  local WINDOW_BASE="$BASE_DIR/WindowRules.conf"
  local WINDOW_USER="$USER_DIR/WindowRules.conf"
  local KEYBINDS_BASE="$BASE_DIR/Keybinds.conf"
  local KEYBINDS_USER="$USER_DIR/UserKeybinds.conf"

  # Startup_Apps: strip exec-once lines from UserConfigs that are exact
  # duplicates of the base Startup_Apps.conf.
  if [ -f "$STARTUP_BASE" ] && [ -f "$STARTUP_USER" ]; then
    local tmp_startup
    local backup_startup
    backup_startup="$STARTUP_USER.backup-dupfix-$(date +%Y%m%d-%H%M%S)"
    tmp_startup=$(mktemp)
    awk '
      function trim(s){ gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
      FNR==NR {
        if ($0 ~ /^[ \t]*exec-once[ \t]*=/) {
          line=trim($0)
          base[line]=1
        }
        next
      }
      {
        if ($0 ~ /^[ \t]*exec-once[ \t]*=/) {
          line=trim($0)
          if (line in base) next
        }
        print
      }
    ' "$STARTUP_BASE" "$STARTUP_USER" >"$tmp_startup"
    if ! cmp -s "$STARTUP_USER" "$tmp_startup"; then
      cp "$STARTUP_USER" "$backup_startup"
      mv "$tmp_startup" "$STARTUP_USER"
      echo "${NOTE:-[NOTE]} - Removed duplicate Startup_Apps entries matching base config." 2>&1 | tee -a "$log"
    else
      rm -f "$tmp_startup"
    fi
  fi

  # WindowRules: strip windowrule/layerrule lines from UserConfigs that
  # are exact duplicates of the base WindowRules.conf.
  if [ -f "$WINDOW_BASE" ] && [ -f "$WINDOW_USER" ]; then
    local tmp_window
    local backup_window
    backup_window="$WINDOW_USER.backup-dupfix-$(date +%Y%m%d-%H%M%S)"
    tmp_window=$(mktemp)
    awk '
      function trim(s){ gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
      FNR==NR {
        if ($0 ~ /^[ \t]*(windowrule|layerrule)[ \t]*=/) {
          line=trim($0)
          base[line]=1
        }
        next
      }
      {
        if ($0 ~ /^[ \t]*(windowrule|layerrule)[ \t]*=/) {
          line=trim($0)
          if (line in base) next
        }
        print
      }
    ' "$WINDOW_BASE" "$WINDOW_USER" >"$tmp_window"
    if ! cmp -s "$WINDOW_USER" "$tmp_window"; then
      cp "$WINDOW_USER" "$backup_window"
      mv "$tmp_window" "$WINDOW_USER"
      echo "${NOTE:-[NOTE]} - Removed duplicate WindowRules entries matching base config." 2>&1 | tee -a "$log"
    else
      rm -f "$tmp_window"
    fi
  fi

  # Keybinds: strip bind* lines from UserKeybinds.conf that are exact
  # duplicates of the base Keybinds.conf. Comments and unbinds are kept.
  if [ -f "$KEYBINDS_BASE" ] && [ -f "$KEYBINDS_USER" ]; then
    local tmp_keybinds
    local backup_keybinds
    backup_keybinds="$KEYBINDS_USER.backup-dupfix-$(date +%Y%m%d-%H%M%S)"
    tmp_keybinds=$(mktemp)
    awk '
      function trim(s){ gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
      FNR==NR {
        # Match any Hyprland bind variant: bindd, bindmd, bindld, binded,
        # bindlnd, bindeld, etc.
        if ($0 ~ /^[ \t]*bind[a-z]*[ \t]*=/) {
          line=trim($0)
          base[line]=1
        }
        next
      }
      {
        if ($0 ~ /^[ \t]*bind[a-z]*[ \t]*=/) {
          line=trim($0)
          if (line in base) next
        }
        print
      }
    ' "$KEYBINDS_BASE" "$KEYBINDS_USER" >"$tmp_keybinds"
    if ! cmp -s "$KEYBINDS_USER" "$tmp_keybinds"; then
      cp "$KEYBINDS_USER" "$backup_keybinds"
      mv "$tmp_keybinds" "$KEYBINDS_USER"
      echo "${NOTE:-[NOTE]} - Removed duplicate UserKeybinds entries matching base Keybinds.conf." 2>&1 | tee -a "$log"
    else
      rm -f "$tmp_keybinds"
    fi
  fi
}
restore_user_configs() {
  local log="$1"
  local express_mode="$2"
  local hypr_dir="$HOME/.config/hypr"
  local backup="$hypr_dir-backup-$(get_backup_dirname)"
  local answer

  [[ -d "$backup" ]] || return 0
  if [[ -f "$backup/hyprland.conf" && ! -f "$backup/hyprland.lua" ]]; then
    printf '%s Legacy Hyprlang configuration is available at %s. See README.md for manual migration.\n' "$WARN" "$backup" | tee -a "$log"
    return 0
  fi

  [[ -d "$backup/UserConfigs" && "$express_mode" -eq 0 ]] || return 0
  if read -r -p "$CAT Restore the previous Lua UserConfigs directory? (Y/n): " answer &&
      [[ "$answer" != [Nn]* ]]; then
    cp -a -- "$backup/UserConfigs/." "$hypr_dir/UserConfigs/" 2>&1 | tee -a "$log"
    printf '%s Restored UserConfigs from %s.\n' "$OK" "$backup" | tee -a "$log"
  fi
}

restore_user_scripts() {
  local log="$1"
  local express_mode="$2"

  local DIRSHPATH="$HOME/.config/hypr"
  local BACKUP_DIR
  BACKUP_DIR=$(get_backup_dirname)
  local BACKUP_DIR_PATH_S="$DIRSHPATH-backup-$BACKUP_DIR/UserScripts"
  local SCRIPTS_TO_RESTORE=("RofiBeats.sh" "Weather.py" "Weather.sh")

  if [ -d "$BACKUP_DIR_PATH_S" ] && [ "$express_mode" -eq 1 ]; then
    echo "${NOTE:-[NOTE]} Express mode: skipping UserScripts restoration prompts." 2>&1 | tee -a "$log"
    return
  fi

  if [ -d "$BACKUP_DIR_PATH_S" ] && [ "$express_mode" -eq 0 ]; then
    echo -e "${NOTE:-[NOTE]} Restoring previous ${MAGENTA:-}User-Scripts${RESET:-}..." 2>&1 | tee -a "$log"

    for SCRIPT_NAME in "${SCRIPTS_TO_RESTORE[@]}"; do
      local BACKUP_SCRIPT="$BACKUP_DIR_PATH_S/$SCRIPT_NAME"
      if [ -f "$BACKUP_SCRIPT" ]; then
        printf "\n${INFO:-[INFO]} Found ${YELLOW:-}$SCRIPT_NAME${RESET:-} in hypr backup...\n"
        read -r -p "${CAT:-[ACTION]} Do you want to restore ${YELLOW:-}$SCRIPT_NAME${RESET:-} from backup? (y/N): " script_restore

        if [[ "$script_restore" == [Yy]* ]]; then
          if cp "$BACKUP_SCRIPT" "$DIRSHPATH/UserScripts/$SCRIPT_NAME"; then
            echo "${OK:-[OK]} - $SCRIPT_NAME restored!" 2>&1 | tee -a "$log"
          else
            echo "${ERROR:-[ERROR]} - Failed to restore $SCRIPT_NAME!" 2>&1 | tee -a "$log"
          fi
        else
          echo "${NOTE:-[NOTE]} - Skipped restoring $SCRIPT_NAME." 2>&1 | tee -a "$log"
        fi
      fi
    done
  fi
}

restore_hypr_files() {
  local log="$1"
  local express_mode="$2"

  local DIRPATH="$HOME/.config/hypr"
  local BACKUP_DIR
  BACKUP_DIR=$(get_backup_dirname)
  local BACKUP_DIR_PATH_F="$DIRPATH-backup-$BACKUP_DIR"
  local FILES_2_RESTORE=("hyprlock.conf" "hypridle.conf")

  if [ -d "$BACKUP_DIR_PATH_F" ] && [ "$express_mode" -eq 1 ]; then
    echo "${NOTE:-[NOTE]} Express mode: skipping individual hypr file restoration prompts." 2>&1 | tee -a "$log"
    return
  fi

  if [ -d "$BACKUP_DIR_PATH_F" ] && [ "$express_mode" -eq 0 ]; then
    echo -e "${NOTE:-[NOTE]} Restoring some files in ${MAGENTA:-}$HOME/.config/hypr directory${RESET:-}..." 2>&1 | tee -a "$log"

    for FILE_RESTORE in "${FILES_2_RESTORE[@]}"; do
      local BACKUP_FILE="$BACKUP_DIR_PATH_F/$FILE_RESTORE"
      if [ -f "$BACKUP_FILE" ]; then
        echo -e "\n${INFO:-[INFO]} Found ${YELLOW:-}$FILE_RESTORE${RESET:-} in hypr backup..."
        read -r -p "${CAT:-[ACTION]} Do you want to restore ${YELLOW:-}$FILE_RESTORE${RESET:-} from backup? (y/N): " file2restore

        if [[ "$file2restore" == [Yy]* ]]; then
          if cp "$BACKUP_FILE" "$DIRPATH/$FILE_RESTORE"; then
            echo "${OK:-[OK]} - $FILE_RESTORE restored!" 2>&1 | tee -a "$log"
          else
            echo "${ERROR:-[ERROR]} - Failed to restore $FILE_RESTORE!" 2>&1 | tee -a "$log"
          fi
        else
          echo "${NOTE:-[NOTE]} - Skipped restoring $FILE_RESTORE." 2>&1 | tee -a "$log"
        fi
      else
        echo "${ERROR:-[ERROR]} - Backup file $BACKUP_FILE does not exist." 2>&1 | tee -a "$log"
      fi
    done
  fi
}
