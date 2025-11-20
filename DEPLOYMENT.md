# Deployment Guide

## Overview

This guide covers deploying Infrastructure Insight across multiple VMs in a production or staging environment.

---

## Architecture Overview

```
┌─────────────────┐
│ Load Balancer VM│  10.0.0.5 (HAProxy)
└────────┬────────┘
         │
    ┌────┴────┐
    ▼         ▼
┌──────────┐ ┌──────────┐
│Web VM #1 │ │Web VM #2 │  10.0.0.10, 10.0.0.11
└────┬─────┘ └────┬─────┘
     └──────┬─────┘
            ▼
     ┌──────────┐
     │ App VM   │          10.0.0.15
     └──────────┘
            ▲
            │
     ┌──────────┐
     │Backup VM │          10.0.0.20
     └──────────┘
```

---

## VM Requirements

### Minimum Specifications

| VM Role | CPU | RAM | Disk | OS |
|---------|-----|-----|------|-----|
| Load Balancer | 1 core | 512MB | 10GB | Ubuntu 20.04+ |
| Web Server 1 | 1 core | 1GB | 10GB | Ubuntu 20.04+ |
| Web Server 2 | 1 core | 1GB | 10GB | Ubuntu 20.04+ |
| App Server | 2 cores | 2GB | 20GB | Ubuntu 20.04+ |
| Backup Server | 2 cores | 2GB | 100GB | Ubuntu 20.04+ |

### Network Requirements

- All VMs in same subnet or with direct connectivity
- Open ports between VMs (firewall rules below)
- SSH access for deployment and management

---

## Step-by-Step Deployment

### 1. Prepare All VMs

Run on **each VM**:

```bash
# Update system
sudo apt-get update && sudo apt-get upgrade -y

# Install Docker
git clone <your-repo-url> /opt/infrastructure-insight
cd /opt/infrastructure-insight
chmod +x scripts/install_docker.sh
./scripts/install_docker.sh

# Log out and back in for group changes
exit
```

Re-SSH into each VM after installation.

### 2. Configure Firewall Rules

#### Load Balancer VM (10.0.0.5)

```bash
cd /opt/infrastructure-insight
sudo ./scripts/configure_firewall.sh

# Additional rule: allow traffic from anywhere to port 80
sudo ufw allow from any to any port 80 proto tcp
sudo ufw reload
```

#### Web Server VMs (10.0.0.10, 10.0.0.11)

```bash
cd /opt/infrastructure-insight
sudo ./scripts/configure_firewall.sh

# Allow traffic from load balancer
sudo ufw allow from 10.0.0.5 to any port 80 proto tcp
sudo ufw reload
```

#### App Server VM (10.0.0.15)

```bash
cd /opt/infrastructure-insight
sudo ./scripts/configure_firewall.sh

# Allow traffic from web servers
sudo ufw allow from 10.0.0.10 to any port 3000 proto tcp
sudo ufw allow from 10.0.0.11 to any port 3000 proto tcp
sudo ufw reload
```

#### Backup Server VM (10.0.0.20)

```bash
cd /opt/infrastructure-insight

# Basic firewall (SSH only)
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw enable
```

### 3. Deploy Containers

#### App Server (10.0.0.15)

```bash
cd /opt/infrastructure-insight

# Create docker-compose override for app-only
cat > docker-compose.override.yml <<EOF
version: '3.9'
services:
  app-server:
    ports:
      - "3000:3000"
  web-server-1:
    deploy:
      replicas: 0
  web-server-2:
    deploy:
      replicas: 0
  load-balancer:
    deploy:
      replicas: 0
  netdata:
    ports:
      - "19999:19999"
EOF

docker compose up -d app-server netdata
```

#### Web Server 1 (10.0.0.10)

```bash
cd /opt/infrastructure-insight

# Update nginx1.conf to point to app server IP
sudo sed -i 's/app-server:3000/10.0.0.15:3000/g' configs/nginx/nginx1.conf

# Create override file
cat > docker-compose.override.yml <<EOF
version: '3.9'
services:
  web-server-1:
    ports:
      - "80:80"
  app-server:
    deploy:
      replicas: 0
  web-server-2:
    deploy:
      replicas: 0
  load-balancer:
    deploy:
      replicas: 0
  netdata:
    deploy:
      replicas: 0
EOF

docker compose up -d web-server-1
```

#### Web Server 2 (10.0.0.11)

```bash
cd /opt/infrastructure-insight

# Update nginx2.conf to point to app server IP
sudo sed -i 's/app-server:3000/10.0.0.15:3000/g' configs/nginx/nginx2.conf

# Create override file
cat > docker-compose.override.yml <<EOF
version: '3.9'
services:
  web-server-2:
    ports:
      - "80:80"
  app-server:
    deploy:
      replicas: 0
  web-server-1:
    deploy:
      replicas: 0
  load-balancer:
    deploy:
      replicas: 0
  netdata:
    deploy:
      replicas: 0
EOF

docker compose up -d web-server-2
```

#### Load Balancer (10.0.0.5)

```bash
cd /opt/infrastructure-insight

# Update haproxy.cfg to use actual IPs
sudo sed -i 's/web-server-1:80/10.0.0.10:80/g' configs/haproxy/haproxy.cfg
sudo sed -i 's/web-server-2:80/10.0.0.11:80/g' configs/haproxy/haproxy.cfg

# Create override file
cat > docker-compose.override.yml <<EOF
version: '3.9'
services:
  load-balancer:
    ports:
      - "80:80"
      - "8404:8404"
  app-server:
    deploy:
      replicas: 0
  web-server-1:
    deploy:
      replicas: 0
  web-server-2:
    deploy:
      replicas: 0
  netdata:
    deploy:
      replicas: 0
EOF

docker compose up -d load-balancer
```

