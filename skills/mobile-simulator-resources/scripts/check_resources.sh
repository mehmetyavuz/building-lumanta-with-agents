#!/usr/bin/env bash
# Decides whether the machine has room for one more iOS simulator or Android emulator.
# Prints the measurements and a verdict; exits 0 if a new device may be booted, 1 if not.
# Thresholds can be overridden: MIN_FREE_MEM_PCT, MAX_LOAD, MAX_DEVICES.
set -u

os=$(uname -s)

if [ "$os" = "Darwin" ]; then
  ram_bytes=$(sysctl -n hw.memsize)
  ncpu=$(sysctl -n hw.ncpu)
  load1=$(sysctl -n vm.loadavg | awk '{print $2}')
  free_pct=$(memory_pressure 2>/dev/null | awk -F': ' '/free percentage/ {gsub("%","",$2); print $2}')
else
  ram_bytes=$(awk '/MemTotal/ {print $2 * 1024}' /proc/meminfo)
  ncpu=$(nproc)
  load1=$(awk '{print $1}' /proc/loadavg)
  free_pct=$(awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {printf "%d", a * 100 / t}' /proc/meminfo)
fi

ram_gb=$(( ram_bytes / 1024 / 1024 / 1024 ))

# iOS simulators that are booted.
ios_booted=0
if command -v xcrun >/dev/null 2>&1; then
  ios_booted=$(xcrun simctl list devices booted 2>/dev/null | grep -c '(Booted)')
fi

# Android emulators that are running.
adb_bin=$(command -v adb || true)
[ -z "$adb_bin" ] && [ -x "$HOME/Library/Android/sdk/platform-tools/adb" ] && adb_bin="$HOME/Library/Android/sdk/platform-tools/adb"
[ -z "$adb_bin" ] && [ -n "${ANDROID_HOME:-}" ] && [ -x "$ANDROID_HOME/platform-tools/adb" ] && adb_bin="$ANDROID_HOME/platform-tools/adb"
android_running=0
if [ -n "$adb_bin" ]; then
  android_running=$("$adb_bin" devices 2>/dev/null | grep -c '^emulator-')
fi

devices=$(( ios_booted + android_running ))

min_free=${MIN_FREE_MEM_PCT:-25}
max_load=${MAX_LOAD:-$(( ncpu > 2 ? ncpu - 2 : 1 ))}
default_max_devices=$(( ram_gb / 8 )); [ "$default_max_devices" -lt 1 ] && default_max_devices=1
max_devices=${MAX_DEVICES:-$default_max_devices}

ok=1
reasons=()
if [ -z "$free_pct" ]; then
  ok=0; reasons+=("free memory could not be measured")
elif [ "$free_pct" -lt "$min_free" ]; then
  ok=0; reasons+=("free memory ${free_pct}% < ${min_free}%")
fi
if awk -v l="$load1" -v m="$max_load" 'BEGIN {exit !(l >= m)}'; then
  ok=0; reasons+=("1-min load ${load1} >= ${max_load}")
fi
if [ "$devices" -ge "$max_devices" ]; then
  ok=0; reasons+=("${devices} devices running >= limit ${max_devices}")
fi

echo "machine:      ${ram_gb} GB RAM, ${ncpu} cores"
echo "free memory:  ${free_pct:-?}% (need >= ${min_free}%)"
echo "load (1 min): ${load1} (need < ${max_load})"
echo "devices:      ${ios_booted} iOS simulator(s) + ${android_running} Android emulator(s) (need < ${max_devices})"
if [ "$ok" -eq 1 ]; then
  echo "verdict:      OK - a new simulator/emulator may be booted"
  exit 0
fi
joined=$(printf '%s; ' "${reasons[@]}")
echo "verdict:      WAIT - ${joined%; }"
exit 1
