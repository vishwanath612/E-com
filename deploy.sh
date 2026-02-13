#!/bin/bash

# Configuration
REPO_URL="https://github.com/yourusername/ecommerce-repo.git"
APP_DIR="ecommerce-app"
IMAGE_NAME="ecommerce-app"
CONTAINER_NAME="ecommerce-container"

echo "Starting deployment of E-Commerce App..."

# Install Docker if not already installed
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    sudo apt-get update
    sudo apt-get install -y docker.io
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker $USER
fi

# Install Git if not already installed
if ! command -v git &> /dev/null; then
    echo "Installing Git..."
    sudo apt-get update
    sudo apt-get install -y git
fi

# Clone or pull the repository
if [ -d "$APP_DIR" ]; then
    echo "Updating existing repository..."
    cd "$APP_DIR"
    git pull origin main
else
    echo "Cloning repository..."
    git clone "$REPO_URL" "$APP_DIR"
    cd "$APP_DIR"
fi

# Build the Docker image
echo "Building Docker image..."
sudo docker build -t "$IMAGE_NAME" .

# Stop and remove existing container (ignore errors if not running)
echo "Stopping and removing existing container..."
sudo docker stop "$CONTAINER_NAME" 2>/dev/null || true
sudo docker rm "$CONTAINER_NAME" 2>/dev/null || true

# Also kill any container using port 80 (from old deployments)
OLD_CONTAINER=$(sudo docker ps -q --filter "publish=80" 2>/dev/null)
if [ -n "$OLD_CONTAINER" ]; then
    echo "Removing old container using port 80..."
    sudo docker stop "$OLD_CONTAINER" || true
    sudo docker rm "$OLD_CONTAINER" || true
fi

# Run the new container
echo "Starting new container..."
sudo docker run -d --name "$CONTAINER_NAME" -p 80:80 "$IMAGE_NAME"

echo "Deployment completed successfully!"
echo "Your e-commerce app is now running on port 80"
echo "Check status with: sudo docker ps"
echo "View logs with: sudo docker logs $CONTAINER_NAME"
