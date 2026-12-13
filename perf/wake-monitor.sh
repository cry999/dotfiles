#!/usr/bin/env bash
# スリープ/ロック復帰前後のメモリ・スワップ・CPU を一定間隔で記録する。
# 復帰直後に何が詰まっているか（スワップイン、CPU 上位プロセス）を見るためのもの。
#
# Usage: perf/wake-monitor.sh [間隔秒(既定 2)] [出力先]
#   1. 実行したままスリープ（またはロック）する。症状を再現するには 30 分以上置く
#   2. 復帰後 1〜2 分そのまま待ってから Ctrl-C で止める
#   終了時に直近のスリープ/復帰ログを追記し、結果をクリップボードにコピーする。
set -euo pipefail

interval="${1:-2}"
out="${2:-$HOME/perf-logs/wake-$(date +%Y%m%d-%H%M%S).txt}"
mkdir -p "$(dirname "$out")"

# "Wake Requests" 行は除外し、Sleep / Wake / DarkWake のイベント行だけ拾う
sleep_wake_log() {
  pmset -g log | grep -E "^[0-9-]+ [0-9:]+ [+-][0-9]+ (Sleep|Wake|DarkWake) +	" | tail -"$1" || true
}

finish() {
  {
    printf '\n## Sleep/Wake (recent)\n'
    sleep_wake_log 10
  } >>"$out" 2>&1
  pbcopy <"$out"
  echo
  echo "saved: $out (copied to clipboard)"
  exit 0
}
trap finish INT TERM

# vm_stat の累積カウンタを取り出す
counter() { vm_stat | awk -v k="$1" -F: '$1 == k { gsub(/[ .]/, "", $2); print $2 }'; }

prev_pagein=$(counter Pageins)
prev_swapin=$(counter Swapins)
prev_swapout=$(counter Swapouts)

echo "recording every ${interval}s -> $out (Ctrl-C to stop)"
while true; do
  pagein=$(counter Pageins)
  swapin=$(counter Swapins)
  swapout=$(counter Swapouts)
  {
    printf '\n=== %s\n' "$(date '+%H:%M:%S')"
    sysctl -n vm.swapusage
    # 前回サンプルからの差分。復帰直後にここが跳ねていれば、スワップからの読み戻しで詰まっている
    printf 'delta: pageins=%d swapins=%d swapouts=%d\n' \
      $((pagein - prev_pagein)) $((swapin - prev_swapin)) $((swapout - prev_swapout))
    vm_stat | grep -E "Pages free|Pages occupied by compressor"
    # top は 1 回目のサンプルの CPU% が常に 0 なので、2 回取って 2 回目を使う
    top -l 2 -s 1 -o cpu -n 5 -stats pid,command,cpu,mem | tail -5
  } >>"$out" 2>&1
  prev_pagein=$pagein prev_swapin=$swapin prev_swapout=$swapout
  sleep "$interval"
done
