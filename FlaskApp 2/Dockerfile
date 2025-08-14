# Dockerfile for Flask App
FROM python:3.10-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    netcat-openbsd \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt /app/
RUN pip install --no-cache-dir -r requirements.txt

COPY . /app

RUN chmod +x entrypoint.sh

EXPOSE 5000

ENTRYPOINT ["/bin/sh", "entrypoint.sh"]
