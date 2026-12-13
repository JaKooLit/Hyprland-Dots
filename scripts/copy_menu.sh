#!/usr/bin/env bash

# show_copy_menu
# Arguments:
#   $1 - express_supported flag (1 if available, 0 otherwise)
#   $2 - allow_repo_update flag (defaults to 1)
# Sets global COPY_MENU_CHOICE to one of: install, upgrade, express, update, quit
show_copy_menu() {
  local express_supported="${1:-0}"
  local allow_repo_update="${2:-1}"
  local menu_title="      KooL's Hyprland Dotfiles      "
  local prompt="Select what you would like to do:"

  local install_tag="Install"
  local upgrade_tag="Upgrade"
  local express_tag="Express"
  local update_tag="Update"
  local quit_tag="Quit"

  local install_desc="Fresh copy"
  local upgrade_desc="Backups + prompts"
  local express_desc="Skips restores & wallpapers"
  local update_desc="Stash + git pull"
  local quit_desc="Exit without changes"

  local choice=""
  local quit_number=4
  local menu_options=("$install_tag" "$install_desc" "$upgrade_tag" "$upgrade_desc" "$express_tag" "$express_desc")
  if [ "$allow_repo_update" -eq 1 ]; then
    quit_number=5
    menu_options+=("$update_tag" "$update_desc")
  fi
  menu_options+=("$quit_tag" "$quit_desc")

  run_basic_menu() {
    local text_choice
    while true; do
      printf "\n%s\n" "$menu_title"
      printf "%s\n" "$prompt"
      printf "  1) Install - %s\n" "$install_desc"
      printf "  2) Upgrade - %s\n" "$upgrade_desc"
      if [ "$express_supported" -eq 1 ]; then
        printf "  3) Express - %s\n" "$express_desc"
      else
        printf "  3) Express - %s (disabled)\n" "$express_desc"
      fi
      if [ "$allow_repo_update" -eq 1 ]; then
        printf "  4) Update  - %s\n" "$update_desc"
      fi
      printf "  %s) Quit    - %s\n" "$quit_number" "$quit_desc"
      printf "Enter choice [1-%s]: " "$quit_number"
      if ! read -r text_choice || [ "$text_choice" = "$quit_number" ]; then
        choice="$quit_tag"
        break
      fi
      case "$text_choice" in
      1) choice="$install_tag"; break ;;
      2) choice="$upgrade_tag"; break ;;
      3)
        if [ "$express_supported" -eq 1 ]; then
          choice="$express_tag"
          break
        else
          echo "Express is disabled on this system."
        fi
        ;;
      4) choice="$update_tag"; break ;;
      *) printf 'Invalid selection. Please choose 1-%s.\n' "$quit_number" ;;
      esac
    done
  }

  if [ "$COPY_TUI_BACKEND" = "basic" ]; then
    run_basic_menu
    COPY_MENU_CHOICE="$choice"
    return 0
  fi

  # Fallback to whiptail if present
  if command -v whiptail >/dev/null 2>&1; then
    if ! choice=$(whiptail --title "$menu_title" --menu "$prompt" 17 60 8 \
      "${menu_options[@]}" 3>&1 1>&2 2>&3); then
      COPY_MENU_CHOICE="quit"
      return 1
    fi
  else
    # Plain-text fallback
    run_basic_menu
  fi

  # shellcheck disable=SC2034  # used by parent script after sourcing this file
  COPY_MENU_CHOICE="$choice"
}
