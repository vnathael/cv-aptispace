FROM python:3.11-slim

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    pandoc \
    make \
    libcairo2 \
    libpango-1.0-0 \
    libpangocairo-1.0-0 \
    libgdk-pixbuf-2.0-0 \
    libffi-dev \
    shared-mime-info \
    fonts-liberation \
    fontconfig \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install WeasyPrint via pip
RUN pip install --no-cache-dir weasyprint

# Set working directory
WORKDIR /cv

# Copy project files
COPY . /cv

# Build the CV by default
CMD ["make", "build"]
