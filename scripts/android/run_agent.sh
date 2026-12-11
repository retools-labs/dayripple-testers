#!/usr/bin/env bash
# Runs inside android-emulator-runner once the emulator is up: checks that
# blocked hosts are unreachable, applies the persona's phone settings,
# installs the app and hands the emulator to Claude Code. The agent's output
# goes to results/ (encrypted later), never to the public log.
set -uo pipefail
adb wait-for-device
mkdir -p "results/$PERSONA"
# 1. Blocked hosts must not resolve to a real IP from inside the emulator
for h in $BLOCK_HOSTS; do
  ip=$(adb shell ping -c 1 -W 2 "$h" 2>&1 | head -1 | grep -oE '\(([0-9]{1,3}\.){3}[0-9]{1,3}\)' | tr -d '()')
  case "$ip" in ""|0.0.0.0|127.*) ;; *) echo "$h reachable from the emulator ($ip): aborting"; exit 1 ;; esac
done
# 2. Phone language (the emulator boots in en-US; google_apis images allow adb root)
if [ "$(adb shell getprop persist.sys.locale | tr -d '\r')" != "$LOCALE" ]; then
  adb root >/dev/null 2>&1; sleep 3; adb wait-for-device
  adb shell "setprop persist.sys.locale $LOCALE; setprop ctl.restart zygote"; sleep 10; adb wait-for-device
  for i in $(seq 1 60); do [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ] && break; sleep 3; done
fi
# Navigation mode
if [ "${NAV_MODE:-}" = "three" ]; then
  echo "Navigation mode: $NAV_MODE"
  adb shell cmd overlay enable-exclusive --category com.android.internal.systemui.navbar.threebutton >/dev/null 2>&1 || adb shell cmd overlay enable com.android.internal.systemui.navbar.threebutton >/dev/null 2>&1
  sleep 3
elif [ "${NAV_MODE:-}" = "gesture" ]; then
  echo "Navigation mode: $NAV_MODE"
  adb shell cmd overlay enable-exclusive --category com.android.internal.systemui.navbar.gestural >/dev/null 2>&1 || adb shell cmd overlay enable com.android.internal.systemui.navbar.gestural >/dev/null 2>&1
  sleep 3
