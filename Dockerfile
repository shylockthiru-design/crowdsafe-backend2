# Use a Python 3.10 and Node.js combined environment
FROM ubuntu:22.04

# Prevent interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Install System Dependencies (OpenCV requires libgl1 and libglib2.0-0)
RUN apt-get update && apt-get install -y \
    curl \
    python3 \
    python3-pip \
    libgl1-mesa-glx \
    libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js 18
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Set working directory to app root
WORKDIR /app

# 1. Install Python AI Model dependencies
COPY ai-model/requirements.txt ./ai-model/
RUN pip3 install --no-cache-dir -r ai-model/requirements.txt || true

# 2. Install Node.js Backend dependencies
COPY backend/package*.json ./backend/
WORKDIR /app/backend
RUN npm install

# 3. Copy the rest of the application source code
WORKDIR /app
COPY ai-model/ ./ai-model/
COPY backend/ ./backend/

# Ensure uploads directory exists
RUN mkdir -p uploads

# Set Environment variables
ENV PORT=3001
ENV NODE_ENV=production

# Expose the API port
EXPOSE 3001

# Start the Node.js backend
WORKDIR /app/backend
CMD ["npm", "start"]
