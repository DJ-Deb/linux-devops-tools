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

<a id="directory-cleanup"></a>

### 2. Directory Cleanup (`directory_cleanup.sh`)

Identifies and removes old directories from a specified target location based on their last modification time. Supports dry-run mode to preview directories before deletion and execute mode to perform the cleanup.

**Features:**
- Identify directories older than a specified number of days.
- Specify a custom target directory.
- Preview directories before deleting them using dry-run mode.
- Require explicit confirmation before deletion.
- Maintain cleanup activity logs.
- Display identified directories and total directory count.
- Delete directories recursively using `rm -rf`.
- Exclude the target directory itself from cleanup.

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x directory_cleanup.sh
```

3. Execute the script with default configuration:

```bash
./directory_cleanup.sh
```

**Execution with Custom Arguments:**

The script accepts three optional command-line arguments:

| Argument | Description | Default Value |
|---|---|---|
| `$1` | Target directory to clean | `/tmp` |
| `$2` | Minimum age of directories in days | `7` |
| `$3` | Cleanup mode (`--dry-run` or `--execute`) | `--dry-run` |

**Syntax:**

```bash
./directory_cleanup.sh [TARGET_DIR] [DAYS_OLD] [MODE]
```

**Examples:**

1. Identify directories older than 7 days inside `/tmp` (default configuration):

```bash
./directory_cleanup.sh
```

2. Identify directories older than 15 days inside `/var/tmp`:

```bash
./directory_cleanup.sh /var/tmp 15
```

3. Preview directories older than 30 days inside `/tmp`:

```bash
./directory_cleanup.sh /tmp 30 --dry-run
```

4. Delete directories older than 10 days inside `/var/tmp` after confirmation:

```bash
./directory_cleanup.sh /var/tmp 10 --execute
```

5. Clean directories older than 5 days inside a custom directory:

```bash
./directory_cleanup.sh /home/user/cache 5 --execute
```

**Alternative Execution Using Bash:**

```bash
bash directory_cleanup.sh /tmp 15 --dry-run
```

**Cleanup Modes:**

| Mode | Description |
|---|---|
| `--dry-run` | Displays directories identified for cleanup without deleting anything. |
| `--execute` | Requests user confirmation and then deletes the identified directories. |

**Expected Output (Dry-Run Mode):**

```text
====================================
       DIRECTORY CLEANUP
====================================

Target Directory : /tmp
Older Than       : 7 days
Mode             : --dry-run

Directories identified:
/tmp/old_cache
/tmp/temp_backup
/tmp/old_application

Total directories: 3

Dry-run enabled. No directories deleted.
```

**Expected Output (Execute Mode):**

```text
====================================
       DIRECTORY CLEANUP
====================================

Target Directory : /tmp
Older Than       : 7 days
Mode             : --execute

Directories identified:
/tmp/old_cache
/tmp/temp_backup
/tmp/old_application

Total directories: 3

Are you sure you want to delete these directories? (yes/no): yes

Deleted: /tmp/old_cache
Deleted: /tmp/temp_backup
Deleted: /tmp/old_application

Cleanup completed.
```

**Logging:**

Cleanup activities are recorded in:

```bash
$HOME/logs/directory_cleanup.log
```

Example log entries:

```text
[2026-12-02 10:30:15] DELETED: /tmp/old_cache
[2026-12-02 10:30:16] DELETED: /tmp/temp_backup
[2026-12-02 10:30:16] Cleanup completed. Target: /tmp
```

**Requirements:**
- Linux operating system
- Bash 4.0 or later
- `find` utility
- `realpath` utility
- `rm` utility
- `date` utility
- Write permissions for the target directory and log directory

**Important Notes:**
- Always use `--dry-run` before executing cleanup operations.
- The script uses `find -mtime`, which evaluates directory modification time rather than the age of individual files.
- The script uses `rm -rf` to recursively delete directories and their contents.
- Deleted directories cannot be recovered through this script.
- The script requires explicit confirmation (`yes`) before deleting directories.
- Cleanup logs are stored under `$HOME/logs/`.
- Directories that cannot be accessed are silently skipped.
- The expected output is illustrative. Actual results depend on your filesystem.

## General Notes

- Review each script's variables and command-line arguments before execution.
- Test cleanup and permission-management scripts on non-production data first.
- Use `sudo` only when elevated permissions are necessary.
- Keep backups in a separate storage location and periodically verify that they can be restored.
- The exact options, thresholds, paths, and output depend on each script's implementation.
