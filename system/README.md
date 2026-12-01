
## Linux System Administration & Monitoring Scripts

A collection of essential Bash utility scripts for Linux system administration, server monitoring, and DevOps automation.

| Script | Responsibility |
|---|---|
| `system_info.sh` | Display OS, kernel, hostname, and system architecture |
| `system_health.sh` | Generate an overall server health report |
| `cpu_monitor.sh` | Monitor CPU utilization |
| `memory_monitor.sh` | Monitor RAM and swap usage |
| `disk_monitor.sh` | Check disk utilization and available space |
| `process_monitor.sh` | Monitor running processes and resource consumption |
| `uptime_check.sh` | Check system uptime and load average |
| `user_management.sh` | Create, modify, and delete Linux users |
| `service_management.sh` | Start, stop, restart, and check system services |

### Usage

Make scripts executable:

```bash
chmod +x *.sh
```

Execute a script:

```bash
./system_info.sh
```

**Note:** Some scripts may require `sudo` privileges.


### 1. System Information (`system_info.sh`)

Displays detailed information about the Linux system, including:
- Operating system name, version, and ID
- Kernel name, release, and version
- Hostname and FQDN
- System architecture
- CPU model

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x system_info.sh
```

3. Execute the script:

```bash
./system_info.sh
```

**Alternative execution using Bash:**

```bash
bash system_info.sh
```

**Expected Output:**

```text
==========================================
          SYSTEM INFORMATION
==========================================

[OS INFORMATION]
OS Name       : Ubuntu
OS Version    : 24.04 LTS
OS ID         : ubuntu

[KERNEL INFORMATION]
Kernel        : Linux
Kernel Release: 6.x.x
Kernel Version: ...

[HOST INFORMATION]
Hostname      : linux-server
FQDN          : linux-server

[ARCHITECTURE]
Architecture  : x86_64
CPU Type      : Intel(R) Core(TM) ...

==========================================
       INFORMATION COMPLETED
==========================================
```

**Requirements:**
- Linux operating system
- Bash shell
- `uname`, `hostname`, and `lscpu` utilities
- Read access to `/etc/os-release`

**Note:** The expected output is illustrative. Actual values depend on your Linux system.


### 2. System Health Monitoring (`system_health.sh`)

Generates a comprehensive server health report by monitoring important system resources and services.

**Features:**

- **CPU Health:** Monitor CPU utilization against an 80% threshold.
- **Memory Health:** Check RAM utilization against an 80% threshold.
- **Disk Health:** Monitor disk usage across mounted filesystems.
- **Load Average:** Display system load averages.
- **System Uptime:** Display how long the server has been running.
- **Top CPU Processes:** Display the top 5 CPU-consuming processes.
- **Top Memory Processes:** Display the top 5 memory-consuming processes.
- **Failed Services:** Identify failed systemd services.
- **Report Generation:** Automatically generate a timestamped health report.

**Execution:**

1. Navigate to the script directory:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x system_health.sh
```

3. Execute the script:

```bash
./system_health.sh
```

**Alternative execution using Bash:**

```bash
bash system_health.sh
```

**Generated Report:**

The script automatically generates a timestamped log file in the current working directory.

Example:

```text
system_health_20261201_221500.log
```

**Example Output:**

```text
==========================================
          SERVER HEALTH REPORT
==========================================
Hostname : linux-server
Date     : Tue Dec  1 22:15:00 IST 2026
OS       : Ubuntu 24.04 LTS
Uptime   : up 5 days, 3 hours
==========================================

[CPU HEALTH]
[HEALTHY] CPU Usage: 25%

[MEMORY HEALTH]
[HEALTHY] Memory Usage: 45%

[DISK HEALTH]
/             35%
[HEALTHY] Disk usage on /: 35%

[LOAD AVERAGE]
0.25, 0.30, 0.20

[SYSTEM UPTIME]
up 5 days, 3 hours

[TOP 5 CPU PROCESSES]
PID   COMMAND    %CPU  %MEM
...

[TOP 5 MEMORY PROCESSES]
PID   COMMAND    %CPU  %MEM
...

[FAILED SERVICES]
[HEALTHY] No failed services
```

