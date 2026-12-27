FROM node:24-alpine AS web
WORKDIR /web
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

FROM python:3.12-slim
WORKDIR /app
COPY backend/requirements.txt ./
# The two Windows-only helper packages are not needed here
RUN grep -viE '^(nodejs|msvc)' requirements.txt > r.txt && pip install --no-cache-dir -r r.txt "psycopg[binary]"
COPY backend/app ./backend/app
COPY finder ./finder
COPY --from=web /web/out ./frontend/out
RUN useradd --create-home app && mkdir /data && chown app /data
USER app
ENV IPI_DATA_DIR=/data
VOLUME /data
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--app-dir", "backend", "--host", "0.0.0.0", "--port", "8000"]
