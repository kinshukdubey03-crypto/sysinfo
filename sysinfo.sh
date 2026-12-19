#!/usr/bin/env bash
#
# sysinfo - a small, dependency-light Linux system information tool.
# Works with Bash 4+ and common Linux utilities.
#
set -o nounset
set -o pipefail

readonly SYSINFO_VERSION="1.0.0"
readonly SCRIPT_NAME="${0##*/}"

COLOR=1
if [[ ! -t 1 || -n "${NO_COLOR:-}" ]]; then
  COLOR=0
fi

usage() {
  cat <<EOF
$SCRIPT_NAME $SYSINFO_VERSION - display useful Linux system information

Usage:
  $SCRIPT_NAME [OPTIONS]

Options:
  -h, --help       Show this help and exit
  -v, --version    Show version and exit
      --no-color   Disable colored output

Examples:
  ./$SCRIPT_NAME
  ./$SCRIPT_NAME --no-color

The script reads standard Linux system interfaces and does not require root.
Optional tools (such as lspci and ip) add extra details when installed.
EOF
}

fail() {
  printf '%s: %s\n' "$SCRIPT_NAME" "$*" >&2
  exit 2
}

while (($#)); do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    -v|--version) printf '%s %s\n' "$SCRIPT_NAME" "$VERSION"; exit 0 ;;
    --no-color) COLOR=0 ;;
    --) shift; (($# == 0)) || fail "unexpected positional arguments"; break ;;
    -*) fail "unknown option: $1 (try --help)" ;;
    *) fail "unexpected argument: $1 (try --help)" ;;
  esac
  shift
done

if (( COLOR )); then
  C_TITLE=$'\033[1;36m'
  C_LABEL=$'\033[1m'
  C_RESET=$'\033[0m'
else
  C_TITLE=''
  C_LABEL=''
  C_RESET=''
fi

section() {
  printf '\n%s── %s ──%s\n' "$C_TITLE" "$1" "$C_RESET"
}

item() {
  printf '  %s%-15s%s %s\n' "$C_LABEL" "$1:" "$C_RESET" "${2:-Unknown}"
}

read_os() {
  if [[ -r /etc/os-release ]]; then
    # os-release is a shell-compatible data file supplied by the OS.
    # shellcheck source=/etc/os-release
    . /etc/os-release
    printf '%s' "${PRETTY_NAME:-${NAME:-Unknown Linux}}"
  else
    printf 'Unknown Linux'
  fi
}

read_cpu() {
  if [[ -r /proc/cpuinfo ]]; then
    awk -F: '/^model name[[:space:]]*:/ {sub(/^[[:space:]]+/, "", $2); print $2; exit}' /proc/cpuinfo
  fi
}

read_memory() {
  if [[ -r /proc/meminfo ]]; then
    awk '
      /^MemTotal:/ { total=$2 }
      /^MemAvailable:/ { available=$2 }
      END {
        if (total > 0) {
          used=total-available
          printf "%.1f GiB used / %.1f GiB total", used/1048576, total/1048576
        } else {
          print "Unknown"
        }
      }' /proc/meminfo
  else
    printf 'Unknown'
  fi
}

read_root_disk() {
  if command -v df >/dev/null 2>&1; then
    df -hP / 2>/dev/null | awk 'NR==2 {printf "%s used / %s total (%s)", $3, $2, $5}'
  else
    printf 'Unavailable (df not installed)'
  fi
}

read_uptime() {
  if [[ -r /proc/uptime ]]; then
    awk '{seconds=int($1); days=int(seconds/86400); hours=int((seconds%86400)/3600); minutes=int((seconds%3600)/60);
      if (days) printf "%d days, ", days;
      printf "%d hours, %d minutes", hours, minutes}' /proc/uptime
  elif command -v uptime >/dev/null 2>&1; then
    uptime -p 2>/dev/null || printf 'Unknown'
  else
    printf 'Unknown'
  fi
}

read_ip() {
  if command -v hostname >/dev/null 2>&1; then
    local addresses
    addresses=$(hostname -I 2>/dev/null || true)
    if [[ -n "$addresses" ]]; then
      printf '%s' "$addresses"
      return
    fi
  fi
  if command -v ip >/dev/null 2>&1; then
    ip -brief address 2>/dev/null | awk '$1 != "lo" {print $3}' | paste -sd ' ' -
    return
  fi
  printf 'Unavailable'
}

read_package_manager() {
  local managers=()
  local manager
  for manager in pacman apt dnf yum zypper apk xbps-install emerge; do
    if command -v "$manager" >/dev/null 2>&1; then
      managers+=("$manager")
    fi
  done
  if (("${#managers[@]}")); then
    local IFS=', '
    printf '%s' "${managers[*]}"
  else
    printf 'Not detected'
  fi
}

printf '%s\n' "========================================"
printf '%s  LINUX SYSTEM INFORMATION%s\n' "$C_TITLE" "$C_RESET"
printf '%s\n' "========================================"

section "System"
item "Hostname" "$(hostname 2>/dev/null || printf 'Unknown')"
item "Operating System" "$(read_os)"
item "Kernel" "$(uname -sr 2>/dev/null || printf 'Unknown')"
item "Architecture" "$(uname -m 2>/dev/null || printf 'Unknown')"
item "Uptime" "$(read_uptime)"

section "Hardware"
item "CPU" "$(read_cpu | sed -n '1p')"
item "CPU Cores" "$(getconf _NPROCESSORS_ONLN 2>/dev/null || printf 'Unknown')"
item "Memory" "$(read_memory)"

if command -v lspci >/dev/null 2>&1; then
  gpu=$(lspci 2>/dev/null | awk -F': ' '/VGA compatible controller|3D controller|Display controller/ {print $2; exit}')
  item "Graphics" "${gpu:-Not detected}"
else
  item "Graphics" "Not detected (install pciutils for lspci)"
fi

section "Storage & Network"
item "Root Disk" "$(read_root_disk)"
item "IP Address" "$(read_ip)"
item "Package Manager" "$(read_package_manager)"

printf '\n%s\n' "Information collected without requiring root privileges."