fi
# 3. App + persona settings. The package inside the APK wins over app_id
# (which may be the iOS bundle id)
AAPT2=$(ls "${ANDROID_HOME:-/usr/local/lib/android/sdk}"/build-tools/*/aapt2 2>/dev/null | sort -V | tail -1)
PKG=$([ -n "$AAPT2" ] && "$AAPT2" dump packagename app.apk 2>/dev/null | tr -d '\r')
if [ -n "$PKG" ] && [ "$PKG" != "$APP_ID" ]; then echo "Package read from the APK (differs from app_id)"; APP_ID=$PKG; fi
export APP_ID
adb install -r -g app.apk || adb install -r app.apk
adb shell settings put system font_scale "${FONT_SCALE:-1.0}"
[ "${THEME:-light}" = dark ] && adb shell cmd uimode night yes
adb emu geo fix "${GEO#*,}" "${GEO%,*}" >/dev/null 2>&1   # longitude first
settle_gms() {
  local log_dir="results/$PERSONA/device_logs" started_at elapsed pid last_pid="" stable_checks=0 pid_changes=0 result=timeout
  mkdir -p "$log_dir"
  started_at=$(date +%s)

  if [ "${GMS_SETTLE:-true}" = false ]; then
    result=skipped
  else
    while [ $(($(date +%s) - started_at)) -lt 300 ]; do
      pid=$(adb shell pidof com.google.android.gms.persistent 2>/dev/null | tr -d '\r' | awk '{print $1}')
      if [ -z "$pid" ]; then
        pid=$(adb shell ps -A 2>/dev/null | grep 'com.google.android.gms.persistent' | awk 'NR == 1 {print $2}' | tr -d '\r')
      fi

      if [ -n "$pid" ] && [ "$pid" = "$last_pid" ]; then
        stable_checks=$((stable_checks + 1))
        [ "$stable_checks" -ge 40 ] && { result=stable; break; }
      else
        [ -n "$last_pid" ] && pid_changes=$((pid_changes + 1))
        stable_checks=0
      fi
      last_pid=$pid
      sleep 3
    done
  fi

  elapsed=$(($(date +%s) - started_at))
  [ "$result" = timeout ] && echo "WARNING: GMS settle timed out after ${elapsed}s; starting app anyway"
  printf 'result=%s\nwait_seconds=%s\nlast_pid=%s\npid_changes=%s\n' \
    "$result" "$elapsed" "$last_pid" "$pid_changes" > "$log_dir/gms_settle.txt"
}
settle_gms || true
adb shell monkey -p "$APP_ID" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
adb logcat -c; sleep 5
# 4. Optional screen recording, kept in results/ (encrypted like the rest)
REC=""
if [ "${RECORD_VIDEO:-false}" = true ]; then
  adb shell settings put system show_touches 1
  SZ=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1); W=${SZ%x*}; H=${SZ#*x}
  RW=$((W * 2 / 3 / 16 * 16)); RH=$((H * RW / W / 16 * 16))   # 2/3 size, multiples of 16 for the encoder
  rm -f /tmp/stop-rec
  # screenrecord stops at 180 s: chain files until the agent is done
  ( i=0; opt="--size ${RW}x${RH}"
    while [ ! -f /tmp/stop-rec ] && [ $i -lt 40 ]; do
      i=$((i + 1)); t0=$(date +%s)
      adb shell screenrecord $opt --bit-rate 4000000 --time-limit 180 "/sdcard/rec_$(printf %02d $i).mp4"
      [ $(($(date +%s) - t0)) -lt 3 ] && opt=""   # size refused: native size
    done ) &
  REC=$!
fi
# 5. The agent: only the listed tools, nothing else (another model API if llm_base_url is set)
source scripts/llm_env.sh || exit 1
DEVICE_LOG_DIR="results/$PERSONA/device_logs"
mkdir -p "$DEVICE_LOG_DIR"
(
  while true; do
    date +%T
    adb shell dumpsys activity activities 2>&1 | grep -E "mResumedActivity|topResumedActivity" || true
    sleep 10
  done
) >> "$DEVICE_LOG_DIR/top_activity_timeline.txt" 2>&1 &
TOP_ACTIVITY_TIMELINE=$!
claude -p "Read $BRIEF and personas.json, then do the mission until the final report. PERSONA=$PERSONA PLATFORM=android APP_ID=$APP_ID. Device: ${DEVICE}, font scale x${FONT_SCALE:-1.0}, theme ${THEME:-light}, language $LOCALE. Report anything that does not fit this screen (cut text, off-screen buttons, broken layout)." \
  --model "${MODEL:-sonnet}" --max-turns 400 --output-format json \
  --allowedTools "Bash(adb:*),Bash(python3 scripts/android/screen.py:*),Bash(python3 scripts/android/type.py:*),Bash(python3 scripts/android/consent_tap.py:*),Bash(sleep:*),Bash(ls:*),Bash(cat:*),Bash(mkdir:*),Read,Write,Edit" \
  > results/agent-output.json 2> results/agent-errors.txt
CODE=$?
kill "$TOP_ACTIVITY_TIMELINE" 2>/dev/null || true
wait "$TOP_ACTIVITY_TIMELINE" 2>/dev/null || true

adb logcat -b all -d > "$DEVICE_LOG_DIR/logcat_all.txt" 2>&1 || true
grep -E -C1 'am_kill|am_proc_died|am_proc_start|lowmemorykiller|onRenderProcessGone|chromium|AlloShell|ActivityManager.*(kr\.retools\.alloshell)|Process .* has died|ANR' \
  "$DEVICE_LOG_DIR/logcat_all.txt" > "$DEVICE_LOG_DIR/logcat_filtered.txt" || true
if [ -n "$APP_ID" ]; then
  adb shell dumpsys activity exit-info "$APP_ID" > "$DEVICE_LOG_DIR/exit_info.txt" 2>&1 || true
  adb shell dumpsys meminfo "$APP_ID" > "$DEVICE_LOG_DIR/meminfo_end.txt" 2>&1 || true
  adb shell dumpsys activity activities 2>&1 | grep -E "mResumedActivity|topResumedActivity" \
    > "$DEVICE_LOG_DIR/top_activity_end.txt" || true
fi
python3 scripts/agent_status.py results/agent-output.json results/agent-errors.txt "$PERSONA" || true
if [ -n "$REC" ]; then
  touch /tmp/stop-rec; adb shell pkill -INT screenrecord; sleep 4; kill "$REC" 2>/dev/null
  mkdir -p "results/$PERSONA/video"
  for f in $(adb shell ls /sdcard/ | tr -d '\r' | grep '^rec_'); do adb pull "/sdcard/$f" "results/$PERSONA/video/" >/dev/null 2>&1; done
fi
echo "Agent finished (exit $CODE), $(ls "results/$PERSONA" | wc -l) files"