### 4. Configure Backup Server (10.0.0.20)

```bash
cd /opt/infrastructure-insight

# Set up SSH keys for passwordless access
ssh-keygen -t rsa -b 4096 -f ~/.ssh/backup_key -N ""
ssh-copy-id -i ~/.ssh/backup_key.pub devops@10.0.0.15

# Test backup manually
./scripts/backup/backup.sh devops@10.0.0.15:/ /backups/app-server

# Set up cron
crontab -e
# Add:
# 0 3 * * 0 /opt/infrastructure-insight/scripts/backup/backup.sh devops@10.0.0.15:/ /backups/app-server >> /var/log/backup.log 2>&1
```

---

## Verification

### 1. Test App Server

```bash
curl http://10.0.0.15:3000/api/metrics
```

### 2. Test Web Servers

```bash
curl http://10.0.0.10/health
curl http://10.0.0.11/health
curl http://10.0.0.10/api/metrics
curl http://10.0.0.11/api/metrics
```

### 3. Test Load Balancer

```bash
# From external machine
curl http://<load-balancer-public-ip>/health
curl http://<load-balancer-public-ip>/api/metrics

# Check stats
curl http://<load-balancer-public-ip>:8404/stats
```

### 4. Test Load Distribution

```bash
for i in {1..20}; do
  curl -s http://<load-balancer-public-ip>/health
  echo ""
done
```

You should see alternating responses from web-server-1 and web-server-2.

---

## Monitoring

### HAProxy Stats

Access HAProxy stats dashboard:
```
http://<load-balancer-ip>:8404/stats
```

### Netdata Dashboard

Access Netdata on app server:
```
http://<app-server-ip>:19999
```

### Container Health

On each VM:
```bash
docker compose ps
docker compose logs -f
```

---

## Maintenance

### Update Application Code

```bash
# On app server
cd /opt/infrastructure-insight
git pull
docker compose up -d --build app-server
```

### Rolling Web Server Updates

```bash
# Update web-server-1 first
ssh 10.0.0.10
cd /opt/infrastructure-insight
git pull
docker compose restart web-server-1

# Wait for health check, then update web-server-2
ssh 10.0.0.11
cd /opt/infrastructure-insight
git pull
docker compose restart web-server-2
```

### Restart Services

```bash
# Individual service
docker compose restart <service-name>

# All services
docker compose restart
```

---

## Troubleshooting

### Service Not Accessible

1. Check firewall: `sudo ufw status`
2. Verify container running: `docker compose ps`
3. Check logs: `docker compose logs <service>`
4. Test connectivity: `telnet <ip> <port>`

### Load Balancer Not Distributing

1. Check HAProxy stats: http://<lb-ip>:8404/stats
2. Verify web servers show "UP" status
3. Check backend health: `curl http://<web-ip>/health`
4. Review HAProxy logs: `docker compose logs load-balancer`

### Backup Failures

1. Test SSH connectivity: `ssh devops@<app-server-ip>`
2. Check disk space: `df -h`
3. Review backup logs: `tail -f /var/log/backup.log`
4. Verify rsync installed: `which rsync`

---

## Security Hardening (Production)

1. **Enable HTTPS**: Use Let's Encrypt certificates with Certbot
2. **Change Default Ports**: Don't expose 8404, 19999 publicly
3. **Enable Authentication**: Add basic auth to HAProxy stats
4. **Restrict SSH**: Use key-based auth only, disable password login
5. **Update Regularly**: Keep Docker images and OS packages current
6. **Network Segmentation**: Use VLANs or security groups
7. **Enable Logging**: Centralize logs with ELK or similar
8. **Monitoring Alerts**: Set up alerting for service failures

---

## Scaling

### Add More Web Servers

1. Provision new VM (10.0.0.12)
2. Deploy web-server container
3. Update HAProxy config:
   ```haproxy
   server web3 10.0.0.12:80 check
   ```
4. Restart load balancer

### Horizontal App Server Scaling

1. Deploy multiple app server VMs
2. Configure web servers to load balance across app servers:
   ```nginx
   upstream app_servers {
     server 10.0.0.15:3000;
     server 10.0.0.16:3000;
   }
   ```

---

## Backup and Disaster Recovery

### Full System Backup

Automated weekly via cron on backup server.

### Manual Backup

```bash
ssh backup@10.0.0.20
./scripts/backup/backup.sh devops@10.0.0.15:/ /backups/app-$(date +%F)
```

### Disaster Recovery Procedure

1. Provision new VMs
2. Install Docker on all VMs
3. Restore from backup:
   ```bash
   ./scripts/backup/restore.sh /backups/app-2025-10-30 10.0.0.15 devops
   ```
4. Deploy containers as per deployment guide
5. Update DNS/load balancer to point to new IPs

---

## Support and Documentation

- **Main README**: [README.md](README.md)
- **Scripts**: `scripts/` directory
- **Configs**: `configs/` directory
- **Docker Compose**: `docker-compose.yml`

---

**Deployment complete! Access your application at http://<load-balancer-public-ip>** 🚀


