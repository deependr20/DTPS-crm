#!/bin/bash

# Zoconut Docker Deployment Script for Hostinger VPS
# Server: 72.60.38.30 (Mumbai, India)

set -e

echo "🚀 Starting Zoconut deployment on Hostinger VPS..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
APP_NAME="zoconut"
DOMAIN="dtps.tech"
SERVER_IP="72.60.38.30"
SERVER_USER="root"

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Zoconut Hostinger VPS Deployment    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}📋 Deployment Configuration:${NC}"
echo "  App Name: $APP_NAME"
echo "  Domain: $DOMAIN"
echo "  Server IP: $SERVER_IP"
echo "  Server Location: Mumbai, India"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker is not installed. Installing Docker...${NC}"
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo systemctl start docker
    sudo systemctl enable docker
    rm get-docker.sh
    echo -e "${GREEN}✅ Docker installed successfully${NC}"
fi

# Check if Docker Compose is installed
if ! command -v docker compose &> /dev/null; then
    echo -e "${RED}❌ Docker Compose is not installed. Installing Docker Compose...${NC}"
    sudo apt-get update
    sudo apt-get install -y docker-compose-plugin
    echo -e "${GREEN}✅ Docker Compose installed successfully${NC}"
fi

echo -e "${GREEN}✅ Docker and Docker Compose are ready${NC}"
echo ""

# Check if .env.local exists
if [ ! -f .env.local ]; then
    echo -e "${RED}❌ .env.local file not found!${NC}"
    echo -e "${YELLOW}Creating .env.local from .env...${NC}"
    cp .env .env.local
    echo -e "${GREEN}✅ .env.local created${NC}"
fi

# Stop existing containers
echo -e "${YELLOW}🛑 Stopping existing containers...${NC}"
docker compose down 2>/dev/null || true

# Remove old images (optional, saves space)
echo -e "${YELLOW}🗑️ Cleaning up old images...${NC}"
docker image prune -f || true

# Pull latest code (if using git)
if [ -d .git ]; then
    echo -e "${YELLOW}📥 Pulling latest code...${NC}"
    git pull || echo -e "${YELLOW}⚠️ Git pull skipped${NC}"
fi

# Build new image
echo -e "${YELLOW}🔨 Building Docker image...${NC}"
echo -e "${BLUE}This may take 5-10 minutes...${NC}"
docker compose build --no-cache

# Start services
echo -e "${YELLOW}🚀 Starting services...${NC}"
docker compose up -d

# Wait for services to be ready
echo -e "${YELLOW}⏳ Waiting for services to start (30 seconds)...${NC}"
sleep 30

# Check if services are running
echo -e "${YELLOW}🔍 Checking service status...${NC}"
if docker compose ps | grep -q "Up"; then
    echo -e "${GREEN}✅ Services are running successfully!${NC}"
else
    echo -e "${RED}❌ Some services failed to start. Showing logs:${NC}"
    docker compose logs --tail=50
    exit 1
fi

# Display running containers
echo ""
echo -e "${GREEN}📊 Running containers:${NC}"
docker compose ps

# Test the application
echo ""
echo -e "${YELLOW}🧪 Testing application...${NC}"
if curl -f http://localhost:3000 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Application is responding on port 3000${NC}"
else
    echo -e "${YELLOW}⚠️ Application may still be starting up...${NC}"
fi

# Display logs
echo ""
echo -e "${YELLOW}📝 Recent logs:${NC}"
docker compose logs --tail=30

echo ""
echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   🎉 Deployment Completed!            ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}🌐 Your application is available at:${NC}"
echo -e "${GREEN}   - HTTPS: https://$DOMAIN${NC}"
echo -e "${GREEN}   - HTTP: http://$DOMAIN${NC}"
echo -e "${GREEN}   - Direct IP: http://$SERVER_IP${NC}"
echo ""
echo -e "${YELLOW}📋 Useful commands:${NC}"
echo "  View logs:        docker compose logs -f"
echo "  View app logs:    docker compose logs -f app"
echo "  View nginx logs:  docker compose logs -f nginx"
echo "  Stop services:    docker compose down"
echo "  Restart services: docker compose restart"
echo "  Restart app only: docker compose restart app"
echo "  Update & redeploy: ./deploy-hostinger.sh"
echo ""
echo -e "${BLUE}🔐 SSL Certificate Setup:${NC}"
echo "  If SSL is not working, run: sudo certbot --nginx -d $DOMAIN -d www.$DOMAIN"
echo ""
echo -e "${GREEN}✨ Happy coding!${NC}"

