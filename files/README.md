# Linux File Management & Storage Utility Scripts

A collection of essential Bash utility scripts for Linux file management, storage maintenance, backup automation, and filesystem administration.

## Table of Contents

- [Overview](#overview)
- [Usage](#usage)
- [1. Find Large Files (`find_large_files.sh`)](#find-large-files)
- [2. Directory Cleanup (`directory_cleanup.sh`)](#directory-cleanup)
- [3. File Backup (`file_backup.sh`)](#file-backup)
- [4. Archive Files (`archive_files.sh`)](#archive-files)
- [5. Log Rotation (`log_rotation.sh`)](#log-rotation)
- [6. Disk Cleanup (`disk_cleanup.sh`)](#disk-cleanup)
- [7. File Permissions (`file_permissions.sh`)](#file-permissions)
- [8. File Search (`file_search.sh`)](#file-search)

---

| Script | Responsibility |
|---|---|
| `find_large_files.sh` | Find files consuming excessive storage |
| `directory_cleanup.sh` | Remove old temporary directories |
| `file_backup.sh` | Back up important files |
| `archive_files.sh` | Compress old files |
| `log_rotation.sh` | Rotate and archive logs |
| `disk_cleanup.sh` | Clean unnecessary files |
| `file_permissions.sh` | Manage file permissions |
| `file_search.sh` | Search files using patterns |

## Usage

Make the scripts executable:

```bash
chmod +x *.sh
```

Execute a script:

```bash
./find_large_files.sh
```

You can also execute a script directly through Bash:

```bash
bash find_large_files.sh
```

**Note:** Some operations may require `sudo` privileges depending on the directories and files being accessed or modified. Review cleanup, backup, archive, and permission changes before running them on production systems.

---

### Execution

The `find_large_files.sh` script scans a specified directory and identifies files larger than a given size. It displays the largest files in descending order.

**Syntax:**

```bash
./find_large_files.sh [SEARCH_DIR] [MIN_SIZE] [TOP_LIMIT]
```

**Arguments:**

| Argument | Description | Default |
|---|---|---|
| `SEARCH_DIR` | Directory to scan for large files | `/` |
| `MIN_SIZE` | Minimum file size to search for | `100M` |
| `TOP_LIMIT` | Maximum number of results to display | `20` |

**Examples:**

1. Scan the entire filesystem using default configurations:

```bash
sudo ./find_large_files.sh
```

2. Scan a specific directory:

```bash
./find_large_files.sh /var/log
```

3. Find files larger than 500 MB:

```bash
./find_large_files.sh /home 500M
```

4. Display the top 10 files larger than 100 MB:

```bash
./find_large_files.sh /var 100M 10
```

5. Scan a directory for files larger than 1 GB and display the top 5:

```bash
./find_large_files.sh /home 1G 5
```

**Supported Size Units:**

- `K` – Kilobytes
- `M` – Megabytes
- `G` – Gigabytes
- `T` – Terabytes

**Sample Output:**

```text
====================================
       LARGE FILE SCANNER
====================================

Search Directory : /var/log
Minimum Size     : 100M
Top Results      : 20

Searching for large files...

1.2GB  /var/log/application.log
850MB  /var/log/system.log
450MB  /var/log/archive.log

Scan completed.
```

**Requirements:**

- Linux environment with GNU `find`, `sort`, `head`, and `numfmt`.
- Execute with `sudo` if you need access to protected directories.
- The script suppresses permission-related errors and displays only accessible files.

**Note:** The script scans recursively. Searching the entire filesystem (`/`) may take some time depending on disk size and permissions.



## General Notes

- Review each script's variables and command-line arguments before execution.
- Test cleanup and permission-management scripts on non-production data first.
- Use `sudo` only when elevated permissions are necessary.
- Keep backups in a separate storage location and periodically verify that they can be restored.
- The exact options, thresholds, paths, and output depend on each script's implementation.
