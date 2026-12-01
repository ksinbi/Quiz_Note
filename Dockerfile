
FROM python:3.12-slim

WORKDIR /app

# Nginx 설치
RUN apt-get update && \
    apt-get install -y --no-install-recommends nginx && \
    rm -rf /var/lib/apt/lists/*

COPY backend/requirements.txt ./backend/requirements.txt
COPY frontend/requirements.txt ./frontend/requirements.txt
COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN sed -i 's/\r$//' run.sh && chmod +x run.sh
RUN rm -f /etc/nginx/sites-enabled/default

EXPOSE 8501

CMD ["/bin/sh", "/app/run.sh"]
