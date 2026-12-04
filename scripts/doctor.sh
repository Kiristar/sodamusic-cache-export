#!/usr/bin/env sh
# 本机环境自检：Python 依赖、外部工具、前端构建、汽水音乐缓存
set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT_DIR=$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)
cd "$ROOT_DIR"

if [ -x ".venv/bin/python" ]; then
  PY=".venv/bin/python"
elif command -v python3 >/dev/null 2>&1; then
  PY="python3"
elif command -v python >/dev/null 2>&1; then
  PY="python"
else
  echo "未找到 Python 3，请先安装 Python。"
  exit 1
fi

MISSING=0

echo "== Python =="
if "$PY" -c 'import sys, Crypto, mutagen; print("python", sys.version.split()[0], "| pycryptodome", Crypto.__version__, "| mutagen", mutagen.version_string)'; then
  :
else
  echo "缺少依赖，请执行：$PY -m pip install -r requirements.txt"
  MISSING=1
fi

echo
echo "== 外部工具 =="
for tool in node ffmpeg ffprobe afconvert; do
  path=$(command -v "$tool" 2>/dev/null || true)
  if [ -n "$path" ]; then
    echo "  ok      $tool -> $path"
  else
    echo "  缺少    $tool"
    case "$tool" in
      node|ffmpeg|ffprobe) MISSING=1 ;;
    esac
  fi
done

echo
echo "== 前端构建 =="
if [ -f "src/web/index.html" ]; then
  echo "  ok      src/web/index.html"
else
  echo "  缺少    请执行：cd web && npm install && npm run build:web"
  MISSING=1
fi

echo
echo "== 汽水音乐 App / 缓存 =="
APP="$(find /Applications "$HOME/Applications" -maxdepth 2 \( -name '汽水音乐.app' -o -name 'SodaMusic.app' \) 2>/dev/null | head -1)"
if [ -n "$APP" ]; then
  echo "  ok      App -> $APP"
else
  echo "  缺少    未找到汽水音乐 App（离线解密需要 App 内的 device.node）"
  MISSING=1
fi

CACHE_DIR="$("$PY" -c 'import sys; sys.path.insert(0, "src"); from export_sodamusic_cache import DEFAULT_CACHE_DIR; print(DEFAULT_CACHE_DIR)' 2>/dev/null)"
if [ -n "$CACHE_DIR" ] && [ -d "$CACHE_DIR" ]; then
  echo "  ok      缓存 -> $CACHE_DIR"
else
  echo "  缺少    未找到缓存目录（先启动并播放汽水音乐）"
  MISSING=1
fi

echo
echo "== 缓存索引摘要 =="
"$PY" src/analyze_sodamusic_cache.py 2>&1 | grep -E "Cache directory|Parsed entries|Tracks with local cache" || echo "  分析失败，请查看上方错误"

echo
if [ "$MISSING" -eq 0 ]; then
  echo "环境就绪。"
  exit 0
fi
echo "环境未就绪，请先处理上面标记为“缺少”的项目。"
exit 1
