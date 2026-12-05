
## Linux System Administration & Monitoring Scripts

A collection of essential Bash utility scripts for Linux system administration, server monitoring, and DevOps automation.

## Table of Contents

- [System Information (`system_info.sh`)](#system-info)
- [System Health Monitoring (`system_health.sh`)](#system-health-monitoring)
- [CPU Monitoring (`cpu_monitor.sh`)](#cpu-monitoring)
- [Memory Monitoring (`memory_monitor.sh`)](#memory-monitoring)
- [Disk Monitoring (`disk_monitor.sh`)](#disk-monitoring)
- [Process Monitoring (`process_monitor.sh`)](#process-monitoring)
- [System Uptime & Load Monitoring (`uptime_check.sh`)](#system-uptime-load-monitoring)
- [User Management (`user_management.sh`)](#user-management)
- [Service Management (`service_management.sh`)](#service-management)

---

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

---

<a id="system-info"></a>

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


<a id="system-health-monitoring"></a>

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


<a id="cpu-monitoring"></a>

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


<a id="memory-monitoring"></a>

### 4. Memory Monitoring (`memory_monitor.sh`)

Continuously monitors system RAM and Swap memory utilization, providing real-time memory statistics and threshold-based health alerts.

**Features:**

- **Total RAM:** Display total physical memory.
- **Used RAM:** Monitor currently used memory.
- **Available RAM:** Display memory available for new applications.
- **RAM Utilization:** Calculate RAM usage percentage.
- **Total Swap:** Display total swap memory.
- **Used Swap:** Monitor currently used swap memory.
- **Free Swap:** Display available swap memory.
- **Swap Utilization:** Calculate swap usage percentage.
- **Threshold Monitoring:** Generate critical alerts when RAM or Swap usage exceeds configured limits.
- **Overall Health Status:** Determine the server's memory health.
- **CSV Logging:** Store timestamped memory statistics in a CSV log file.
- **Continuous Monitoring:** Monitor memory usage at configurable intervals.

**Execution:**

1. Navigate to the script directory:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x memory_monitor.sh
```

3. Execute the script:

```bash
./memory_monitor.sh
```

**Alternative execution using Bash:**

```bash
bash memory_monitor.sh
```

**Stop Monitoring:**

Press `Ctrl + C` to stop the monitoring process.

**Example Output:**

```text
==========================================
       MEMORY MONITORING UTILITY
==========================================
Hostname       : linux-server
Total RAM      : 16Gi
Total Swap     : 4Gi
Interval       : 3s
RAM Threshold  : 80%
Swap Threshold : 70%
Log File       : memory_monitor_20261201.log
Press Ctrl+C to stop.
==========================================

==========================================
Timestamp : 2026-12-01 22:15:00
==========================================

[RAM INFORMATION]
Total RAM     : 16384 MB
Used RAM      : 6144 MB
Available RAM : 10240 MB
RAM Usage     : 37.50%
RAM Status    : HEALTHY

[SWAP INFORMATION]
Total Swap    : 4096 MB
Used Swap     : 512 MB
Free Swap     : 3584 MB
Swap Usage    : 12.50%
Swap Status   : HEALTHY

[OVERALL STATUS]
SERVER MEMORY STATUS: HEALTHY
```

*Output values are illustrative.*

**Generated CSV Log File:**

The script automatically creates a daily CSV log file in the current working directory.

Example:

```text
memory_monitor_20261201.log
```

CSV structure:

| Column | Description |
|---|---|
| `timestamp` | Date and time of monitoring |
| `total_ram_mb` | Total physical RAM |
| `used_ram_mb` | Used RAM |
| `available_ram_mb` | Available RAM |
| `ram_usage_percent` | RAM utilization percentage |
| `total_swap_mb` | Total swap memory |
| `used_swap_mb` | Used swap memory |
| `free_swap_mb` | Free swap memory |
| `swap_usage_percent` | Swap utilization percentage |
| `status` | Overall memory health status |

**Configuration:**

Customize monitoring behavior by modifying these variables:

```bash
INTERVAL=3
RAM_THRESHOLD=80
SWAP_THRESHOLD=70

LOG_FILE="memory_monitor_$(date +%Y%m%d).log"
```

| Variable | Default | Purpose |
|---|---:|---|
| `INTERVAL` | 3 seconds | Delay between monitoring cycles |
| `RAM_THRESHOLD` | 80% | RAM critical alert threshold |
| `SWAP_THRESHOLD` | 70% | Swap critical alert threshold |
| `LOG_FILE` | Daily log | Stores memory monitoring records |

**Requirements:**

- Linux operating system
- Bash shell
- `free` (provided by `procps` on Debian/Ubuntu)
- `awk`
- `date`
- Access to `/proc/meminfo`

**Note:** Root privileges are not normally required for memory monitoring.


<a id="disk-monitoring"></a>

### 5. Disk Monitoring (`disk_monitor.sh`)

Continuously monitors Linux filesystem storage utilization and inode consumption, providing real-time disk health reports with configurable threshold-based alerts.

**Features:**

- **Filesystem Detection:** Identify mounted filesystems.
- **Total Disk Space:** Display total storage capacity.
- **Used Disk Space:** Monitor consumed storage.
- **Available Disk Space:** Display remaining storage.
- **Disk Utilization:** Calculate filesystem usage percentage.
- **Inode Monitoring:** Monitor inode consumption for each mounted filesystem.
- **Threshold Alerts:** Generate critical alerts when disk or inode utilization reaches configured limits.
- **Filesystem Health:** Determine the overall health status of each filesystem.
- **CSV Logging:** Save timestamped disk statistics for historical monitoring.
- **Continuous Monitoring:** Automatically scan filesystems at configurable intervals.
- **Filesystem Filtering:** Exclude temporary filesystems such as `tmpfs` and `devtmpfs`.

**Execution:**

1. Navigate to the script directory:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x disk_monitor.sh
```

3. Execute the script:

```bash
./disk_monitor.sh
```

**Alternative execution using Bash:**

```bash
bash disk_monitor.sh
```

**Stop Monitoring:**

Press `Ctrl + C` to stop the monitoring process.

**Example Output:**

```text
==========================================
          DISK MONITORING
==========================================
Hostname        : linux-server
Interval        : 10s
Disk Threshold  : 80%
Inode Threshold : 80%
Log File        : disk_monitor_20261201.log
Press Ctrl+C to stop.
==========================================

==========================================
DISK HEALTH REPORT - 2026-12-01 22:15:00
==========================================

Filesystem    : /dev/sda1
Mount Point   : /
Total Space   : 100G
Used Space    : 45G
Available     : 55G
Disk Usage    : 45%
Inode Usage   : 32%
Status        : HEALTHY

==========================================
Next scan in 10 seconds...
==========================================
```

*Output values are illustrative.*

**Generated CSV Log File:**

The script automatically creates a daily log file in the current working directory.

Example:

```text
disk_monitor_20261201.log
```

CSV structure:

| Column | Description |
|---|---|
| `timestamp` | Date and time of monitoring |
| `filesystem` | Filesystem device or source |
| `mount_point` | Filesystem mount location |
| `total` | Total storage capacity |
| `used` | Consumed storage |
| `available` | Remaining storage |
| `disk_usage` | Disk utilization percentage |
| `inode_usage` | Inode utilization percentage |
| `status` | Overall filesystem health status |

**Configuration:**

Customize monitoring behavior by modifying these variables:

```bash
INTERVAL=10
DISK_THRESHOLD=80
INODE_THRESHOLD=80

LOG_FILE="disk_monitor_$(date +%Y%m%d).log"
```

| Variable | Default | Purpose |
|---|---:|---|
| `INTERVAL` | 10 seconds | Delay between filesystem scans |
| `DISK_THRESHOLD` | 80% | Disk utilization alert threshold |
| `INODE_THRESHOLD` | 80% | Inode utilization alert threshold |
| `LOG_FILE` | Daily log | Stores disk monitoring records |

**Requirements:**

- Linux operating system
- Bash shell
- `df` (provided by GNU coreutils)
- `awk`
- `date`
- Access to mounted filesystem information

**Note:** Root privileges are not normally required for monitoring mounted filesystems.


<a id="process-monitoring"></a>

### 6. Process Monitoring (`process_monitor.sh`)

Continuously monitors running Linux processes, tracks CPU and memory consumption, identifies resource-intensive processes, and detects zombie processes.

**Features:**

- **Process Statistics:** Display total number of system processes.
- **Running Processes:** Count actively running processes.
- **Sleeping Processes:** Identify sleeping processes.
- **Blocked Processes:** Detect processes waiting for I/O operations.
- **Zombie Processes:** Identify zombie processes and display their PID and parent PID.
- **Stopped Processes:** Count stopped processes.
- **Top CPU Processes:** Display the top resource-consuming processes based on CPU utilization.
- **Top Memory Processes:** Display processes consuming the most RAM.
- **Resource Alerts:** Generate alerts when individual process CPU or memory utilization reaches configured thresholds.
- **Process Details:** Display PID, PPID, username, process state, CPU usage, memory usage, and command.
- **Logging:** Save details of processes exceeding configured resource thresholds.
- **Continuous Monitoring:** Automatically refresh process statistics at configurable intervals.

**Execution:**

1. Navigate to the script directory:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x process_monitor.sh
```

3. Execute the script:

```bash
./process_monitor.sh
```

**Alternative execution using Bash:**

```bash
bash process_monitor.sh
```

**Stop Monitoring:**

Press `Ctrl + C` to stop the monitoring process.

**Example Output:**

```text
==========================================
        PROCESS MONITORING
==========================================
Hostname       : linux-server
Total Processes: 145
Interval       : 5s
Top Processes  : 10
CPU Threshold  : 80%
Memory Threshold: 80%
Log File       : process_monitor_20261201.log
Press Ctrl+C to stop.
==========================================

==========================================
PROCESS REPORT - 2026-12-01 22:15:00
==========================================

[PROCESS STATISTICS]
Total Processes   : 145
Running Processes : 3
Sleeping Processes: 135
Blocked Processes : 2
Zombie Processes  : 0
Stopped Processes : 5

[TOP CPU PROCESSES]
PID   PPID  USER  STAT  %CPU  %MEM  COMMAND
1250  1000  root  S     45.2  12.5  python
...

[TOP MEMORY PROCESSES]
PID   PPID  USER  STAT  %CPU  %MEM  COMMAND
1250  1000  root  S     45.2  12.5  python
...

[RESOURCE ALERTS]
No high resource-consuming processes.

[ZOMBIE PROCESSES]
No zombie processes found.

[TOTAL PROCESS COUNT]
145

==========================================
Next scan in 5 seconds...
==========================================
```

*Output values are illustrative.*

**Generated Log File:**

The script automatically creates a daily log file in the current working directory.

Example:

```text
process_monitor_20261201.log
```

CSV structure:

| Column | Description |
|---|---|
| `timestamp` | Date and time of detection |
| `pid` | Process ID |
| `ppid` | Parent process ID |
| `user` | Process owner |
| `state` | Current process state |
| `cpu_percent` | CPU utilization percentage |
| `memory_percent` | Memory utilization percentage |
| `command` | Process command name |
| `status` | Resource health status |

**Configuration:**

Customize monitoring behavior by modifying these variables:

```bash
INTERVAL=5
TOP_PROCESSES=10
CPU_THRESHOLD=80
MEM_THRESHOLD=80

LOG_FILE="process_monitor_$(date +%Y%m%d).log"
```

| Variable | Default | Purpose |
|---|---:|---|
| `INTERVAL` | 5 seconds | Delay between monitoring cycles |
| `TOP_PROCESSES` | 10 | Number of top processes to display |
| `CPU_THRESHOLD` | 80% | Per-process CPU alert threshold |
| `MEM_THRESHOLD` | 80% | Per-process memory alert threshold |
| `LOG_FILE` | Daily log | Stores high-resource process records |

**Requirements:**

- Linux operating system
- Bash shell
- `ps` (provided by `procps` on Debian/Ubuntu)
- `awk`
- `date`
- `head`
- `wc`

**Note:** Root privileges are not normally required. However, processes belonging to other users may have limited visibility depending on system permissions.


<a id="system-uptime-load-monitoring"></a>

### 7. System Uptime & Load Monitoring (`uptime_check.sh`)

Continuously monitors Linux system uptime, load averages, and CPU core utilization to evaluate overall server load and availability.

**Features:**

- **System Uptime:** Display how long the server has been running.
- **Uptime in Seconds:** Retrieve precise system uptime in seconds.
- **1-Minute Load Average:** Monitor short-term system load.
- **5-Minute Load Average:** Monitor medium-term system load.
- **15-Minute Load Average:** Monitor long-term system load.
- **CPU Core Detection:** Automatically detect the number of available CPU cores.
- **Load Per Core:** Calculate average system load per CPU core.
- **Load Percentage:** Calculate normalized load relative to available CPU cores.
- **Threshold Monitoring:** Generate high-load alerts when normalized load reaches the configured threshold.
- **Health Status:** Display `NORMAL` or `HIGH LOAD` based on system load.
- **CSV Logging:** Store timestamped uptime and load statistics.
- **Continuous Monitoring:** Automatically refresh system statistics at configurable intervals.

**Execution:**

1. Navigate to the script directory:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x uptime_check.sh
```

3. Execute the script:

```bash
./uptime_check.sh
```

**Alternative execution using Bash:**

```bash
bash uptime_check.sh
```

**Stop Monitoring:**

Press `Ctrl + C` to stop the monitoring process.

**Example Output:**

```text
==========================================
       SYSTEM UPTIME MONITOR
==========================================
Hostname    : linux-server
CPU Cores   : 8
Interval    : 5s
Log File    : uptime_check_20261201.log
Press Ctrl+C to stop.
==========================================

==========================================
SYSTEM STATUS - 2026-12-01 22:15:00
==========================================

[UPTIME INFORMATION]
System Uptime  : up 5 days, 3 hours
Uptime Seconds : 442800

[LOAD AVERAGES]
1 Minute Load  : 2.40
5 Minute Load  : 1.80
15 Minute Load : 1.20

[CPU INFORMATION]
CPU Cores      : 8
Load Per Core  : 0.30
Load Level     : 30.00%

System Status  : NORMAL

==========================================
Next check in 5 seconds...
==========================================
```

*Output values are illustrative.*

**Generated Log File:**

The script automatically creates a daily log file in the current working directory.

Example:

```text
uptime_check_20261201.log
```


CSV structure:

| Column | Description |
|---|---|
| `timestamp` | Date and time of monitoring |
| `uptime` | Human-readable system uptime |
| `load_1m` | 1-minute load average |
| `load_5m` | 5-minute load average |
| `load_15m` | 15-minute load average |
| `cpu_cores` | Number of available CPU cores |
| `load_per_core` | Average 1-minute load per CPU core |
| `load_percentage` | Normalized system load percentage relative to available CPU cores |
| `status` | Overall system load status |

**Load Percentage Calculation:**

The script calculates normalized system load using the 1-minute load average and the number of available CPU cores.

Formula:

```text
Load Percentage = (1-Minute Load Average / CPU Cores) × 100
```

Example:

```text
CPU Cores          : 8
1-Minute Load      : 2.40
Load Per Core      : 0.30
Load Percentage   : 30.00%
System Status      : NORMAL
```

**Load Percentage Interpretation:**

| Load Percentage | Interpretation |
|---|---|
| Below 80% | Normal load |
| 80% or above | High load |
| 100% | Load average equals the number of CPU cores |
| Above 100% | Load average exceeds the number of CPU cores |

**Note:** Load percentage is a normalized load indicator, not actual CPU utilization. Linux load average also includes tasks waiting for certain I/O operations.


<a id="user-management"></a>

## 8. User Management Script (`user_management.sh`)

### Overview
A Bash utility for managing Linux user accounts and group memberships. It simplifies common system administration tasks through a command-based interface.

### Features

- **Create User:** Create a new Linux user with a home directory and Bash shell.
- **Modify User:** Change an existing user's login shell.
- **Delete User:** Delete a user account and optionally remove their home directory.
- **Group Management:** Add users to existing Linux groups.
- **Lock User:** Lock a user account to prevent password-based authentication.
- **Unlock User:** Unlock a previously locked user account.
- **User Information:** Display UID, GID, home directory, shell, and group membership.
- **List Users:** Display regular users with UID, username, and home directory.
- **Logging:** Record user management operations with timestamps.
- **Input Validation:** Validate usernames and check user and group existence.
- **Root Permission Check:** Require root privileges to execute the script.

### Requirements

- Linux operating system
- Bash
- Root or sudo privileges
- Standard Linux utilities:
  - `useradd`
  - `usermod`
  - `userdel`
  - `passwd`
  - `id`
  - `getent`
  - `groups`
  - `awk`

### Installation & Execution

```bash
chmod +x user_management.sh
```

Run the script using:

```bash
bash ./user_management.sh <operation> <username> [additional_argument]
```

### Available Commands

| Command | Description | Example |
|---|---|---|
| `create` | Create a new user | `bash ./user_management.sh create john` |
| `modify` | Change user's login shell | `bash ./user_management.sh modify john /bin/zsh` |
| `delete` | Delete a user and home directory | `bash ./user_management.sh delete john` |
| `add-group` | Add user to a group | `bash ./user_management.sh add-group john developers` |
| `lock` | Lock a user account | `bash ./user_management.sh lock john` |
| `unlock` | Unlock a user account | `bash ./user_management.sh unlock john` |
| `info` | Display user information | `bash ./user_management.sh info john` |
| `list` | List regular system users | `bash ./user_management.sh list` |

### Sample Output

**1. Creating a User**

```text
$ bash ./user_management.sh create john

User created: john
New password:
Retype new password:
passwd: password updated successfully
```

**2. Modifying a User**

```text
$ bash ./user_management.sh modify john /bin/zsh

Shell updated for john
```

**3. Adding a User to a Group**

```text
$ bash ./user_management.sh add-group john developers

john added to developers
```

**4. Locking a User**

```text
$ bash ./user_management.sh lock john

User locked: john
```

**5. Displaying User Information**

```text
$ bash ./user_management.sh info john

==========================================
USER INFORMATION
==========================================
uid=1001(john) gid=1001(john) groups=1001(john),1002(developers)
john:x:1001:1001::/home/john:/bin/zsh
john : john developers
==========================================
```

**6. Listing Users**

```text
$ bash ./user_management.sh list

==========================================
SYSTEM USERS
==========================================
john                 UID: 1001     HOME: /home/john
admin                UID: 1002     HOME: /home/admin
==========================================
```

**7. Deleting a User**

```text
$ bash ./user_management.sh delete john

WARNING: This will delete user john.
Are you sure? (yes/no): yes
User deleted: john
```

### Log File

The script generates a log file named:

```text
user_management.log
```

Each successful operation is recorded with a timestamp.

Example:

```text
2026-12-01 10:30:15 | CREATED user=john
2026-12-01 10:35:20 | MODIFIED user=john shell=/bin/zsh
2026-12-01 10:40:10 | GROUP_ADDED user=john group=developers
2026-12-01 10:45:30 | LOCKED user=john
2026-12-01 10:50:00 | DELETED user=john
```

### Configuration

| Variable | Description | Default |
|---|---|---|
| `LOG_FILE` | File used to record management operations | `user_management.log` |
| `GREEN` | Success message color | Green |
| `RED` | Error message color | Red |
| `YELLOW` | Warning message color | Yellow |
| `NC` | Reset terminal color | No Color |

**Note:** User deletion with `userdel -r` removes the user's home directory and mail spool where supported. Review the account and its data before confirming deletion.


<a id="service-management"></a>

## 9. Service Management Script (`service_management.sh`)

### Overview

A Bash utility for managing Linux services through systemd. It simplifies common service administration tasks and records service management operations in a log file.

### Features

- **Start Service:** Start a stopped systemd service.
- **Stop Service:** Stop a running systemd service.
- **Restart Service:** Restart a service.
- **Reload Service:** Reload service configuration without performing a full restart, if supported by the service.
- **Enable Service:** Configure a service to start automatically during system boot.
- **Disable Service:** Prevent a service from starting automatically during system boot.
- **Service Status:** Display detailed information about a service, including its active state.
- **List Running Services:** Display all currently running systemd services.
- **Service Validation:** Check whether the specified service unit exists before performing an operation.
- **Dependency Check:** Verify that `systemctl` is available before execution.
- **Logging:** Record successful and failed service management operations with timestamps.
- **Colored Output:** Display success, error, and warning messages using terminal colors.

### Requirements

- Linux operating system using systemd
- Bash
- `systemctl` (systemd)
- `awk`
- `grep`
- Root or sudo privileges for operations that require elevated permissions

### Installation & Execution

```bash
chmod +x service_management.sh
```

Run the script using:

```bash
bash ./service_management.sh <operation> <service_name>
```

### Available Commands

| Command | Description | Example |
|---|---|---|
| `start` | Start a service | `bash ./service_management.sh start nginx` |
| `stop` | Stop a service | `bash ./service_management.sh stop nginx` |
| `restart` | Restart a service | `bash ./service_management.sh restart nginx` |
| `reload` | Reload service configuration | `bash ./service_management.sh reload nginx` |
| `enable` | Enable service at boot | `bash ./service_management.sh enable nginx` |
| `disable` | Disable service at boot | `bash ./service_management.sh disable nginx` |
| `status` | Display service status | `bash ./service_management.sh status nginx` |
| `list` | List currently running services | `bash ./service_management.sh list` |

### Sample Output

**1. Starting a Service**

```text
$ bash ./service_management.sh start nginx

Service started: nginx
```

**2. Stopping a Service**

```text
$ bash ./service_management.sh stop nginx

Stopping service: nginx
Service stopped: nginx
```

**3. Restarting a Service**

```text
$ bash ./service_management.sh restart nginx

Service restarted: nginx
```

**4. Reloading a Service**

```text
$ bash ./service_management.sh reload nginx

Service configuration reloaded: nginx
```

**5. Enabling a Service**

```text
$ bash ./service_management.sh enable nginx

Service enabled at boot: nginx
```

**6. Displaying Service Status**

```text
$ bash ./service_management.sh status nginx

● nginx.service - A high performance web server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; enabled)
     Active: active (running)
```

**7. Listing Running Services**

```text
$ bash ./service_management.sh list

UNIT             LOAD   ACTIVE SUB     DESCRIPTION
nginx.service    loaded active running A high performance web server
ssh.service      loaded active running OpenBSD Secure Shell server
cron.service     loaded active running Regular background program processing daemon
```

**8. Handling Invalid Services**

```text
$ bash ./service_management.sh start invalid-service

Service unit not found: invalid-service
```

### Log File

The script generates a log file named:

```text
service_management.log
```

Each start, stop, restart, reload, enable, and disable operation is recorded with a timestamp and execution result.

Example:

```text
2026-12-01 10:30:15 | START service=nginx result=SUCCESS
2026-12-01 10:35:20 | STOP service=nginx result=SUCCESS
2026-12-01 10:40:10 | RESTART service=nginx result=SUCCESS
2026-12-01 10:45:30 | RELOAD service=nginx result=SUCCESS
2026-12-01 10:50:00 | ENABLE service=nginx result=SUCCESS
2026-12-01 10:55:00 | DISABLE service=nginx result=SUCCESS
```

### Configuration

| Variable | Description | Default |
|---|---|---|
| `LOG_FILE` | File used to record service operations | `service_management.log` |
| `GREEN` | Success message color | Green |
| `RED` | Error message color | Red |
| `YELLOW` | Warning message color | Yellow |
| `NC` | Reset terminal color | No Color |

### Important Notes

- The script requires a systemd-based Linux distribution. It will not work on systems that use alternatives such as OpenRC or SysVinit.
- Some operations require root privileges. Run the script with `sudo` when necessary.
- Not every service supports `reload`. If unsupported, use `restart` when appropriate.
- `enable` and `start` are different operations: enabling configures startup at boot, while starting activates the service immediately.
- `disable` does not stop an already running service.
- The `status` command displays systemd output directly and is not recorded in the log file.
- The `list` command displays running services only, not all installed service units.

### Important Notes

- These scripts are designed primarily for Linux distributions. Some commands, package names, and options may differ across distributions.
- Install all required dependencies before executing a script. The required packages are listed in each script's **Prerequisites** section.
- Some scripts require root privileges to access network interfaces, firewall rules, or system-level information. Run them with `sudo` when necessary.
- Use `chmod +x script_name.sh` to grant execution permission before running a script.
- Execute scripts from the project directory or provide the appropriate paths when accessing configuration and log files.
- Some scripts use external utilities such as `ping`, `curl`, `dig`, `traceroute`, `ss`, `ip`, `nc`, and `openssl`. Their availability depends on the installed packages.
- Network checks may produce inaccurate or incomplete results when ICMP traffic, DNS queries, TCP connections, or traceroute probes are blocked by a firewall or network administrator.
- A failed network probe does not always indicate that the destination server is unavailable. Network policies, firewalls, routing rules, and service configurations can affect the results.
- Scripts that monitor network traffic generally collect statistics at execution time. Continuous monitoring scripts may need to remain running to calculate traffic rates accurately.
- Log files are created or updated according to each script's configuration. Ensure the executing user has permission to write to the configured log directory.
- Avoid running firewall-management operations without understanding their effects. Incorrect rules can block SSH access or interrupt existing network connections.
- Validate IP addresses, hostnames, port numbers, and other arguments before execution. Use only trusted destinations and authorized systems for network testing.
- These scripts are intended for system administration, troubleshooting, and learning purposes. Review the script before executing it in production environments.
- Some commands and output formats may vary depending on the Linux distribution and installed utility versions.