# Stage 1: Build stage
FROM python:3.12-slim AS builder

WORKDIR /src

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for layer caching
COPY requirements-prod.txt .

# Install dependencies to /app/.local for portability
RUN pip install --no-cache-dir --prefix=/app/.local -r requirements-prod.txt

# Stage 2: Production stage
FROM python:3.12-slim AS production

WORKDIR /src

# Install runtime dependencies only
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user for security FIRST
RUN useradd --create-home --shell /bin/bash appuser

# Copy installed packages from builder to /app/.local
COPY --from=builder /app/.local /app/.local

# Ensure scripts in .local are usable
ENV PATH=/app/.local/bin:$PATH
ENV PYTHONPATH=/app/.local/lib/python3.12/site-packages

# Copy application code
COPY main.py .
COPY src/ ./src/
COPY alembic/ ./alembic/
COPY alembic.ini .

# Change ownership of app directory
RUN chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# Environment variables (to be overridden at runtime)
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Start the application
CMD ["python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
