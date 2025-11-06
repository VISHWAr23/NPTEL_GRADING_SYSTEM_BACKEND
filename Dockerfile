FROM python:3.11-bullseye

# Install system dependencies needed to build and run numpy/pandas/matplotlib/reportlab
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
     && apt-get install -y --no-install-recommends \
         apt-utils \
         ca-certificates \
         gnupg \
         dirmngr \
         build-essential \
         gcc \
         gfortran \
         libatlas-base-dev \
         libopenblas-dev \
         liblapack-dev \
         libfreetype6-dev \
         libpng-dev \
         libjpeg-dev \
         zlib1g-dev \
         pkg-config \
         libxml2-dev \
         libxslt1-dev \
         libffi-dev \
         wget \
     || (apt-get update --fix-missing && apt-get install -y --no-install-recommends \
         build-essential \
         gcc \
         gfortran \
         libatlas-base-dev \
         libopenblas-dev \
         liblapack-dev \
         libfreetype6-dev \
         libpng-dev \
         libjpeg-dev \
         zlib1g-dev \
         pkg-config \
         libxml2-dev \
         libxslt1-dev \
         libffi-dev \
         wget) \
     && rm -rf /var/lib/apt/lists/*

# Create app directory
WORKDIR /app

# Copy dependency files first for better caching
COPY requirements.txt /app/requirements.txt

# Upgrade pip and install wheel first, then install requirements
RUN python -m pip install --upgrade pip setuptools wheel \
    && python -m pip install --no-cache-dir numpy==1.25.2 \
    && python -m pip install --no-cache-dir -r requirements.txt

# Copy app source
COPY . /app

# Expose the port (Render sets $PORT at runtime)
EXPOSE 8000

# Default PORT for local docker run
ENV PORT=8000

# Use gunicorn to serve the Flask app and bind to the PORT environment variable
# Use sh -c so the ${PORT} env var is expanded at container runtime
CMD ["sh", "-c", "gunicorn app:app --workers 3 --bind 0.0.0.0:${PORT}"]
