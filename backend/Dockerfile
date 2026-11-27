FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN mkdir -p media staticfiles && useradd --create-home app && chown -R app:app /app
USER app
EXPOSE 8000
CMD ["sh","entrypoint.sh"]
