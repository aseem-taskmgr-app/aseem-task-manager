FROM node:22-slim AS fe
WORKDIR /fe
COPY overlay.b64 /fe/
RUN base64 -d overlay.b64 | tar xz && cd frontend && npm ci --no-audit --no-fund && npx vite build

FROM python:3.11-slim
RUN apt-get update && apt-get install -y --no-install-recommends fonts-dejavu-core fonts-noto-core && rm -rf /var/lib/apt/lists/*
WORKDIR /srv
COPY part* /srv/
COPY overlay.b64 /srv/
RUN cat part* | base64 -d > app.zip && python -c "import zipfile; zipfile.ZipFile('app.zip').extractall('.')"
RUN base64 -d overlay.b64 | tar xz backend
RUN rm -rf frontend/dist
COPY --from=fe /fe/frontend/dist /srv/frontend/dist
RUN mkdir -p backend/app/fonts && cp /usr/share/fonts/truetype/dejavu/DejaVuSans.ttf /usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf backend/app/fonts/ && cp /usr/share/fonts/truetype/noto/NotoNaskhArabic-Regular.ttf /usr/share/fonts/truetype/noto/NotoNaskhArabic-Bold.ttf backend/app/fonts/
RUN pip install --no-cache-dir -r backend/requirements.txt psycopg2-binary "psycopg[binary]"
WORKDIR /srv/backend
ENV ATM_DIST=/srv/frontend/dist
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-10000}"]