*Output values are illustrative and depend on the actual server.*

**Configuration:**

You can customize the resource monitoring thresholds by modifying these variables inside the script:

```bash
CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80
```

| Threshold | Default | Purpose |
|---|---:|---|
| CPU | 80% | CPU utilization alert |
| Memory | 80% | RAM utilization alert |
| Disk | 80% | Intended disk utilization alert |

**Requirements:**

- Linux operating system
- Bash shell
- `top`, `free`, `df`, `awk`, `ps`, `uptime`
- `systemctl` (for systemd service monitoring)
- Standard Linux utilities

**Note:** Root privileges are generally not required for basic monitoring. Some process and service details may require elevated permissions.


### 3. CPU Monitoring (`cpu_monitor.sh`)

Continuously monitors CPU utilization and provides real-time CPU performance statistics with threshold-based health alerts.

**Features:**

- **CPU Utilization:** Calculate overall CPU usage percentage.
- **User CPU:** Monitor CPU time consumed by user processes.
- **System CPU:** Monitor CPU time consumed by kernel processes.
- **I/O Wait:** Track CPU waiting time for I/O operations.
- **Idle CPU:** Display available CPU idle percentage.
- **Load Average:** Display 1-minute, 5-minute, and 15-minute load averages.
- **Health Status:** Display `HEALTHY` or `CRITICAL` based on CPU utilization.
- **Continuous Monitoring:** Monitor CPU performance at configurable intervals.
- **Logging:** Save monitoring statistics to a timestamped daily log file.

**Execution:**

1. Navigate to the script directory:

```bash
cd linux-scripts
```

2. Install the required dependency:

```bash
sudo apt update
sudo apt install sysstat -y
```

3. Give execution permission:

```bash
chmod +x cpu_monitor.sh
```

4. Execute the script:

```bash
./cpu_monitor.sh
```

**Alternative execution using Bash:**

```bash
bash cpu_monitor.sh
```

**Stop Monitoring:**

Press `Ctrl + C` to stop the monitoring process.

**Example Output:**

```text
==========================================
          CPU MONITORING
==========================================
Hostname  : linux-server
CPU Cores : 8
Interval  : 2s
Threshold : 80%
Log File  : cpu_monitor_20261201.log
Press Ctrl+C to stop monitoring.
==========================================

------------------------------------------
Timestamp : 2026-12-01 22:15:00
CPU Usage : 35.50%
User      : 25.50%
System    : 8.00%
I/O Wait  : 2.00%
Idle      : 64.50%
Load Avg  : 0.45 0.35 0.20
Status    : HEALTHY
------------------------------------------
```

*Output values are illustrative.*

**Generated Log File:**

The script automatically creates a daily log file in the current working directory.

Example:

```text
cpu_monitor_20261201.log
```

Each monitoring record contains:

```text
TIMESTAMP,CPU_USAGE,USER,SYSTEM,IOWAIT,IDLE,LOAD_AVERAGE,STATUS
```

**Configuration:**

Customize the monitoring behavior by modifying these variables:

```bash
INTERVAL=2
CPU_THRESHOLD=80
LOG_FILE="cpu_monitor_$(date +%Y%m%d).log"
```

| Variable | Default | Purpose |
|---|---:|---|
| `INTERVAL` | 2 seconds | Delay between monitoring cycles |
| `CPU_THRESHOLD` | 80% | CPU critical alert threshold |
| `LOG_FILE` | Daily log | Stores CPU monitoring records |

**Requirements:**

- Linux operating system
- Bash shell
- `sysstat` package (`mpstat`)
- `awk`, `date`, `hostname`, `nproc`
- Access to `/proc/loadavg`

**Note:** The script requires `mpstat`, which is provided by the `sysstat` package. Root privileges are not normally required.
