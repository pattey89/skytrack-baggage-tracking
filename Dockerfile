# Stage 1: Builder
FROM python:3.12-alpine AS builder

RUN apk upgrade --no-cache

WORKDIR /app

COPY requirements.txt .

RUN python -m pip install --no-cache-dir --upgrade pip

RUN python -m venv --without-pip /opt/venv

RUN python -m pip --python /opt/venv install \
    --no-cache-dir -r requirements.txt


# Stage 2: Runtime
FROM python:3.12-alpine AS runtime

RUN apk upgrade --no-cache

WORKDIR /app

# Remove unnecessary package installation tools
RUN python -m pip uninstall -y pip \
    && rm -rf /usr/local/lib/python3.12/ensurepip

# Copy application dependencies from builder
COPY --from=builder /opt/venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"

# Copy application and dashboard files
COPY app.py .
COPY templates/ ./templates/
COPY static/ ./static/

# Create non-root user
RUN addgroup -S appgroup \
    && adduser -S -H -G appgroup appuser

USER appuser

EXPOSE 5000

CMD ["python", "app.py"]