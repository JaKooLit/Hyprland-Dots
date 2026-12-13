#!/usr/bin/env bash

# Generate Lua hardware defaults without forcing the discrete GPU on hybrid systems.
detect_install_hardware() {
  local log="$1"
  local graphics
  INSTALL_VM=false
  INSTALL_SOFTWARE_CURSOR=false
  INSTALL_NIXOS=false

  if systemd-detect-virt --quiet --vm; then
    INSTALL_VM=true
    INSTALL_SOFTWARE_CURSOR=true
    printf '%s Virtual machine detected. Using software cursor settings.\n' "$INFO" | tee -a "$log"
  fi

  if command -v lspci >/dev/null 2>&1; then
    if graphics=$(LC_ALL=C lspci -nn | grep -E '\[03(00|02|80)\]'); then
      if [[ "$graphics" == *'[10de:'* ]] && ! grep -vF '[10de:' <<<"$graphics" >/dev/null; then
        INSTALL_SOFTWARE_CURSOR=true
        printf '%s NVIDIA is the only detected display vendor. Using software cursor settings.\n' "$INFO" | tee -a "$log"
      fi
    fi
  fi

  if grep -Eq '^ID="?nixos"?$' /etc/os-release; then
    INSTALL_NIXOS=true
  fi
}
