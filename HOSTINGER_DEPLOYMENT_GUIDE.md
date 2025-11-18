# 🚀 Hostinger VPS Deployment Guide

## Server Information
- **IP Address**: `72.60.38.30`
- **OS**: Ubuntu 24.04 LTS
- **Location**: Mumbai, India
- **Domain**: dtps.tech
- **Root Password**: (as shown in Hostinger panel)

---

## 📋 Prerequisites

Before deploying, ensure you have:
1. SSH access to your Hostinger VPS
2. Domain DNS configured to point to `72.60.38.30`
3. Your project files ready to upload

---

## 🔧 Step 1: Initial Server Setup

### Connect to your server via SSH:
```bash
ssh root@72.60.38.30
```

### Update the system:
```bash
apt update && apt upgrade -y
```

### Install required packages:
```bash
# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
systemctl start docker
systemctl enable docker
rm get-docker.sh

# Install Docker Compose
apt-get install -y docker-compose-plugin

# Install Git (if not already installed)
apt-get install -y git

# Install Certbot for SSL
apt-get install -y certbot python3-certbot-nginx
```

---

## 📤 Step 2: Upload Your Project

### Option A: Using Git (Recommended)
```bash
# On your server
cd /root
git clone https://github.com/deependr20/DTPS-crm.git
cd DTPS-crm
```

### Option B: Using SCP from your local machine
```bash
# From your local machine (in the project directory)
scp -r ./* root@72.60.38.30:/root/dtps-app/
```

### Option C: Using rsync (faster for updates)
```bash
# From your local machine
rsync -avz --exclude 'node_modules' --exclude '.git' ./ root@72.60.38.30:/root/dtps-app/
```

---

## 🚀 Step 3: Deploy the Application

### On your server:
```bash
cd /root/DTPS-crm  # or /root/dtps-app if using SCP

# Make the deployment script executable
chmod +x deploy-hostinger.sh

# Run the deployment
./deploy-hostinger.sh
```

The script will:
- ✅ Check and install Docker/Docker Compose if needed
- ✅ Create `.env.local` if it doesn't exist
- ✅ Stop any existing containers
- ✅ Build the Docker image
- ✅ Start all services (app + nginx)
- ✅ Show logs and status

---

## 🔐 Step 4: Setup SSL Certificate

### Get SSL certificate from Let's Encrypt:
```bash
# Stop nginx temporarily
docker compose down nginx

# Get certificate
certbot certonly --standalone -d dtps.tech -d www.dtps.tech

# Start nginx again
docker compose up -d nginx
```

### Auto-renewal setup:
```bash
# Test renewal
certbot renew --dry-run

# Renewal is automatic via cron
```

---

## 🌐 Step 5: Configure DNS

In your domain registrar (or Hostinger DNS panel):

```
Type    Name    Value           TTL
A       @       72.60.38.30     3600
A       www     72.60.38.30     3600
```

Wait 5-30 minutes for DNS propagation.

---

## ✅ Step 6: Verify Deployment

### Check if services are running:
```bash
docker compose ps
```

### Check application logs:
```bash
docker compose logs -f app
```

### Test the application:
```bash
# Test locally on server
curl http://localhost:3000

# Test from outside
curl http://72.60.38.30
curl https://dtps.tech
```

---

## 🔄 Updating Your Application

### Method 1: Using the deployment script
```bash
cd /root/DTPS-crm
git pull  # if using git
./deploy-hostinger.sh
```

### Method 2: Manual update
```bash
cd /root/DTPS-crm
docker compose down
docker compose build --no-cache
docker compose up -d
```

---

## 📊 Monitoring & Maintenance

### View logs:
```bash
# All services
docker compose logs -f

# Just the app
docker compose logs -f app

# Just nginx
docker compose logs -f nginx

# Last 100 lines
docker compose logs --tail=100
```

### Check resource usage:
```bash
docker stats
```

### Restart services:
```bash
# Restart all
docker compose restart

# Restart just the app
docker compose restart app
```

---

## 🐛 Troubleshooting

### Application not starting:
```bash
# Check logs
docker compose logs app

# Check if port 3000 is in use
netstat -tulpn | grep 3000

# Rebuild from scratch
docker compose down
docker system prune -a
./deploy-hostinger.sh
```

### SSL certificate issues:
```bash
# Check certificate
certbot certificates

# Renew manually
certbot renew --force-renewal

# Check nginx config
docker compose exec nginx nginx -t
```

### Out of disk space:
```bash
# Clean up Docker
docker system prune -a --volumes

# Check disk usage
df -h
du -sh /var/lib/docker
```

---

## 🔒 Security Recommendations

1. **Change root password** (if using default from Hostinger)
2. **Setup firewall**:
   ```bash
   ufw allow 22/tcp
   ufw allow 80/tcp
   ufw allow 443/tcp
   ufw enable
   ```
3. **Create non-root user** (optional but recommended)
4. **Setup SSH key authentication** instead of password
5. **Regular backups** of your database and files

---

## 📞 Quick Reference

| Task | Command |
|------|---------|
| Deploy | `./deploy-hostinger.sh` |
| View logs | `docker compose logs -f` |
| Restart | `docker compose restart` |
| Stop | `docker compose down` |
| Start | `docker compose up -d` |
| Update | `git pull && ./deploy-hostinger.sh` |

---

## 🎯 Next Steps

1. ✅ Deploy the application
2. ✅ Setup SSL certificate
3. ✅ Configure DNS
4. ✅ Test all functionality
5. ✅ Setup monitoring (optional)
6. ✅ Configure backups (optional)

---

**Need help?** Check the logs first: `docker compose logs -f`

