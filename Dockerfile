# Stage 1: Build frontend
FROM node:20-alpine AS frontend-builder
WORKDIR /app
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
RUN npm run build

# Stage 2: Python backend
FROM mcr.microsoft.com/playwright/python:v1.47.0-noble

# Install system dependencies (xvfb, docker CLI, etc.)
RUN apt-get update && apt-get install -y --no-install-recommends \
    xvfb \
    docker.io \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy and install python dependencies
COPY backend/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Pre-install playwright firefox browser which is used by invisible-playwright
RUN playwright install firefox

# Copy the built frontend static assets into the backend static directory
COPY --from=frontend-builder /app/dist ./static

# Copy the backend source files
COPY backend/ ./

# Expose port
EXPOSE 8000

# Start backend application
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
