# The CI workflow resolves and records the immutable base image digest.
ARG BASE_IMAGE=python:3.13-alpine
FROM ${BASE_IMAGE}
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
COPY requirements.txt .
RUN apk upgrade --no-cache \
    && python -m pip install --no-cache-dir --upgrade pip==26.3.1 setuptools==84.2.1 \
    && python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip check \
    && python -m pip uninstall -y setuptools pip
COPY src/ ./src/
USER 10001:10001
# This is a local demonstration; CI runs a test-client smoke check with no network.
CMD ["python", "src/vulnerable_app.py"]
