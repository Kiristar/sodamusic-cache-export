#!/bin/zsh
# macOS 双击入口：停止本地导出 Web 服务
set -uo pipefail

SCRIPT_DIR="${0:A:h}"

"${SCRIPT_DIR}/stop.sh"
STATUS=$?

if [ -t 0 ]; then
  echo
  read -r "?按回车关闭..."
fi

exit $STATUS
