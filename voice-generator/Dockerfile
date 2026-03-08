FROM python:3.11-slim

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

# Streamlit config
RUN mkdir -p /root/.streamlit
RUN echo '[server]\nheadless = true\nenableCORS = false\nenableXsrfProtection = false\nport = 8505\naddress = "0.0.0.0"\n' > /root/.streamlit/config.toml

EXPOSE 8505

HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
    CMD curl -f http://localhost:8505/_stcore/health || exit 1

CMD ["streamlit", "run", "app.py", "--server.port=8505"]
