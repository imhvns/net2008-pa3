FROM python:3.12-slim

WORKDIR /app

COPY logsum.py .

RUN useradd --create-home --uid 10001 appuser \
    && mkdir -p /out \
    && chown appuser:appuser /out

USER appuser

ENTRYPOINT ["python", "/app/logsum.py"]
