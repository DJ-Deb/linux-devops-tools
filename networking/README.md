# Linux Network & Connectivity Utility Scripts

A collection of practical Bash utility scripts for Linux network diagnostics, connectivity monitoring, DNS resolution, port checks, SSL/TLS certificate monitoring, HTTP health checks, firewall administration, and network troubleshooting.

## Table of Contents

- [Connectivity Check(`connectivity_check.sh`)](#connectivity-check)
- [Port Check(`port_check.sh`)](#port-check)
- [DNS Lookup(`dns_lookup.sh`)](#dns-lookup)
- [Network Monitor(`network_monitor.sh`)](#network-monitor)
- [SSL Expiry Check(`ssl_expiry_check.sh`)](#ssl-expiry-check)
- [HTTP Health Check(`http_health_check.sh`)](#http-health-check)
- [Firewall Manager(`firewall_manager.sh`)](#firewall-manager)
- [Network Traffic Monitor(`network_traffic_monitor.sh`)](#network-traffic-monitor)
- [Route Check(`route_check.sh`)](#route-check)
- [Traceroute Check(`traceroute_check.sh`)](#traceroute-check)

---

| Script | Responsibility |
|---|---|
| `connectivity_check.sh` | Verify connectivity to remote hosts and servers |
| `port_check.sh` | Check whether a local or remote port is listening or accessible |
| `dns_lookup.sh` | Resolve DNS records and inspect DNS configuration |
| `network_monitor.sh` | Monitor network interfaces and their operational status |
| `ssl_expiry_check.sh` | Check SSL/TLS certificate validity and expiration |
| `http_health_check.sh` | Check website and API endpoint availability |
| `firewall_manager.sh` | Inspect and manage firewall rules using supported firewall tools |
| `network_traffic_monitor.sh` | Monitor incoming and outgoing network traffic |
| `route_check.sh` | Inspect routing tables and default gateway configuration |
| `traceroute_check.sh` | Trace network paths to help diagnose connectivity issues |

---

 <a id="connectivity-check"></a>

### 1. Network Connectivity Check (`connectivity_check.sh`)

Checks network connectivity for a specified hostname or IP address. Performs DNS resolution, ICMP ping, and TCP port connectivity checks to identify potential network issues.

**Features:**
- Check DNS resolution using `getent`.
- Verify host reachability using ICMP ping.
- Check TCP port connectivity using Netcat (`nc`).
- Support checking multiple TCP ports in a single execution.
- Configure connection timeout.
- Display color-coded PASS, FAIL, and WARN messages.
- Generate timestamped logs in `connectivity_check.log`.
- Return appropriate exit codes based on check results.

**Prerequisites:**

Install the required utilities:

```bash
# Ubuntu / Debian
sudo apt install iputils-ping netcat-openbsd

# RHEL / CentOS / Fedora
sudo dnf install iputils nmap-ncat
```

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x connectivity_check.sh
```

3. Execute the script:

**Check DNS and Ping only:**

```bash
bash ./connectivity_check.sh google.com
```

**Check DNS, Ping, and a single TCP port:**

```bash
bash ./connectivity_check.sh google.com 443
```

**Check DNS, Ping, and multiple TCP ports:**

```bash
bash ./connectivity_check.sh google.com 80 443 8080
```

**Check connectivity using an IP address:**

```bash
bash ./connectivity_check.sh 8.8.8.8
```

**Example Output:**

```text
[2026-12-05 15:30:00] Starting connectivity check for google.com

[PASS] DNS resolution: google.com
[PASS] Ping: google.com
[PASS] TCP: google.com:80
[PASS] TCP: google.com:443

[2026-12-05 15:30:02] Connectivity check completed successfully.
```

**Exit Codes:**

| Exit Code | Description |
|---|---|
| `0` | All connectivity checks passed. |
| `1` | One or more connectivity checks failed. |
| `2` | Invalid usage or missing arguments. |

**Log File:**

All execution summaries are stored in:

```text
connectivity_check.log
```

**Note:** Ping failures do not necessarily indicate that a host is unreachable. Some servers and networks block ICMP traffic while allowing TCP connections.

 <a id="port-check"></a>

### 2. Port Listening Check (`port_check.sh`)

Checks whether a specified TCP port is currently in the LISTENING state on the local Linux machine. Uses the `ss` networking utility to identify active listening ports.

**Features:**
- Check whether a specific TCP port is listening.
- Validate port numbers (1–65535).
- Identify active listening TCP ports.
- Display SUCCESS, WARNING, and ERROR messages.
- Return appropriate exit codes based on the check result.

**Prerequisites:**

Install the `ss` utility if it is not already available:

```bash
# Ubuntu / Debian
sudo apt install iproute2

# RHEL / CentOS / Fedora
sudo dnf install iproute
```

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x port_check.sh
```

3. Execute the script by providing a port number:

**Check common application ports:**

```bash
# HTTP
bash ./port_check.sh 80

# HTTPS
bash ./port_check.sh 443

# SSH
bash ./port_check.sh 22

# MySQL
bash ./port_check.sh 3306

# Node.js
bsah ./port_check.sh 3000
```

**Example Output:**

```text
SUCCESS: Port 3000 is LISTENING
```

If the port is not listening:

```text
WARNING: Port 3000 is NOT LISTENING
```

If an invalid port is provided:

```text
ERROR: Invalid port number: 70000
```

**Exit Codes:**

| Exit Code | Description |
|---|---|
| `0` | Port is listening. |
| `1` | Missing or invalid port argument. |
| `2` | Port is not listening. |

**Note:** This script checks TCP listening sockets only. It does not verify whether the application is responding correctly or whether the port is accessible from another machine. Run with `sudo` if you need visibility into sockets restricted by system permissions.

 <a id="dns-lookup"></a>

### 3. DNS Lookup (`dns_lookup.sh`)

Performs DNS queries for a specified domain name and retrieves various DNS records using the `dig` command-line utility. Helps network administrators and DevOps engineers inspect domain configurations and troubleshoot DNS-related issues.

**Features:**
- Retrieve IPv4 addresses (A records).
- Retrieve IPv6 addresses (AAAA records).
- Identify canonical domain names (CNAME records).
- Retrieve mail server information (MX records).
- Identify authoritative name servers (NS records).
- Retrieve domain text records (TXT records).
- Retrieve Start of Authority information (SOA records).
- Check whether the required `dig` dependency is installed.
- Display DNS records in organized sections.

**Prerequisites:**

Install the `dig` utility:

```bash
# Ubuntu / Debian
sudo apt update
sudo apt install dnsutils

# RHEL / CentOS / Fedora
sudo dnf install bind-utils
```

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x dns_lookup.sh
```

3. Execute the script by providing a domain name:

**Lookup Google DNS records:**

```bash
bash ./dns_lookup.sh google.com
```

**Lookup GitHub DNS records:**

```bash
bash ./dns_lookup.sh github.com
```

**Lookup your own domain:**

```bash
bash ./dns_lookup.sh example.com
```

**Example Output:**

```text
======================================
 DNS Lookup: google.com
======================================

[A RECORD - IPv4]
142.250.x.x

[AAAA RECORD - IPv6]
...

[CNAME RECORD]

[MX RECORD]
...

[NS RECORD]
...

[TXT RECORD]
...

[SOA RECORD]
...

======================================
 DNS Lookup Completed
======================================
```

**Exit Codes:**

| Exit Code | Description |
|---|---|
| `0` | Script completed its DNS lookup commands. |
| `1` | Missing domain argument or required dependency. |

**Note:** An empty result for a particular DNS record does not necessarily indicate a DNS failure. The domain may simply not have that record configured. The script currently displays query results but does not validate individual DNS query response codes.

 <a id="network-interface-monitor"></a>

### 4. Network Interface Monitor (`network_interface_monitor.sh`)

Monitors and displays detailed network interface information for a Linux machine. Retrieves interface status, MAC addresses, assigned IP addresses, network traffic statistics, packet counts, errors, and dropped packets using Linux networking utilities and the `/sys/class/net` filesystem.

**Features:**
- Monitor all available network interfaces.
- Monitor a specific network interface by name.
- Display interface operational status.
- Retrieve MAC addresses.
- Display assigned IPv4 and IPv6 addresses.
- Monitor received and transmitted network traffic.
- Convert network traffic from bytes to megabytes.
- Display received and transmitted packet counts.
- Track received and transmitted network errors.
- Monitor received and transmitted dropped packets.
- Validate network interface names.
- Display information in organized sections.

**Prerequisites:**

The script requires the `ip` command and standard Linux utilities such as `awk`, `sed`, and `cat`.

Install the required package if necessary:

```bash
# Ubuntu / Debian
sudo apt update
sudo apt install iproute2 gawk sed coreutils

# RHEL / CentOS / Fedora
sudo dnf install iproute gawk sed coreutils
```

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x network_interface_monitor.sh
```

3. Execute the script:

**Monitor all network interfaces:**

```bash
bash ./network_interface_monitor.sh
```

**Monitor a specific network interface:**

```bash
bash ./network_interface_monitor.sh eth0
```

**Monitor a wireless interface:**

```bash
bash ./network_interface_monitor.sh wlan0
```

**Identify available network interfaces:**

```bash
ip -o link show
```

**Example Output:**

```text
==========================================
       NETWORK INTERFACE MONITOR
==========================================

------------------------------------------
Interface: eth0
------------------------------------------
Status          : up
MAC Address     : 00:1a:2b:3c:4d:5e
IPv4 Address    : 192.168.1.10/24
IPv6 Address    : fe80::1234/64

----- Traffic Statistics -----
Received        : 125.45 MB
Transmitted     : 45.32 MB
RX Packets      : 105432
TX Packets      : 85432

----- Error Statistics -----
RX Errors       : 0
TX Errors       : 0
RX Dropped      : 0
TX Dropped      : 0

==========================================
       MONITORING COMPLETED
==========================================
```

**Exit Codes:**

| Exit Code | Description |
|---|---|
| `0` | Monitoring completed successfully. |
| `1` | Required dependency missing or requested interface does not exist. |

**Note:**
- Traffic statistics represent cumulative counters since the interface was initialized or its statistics were reset.
- The script reports total traffic, not real-time bandwidth or network speed.
- Interface names vary across Linux systems. Common examples include `eth0`, `ens33`, `enp0s3`, and `wlan0`.
- Some virtual interfaces, loopback interfaces, and wireless interfaces may also appear in the results.

