#!/usr/bin/env bash
# Mac の現状スナップショットを取る（読み取り専用、設定は変更しない）。
# スペック・メモリ/スワップ・CPU/メモリ上位プロセス・ログイン項目・
# サードパーティ常駐・電源設定・直近のスリープ/復帰ログを 1 ファイルにまとめる。
#
# Usage: perf/snapshot.sh [出力先]
#   出力先の既定値: ~/perf-logs/snapshot-YYYYmmdd-HHMMSS.txt
#   実行後、結果はクリップボードにもコピーされる。
set -euo pipefail

out="${1:-$HOME/perf-logs/snapshot-$(date +%Y%m%d-%H%M%S).txt}"
mkdir -p "$(dirname "$out")"

section() { printf '\n## %s\n' "$1"; }

{
  section "HW"
  system_profiler SPHardwareDataType | grep -E "Model Name|Model Identifier|Chip|Processor|Cores|Memory" || true

  section "OS"
  sw_vers
  uptime

  section "Memory"
  sysctl vm.swapusage
  memory_pressure | tail -1 || true

  section "Disk"
  df -h /

  # top -l 2 の 2 回目のサンプルが実際の CPU 使用率になる
  section "Top CPU"
  top -l 2 -s 1 -o cpu -n 15 -stats pid,command,cpu,mem | tail -16

  section "Top MEM"
  top -l 1 -o mem -n 15 -stats pid,command,cpu,mem | tail -16

  section "Login items"
  osascript -e 'tell application "System Events" to get the name of every login item' 2>&1 || true

  section "LaunchAgents/Daemons (3rd party)"
  ls ~/Library/LaunchAgents /Library/LaunchAgents /Library/LaunchDaemons 2>/dev/null || true

  section "Running non-Apple agents"
  launchctl list | awk 'NR>1 && $3 !~ /^com\.apple/ {print $3}'

  section "Power settings"
  pmset -g

  section "Sleep/Wake (recent)"
  # 行頭が "YYYY-MM-DD HH:MM:SS +ZZZZ <Type>" の形式のイベント行だけ拾う（長い Wake Requests 行は除外）
  pmset -g log | grep -E "^[0-9-]+ [0-9:]+ [+-][0-9]+ (Sleep|Wake|DarkWake) " | grep -v "Wake Requests" | tail -15 || true
} >"$out" 2>&1

pbcopy <"$out"
echo "saved: $out (copied to clipboard)"
