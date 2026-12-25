FROM python:3.12-slim
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && useradd --create-home --uid 10001 appuser
COPY app.py LICENSE ./
COPY templates ./templates
LABEL org.opencontainers.image.source="https://github.com/atulkamble/aws-bedrock-ai-chatbot" org.opencontainers.image.licenses="LicenseRef-NonCommercialEducational"
USER appuser
EXPOSE 5000
CMD ["gunicorn","--workers","2","--timeout","120","--bind","0.0.0.0:5000","app:app"]
