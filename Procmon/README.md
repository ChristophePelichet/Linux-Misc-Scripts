# Procmon - Process CPU Monitor

A lightweight, flexible bash script to monitor CPU usage of any Linux process and log alerts when usage exceeds a configurable threshold.

## Features

- 🔍 **Generic Process Monitoring** - Monitor any process by name
- 📊 **Configurable Threshold** - Set custom CPU usage alerts (default: 90%)
- 📝 **Detailed Logging** - Automatic logging with timestamps and process details
- ⏱️ **Alert Cooldown** - Prevents log flooding with configurable delays (60s default)
- 🎨 **Color-coded Output** - Easy-to-read console messages (OK/WARNING/ALERT)
- 🔄 **Continuous Monitoring** - Real-time CPU usage tracking every 5 seconds
- 📈 **Top Processes Report** - Logs top 10 CPU-consuming processes during alerts

## Requirements

- Linux/Unix operating system
- Bash shell (version 4.0+)
- Standard utilities: `ps`, `awk`, `grep`, `pgrep`

## Installation

### Option 1: Direct Download

Download the script to your preferred location:

```bash
# Create a scripts directory (optional)
mkdir -p ~/scripts
cd ~/scripts

# Download the script (replace URL with actual source)
curl -o procmon.sh https://raw.githubusercontent.com/yourusername/repo/main/procmon.sh

# Make it executable
chmod +x procmon.sh
```

### Option 2: Clone Repository

```bash
git clone https://github.com/yourusername/repo.git
cd repo/Procmon
chmod +x procmon.sh
```

### Option 3: Manual Installation

1. Copy the `procmon.sh` script to your desired location
2. Make it executable:
   ```bash
   chmod +x /path/to/procmon.sh
   ```

### Option 4: System-wide Installation

For system-wide availability:

```bash
sudo cp procmon.sh /usr/local/bin/procmon
sudo chmod +x /usr/local/bin/procmon

# Now you can run it from anywhere
procmon nginx
```

## Quick Start

### Basic Syntax

```bash
./procmon.sh [OPTIONS] PROCESS_NAME
```

### Command-line Options

| Option | Description | Default |
|--------|-------------|---------|
| `-t, --threshold N` | CPU threshold percentage | 90.0% |
| `-l, --log FILE` | Log file path | `/tmp/PROCESS_NAME_cpu.log` |
| `-h, --help` | Display help message | - |

### Basic Examples

**Monitor a process with default settings:**
```bash
./procmon.sh nginx
```

**Monitor with custom threshold:**
```bash
./procmon.sh -t 80 mysqld
```

**Monitor with custom threshold and log file:**
```bash
./procmon.sh -t 75 -l /var/log/myapp_cpu.log myapp
```

**📚 For more examples, see [documentation/exemples.md](documentation/exemples.md)**

This includes examples for:
- Web servers (Apache, Nginx, Lighttpd)
- Databases (MySQL, PostgreSQL, MongoDB, Redis)
- Application servers (Node.js, Java, Python, PHP)
- System services (Docker, SSH, CUPS)
- Production deployments (systemd, Docker, Kubernetes)
- And much more...

## How It Works

1. The script checks the specified process every 5 seconds
2. If CPU usage exceeds the threshold, an alert is logged
3. After an alert, there's a 60-second cooldown before the next alert
4. Each alert includes:
   - Timestamp
   - Process details
   - Top CPU-consuming processes
5. Press `Ctrl+C` to stop monitoring

## Log File Format

When an alert is triggered, the log file contains:

```
======================================
--- CPU ALERT 2026-04-21 14:30:45 ---
Process: nginx
CPU Usage: 92.3% (threshold: 90.0%)
======================================

Details of process nginx:
[Process details from ps]

Top 10 processes by CPU usage:
[Top CPU consumers from ps]

--------------------------------------
```

## Configuration

Internal script constants (modify in script if needed):

| Variable | Default | Description |
|----------|---------|-------------|
| `CHECK_INTERVAL` | 5 seconds | How often to check CPU usage |
| `ALERT_COOLDOWN` | 60 seconds | Delay between consecutive alerts |
| `TOP_PROCESSES` | 10 | Number of top processes to log |
| `DEFAULT_CPU_THRESHOLD` | 90.0% | Default threshold if not specified |

## Output & Logging

### Console Output

**Normal operation:**
```
[INFO] Starting monitoring of process nginx...
[INFO] Configured threshold: 90.0%
[INFO] Log file: /tmp/nginx_cpu.log
[INFO] Press Ctrl+C to stop

[OK] 2026-04-21 14:30:00 - nginx: 45.2% CPU
[OK] 2026-04-21 14:30:05 - nginx: 48.7% CPU
```

**Alert state:**
```
[ALERT] 2026-04-21 14:30:10 - nginx is using 92.3% CPU (threshold: 90.0%)
[INFO] Waiting for 60 seconds...
```

**Process not found:**
```
[WARNING] Process myapp not detected or inactive
```

## Running in Background

**Quick background execution:**
```bash
nohup ./procmon.sh -t 80 nginx > /dev/null 2>&1 &
```

**Using screen (recommended for interactive monitoring):**
```bash
screen -S cpu_monitor
./procmon.sh nginx
# Press Ctrl+A, then D to detach
# Reattach with: screen -r cpu_monitor
```

**As a systemd service (production):**

See [documentation/exemples.md](documentation/exemples.md) for complete systemd service configuration examples.

## Troubleshooting

| Issue | Solution |
|-------|----------|
| "Script is already running" | Check: `ps aux \| grep procmon.sh`<br>Kill if needed: `pkill -f procmon.sh` |
| "Process not detected" | Verify process name: `ps aux \| grep your_process`<br>Use exact name from ps output |
| "Permission denied" on log | Check log directory permissions<br>Use `-l` to specify writable location |
| Process name unclear | Run `ps aux` to see exact process names |

## Documentation

- **[exemples.md](documentation/exemples.md)** - Comprehensive usage examples for web servers, databases, applications, and production deployments
- **Built-in help** - Run `./procmon.sh --help` for quick reference

## Common Use Cases

- Web servers (Apache, Nginx)
- Databases (MySQL, PostgreSQL, MongoDB, Redis)
- Application servers (Node.js, Java, Python, PHP)
- System services (Docker, CUPS, SSH)
- Development and testing environments

## Contributing

Contributions welcome! Potential improvements:
- Email/Slack notifications
- Memory monitoring support
- Multiple process monitoring
- JSON log format
- Prometheus/Grafana integration

## License

This project is licensed under the MIT License - see the [LICENSE](../LICENSE) file in the project root for details.

## Author

**Christophe Pelichet**
- Email: cpelichet@protonmail.com
- LinkedIn: [christophepelichet](https://www.linkedin.com/in/christophepelichet/)
- GitHub: [christophepelichet](https://github.com/christophepelichet)

---

**Version:** 1.0.0  
**Last Updated:** April 2026
