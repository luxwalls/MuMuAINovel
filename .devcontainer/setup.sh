#!/usr/bin/env bash
# MuMuAINovel — Codespace bootstrap
# Composes the app (prebuilt image, embedding model included) + Postgres.
set -euo pipefail

cd "$(dirname "$0")/.."

# Create .env if missing so compose variable defaults apply cleanly.
if [ ! -f .env ]; then
  cp backend/.env.example .env
fi

echo "==> Pulling images and starting MuMuAINovel..."
docker compose -f docker-compose.yml -f docker-compose.codespace.yml up -d

echo "==> Waiting for the app to become healthy..."
for i in $(seq 1 60); do
  if curl -fsS http://localhost:8000/health >/dev/null 2>&1; then
    echo "==> MuMuAINovel is up: http://localhost:8000"
    exit 0
  fi
  sleep 5
done

echo "(!) App did not report healthy in 5 minutes; check: docker compose logs"
exit 1
