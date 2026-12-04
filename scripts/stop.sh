#!/usr/bin/env sh
# 停止本地导出 Web 服务（默认端口 8765，可用 SODAMUSIC_EXPORT_PORT 覆盖）
set -eu

PORT="${SODAMUSIC_EXPORT_PORT:-8765}"

if ! command -v lsof >/dev/null 2>&1; then
  echo "未找到 lsof，无法按端口查找服务；请手动结束占用 $PORT 的进程。" >&2
  exit 1
fi

PIDS="$(lsof -nP -iTCP:"$PORT" -sTCP:LISTEN -t 2>/dev/null || true)"
if [ -z "$PIDS" ]; then
  echo "端口 ${PORT} 上没有在运行的导出服务。"
  exit 0
fi

PID_TEXT="$(echo ${PIDS})"
echo "正在停止导出服务（PID: ${PID_TEXT}，端口 ${PORT}）..."
kill $PIDS 2>/dev/null || true

i=0
while [ "$i" -lt 10 ]; do
  sleep 0.3
  if ! lsof -nP -iTCP:"$PORT" -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo "已停止。"
    exit 0
  fi
  i=$((i + 1))
done

echo "服务未结束，改用强制停止..." >&2
kill -9 $PIDS 2>/dev/null || true
sleep 0.5
if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN -t >/dev/null 2>&1; then
  echo "停止失败，请检查是否有其他程序占用 ${PORT}。" >&2
  exit 1
fi
echo "已停止。"
