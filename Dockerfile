FROM node:22-slim AS frontend
WORKDIR /app
COPY frontend/package.json ./
RUN npm install
COPY frontend/ ./
RUN npm run build
FROM python:3.12-slim
WORKDIR /app
COPY backend/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt gunicorn whitenoise
COPY backend/ ./
COPY --from=frontend /app/dist /app/dist
ENV PYTHONUNBUFFERED=1
RUN python manage.py makemigrations shop
CMD ["sh", "-c", "python manage.py migrate && python manage.py seed && gunicorn shop.wsgi:application --bind 0.0.0.0:${PORT:-8000} --workers 1 --threads 1"]
