FROM python:3.11-slim
WORKDIR /srv
COPY app.zip /srv/app.zip
RUN python -c "import zipfile; zipfile.ZipFile('app.zip').extractall('.')"
RUN pip install --no-cache-dir -r backend/requirements.txt psycopg2-binary
WORKDIR /srv/backend
ENV ATM_DIST=/srv/frontend/dist
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-10000}"]
