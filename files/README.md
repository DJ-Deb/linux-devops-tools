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

---

<a id="find-large-files"></a>

### 1. Find Large Files (`find_large_files.sh`)

Scans a specified directory and identifies files consuming excessive disk space. Displays the largest files based on the specified minimum file size and result limit.

**Features:**
- Search for files larger than a specified size.
- Specify a custom directory to scan.
- Configure the minimum file size.
- Limit the number of results displayed.
- Sort results by file size in descending order.
- Display file sizes in human-readable format.

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x find_large_files.sh
```

3. Execute the script with default configuration:

```bash
./find_large_files.sh
```

**Execution with Custom Arguments:**

The script accepts three optional command-line arguments:

| Argument | Description | Default Value |
|---|---|---|
| `$1` | Directory to search | `/` |
| `$2` | Minimum file size | `100M` |
| `$3` | Maximum number of results | `20` |

**Syntax:**

```bash
./find_large_files.sh [SEARCH_DIR] [MIN_SIZE] [TOP_LIMIT]
```

**Examples:**

1. Search the entire filesystem for files larger than 100 MB:

```bash
./find_large_files.sh
```

2. Search `/var/log` for files larger than 50 MB:

```bash
./find_large_files.sh /var/log 50M
```

3. Search `/home` for files larger than 200 MB and display the top 10 results:

```bash
./find_large_files.sh /home 200M 10
```

4. Search the current directory for files larger than 500 MB and display the top 5 results:

```bash
./find_large_files.sh . 500M 5
```

**Alternative Execution Using Bash:**

```bash
bash find_large_files.sh /var/log 50M 10
```

**Expected Output:**

```text
====================================
       LARGE FILE SCANNER
====================================

Search Directory : /var/log
Minimum Size     : 50M
Top Results      : 10

Searching for large files...

125MB  /var/log/syslog
98MB   /var/log/application.log
75MB   /var/log/auth.log
62MB   /var/log/kern.log

Scan completed.
```

**Requirements:**
- Linux operating system
- Bash shell
- `find` utility
- `sort` utility
- `head` utility
- `numfmt` utility (usually provided by GNU Coreutils)

**Notes:**
- The default search directory is `/`, which scans the entire filesystem.
- Files that cannot be accessed are silently skipped.
- Use `sudo` if you need permission to scan restricted directories.
- File sizes are displayed using human-readable units such as KB, MB, and GB.
- The script only scans and displays files. It does not delete or modify them.
- The expected output is illustrative. Actual results depend on your filesystem.



## General Notes

- Review each script's variables and command-line arguments before execution.
- Test cleanup and permission-management scripts on non-production data first.
- Use `sudo` only when elevated permissions are necessary.
- Keep backups in a separate storage location and periodically verify that they can be restored.
- The exact options, thresholds, paths, and output depend on each script's implementation.
