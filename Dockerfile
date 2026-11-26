
# syntax=docker/dockerfile:1

# ============================================================
# 1. BASE IMAGE & COMMON RUNTIME CONFIGURATION
# ============================================================

ARG PYTHON_IMAGE=python:3.14-slim

FROM ${PYTHON_IMAGE} AS base

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    VIRTUAL_ENV=/opt/venv \
    PATH="/opt/venv/bin:${PATH}" \
    HOME=/tmp

WORKDIR /app

# Install runtime libraries only
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        libmariadb3 \
    && rm -rf /var/lib/apt/lists/*

# Create a dedicated non-root application user
RUN groupadd --system --gid 10001 app \
    && useradd --system \
        --uid 10001 \
        --gid app \
        --no-create-home \
        --home-dir /nonexistent \
        --shell /usr/sbin/nologin \
        --no-log-init \
        app \
    && mkdir -p /opt/venv /app/media \
    && chown app:app /app/media

EXPOSE 8000


# ============================================================
# 2. DEPENDENCIES BUILD STAGE
# ============================================================

FROM base AS dependencies

# Install build dependencies for Python packages
# such as mysqlclient
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        default-libmysqlclient-dev \
        pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Create isolated Python virtual environment
RUN python -m venv "${VIRTUAL_ENV}"

# Copy dependency definitions first
COPY requirements.txt /tmp/requirements.txt

# Install Python dependencies with BuildKit cache
RUN --mount=type=cache,target=/root/.cache/pip \
    python -m pip install \
        --requirement /tmp/requirements.txt


# ============================================================
# 3. PRODUCTION DEPENDENCIES STAGE
# ============================================================

FROM dependencies AS production-dependencies

# Install Gunicorn for production WSGI serving
RUN python -m pip install gunicorn


# ============================================================
# 4. DEVELOPMENT STAGE
# ============================================================

FROM base AS development

# Copy installed Python dependencies
COPY --from=dependencies \
    /opt/venv \
    /opt/venv

# Copy application source code
COPY . /app

# Keep application source owned by root
# while allowing media directory access
RUN chown -R root:root /app \
    && chown app:app /app/media

# Run application as non-root user
USER app:app

# Django development server
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]


# ============================================================
# 5. PRODUCTION STAGE
# ============================================================

FROM base AS production

# Copy production Python environment
COPY --from=production-dependencies \
    /opt/venv \
    /opt/venv

# Copy application source code
COPY . /app

# Keep application source owned by root
# while allowing media directory access
RUN chown -R root:root /app \
    && chown app:app /app/media

# Run application as non-root user
USER app:app

# Production WSGI server
CMD ["gunicorn", "--bind=0.0.0.0:8000", "--workers=3", "--access-logfile=-", "--error-logfile=-", "--graceful-timeout=30", "--timeout=60", "--max-requests=1000", "--max-requests-jitter=100", "config.wsgi:application"]
