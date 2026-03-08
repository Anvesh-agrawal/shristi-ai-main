FROM python:3.11-slim

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

# Streamlit config — disable CORS/XSRF for containerized deployment
RUN mkdir -p /root/.streamlit
RUN echo '[server]\nheadless = true\nenableCORS = false\nenableXsrfProtection = false\nport = 8501\naddress = "0.0.0.0"\n' > /root/.streamlit/config.toml

EXPOSE 8501

HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
    CMD curl -f http://localhost:8501/_stcore/health || exit 1

CMD ["streamlit", "run", "app.py"]
