#!/usr/bin/env bash
# スリープ/ロック復帰前後のメモリ・スワップ・CPU を一定間隔で記録する。
# 復帰直後に何が詰まっているか（スワップイン、CPU 上位プロセス）を見るためのもの。
#
# Usage: perf/wake-monitor.sh [間隔秒(既定 2)] [出力先]
#   1. 実行したままスリープ（またはロック）する
#   2. 復帰後 1〜2 分そのまま待ってから Ctrl-C で止める
#   終了時に直近のスリープ/復帰ログを追記し、結果をクリップボードにコピーする。
set -euo pipefail

interval="${1:-2}"
out="${2:-$HOME/perf-logs/wake-$(date +%Y%m%d-%H%M%S).txt}"
mkdir -p "$(dirname "$out")"

finish() {
  {
    printf '\n## Sleep/Wake (recent)\n'
    pmset -g log | grep -E "^[0-9-]+ [0-9:]+ [+-][0-9]+ (Sleep|Wake|DarkWake) " | grep -v "Wake Requests" | tail -10 || true
  } >>"$out" 2>&1
  pbcopy <"$out"
  echo
  echo "saved: $out (copied to clipboard)"
  exit 0
}
trap finish INT TERM

echo "recording every ${interval}s -> $out (Ctrl-C to stop)"
while true; do
  {
    printf '\n=== %s\n' "$(date '+%H:%M:%S')"
    sysctl -n vm.swapusage
    # Pageins/Swapins は累積値。前回との差が復帰時に跳ねていれば、スワップからの読み戻しで詰まっている
    vm_stat | grep -E "Pages free|Pages occupied by compressor|Pageins|Swapins|Swapouts"
    # top は 1 回目のサンプルでは CPU% が出ない（全て 0%）ので 2 回取って後半を使う
    top -l 2 -s 1 -o cpu -n 5 -stats pid,command,cpu,mem | tail -5
  } >>"$out" 2>&1
  sleep "$interval"
done
