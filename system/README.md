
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
