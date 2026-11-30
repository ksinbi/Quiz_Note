
#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"
ROOT="$(pwd)"

# 로컬 개발환경에서는 .venv 사용
# Docker 환경에서는 컨테이너의 Python 사용
if [ -x "$ROOT/.venv/bin/python" ]; then
    PY="$ROOT/.venv/bin/python"
else
    PY="python"
fi

# FastAPI 백엔드 실행
"$PY" -m uvicorn backend.main:app \
    --host 127.0.0.1 \
    --port 8000 &

BACKEND_PID=$!

# 종료 시 백엔드 프로세스도 종료
trap 'kill "$BACKEND_PID" 2>/dev/null || true' EXIT

# Streamlit 프런트엔드 실행
cd "$ROOT/frontend"

"$PY" -m streamlit run app.py \
    --server.address 0.0.0.0 \
    --server.port "${PORT:-8501}"
