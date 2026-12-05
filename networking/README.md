# Linux Network & Connectivity Utility Scripts

A collection of practical Bash utility scripts for Linux network diagnostics, connectivity monitoring, DNS resolution, port checks, SSL/TLS certificate monitoring, HTTP health checks, firewall administration, and network troubleshooting.

## Table of Contents

- [Network Connectivity Check(`connectivity_check.sh`)](#connectivity-check)
- [Port Listening Check(`port_check.sh`)](#port-check)
- [DNS Lookup(`dns_lookup.sh`)](#dns-lookup)
- [Network Interface Monitor(`network_monitor.sh`)](#network-monitor)
- [SSL Expiry Check(`ssl_expiry_check.sh`)](#ssl-expiry-check)
- [HTTP Endpoint Health Check(`http_health_check.sh`)](#http-health-check)
- [Firewall Manager(`firewall_manager.sh`)](#firewall-manager)
- [Network Traffic Monitor(`network_traffic_monitor.sh`)](#network-traffic-monitor)
- [Network Routing Inspector(`route_check.sh`)](#route-check)
- [Traceroute Network Path Analyzer(`traceroute_check.sh`)](#traceroute-check)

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

<a id="network-monitor"></a>

### 4. Network Interface Monitor (`network_monitor.sh`)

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
chmod +x network_monitor.sh
```

3. Execute the script:

**Monitor all network interfaces:**

```bash
bash ./network_monitor.sh
```

**Monitor a specific network interface:**

```bash
bash ./network_monitor.sh eth0
```

**Monitor a wireless interface:**

```bash
bash ./network_monitor.sh wlan0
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

<a id="ssl-expiry-check"></a>

### 5. SSL Certificate Expiration Check (`ssl_expiry_check.sh`)

Checks the SSL/TLS certificate of a specified domain and retrieves its expiration date. Calculates the remaining validity period and identifies certificates that are expired or approaching expiration. Useful for DevOps engineers to monitor HTTPS certificates and prevent unexpected SSL expiration issues.

**Features:**
- Retrieve SSL/TLS certificates from remote domains.
- Support custom HTTPS ports.
- Use port `443` by default.
- Retrieve certificate expiration dates using OpenSSL.
- Calculate remaining certificate validity in days.
- Identify expired SSL certificates.
- Generate warnings when certificates are approaching expiration.
- Configure the certificate expiration warning threshold.
- Validate domain and port arguments.
- Apply a connection timeout to prevent indefinite execution.
- Return different exit codes based on certificate status.

**Prerequisites:**

Install the required dependencies:

```bash
# Ubuntu / Debian
sudo apt update
sudo apt install openssl coreutils

# RHEL / CentOS / Fedora
sudo dnf install openssl coreutils
```

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x ssl_expiry_check.sh
```

3. Execute the script:

**Check SSL certificate using the default port (443):**

```bash
bash ./ssl_expiry_check.sh google.com
```

**Check SSL certificate using a custom port:**

```bash
bsah ./ssl_expiry_check.sh example.com 443
```

**Check SSL certificate on a custom application port:**

```bash
bash ./ssl_expiry_check.sh example.com 8443
```

**Example Output:**

```text
==========================================
       SSL CERTIFICATE CHECK
==========================================

Domain : google.com
Port   : 443

Expiration Date : Jun 15 23:59:59 2027 GMT
Days Remaining  : 192
STATUS          : VALID
SSL certificate is healthy.
```

**Certificate Status:**

| Status | Description |
|---|---|
| `VALID` | Certificate has more than 30 days remaining. |
| `WARNING` | Certificate expires within 30 days. |
| `EXPIRED` | Certificate has already expired. |

**Exit Codes:**

| Exit Code | Description |
|---|---|
| `0` | Certificate is valid and healthy. |
| `1` | Missing domain, invalid port, or missing OpenSSL dependency. |
| `2` | Certificate retrieval or expiration-date parsing failed. |
| `3` | SSL certificate has expired. |
| `4` | Certificate expires within the warning threshold. |

**Configuration:**

You can customize the warning threshold by modifying:

```bash
WARNING_DAYS=30
```

For example, to receive warnings 15 days before expiration:

```bash
WARNING_DAYS=15
```

**Note:**
- The script checks certificate expiration only; it does not perform complete certificate-chain, hostname, or trust validation.
- The remote server must be reachable, and the specified port must provide an SSL/TLS service.
- SNI (Server Name Indication) is enabled through the `-servername` option.
- The `timeout` command is used to prevent connections from hanging indefinitely.
- The script uses GNU `date` syntax (`date -d`), so it is intended for Linux systems.

<a id="http-health-check"></a>

### 6. HTTP Endpoint Health Check (`http_health_check.sh`)

Monitors the availability and health of HTTP/HTTPS endpoints by sending HTTP requests and validating the returned status codes. Retrieves response time and remote server IP address to help DevOps engineers monitor application availability and troubleshoot endpoint connectivity issues.

**Features:**
- Check HTTP and HTTPS endpoint availability.
- Validate HTTP response status codes.
- Configure an expected HTTP status code.
- Follow HTTP redirects automatically.
- Measure endpoint response time.
- Retrieve the remote server IP address.
- Configure connection and total request timeouts.
- Detect connection failures and unavailable endpoints.
- Display HEALTHY, UNHEALTHY, and UNAVAILABLE statuses.
- Return appropriate exit codes based on health-check results.

**Prerequisites:**

Install the required dependency:

```bash
# Ubuntu / Debian
sudo apt update
sudo apt install curl

# RHEL / CentOS / Fedora
sudo dnf install curl
```

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x http_health_check.sh
```

3. Execute the script:

**Check an endpoint with the default expected status code (200):**

```bash
bash ./http_health_check.sh https://google.com
```

**Check an application API endpoint:**

```bash
bash./http_health_check.sh https://example.com/api/health
```

**Check an endpoint with a custom expected status code:**

```bash
bash ./http_health_check.sh https://example.com/api/health 201
```

**Check an endpoint expecting a redirect response:**

```bash
bash ./http_health_check.sh https://example.com 301
```

**Example Output:**

```text
==========================================
          HTTP HEALTH CHECK
==========================================

URL             : https://example.com
Expected Status: 200
Timeout         : 10s

HTTP Status     : 200
Response Time   : 0.245s
Remote IP       : 93.184.216.34

STATUS          : HEALTHY
Endpoint is responding successfully.
```

**Health Check Status:**

| Status | Description |
|---|---|
| `HEALTHY` | Endpoint returned the expected HTTP status code. |
| `UNHEALTHY` | Endpoint responded but returned an unexpected HTTP status code. |
| `UNAVAILABLE` | Connection failed or the request timed out. |

**Exit Codes:**

| Exit Code | Description |
|---|---|
| `0` | Endpoint returned the expected HTTP status code. |
| `1` | Missing URL, invalid expected status code, or missing curl dependency. |
| `2` | HTTP request failed or connection timed out. |
| `3` | Endpoint returned an unexpected HTTP status code. |

**Configuration:**

You can customize the request timeout by modifying:

```bash
TIMEOUT=10
```

For example, to allow requests up to 20 seconds:

```bash
TIMEOUT=20
```

**Note:**
- The script follows HTTP redirects using the `-L` option.
- The expected status code is compared against the final response after redirects.
- HTTP 4xx and 5xx responses are treated as unhealthy unless explicitly specified as the expected status.
- The script checks HTTP availability and response status, not application-level functionality.
- The script currently accepts any URL supported by curl; use trusted URLs when executing health checks.

<a id="firewall-manager"></a>

### 7. Firewall Manager (`firewall_manager.sh`)

A command-line firewall management utility for Linux systems using UFW (Uncomplicated Firewall). Allows administrators and DevOps engineers to manage firewall rules, control network access, allow or deny specific ports and IP addresses, and monitor firewall status through a single Bash script.

**Features:**
- Display firewall status and detailed configuration.
- Enable and disable the UFW firewall.
- Allow incoming traffic on specific TCP ports.
- Allow incoming traffic on specific UDP ports.
- Deny incoming traffic on specific TCP or UDP ports.
- Delete existing allow or deny firewall rules.
- Allow traffic from specific IPv4 addresses.
- Deny traffic from specific IPv4 addresses.
- Validate port numbers and network protocols.
- Validate IPv4 addresses using Python's `ipaddress` module.
- Reset all firewall rules with interactive confirmation.
- Require root privileges for firewall operations.
- Provide command-line arguments for firewall management.

**Prerequisites:**

The script requires UFW and Python 3.

Install the required dependencies:

```bash
# Ubuntu / Debian
sudo apt update
sudo apt install ufw python3

# RHEL / CentOS / Fedora
sudo dnf install ufw python3
```

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x firewall_manager.sh
```

3. Execute the script using `sudo`:

**Check firewall status:**

```bash
bash ./firewall_manager.sh status
```

**Enable firewall:**

```bash
bash ./firewall_manager.sh enable
```

**Disable firewall:**

```bash
bash ./firewall_manager.sh disable
```

**Allow a TCP port:**

```bash
bash ./firewall_manager.sh allow 443 tcp
```

**Allow a UDP port:**

```bash
bash ./firewall_manager.sh allow 53 udp
```

**Deny a port:**

```bash
bash ./firewall_manager.sh deny 8080 tcp
```

**Delete an existing firewall rule:**

```bash
bash ./firewall_manager.sh delete 8080 tcp
```

**Allow traffic from a specific IP address:**

```bash
bash ./firewall_manager.sh allow-ip 192.168.1.100
```

**Deny traffic from a specific IP address:**

```bash
bash ./bash.sh deny-ip 192.168.1.200
```

**Reset all firewall rules:**

```bash
bash ./firewall_manager.sh reset
```

The reset operation requires interactive confirmation:

```text
Reset ALL firewall rules? (yes/no):
```

Enter `yes` to proceed.

**Example Output:**

```text
==========================================
Firewall status
==========================================

Status: active

To                         Action      From
--                         ------      ----
443/tcp                    ALLOW       Anywhere
53/udp                     ALLOW       Anywhere
8080/tcp                   DENY        Anywhere
```

**Available Commands:**

| Command | Description |
|---|---|
| `status` | Display firewall status and configuration. |
| `enable` | Enable the UFW firewall. |
| `disable` | Disable the UFW firewall. |
| `allow` | Allow traffic on a specified port and protocol. |
| `deny` | Deny traffic on a specified port and protocol. |
| `delete` | Delete a matching allow or deny port rule. |
| `allow-ip` | Allow traffic from a specific IPv4 address. |
| `deny-ip` | Deny traffic from a specific IPv4 address. |
| `reset` | Remove all firewall rules after confirmation. |

**Exit Codes:**

| Exit Code | Description |
|---|---|
| `0` | Firewall operation completed successfully. |
| `1` | Invalid arguments, missing dependencies, insufficient privileges, or validation failure. |

**Note:**
- Run the script with `sudo` because firewall configuration requires root privileges.
- UFW must be installed on the Linux system.
- The script currently supports IPv4 address validation only.
- The default protocol for port operations is TCP.
- Firewall rule changes can affect SSH and remote server connectivity.
- Before enabling UFW on a remote server, ensure that SSH access (usually port 22) is allowed to avoid locking yourself out.
- The `reset` operation removes existing firewall rules and should be used carefully.

<a id="network-traffic-monitor"></a>

### 8. Network Traffic Monitor (`network_traffic_monitor.sh`)

A real-time network traffic monitoring utility for Linux systems. Tracks incoming (RX) and outgoing (TX) network traffic across network interfaces and calculates bandwidth usage in KB/s. Displays live traffic statistics in the terminal and records monitoring data in a CSV-compatible log file.

**Features:**
- Monitor all available network interfaces simultaneously.
- Monitor a specific network interface.
- Calculate real-time incoming (RX) bandwidth.
- Calculate real-time outgoing (TX) bandwidth.
- Display bandwidth usage in KB/s.
- Track cumulative received and transmitted traffic during the monitoring session.
- Automatically convert traffic values into B, KB, MB, and GB.
- Display live network statistics in a continuously refreshed terminal.
- Configure the monitoring interval.
- Record traffic statistics with timestamps.
- Generate CSV-compatible monitoring logs.
- Stop monitoring using `Ctrl+C`.

**Prerequisites:**

The script requires Bash 4 or later, `awk`, and standard Linux utilities.

```bash
# Ubuntu / Debian
sudo apt update
sudo apt install bash gawk coreutils

# RHEL / CentOS / Fedora
sudo dnf install bash gawk coreutils
```

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x network_traffic_monitor.sh
```

3. Execute the script:

**Monitor all network interfaces:**

```bash
bash ./network_traffic_monitor.sh
```

**Monitor a specific network interface:**

```bash
bash ./network_traffic_monitor.sh eth0
```

**Monitor a wireless interface:**

```bash
bash ./network_traffic_monitor.sh wlan0
```

**Identify available network interfaces:**

```bash
ls /sys/class/net/
```

**Example Output:**

```text
Network Traffic Monitor
Monitoring interval: 2s
Press Ctrl+C to stop.

========== NETWORK TRAFFIC MONITOR ==========
Timestamp: 2026-12-05 15:30:00
Interval: 2s

INTERFACE    INCOMING        OUTGOING        TOTAL RX       TOTAL TX
--------------------------------------------------------------------------
eth0         125.45 KB/s     45.32 KB/s      250.90 KB      90.64 KB
lo           12.50 KB/s      12.50 KB/s      25.00 KB       25.00 KB

Monitoring active...
Log file: ./network_traffic.log
```

**Configuration:**

You can customize the monitoring interval:

```bash
INTERVAL=2
```

For example, to collect traffic statistics every 5 seconds:

```bash
INTERVAL=5
```

You can also customize the log file location:

```bash
LOG_FILE="./network_traffic.log"
```

**Log File:**

All monitoring records are appended to:

```text
network_traffic.log
```

The log file uses CSV-compatible columns:

| Column | Description |
|---|---|
| `Timestamp` | Date and time of the measurement. |
| `Interface` | Network interface name. |
| `RX_KBps` | Incoming bandwidth in KB/s. |
| `TX_KBps` | Outgoing bandwidth in KB/s. |
| `RX_Total` | Cumulative received traffic during the session. |
| `TX_Total` | Cumulative transmitted traffic during the session. |

**Exit / Stop:**

Press the following keyboard combination to stop monitoring:

```text
Ctrl + C
```

**Note:**
- Traffic statistics are collected from `/sys/class/net/` interface counters.
- Bandwidth is calculated using the difference between consecutive traffic measurements.
- Cumulative totals represent traffic observed during the current monitoring session, not lifetime interface traffic.
- The monitoring interval determines the frequency of bandwidth calculations.
- The script requires Bash 4+ because it uses associative arrays.
- Run the script in an interactive terminal because it uses `clear` to refresh the display.

<a id="route-check"></a>

### 9. Network Routing Inspector (`route_check.sh`)

A Linux network routing inspection utility that displays IPv4 and IPv6 routing tables, identifies default gateways, checks gateway reachability, and inspects routing decisions for specific destination IP addresses. Helps DevOps engineers and system administrators troubleshoot network routing and connectivity issues.

**Features:**
- Display the complete IPv4 routing table.
- Display the complete IPv6 routing table.
- Identify configured IPv4 default gateways.
- Display gateway IP addresses and associated network interfaces.
- Check default gateway reachability using ICMP ping.
- Inspect routing paths to specific destination IP addresses.
- Display network interfaces with their assigned IP addresses.
- Display network routing policies and rules.
- Provide color-coded PASS, FAIL, and WARN messages.
- Generate timestamped execution logs.
- Support optional destination IP inspection.
- Validate required networking dependencies.

**Prerequisites:**

The script requires `iproute2`, `iputils-ping`, and standard Linux utilities.

```bash id="3x0qvs"
# Ubuntu / Debian
sudo apt update
sudo apt install iproute2 iputils-ping gawk

# RHEL / CentOS / Fedora
sudo dnf install iproute iputils gawk
```

**Execution:**

1. Navigate to the directory containing the script:

```bash id="0cmtk4"
cd linux-scripts
```

2. Give execution permission:

```bash id="a5drmz"
chmod +x route_check.sh
```

3. Execute the script:

**Inspect all network routing information:**

```bash id="q6xb4y"
bash ./route_check.sh
```

**Inspect the routing path to a specific destination:**

```bash id="9g4k1v"
bash ./route_check.sh 8.8.8.8
```

**Inspect the routing path to Google's DNS server:**

```bash id="x2rf3j"
bash ./route_check.sh 1.1.1.1
```

**Example Output:**

```text id="s8wn35"
========== NETWORK INTERFACES ==========
lo               UNKNOWN        127.0.0.1/8
eth0             UP             192.168.1.10/24

========== IPV4 ROUTING TABLE ==========
default via 192.168.1.1 dev eth0
192.168.1.0/24 dev eth0 proto kernel scope link

========== IPV6 ROUTING TABLE ==========
::1 dev lo proto kernel metric 256

========== DEFAULT GATEWAY ==========
default via 192.168.1.1 dev eth0
Gateway: 192.168.1.1
Interface: eth0
[PASS] Gateway reachable

========== ROUTING RULES ==========
0: from all lookup local
32766: from all lookup main
32767: from all lookup default

========== DESTINATION ROUTE ==========
Destination: 8.8.8.8
8.8.8.8 via 192.168.1.1 dev eth0 src 192.168.1.10

Routing inspection completed
```

**Log File:**

Execution summaries are stored in:

```text
route_check.log
```

**Exit Codes:**

| Exit Code | Description |
|---|---|
| `0` | Routing inspection completed. |
| `1` | Required networking dependency is missing. |
| `2` | Invalid command-line arguments. |

**Note:**
- The script displays routing information without modifying network configuration.
- Gateway reachability is checked using ICMP ping.
- A gateway that does not respond to ping may still be operational because ICMP traffic can be blocked.
- Destination route inspection uses the Linux kernel routing table to determine the selected route.
- The optional destination argument should be an IP address because the script uses `ip route get`, not DNS resolution.
- The routing information displayed depends on the current network configuration and routing policies.

<a id="traceroute-check"></a>

### 10. Traceroute Network Path Analyzer (`traceroute_check.sh`)

A network diagnostic utility that traces the network path between a local Linux machine and a specified destination. Identifies intermediate routers (hops), measures response times, and helps DevOps engineers troubleshoot routing issues, network latency, and connectivity problems.

**Features:**
- Trace the network route to a domain or IP address.
- Identify intermediate network hops between source and destination.
- Display hop IP addresses without hostname resolution.
- Configure the maximum number of hops.
- Configure the timeout for each probe.
- Send multiple probes per hop.
- Support both `traceroute` and `tracepath` utilities.
- Automatically detect available tracing utilities.
- Display network path information in the terminal.
- Generate timestamped diagnostic logs.
- Validate destination, maximum hops, and timeout arguments.
- Provide configurable tracing parameters.

**Prerequisites:**

Install either `traceroute` or `tracepath`.

```bash
# Ubuntu / Debian
sudo apt update
sudo apt install traceroute iputils-tracepath

# RHEL / CentOS / Fedora
sudo dnf install traceroute iputils
```

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x traceroute_check.sh
```

3. Execute the script:

**Trace a domain using default settings:**

```bash
bash ./traceroute_check.sh google.com
```

**Trace an IP address:**

```bash
bash ./traceroute_check.sh 8.8.8.8
```

**Specify the maximum number of hops:**

```bash
bash ./traceroute_check.sh google.com 20
```

**Specify maximum hops and timeout:**

```bash
bash ./traceroute_check.sh example.com 30 5
```

**Example Output:**

```text
Starting network path analysis...

========== TRACEROUTE DIAGNOSTICS ==========
Destination : google.com
Maximum hops: 30
Timeout     : 3s
Probes      : 3

traceroute to google.com (...)
 1  192.168.1.1
 2  10.10.0.1
 3  172.16.0.1
 4  ...
 5  ...

[INFO] Trace completed.
```

**Configuration:**

You can customize the default monitoring parameters:

```bash
MAX_HOPS=30
TIMEOUT=3
PROBES=3
LOG_FILE="./traceroute_check.log"
```

| Variable | Description | Default |
|---|---|---|
| `MAX_HOPS` | Maximum number of network hops. | `30` |
| `TIMEOUT` | Timeout per probe in seconds. | `3` |
| `PROBES` | Number of probes per hop (traceroute only). | `3` |
| `LOG_FILE` | Diagnostic log file location. | `./traceroute_check.log` |

**Log File:**

Traceroute diagnostic results are appended to:

```text
traceroute_check.log
```

Each log entry includes:
- Execution timestamp.
- Destination hostname or IP address.
- Traceroute output.
- Intermediate hop information.
- Probe response information.

**Exit Codes:**

| Exit Code | Description |
|---|---|
| `0` | Tracing completed successfully or the script completed its execution. |
| `1` | Neither `traceroute` nor `tracepath` is installed. |
| `2` | Invalid arguments or usage. |

**Note:**
- Routers may block or restrict traceroute probes, resulting in `*` entries or missing hop responses.
- Missing responses do not necessarily indicate a network failure.
- `traceroute` and `tracepath` use different probing methods and may produce different results.
- The configured probe count applies only to the `traceroute` implementation.
- The script prioritizes `traceroute` when both utilities are installed.
- Traceroute helps identify where delays or routing issues may occur, but does not independently prove the exact cause of a network problem.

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