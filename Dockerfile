# The CI workflow resolves and records the immutable base image digest.
ARG BASE_IMAGE=python:3.13-alpine
FROM ${BASE_IMAGE}
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade -r requirements.txt
COPY src/ ./src/
USER 10001:10001
# This is a local demonstration; CI runs a test-client smoke check with no network.
CMD ["python", "src/vulnerable_app.py"]
