# Use Python 3.12
FROM python:3.12-slim

# Set working directory
WORKDIR /app

# Prevent Python from generating .pyc files
ENV PYTHONDONTWRITEBYTECODE=1

# Enable immediate log output
ENV PYTHONUNBUFFERED=1

# Copy project configuration
COPY pyproject.toml .

# Copy backend source code
COPY backend/ ./backend/

# Install project dependencies
RUN pip install --no-cache-dir .

# Expose FastAPI port
EXPOSE 8000

# Start backend
CMD ["python", "backend/run.py"]