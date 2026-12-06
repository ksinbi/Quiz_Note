
#!/bin/sh

set -eu

cd /app

PORT="${PORT:-10000}"
STREAMLIT_PORT=8502

echo "=== Starting Quiz Note ==="
echo "Render PORT: $PORT"

# 1. FastAPI 실행
python -m uvicorn backend.main:app \
    --host 127.0.0.1 \
    --port 8000 &

BACKEND_PID=$!

# 2. Streamlit 실행
python -m streamlit run frontend/app.py \
    --server.address 127.0.0.1 \
    --server.port "$STREAMLIT_PORT" \
    --server.headless true &

STREAMLIT_PID=$!

# 3. Nginx 설정
cat > /etc/nginx/conf.d/default.conf <<EOF
map \$http_upgrade \$connection_upgrade {
    default upgrade;
    '' close;
}

server {
    listen 0.0.0.0:${PORT};
    server_name _;

    # 업로드 용량 제한 없음 (Nginx 기본값은 1MB)
    client_max_body_size 0;
    proxy_request_buffering off;

    location = /notion/oauth/callback {
        proxy_pass http://127.0.0.1:8000/notion/oauth/callback;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }

    location / {
        proxy_pass http://127.0.0.1:${STREAMLIT_PORT};
        proxy_http_version 1.1;

        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection \$connection_upgrade;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;

        proxy_read_timeout 86400;
        proxy_buffering off;
    }
}
EOF

# 4. Nginx 설정 검사
echo "=== Checking Nginx configuration ==="
nginx -t

# 5. Nginx 실행
echo "=== Starting Nginx on port $PORT ==="
nginx -g 'daemon off;' &

NGINX_PID=$!

# 6. 종료 처리
cleanup() {
    kill "$NGINX_PID" "$STREAMLIT_PID" "$BACKEND_PID" 2>/dev/null || true
}

trap cleanup EXIT INT TERM

wait "$NGINX_PID"
