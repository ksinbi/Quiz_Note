
FROM python:3.12-slim

WORKDIR /app

# Nginx 설치
RUN apt-get update && \
    apt-get install -y --no-install-recommends nginx curl && \
    rm -rf /var/lib/apt/lists/*

# Python 의존성 설치
COPY backend/requirements.txt ./backend/requirements.txt
COPY frontend/requirements.txt ./frontend/requirements.txt
COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

# 프로젝트 파일 복사
COPY . .

# 실행 권한 및 기본 Nginx 설정 제거
RUN sed -i 's/\r$//' run.sh && \
    chmod +x run.sh && \
    rm -f /etc/nginx/sites-enabled/default

EXPOSE 10000

CMD ["/bin/sh", "/app/run.sh"]
