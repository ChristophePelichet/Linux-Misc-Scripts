# Procmon Script - Usage Examples

This document provides practical examples for using the `procmon.sh` script in various real-world scenarios.

## Table of Contents

- [Basic Usage Examples](#basic-usage-examples)
- [Web Servers](#web-servers)
- [Database Servers](#database-servers)
- [Application Servers](#application-servers)
- [System Services](#system-services)
- [Development & Testing](#development--testing)
- [Advanced Usage](#advanced-usage)
- [Production Deployment](#production-deployment)

---

## Basic Usage Examples

### Monitor a Process with Default Settings

```bash
./procmon.sh nginx
```

**What it does:**
- Monitors the `nginx` process
- Uses default 90% CPU threshold
- Logs to `/tmp/nginx_cpu.log`
- Checks every 5 seconds

### Display Help Information

```bash
./procmon.sh --help
```

### Quick Test with Lower Threshold

```bash
./procmon.sh -t 50 httpd
```

---

## Web Servers

### Apache HTTP Server

**Basic monitoring:**
```bash
./procmon.sh httpd
```

**Production monitoring with custom threshold:**
```bash
./procmon.sh -t 80 -l /var/log/apache/cpu_monitor.log httpd
```

**Monitor Apache with low threshold for testing:**
```bash
./procmon.sh --threshold 60 --log /tmp/apache_debug.log httpd
```

### Nginx

**Standard monitoring:**
```bash
./procmon.sh nginx
```

**High-traffic server with aggressive threshold:**
```bash
./procmon.sh -t 95 -l /var/log/nginx/cpu.log nginx
```

**Development environment:**
```bash
./procmon.sh -t 70 nginx
```

### Lighttpd

```bash
./procmon.sh -t 85 lighttpd
```

---

## Database Servers

### MySQL / MariaDB

**Monitor MySQL daemon:**
```bash
./procmon.sh -t 85 mysqld
```

**Production database with custom log:**
```bash
./procmon.sh --threshold 80 --log /var/log/mysql/cpu_alerts.log mysqld
```

**Monitor MariaDB:**
```bash
./procmon.sh -t 85 mariadbd
```

### PostgreSQL

**Standard monitoring:**
```bash
./procmon.sh postgres
```

**Production setup:**
```bash
./procmon.sh -t 75 -l /var/log/postgresql/cpu_monitor.log postgres
```

### MongoDB

**Monitor MongoDB server:**
```bash
./procmon.sh -t 80 mongod
```

**Replica set member monitoring:**
```bash
./procmon.sh --threshold 85 --log /var/log/mongodb/cpu.log mongod
```

### Redis

**Cache server monitoring:**
```bash
./procmon.sh -t 70 redis-server
```

---

## Application Servers

### Node.js Applications

**Monitor Node.js process:**
```bash
./procmon.sh -t 80 node
```

**Specific Node app (if renamed):**
```bash
./procmon.sh -t 75 -l /var/log/myapp/cpu.log myapp
```

### Java Applications

**Tomcat server:**
```bash
./procmon.sh -t 85 -l /var/log/tomcat/cpu.log java
```

**JBoss/WildFly:**
```bash
./procmon.sh --threshold 80 java
```

### Python Applications

**Gunicorn workers:**
```bash
./procmon.sh -t 80 gunicorn
```

**uWSGI application:**
```bash
./procmon.sh -t 75 uwsgi
```

**Celery worker:**
```bash
./procmon.sh -t 70 -l /var/log/celery/cpu.log celery
```

### Ruby Applications

**Puma web server:**
```bash
./procmon.sh -t 80 puma
```

**Unicorn:**
```bash
./procmon.sh -t 85 unicorn
```

### PHP Applications

**PHP-FPM:**
```bash
./procmon.sh -t 80 php-fpm
```

**Custom threshold for busy server:**
```bash
./procmon.sh --threshold 90 --log /var/log/php/cpu_monitor.log php-fpm
```

---

## System Services

### CUPS Printing Service

**Original use case:**
```bash
./procmon.sh -t 90 -l /var/log/cups/cpu_debug.log cupsd
```

**Alert on any unusual activity:**
```bash
./procmon.sh -t 50 cupsd
```

### SSH Daemon

**Monitor SSH service:**
```bash
./procmon.sh -t 75 sshd
```

### Docker Daemon

**Monitor Docker:**
```bash
./procmon.sh -t 85 -l /var/log/docker/cpu.log dockerd
```

**Container runtime:**
```bash
./procmon.sh -t 80 containerd
```

### Systemd

**Monitor systemd itself:**
```bash
./procmon.sh -t 70 systemd
```

### Cron Daemon

```bash
./procmon.sh -t 60 cron
```

---

## Development & Testing

### Local Development Server

**Monitor development Node.js app:**
```bash
./procmon.sh -t 60 -l ~/dev/logs/app_cpu.log node
```

**Python development server:**
```bash
./procmon.sh -t 50 python
```

### Testing with Very Low Threshold

**Catch any CPU spike during testing:**
```bash
./procmon.sh -t 30 -l /tmp/test_cpu.log myapp
```

### Build Processes

**Monitor build server:**
```bash
./procmon.sh -t 95 make
```

**Monitor compiler:**
```bash
./procmon.sh -t 90 gcc
```

---

## Advanced Usage

### Running in Background with nohup

**Start monitoring in background:**
```bash
nohup ./procmon.sh -t 80 nginx > /dev/null 2>&1 &
```

**With custom output:**
```bash
nohup ./procmon.sh -t 85 -l /var/log/mysql/cpu.log mysqld > /tmp/procmon_stdout.log 2>&1 &
```

### Using Screen Sessions

**Start in screen:**
```bash
screen -S nginx_monitor
./procmon.sh -t 80 nginx
# Press Ctrl+A then D to detach
```

**Reattach to monitor:**
```bash
screen -r nginx_monitor
```

### Multiple Processes Monitoring

**Monitor different processes simultaneously:**

Terminal 1:
```bash
./procmon.sh -t 80 -l /var/log/nginx_cpu.log nginx
```

Terminal 2:
```bash
./procmon.sh -t 85 -l /var/log/mysql_cpu.log mysqld
```

Terminal 3:
```bash
./procmon.sh -t 75 -l /var/log/redis_cpu.log redis-server
```

### Scheduled Monitoring with Cron

**Create a wrapper script (`/usr/local/bin/start_procmon.sh`):**
```bash
#!/bin/bash
# Kill any existing procmon for this process
pkill -f "procmon.sh.*nginx"

# Start new monitoring
nohup /opt/scripts/procmon.sh -t 80 -l /var/log/nginx/cpu.log nginx &
```

**Add to crontab:**
```bash
# Restart monitoring daily at midnight
0 0 * * * /usr/local/bin/start_procmon.sh
```

---

## Production Deployment

### High-Availability Web Server

```bash
./procmon.sh \
    --threshold 85 \
    --log /var/log/production/webserver_cpu.log \
    nginx
```

### Database Server with Email Alerts

**Create a wrapper script with email notifications:**

`/opt/scripts/db_monitor.sh`:
```bash
#!/bin/bash

ALERT_EMAIL="admin@example.com"
LOG_FILE="/var/log/mysql/cpu_monitor.log"

# Start monitoring
./procmon.sh -t 80 -l "$LOG_FILE" mysqld &

# Monitor the log file for alerts
tail -F "$LOG_FILE" | while read line; do
    if echo "$line" | grep -q "CPU ALERT"; then
        echo "$line" | mail -s "MySQL CPU Alert" "$ALERT_EMAIL"
    fi
done
```

### Systemd Service Configuration

**Create `/etc/systemd/system/procmon-nginx.service`:**
```ini
[Unit]
Description=Process Monitor for Nginx
After=nginx.service

[Service]
Type=simple
User=root
WorkingDirectory=/opt/scripts
ExecStart=/opt/scripts/procmon.sh -t 85 -l /var/log/nginx/cpu_monitor.log nginx
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

**Enable and start:**
```bash
sudo systemctl daemon-reload
sudo systemctl enable procmon-nginx
sudo systemctl start procmon-nginx
sudo systemctl status procmon-nginx
```

### Container Deployment

**Dockerfile example:**
```dockerfile
FROM ubuntu:22.04

RUN apt-get update && \
    apt-get install -y procps gawk grep && \
    rm -rf /var/lib/apt/lists/*

COPY procmon.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/procmon.sh

# Monitor specific process in container
CMD ["/usr/local/bin/procmon.sh", "-t", "80", "myapp"]
```

### Kubernetes Sidecar Pattern

**Pod with monitoring sidecar:**
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: app-with-monitoring
spec:
  containers:
  - name: app
    image: myapp:latest
    
  - name: cpu-monitor
    image: procmon:latest
    command: ["/usr/local/bin/procmon.sh"]
    args: ["-t", "85", "-l", "/var/log/cpu.log", "myapp"]
    volumeMounts:
    - name: logs
      mountPath: /var/log
      
  volumes:
  - name: logs
    emptyDir: {}
```

---

## Troubleshooting Examples

### Debug Mode - Very Verbose

**Monitor with aggressive settings to catch everything:**
```bash
./procmon.sh -t 20 -l /tmp/debug_full.log myprocess
```

### Check if Process is Detected

```bash
# Run procmon briefly and check output
timeout 30 ./procmon.sh -t 95 myprocess
```

### Verify Log Output

```bash
# Start monitoring
./procmon.sh -t 80 nginx &

# Watch the log file in real-time
tail -f /tmp/nginx_cpu.log
```

---

## Performance Testing Examples

### Load Testing Web Server

**Terminal 1 - Start monitoring:**
```bash
./procmon.sh -t 70 -l /tmp/loadtest_cpu.log nginx
```

**Terminal 2 - Generate load:**
```bash
ab -n 10000 -c 100 http://localhost/
```

### Stress Testing

**Monitor during stress test:**
```bash
# Terminal 1
./procmon.sh -t 60 -l /tmp/stress_test.log stress

# Terminal 2
stress --cpu 8 --timeout 60s
```

---

## Real-World Scenarios

### E-commerce Site

**Monitor critical services:**
```bash
# Web server
screen -dmS web_monitor bash -c './procmon.sh -t 85 -l /var/log/web_cpu.log nginx'

# Database
screen -dmS db_monitor bash -c './procmon.sh -t 80 -l /var/log/db_cpu.log mysqld'

# Cache
screen -dmS cache_monitor bash -c './procmon.sh -t 75 -l /var/log/cache_cpu.log redis-server'
```

### Microservices Architecture

**Monitor each service:**
```bash
./procmon.sh -t 80 -l /var/log/auth-service_cpu.log auth-service &
./procmon.sh -t 80 -l /var/log/payment-service_cpu.log payment-service &
./procmon.sh -t 80 -l /var/log/inventory-service_cpu.log inventory-service &
```

### CI/CD Pipeline

**Monitor build agents:**
```bash
./procmon.sh -t 95 -l /var/log/jenkins/cpu.log java
```

---

## Log Analysis Examples

### View Recent Alerts

```bash
tail -50 /tmp/nginx_cpu.log
```

### Search for Specific Alert

```bash
grep "CPU ALERT" /var/log/mysql/cpu_monitor.log
```

### Count Alerts in Last Hour

```bash
grep "$(date '+%Y-%m-%d %H')" /tmp/nginx_cpu.log | grep "CPU ALERT" | wc -l
```

### Extract Alert Timestamps

```bash
grep "CPU ALERT" /var/log/app_cpu.log | awk '{print $3, $4}'
```

---

## Tips & Best Practices

1. **Choose appropriate thresholds:**
   - Development: 50-70%
   - Staging: 70-85%
   - Production: 85-95%

2. **Log rotation:**
   - Use logrotate for production deployments
   - Monitor log file sizes

3. **Alert integration:**
   - Pipe logs to monitoring systems
   - Set up email/SMS notifications
   - Integrate with PagerDuty, Slack, etc.

4. **Process naming:**
   - Use exact process names from `ps aux`
   - Check process name with: `ps aux | grep processname`

5. **Testing before production:**
   - Always test with lower thresholds first
   - Verify log file permissions
   - Check disk space for logs

---

## Quick Reference

| Use Case | Command |
|----------|---------|
| Basic web server | `./procmon.sh nginx` |
| Database monitoring | `./procmon.sh -t 80 mysqld` |
| Custom threshold | `./procmon.sh -t 75 myapp` |
| Custom log location | `./procmon.sh -l /var/log/app.log myapp` |
| Both custom | `./procmon.sh -t 85 -l /var/log/app.log nginx` |
| Background run | `nohup ./procmon.sh nginx &` |
| Help | `./procmon.sh --help` |

---

**License:** MIT License - See [LICENSE](../../LICENSE) for details  
*Last updated: April 2026*
