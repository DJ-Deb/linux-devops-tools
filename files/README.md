# Linux File Management & Storage Utility Scripts

A collection of essential Bash utility scripts for Linux file management, storage maintenance, backup automation, and filesystem administration.

## Table of Contents

- [Find Large Files (`find_large_files.sh`)](#find-large-files)
- [Directory Cleanup (`directory_cleanup.sh`)](#directory-cleanup)
- [File Backup (`file_backup.sh`)](#file-backup)
- [Archive Files (`archive_files.sh`)](#archive-files)
- [Log Rotation (`log_rotation.sh`)](#log-rotation)
- [Disk Cleanup (`disk_cleanup.sh`)](#disk-cleanup)
- [File Permissions (`file_permissions.sh`)](#file-permissions)
- [File Search (`file_search.sh`)](#file-search)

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
bash ./find_large_files.sh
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
bash ./find_large_files.sh [SEARCH_DIR] [MIN_SIZE] [TOP_LIMIT]
```

**Examples:**

1. Search the entire filesystem for files larger than 100 MB:

```bash
bash ./find_large_files.sh
```

2. Search `/var/log` for files larger than 50 MB:

```bash
bash ./find_large_files.sh /var/log 50M
```

3. Search `/home` for files larger than 200 MB and display the top 10 results:

```bash
bash ./find_large_files.sh /home 200M 10
```

4. Search the current directory for files larger than 500 MB and display the top 5 results:

```bash
bash ./find_large_files.sh . 500M 5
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
bash ./directory_cleanup.sh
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
bash ./directory_cleanup.sh [TARGET_DIR] [DAYS_OLD] [MODE]
```

**Examples:**

1. Identify directories older than 7 days inside `/tmp` (default configuration):

```bash
bash ./directory_cleanup.sh
```

2. Identify directories older than 15 days inside `/var/tmp`:

```bash
bash ./directory_cleanup.sh /var/tmp 15
```

3. Preview directories older than 30 days inside `/tmp`:

```bash
bash ./directory_cleanup.sh /tmp 30 --dry-run
```

4. Delete directories older than 10 days inside `/var/tmp` after confirmation:

```bash
bash ./directory_cleanup.sh /var/tmp 10 --execute
```

5. Clean directories older than 5 days inside a custom directory:

```bash
bash ./directory_cleanup.sh /home/user/cache 5 --execute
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

<a id="file-backup"></a>

### 3. File Backup (`file_backup.sh`)

Creates compressed backups of files and directories using TAR and GZIP. Verifies backup archive integrity and automatically manages old backups based on a configurable retention policy.

**Features:**
- Back up individual files or entire directories.
- Create compressed `.tar.gz` backup archives.
- Generate timestamp-based backup filenames.
- Specify a custom backup destination.
- Verify archive integrity after backup creation.
- Automatically remove older backups based on retention count.
- Maintain backup activity logs.
- Display backup file location and size.
- Use temporary files during backup creation to avoid exposing incomplete archives.

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x file_backup.sh
```

3. Execute the script by providing a source path:

```bash
bash ./file_backup.sh /home/user/documents
```

**Execution with Custom Arguments:**

The script accepts three command-line arguments:

| Argument | Description | Default Value |
|---|---|---|
| `$1` | Source file or directory to back up | Required |
| `$2` | Backup destination directory | `$HOME/backups` |
| `$3` | Number of backups to retain | `5` |

**Syntax:**

```bash
bash ./file_backup.sh SOURCE_PATH [BACKUP_DIR] [RETENTION_COUNT]
```

**Examples:**

1. Back up a directory using default settings:

```bash
bash ./file_backup.sh /home/user/documents
```

2. Back up a specific file:

```bash
bash ./file_backup.sh /home/user/config.json
```

3. Back up a directory to a custom destination:

```bash
bash ./file_backup.sh /var/www/html /mnt/backups
```

4. Back up a directory and retain only the latest 3 backups:

```bash
bash ./file_backup.sh /home/user/projects /mnt/backups 3
```

5. Back up system configuration files:

```bash
bash ./file_backup.sh /etc /mnt/backups 5
```

**Alternative Execution Using Bash:**

```bash
bash file_backup.sh /home/user/documents /home/user/backups 5
```

**Expected Output:**

```text
====================================
          FILE BACKUP
====================================

Source      : /home/user/documents
Backup Dir  : /home/user/backups
Retention   : 5 backups

Backup successful!
Backup File : /home/user/backups/documents_20261202_103015.tar.gz
Backup Size : 25M

Applying retention policy...
Removed: /home/user/backups/documents_20261120_103015.tar.gz

Backup process completed.
```

**Backup Naming Convention:**

Backup files are generated using the following naming format:

```text
SOURCE_NAME_YYYYMMDD_HHMMSS.tar.gz
```

Example:

```text
documents_20261202_103015.tar.gz
```

**Backup Retention Policy:**

The script automatically maintains the specified number of backups for each source name.

For example, if the retention count is set to `3`:

```text
Before Cleanup:

documents_20261128_100000.tar.gz
documents_20261129_100000.tar.gz
documents_20261130_100000.tar.gz
documents_20261201_100000.tar.gz
documents_20261202_100000.tar.gz

After Cleanup:

documents_20261130_100000.tar.gz
documents_20261201_100000.tar.gz
documents_20261202_100000.tar.gz
```

The oldest backups are removed first.

**Logging:**

Backup activities are recorded in:

```bash
$HOME/logs/file_backup.log
```

Example log entries:

```text
[2026-12-02 10:30:15] BACKUP STARTED: /home/user/documents
[2026-12-02 10:30:20] SUCCESS: /home/user/backups/documents_20261202_103015.tar.gz (25M)
[2026-12-02 10:30:20] OLD BACKUP REMOVED: /home/user/backups/documents_20261120_103015.tar.gz
[2026-12-02 10:30:20] BACKUP COMPLETED: /home/user/backups/documents_20261202_103015.tar.gz
```

**Requirements:**
- Linux operating system
- Bash 4.0 or later
- `tar` utility
- `gzip` utility
- `realpath` utility
- `du` utility
- `cut` utility
- `sort` utility
- Read permissions for the source path
- Write permissions for the backup destination and log directory

**Important Notes:**
- The source path is mandatory.
- Both files and directories are supported.
- Backup archives are compressed using GZIP.
- The script verifies archive integrity before marking a backup as successful.
- The backup directory cannot be inside the source directory when backing up a directory.
- Retention is applied separately to backups sharing the same source name.
- Older backups are permanently deleted when the retention limit is exceeded.
- Use `sudo` when backing up restricted system files.
- Keep backup files on a separate disk or remote storage for better disaster recovery.
- The expected output is illustrative. Actual values depend on your system.

<a id="archive-files"></a>

### 4. Archive Files (`archive_files.sh`)

Identifies files older than a specified number of days, compresses them into a TAR.GZ archive, and optionally removes the original files after verifying their contents against the archive.

**Features:**
- Identify files older than a specified number of days.
- Search recursively inside a source directory.
- Create compressed `.tar.gz` archives.
- Specify a custom archive destination.
- Preview files before archiving using dry-run mode.
- Require explicit confirmation before archiving.
- Verify archive integrity after creation.
- Generate SHA-256 checksums for archive integrity verification.
- Optionally delete original files after comparing their contents with archived copies.
- Maintain archive activity logs.
- Preserve original files by default unless deletion is explicitly confirmed.

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x archive_files.sh
```

3. Execute the script with the required arguments:

```bash
bash ./archive_files.sh /var/log /home/user/archives
```

**Execution with Custom Arguments:**

The script accepts four command-line arguments:

| Argument | Description | Default Value |
|---|---|---|
| `$1` | Source directory containing files to archive | Required |
| `$2` | Destination directory for archives | Required |
| `$3` | Minimum age of files in days | `30` |
| `$4` | Archive mode (`--dry-run` or `--execute`) | `--dry-run` |

**Syntax:**

```bash
bash ./archive_files.sh SOURCE_DIR ARCHIVE_DIR [DAYS_OLD] [MODE]
```

**Examples:**

1. Identify files older than 30 days inside `/var/log`:

```bash
bash ./archive_files.sh /var/log /home/user/archives
```

2. Identify files older than 7 days:

```bash
bash ./archive_files.sh /var/log /home/user/archives 7
```

3. Preview files older than 15 days:

```bash
bash ./archive_files.sh /var/log /mnt/backups 15 --dry-run
```

4. Archive files older than 30 days:

```bash
bash ./archive_files.sh /var/log /mnt/backups 30 --execute
```

5. Archive files older than 90 days from a custom directory:

```bash
bash ./archive_files.sh /home/user/application/logs /home/user/archives 90 --execute
```

**Alternative Execution Using Bash:**

```bash
bash archive_files.sh /var/log /home/user/archives 30 --dry-run
```

**Archive Modes:**

| Mode | Description |
|---|---|
| `--dry-run` | Identifies and displays old files without creating archives or deleting files. |
| `--execute` | Creates and verifies the archive after user confirmation. |

**Expected Output (Dry-Run Mode):**

```text
====================================
          FILE ARCHIVER
====================================

Source Directory : /var/log
Archive Directory: /home/user/archives
Older Than       : 30 days
Mode             : --dry-run

Files identified:
/var/log/old_application.log
/var/log/old_system.log
/var/log/old_backup.log

Total files: 3

Dry-run enabled. No files compressed or deleted.
```

**Expected Output (Execute Mode):**

```text
====================================
          FILE ARCHIVER
====================================

Source Directory : /var/log
Archive Directory: /home/user/archives
Older Than       : 30 days
Mode             : --execute

Files identified:
/var/log/old_application.log
/var/log/old_system.log
/var/log/old_backup.log

Total files: 3

Continue with archiving? (yes/no): yes

Creating archive...

Archive created successfully.

Archive : /home/user/archives/old_files_20261202_103015.tar.gz
Size    : 15M

Delete original files after archiving? (yes/no): yes

Removing original files...
Removed: /var/log/old_application.log
Removed: /var/log/old_system.log
Removed: /var/log/old_backup.log

Archiving completed.
```

**Archive Naming Convention:**

Archives are generated using the following naming format:

```text
old_files_YYYYMMDD_HHMMSS.tar.gz
```

Example:

```text
old_files_20261202_103015.tar.gz
```

**Checksum Generation:**

After creating the archive, the script generates a SHA-256 checksum file.

Example:

```text
old_files_20261202_103015.tar.gz
old_files_20261202_103015.tar.gz.sha256
```

Verify the archive checksum using:

```bash
sha256sum -c old_files_20261202_103015.tar.gz.sha256
```

Expected output:

```text
old_files_20261202_103015.tar.gz: OK
```

**Logging:**

Archive activities are recorded in:

```bash
$HOME/logs/archive_files.log
```

Example log entries:

```text
[2026-12-02 10:30:15] DELETED: /var/log/old_application.log
[2026-12-02 10:30:16] DELETED: /var/log/old_system.log
[2026-12-02 10:30:16] DELETED: /var/log/old_backup.log
[2026-12-02 10:30:17] ARCHIVE COMPLETED: /home/user/archives/old_files_20261202_103015.tar.gz
```

**Requirements:**
- Linux operating system
- Bash 4.0 or later
- `find` utility
- `tar` utility
- `gzip` utility
- `sha256sum` utility
- `realpath` utility
- `mkdir` utility
- `mv` and `rm` utilities
- `cmp` utility
- `du` utility
- `cut` utility
- Read and write permissions for the relevant directories

**Important Notes:**
- Both source and archive directories are mandatory.
- The archive directory must be outside the source directory.
- The script only archives regular files.
- File selection is based on modification time using `find -mtime`.
- Dry-run mode does not create archives or modify original files.
- Original files are retained by default.
- Original files are deleted only after explicit confirmation and content comparison against the archive.
- Archive integrity is checked before publishing the archive.
- SHA-256 checksums are generated for subsequent integrity verification.
- Use `sudo` when accessing restricted system directories.
- Keep archives on separate storage for better disaster recovery.
- The expected output is illustrative. Actual results depend on your filesystem.

<a id="log-rotation"></a>

### 5. Log Rotation (`log_rotation.sh`)

Identifies large log files based on a configurable size threshold, creates compressed backups of their contents, and truncates the original log files after successful compression. Automatically manages archived logs using a configurable retention policy.

**Features:**
- Scan a specified directory recursively for `.log` files.
- Identify log files exceeding a configurable size threshold.
- Support human-readable size formats such as KB, MB, and GB.
- Preview logs requiring rotation using dry-run mode.
- Create timestamp-based log archives.
- Compress archived logs using GZIP.
- Truncate original log files after successful compression.
- Automatically remove expired archives based on retention count.
- Exclude the archive directory from subsequent rotation scans.
- Maintain log rotation activity records.
- Sort archived logs by modification time when applying retention.

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x log_rotation.sh
```

3. Execute the script with the required argument:

```bash
bash ./log_rotation.sh /var/log
```

**Execution with Custom Arguments:**

The script accepts four command-line arguments:

| Argument | Description | Default Value |
|---|---|---|
| `$1` | Directory containing log files | Required |
| `$2` | Minimum log file size for rotation | `100M` |
| `$3` | Maximum number of archived logs to retain | `7` |
| `$4` | Rotation mode (`--dry-run` or `--execute`) | `--dry-run` |

**Syntax:**

```bash
bash ./log_rotation.sh LOG_DIR [MAX_SIZE] [RETENTION_COUNT] [MODE]
```

**Examples:**

1. Identify log files larger than 100 MB:

```bash
bash ./log_rotation.sh /var/log
```

2. Identify log files larger than 50 MB:

```bash
bash ./log_rotation.sh /var/log 50M
```

3. Preview rotation of log files larger than 200 MB:

```bash
bash ./log_rotation.sh /var/log 200M 7 --dry-run
```

4. Rotate log files larger than 100 MB and retain the latest 5 archives:

```bash
bash ./log_rotation.sh /var/log 100M 5 --execute
```

5. Rotate application logs larger than 500 MB:

```bash
bash ./log_rotation.sh /home/user/application/logs 500M 10 --execute
```

6. Rotate log files larger than 1 GB and retain 3 archives:

```bash
bash ./log_rotation.sh /var/log 1G 3 --execute
```

**Alternative Execution Using Bash:**

```bash
bash log_rotation.sh /var/log 100M 7 --dry-run
```

**Rotation Modes:**

| Mode | Description |
|---|---|
| `--dry-run` | Identifies and displays log files requiring rotation without modifying them. |
| `--execute` | Requests confirmation, compresses eligible logs, and truncates original files after successful compression. |

**Expected Output (Dry-Run Mode):**

```text
====================================
          LOG ROTATION
====================================

Log Directory : /var/log
Max Size      : 100M
Retention     : 7
Mode          : --dry-run

Logs requiring rotation:
/var/log/syslog (150M)
/var/log/application.log (120M)
/var/log/kern.log (110M)

Dry-run enabled. No logs rotated.
```

**Expected Output (Execute Mode):**

```text
====================================
          LOG ROTATION
====================================

Log Directory : /var/log
Max Size      : 100M
Retention     : 5
Mode          : --execute

Logs requiring rotation:
/var/log/syslog (150M)
/var/log/application.log (120M)

Continue with log rotation? (yes/no): yes

Rotating: /var/log/syslog
Rotated successfully.

Rotating: /var/log/application.log
Rotated successfully.

Applying retention policy...
Removed: /var/log/archive/old_syslog_20261120_103015.log.gz

Log rotation completed.
```

**Archive Directory Structure:**

The script automatically creates an `archive` directory inside the specified log directory.

Example:

```text
/var/log/
│
├── syslog
├── kern.log
├── application.log
│
└── archive/
    ├── syslog_20261201_103015.log.gz
    ├── application_20261201_103015.log.gz
    └── kern_20261201_103015.log.gz
```

**Archive Naming Convention:**

Archived logs follow this naming format:

```text
LOG_NAME_YYYYMMDD_HHMMSS.log.gz
```

Example:

```text
syslog_20261202_103015.log.gz
```

**Retention Policy:**

The script automatically maintains the specified number of archived log files.

For example, with a retention count of `3`:

```text
Before Cleanup:

syslog_20261128_103015.log.gz
syslog_20261129_103015.log.gz
syslog_20261130_103015.log.gz
syslog_20261201_103015.log.gz
syslog_20261202_103015.log.gz

After Cleanup:

syslog_20261130_103015.log.gz
syslog_20261201_103015.log.gz
syslog_20261202_103015.log.gz
```

The oldest archives are removed first, based on modification time.

**Logging:**

Rotation activities are recorded in:

```bash
$HOME/logs/log_rotation.log
```

Example log entries:

```text
[2026-12-02 10:30:15] ROTATED: /var/log/syslog
[2026-12-02 10:30:20] ROTATED: /var/log/application.log
[2026-12-02 10:30:25] EXPIRED: /var/log/archive/old_syslog.log.gz
[2026-12-02 10:30:25] ROTATION COMPLETED: /var/log
```

**Requirements:**
- Linux operating system
- Bash 4.0 or later
- `find` utility
- `stat` utility
- `gzip` utility
- `gunzip` utility
- `numfmt` utility (GNU Coreutils)
- `cp` utility
- `rm` utility
- `du` utility
- `cut` utility
- `sort` utility
- `realpath` utility
- `date` utility
- Read and write permissions for the log directory and archive directory

**Important Notes:**
- Only regular files ending in `.log` are considered.
- Files are selected based on their current size, not their modification age.
- The default minimum size is 100 MB.
- The archive directory is excluded from subsequent log scans.
- Original logs are truncated only after successful compression.
- Archived logs are compressed using GZIP.
- Retention is applied across all matching archived `.log` files in the archive directory, not separately for each original log.
- Use `sudo` when rotating system logs that require elevated permissions.
- The expected output is illustrative. Actual results depend on your filesystem.

<a id="disk-cleanup"></a>

### 6. Disk Cleanup (`disk_cleanup.sh`)

Identifies and removes unnecessary files from a specified directory to reclaim disk space. Searches for old temporary files, backup files, and compressed archives based on their last modification time.

**Features:**
- Scan a specified directory recursively.
- Identify old temporary files (`.tmp`, `.temp`).
- Identify old backup files (`.bak`).
- Identify old compressed files (`.gz`, `.zip`).
- Configure the minimum file age in days.
- Preview cleanup candidates using dry-run mode.
- Require explicit confirmation before deleting files.
- Remove duplicate file paths from cleanup candidates.
- Calculate total reclaimed disk space.
- Display disk usage before and after cleanup.
- Maintain cleanup activity logs.
- Prevent cleanup of the root directory.

**Execution:**

1. Navigate to the directory containing the script:

```bash
cd linux-scripts
```

2. Give execution permission:

```bash
chmod +x disk_cleanup.sh
```

3. Execute the script with default configuration:

```bash
bash ./disk_cleanup.sh
```

**Execution with Custom Arguments:**

The script accepts three optional command-line arguments:

| Argument | Description | Default Value |
|---|---|---|
| `$1` | Target directory to scan | `/tmp` |
| `$2` | Minimum age of files in days | `7` |
| `$3` | Cleanup mode (`--dry-run` or `--execute`) | `--dry-run` |

**Syntax:**

```bash
bash ./disk_cleanup.sh [TARGET_DIR] [DAYS_OLD] [MODE]
```

**Examples:**

1. Scan `/tmp` for unnecessary files older than 7 days:

```bash
bash ./disk_cleanup.sh
```

2. Scan `/var/tmp` for files older than 15 days:

```bash
bash ./disk_cleanup.sh /var/tmp 15
```

3. Preview cleanup candidates older than 30 days:

```bash
bash ./disk_cleanup.sh /tmp 30 --dry-run
```

4. Delete unnecessary files older than 7 days:

```bash
bash ./disk_cleanup.sh /tmp 7 --execute
```

5. Clean old temporary and compressed files from a custom directory:

```bash
bash ./disk_cleanup.sh /home/user/cache 10 --execute
```

6. Clean old files from application logs:

```bash
bash ./disk_cleanup.sh /var/log 30 --execute
```

**Alternative Execution Using Bash:**

```bash
bash disk_cleanup.sh /tmp 15 --dry-run
```

**Cleanup Modes:**

| Mode | Description |
|---|---|
| `--dry-run` | Identifies and displays unnecessary files without deleting anything. |
| `--execute` | Requests confirmation and deletes the identified files. |

**File Types Considered for Cleanup:**

| File Extension | Description |
|---|---|
| `.tmp` | Temporary files |
| `.temp` | Temporary files |
| `.bak` | Backup files |
| `.gz` | GZIP-compressed files |
| `.zip` | ZIP archives |

**Expected Output (Dry-Run Mode):**

```text
====================================
           DISK CLEANUP
====================================

Target Directory : /tmp
Older Than       : 7 days
Mode             : --dry-run

Disk usage before cleanup:
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        50G   32G   18G  65% /

Files identified for cleanup:
/tmp/old_cache.tmp
/tmp/application.bak
/tmp/old_logs.gz
/tmp/archive.zip

Total files: 4

Dry-run enabled. No files deleted.
```

**Expected Output (Execute Mode):**

```text
====================================
           DISK CLEANUP
====================================

Target Directory : /tmp
Older Than       : 7 days
Mode             : --execute

Disk usage before cleanup:
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        50G   32G   18G  65% /

Files identified for cleanup:
/tmp/old_cache.tmp
/tmp/application.bak
/tmp/old_logs.gz

Total files: 3

Are you sure you want to delete these files? (yes/no): yes

Deleted: /tmp/old_cache.tmp
Deleted: /tmp/application.bak
Deleted: /tmp/old_logs.gz

Cleanup completed.
Space reclaimed: 250MB

Disk usage after cleanup:
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        50G   31G   19G  64% /
```

**Disk Usage Monitoring:**

The script uses the `df` utility to display filesystem usage before and after cleanup.

You can also manually check disk usage:

```bash
df -h
```

Check directory storage consumption:

```bash
du -sh /var/log
```

**Logging:**

Cleanup activities are recorded in:

```bash
$HOME/logs/disk_cleanup.log
```

Example log entries:

```text
[2026-12-02 10:30:15] DELETED: /tmp/old_cache.tmp (104857600 bytes)
[2026-12-02 10:30:16] DELETED: /tmp/application.bak (52428800 bytes)
[2026-12-02 10:30:17] CLEANUP COMPLETED: /tmp
[2026-12-02 10:30:17] TOTAL SPACE RECLAIMED: 157286400 bytes
```

**Requirements:**
- Linux operating system
- Bash 4.0 or later
- `find` utility
- `du` utility
- `df` utility
- `realpath` utility
- `stat` utility
- `numfmt` utility (GNU Coreutils)
- `rm` utility
- `date` utility
- Write permissions for the target directory and log directory

**Important Notes:**
- The default target directory is `/tmp`.
- The default cleanup age is 7 days.
- Only regular files matching the specified extensions are considered.
- File selection is based on modification time using `find -mtime`.
- Dry-run mode does not delete or modify files.
- The script requires explicit confirmation before deletion.
- The root directory (`/`) is explicitly excluded as a cleanup target.
- The script does not delete directories.
- Space reclamation is calculated using the original file sizes.
- Use `sudo` when accessing restricted directories.
- Review cleanup candidates carefully before executing the deletion operation.
- The expected output is illustrative. Actual results depend on your filesystem.

<a id="file-permissions"></a>

### 7. File Permission Management (`file_permissions.sh`)

**Purpose:**  
Inspect file or directory permissions, modify permissions using `chmod`, and change ownership using `chown`. The script supports a dry-run mode to preview changes before applying them.

#### Features

- **Permission inspection:** Displays file permissions, numeric permission values, owner, group, and file size.
- **Permission modification:** Changes permissions using numeric (`755`, `644`) or symbolic (`u+x`, `g-w`) formats.
- **Ownership modification:** Changes file or directory ownership using `OWNER[:GROUP]`.
- **Dry-run mode:** Previews the operation without modifying the target.
- **Execution confirmation:** Requires explicit user confirmation before applying changes.
- **Operation logging:** Records successful and failed permission or ownership changes.
- **Updated information:** Displays permissions and ownership after execution.

#### Execution

Navigate to the script directory:

```bash
cd linux-scripts
```

Make the script executable:

```bash
chmod +x file_permissions.sh
```

Run the script:

```bash
bash ./file_permissions.sh ACTION PATH VALUE MODE
```

#### Command-Line Arguments

| Argument | Required | Default | Description |
|---|---|---|---|
| `ACTION` | Yes | None | Operation: `inspect`, `chmod`, or `chown` |
| `PATH` | Yes | None | Target file or directory |
| `VALUE` | For `chmod` / `chown` | None | Permission value or ownership |
| `MODE` | No | `--dry-run` | `--dry-run` or `--execute` |

#### Syntax

**1. Inspect file permissions**

```bash
bash ./file_permissions.sh inspect PATH
```

**2. Change file permissions**

```bash
bash ./file_permissions.sh chmod PATH PERMISSION [MODE]
```

**3. Change file ownership**

```bash
bash ./file_permissions.sh chown PATH OWNER[:GROUP] [MODE]
```

#### Usage Examples

**1. Inspect file permissions**

```bash
bash ./file_permissions.sh inspect /var/log/syslog
```

**2. Inspect directory permissions**

```bash
bash ./file_permissions.sh inspect /var/www/html
```

**3. Preview permission changes**

```bash
bash ./file_permissions.sh chmod /var/www/html/index.html 644
```

**4. Apply permission changes**

```bash
bash ./file_permissions.sh chmod /var/www/html/index.html 644 --execute
```

**5. Add execute permission symbolically**

```bash
bash ./file_permissions.sh chmod deploy.sh u+x --execute
```

**6. Preview ownership changes**

```bash
bash ./file_permissions.sh chown /var/www/html www-data:www-data
```

**7. Apply ownership changes**

```bash
bash ./file_permissions.sh chown /var/www/html www-data:www-data --execute
```

**8. Change only the owner**

```bash
bash ./file_permissions.sh chown appuser /opt/application --execute
```

#### Alternative Bash Execution

You can execute the script without making it executable:

```bash
bash file_permissions.sh inspect /etc/hosts
```

```bash
bash file_permissions.sh chmod /var/www/html/index.html 644 --execute
```

#### Operation Modes

| Mode | Description |
|---|---|
| `--dry-run` | Displays the intended operation without making changes. |
| `--execute` | Requests confirmation and then applies the operation. |

**Important:** Dry-run is the default mode. The script only modifies permissions or ownership when `--execute` is explicitly supplied and the user confirms with `yes`.

#### Expected Output

**Permission inspection:**

```text
====================================
       FILE PERMISSION REPORT
====================================

File        : /var/www/html/index.html
Permissions : -rw-r--r--
Numeric     : 644
Owner       : root
Group       : root
Size        : 2048 bytes
```

**Dry-run permission change:**

```text
====================================
      PERMISSION MANAGEMENT
====================================
Action : chmod
Target : /var/www/html/index.html
Value  : 755
Mode   : --dry-run

Dry-run: Operation preview only.
Would execute: chmod '755' '/var/www/html/index.html'
```

**Successful execution:**

```text
Apply this permission change? (yes/no): yes

Permissions updated successfully.

Updated File Information:
Permissions: -rwxr-xr-x (755)
Owner       : root
Group       : root

Operation completed.
```

#### Logging

All permission and ownership changes are logged in:

```text
$HOME/logs/file_permissions.log
```

Example log entries:

```text
[2026-12-02 10:30:15] CHMOD: 755 -> /var/www/html/index.html
[2026-12-02 10:35:20] CHOWN: www-data:www-data -> /var/www/html
[2026-12-02 10:40:12] CHMOD FAILED: /etc/shadow
```

#### Requirements

- Bash
- `stat`
- `chmod`
- `chown`
- `mkdir`
- `date`

#### Important Notes

1. **Root privileges:** Changing ownership with `chown` generally requires root privileges or appropriate system permissions.
2. **Recursive changes:** This script does not use recursive options. It changes permissions or ownership only on the specified target.
3. **Symbolic permissions:** Supports common symbolic formats such as `u+x`, `g-w`, and `a+r`.
4. **Numeric permissions:** Supports three- and four-digit octal values, such as `755`, `644`, and `4755`.
5. **Special permissions:** Four-digit numeric modes can set special bits such as setuid, setgid, and sticky bit. Use these carefully.
6. **Dry-run limitation:** The script previews the command but does not verify whether the operation would succeed.
7. **Inspect mode:** The `inspect` action does not modify anything and does not require an execution mode.
8. **Ownership validation:** The script performs basic input validation, but the operating system ultimately determines whether the specified owner and group exist and whether the change is permitted.
9. **Target paths:** Quote paths containing spaces when invoking the script.

#### Production Recommendations

For production environments, consider adding:

- Recursive permission and ownership management as an explicit, separately confirmed option.
- Before-and-after permission snapshots for auditing.
- Validation of owner and group names using system account databases.
- Support for ACL inspection and modification using `getfacl` and `setfacl`.
- A `--force` or non-interactive mode for controlled automation.
- File locking to prevent concurrent operations.
- Logging of the executing user, timestamp, action, and exit status.
- Additional validation for symbolic permission expressions.

**Security recommendation:** Avoid applying broad permissions such as `777` or recursively changing ownership of system directories unless you fully understand the security implications.

<a id="file-search"></a>

### 8. File Search Utility (`file_search.sh`)

**Purpose:**  
Search for files and directories using filename patterns, with optional filters for file type, minimum size, maximum size, modification time, and case-insensitive matching.

#### Features

- **Pattern-based search:** Search using filename patterns and wildcards.
- **File type filtering:** Search only files (`f`) or directories (`d`).
- **Minimum size filtering:** Find entries larger than a specified size.
- **Maximum size filtering:** Find entries smaller than a specified size.
- **Modification time filtering:** Find entries modified within the last specified number of days.
- **Case-insensitive search:** Match filenames regardless of letter case.
- **Match counting:** Displays the total number of matching entries.
- **Logging:** Records search parameters and completion statistics.
- **Safe filename handling:** Uses null-delimited output from `find`, allowing filenames containing spaces and special characters.

#### Execution

Navigate to the script directory:

```bash
cd linux-scripts
```

Make the script executable:

```bash
chmod +x file_search.sh
```

Run the script:

```bash
bash ./file_search.sh DIRECTORY PATTERN [OPTIONS]
```

#### Command-Line Arguments

| Argument | Required | Default | Description |
|---|---|---|---|
| `DIRECTORY` | Yes | None | Directory where the search starts |
| `PATTERN` | Yes | None | Filename pattern to match |
| `--type` | No | All types | Search for files (`f`) or directories (`d`) |
| `--min-size` | No | No minimum | Minimum size filter |
| `--max-size` | No | No maximum | Maximum size filter |
| `--mtime` | No | No time filter | Modified within the last specified number of days |
| `--iname` | No | Case-sensitive | Enable case-insensitive matching |
| `--help` | No | None | Display usage instructions |

#### Syntax

```bash
bash ./file_search.sh DIRECTORY PATTERN [OPTIONS]
```

#### Usage Examples

**1. Find all log files**

```bash
bash ./file_search.sh /var/log "*.log"
```

**2. Find text files in a directory**

```bash
bash ./file_search.sh /home "*.txt" --type f
```

**3. Find directories matching a pattern**

```bash
bash ./file_search.sh /home "backup*" --type d
```

**4. Find log files modified within the last 7 days**

```bash
bash ./file_search.sh /var/log "*.log" --mtime 7
```

**5. Find files larger than 10 MB**

```bash
bash ./file_search.sh /home "*.pdf" --min-size 10M
```

**6. Find files smaller than 500 MB**

```bash
bash ./file_search.sh /home "*.zip" --max-size 500M
```

**7. Find files between specified size limits**

```bash
bash ./file_search.sh /var/log "*.log" --min-size 10M --max-size 500M
```

**8. Perform case-insensitive search**

```bash
bash ./file_search.sh /home "backup*" --iname
```

**9. Combine multiple filters**

```bash
bash ./file_search.sh /var/log "*.log" --type f --min-size 10M --mtime 7 --iname
```

**10. Display help**

```bash
bash ./file_search.sh --help
```

#### File Size Formats

The script accepts GNU `find` size suffixes:

| Suffix | Meaning |
|---|---|
| `c` | Bytes |
| `w` | Two-byte words |
| `b` | 512-byte blocks |
| `k` | KiB |
| `M` | MiB |
| `G` | GiB |
| `T` | TiB |
| `P` | PiB |

Examples:

```bash
--min-size 100M
--max-size 1G
--min-size 4096c
```

**Important:** The script uses GNU `find` size comparisons. `--min-size` uses `-size +VALUE`, and `--max-size` uses `-size -VALUE`. GNU `find` rounds size values up to units when evaluating these comparisons, so the filters are not exact byte-range comparisons.

#### Expected Output

```text
==========================================
 File Search Utility
==========================================
Directory : /var/log
Pattern   : *.log
==========================================
[2026-12-02 14:30:00] Searching directory=/var/log pattern=*.log
/var/log/syslog.log
/var/log/auth.log
/var/log/application.log
==========================================
Total matches: 3
[2026-12-02 14:30:01] Search completed. Matches=3
```

#### Logging

Search activity is recorded in:

```text
$HOME/logs/file_search.log
```

Example log entries:

```text
[2026-12-02 14:30:00] Searching directory=/var/log pattern=*.log
[2026-12-02 14:30:01] Search completed. Matches=3
```

#### Requirements

- Bash
- GNU `find`
- `basename`
- `mkdir`
- `date`
- `tee`

#### Important Notes

1. **Quote patterns:** Always quote patterns such as `"*.log"` and `"backup*"` to prevent the shell from expanding them before the script receives them.
2. **Recursive search:** The search includes subdirectories under the specified starting directory.
3. **Default search type:** If `--type` is omitted, both files and directories can match.
4. **Modification time:** `--mtime 7` uses `find -mtime -8`, which selects entries whose modification age is less than approximately eight 24-hour periods. It is not an exact rolling seven-day timestamp comparison.
5. **Size filters:** When both size options are supplied, both conditions must match.
6. **Permissions:** The script may skip inaccessible directories or encounter permission errors. Run with appropriate privileges when necessary.
7. **Symbolic links:** The default `find` behavior does not follow symbolic links to directories.
8. **No deletion:** This utility only searches and reports matching paths; it does not modify or delete files.
9. **Strict error handling:** `set -Eeuo pipefail` enables stricter Bash error handling. An unexpected failure in the search process can terminate the script.
10. **Logging behavior:** Search parameters and match counts are logged, but individual matching paths are printed only to the terminal.

#### Production Recommendations

For production environments, consider adding:

- `--exclude` support for ignoring directories such as `node_modules`, `.git`, and cache folders.
- `--max-depth` support to limit recursive search depth.
- `--output FILE` to save search results.
- `--count-only` to display only the number of matches.
- `--empty` to find empty files and directories.
- `--user` and `--group` filters for ownership-based searches.
- Exact timestamp filtering using `-newermt` for more precise time ranges.
- Separate error logging for inaccessible directories and failed searches.
- An option to follow symbolic links when explicitly required.

**DevOps use cases:** Finding old logs, locating large files, identifying backup files, auditing directory contents, and investigating disk usage across Linux servers.

## Important Notes

- Review each script's variables and command-line arguments before execution.
- Test cleanup and permission-management scripts on non-production data first.
- Use `sudo` only when elevated permissions are necessary.
- Keep backups in a separate storage location and periodically verify that they can be restored.
- The exact options, thresholds, paths, and output depend on each script's implementation.
