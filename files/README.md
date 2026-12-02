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

## Overview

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


## General Notes

- Review each script's variables and command-line arguments before execution.
- Test cleanup and permission-management scripts on non-production data first.
- Use `sudo` only when elevated permissions are necessary.
- Keep backups in a separate storage location and periodically verify that they can be restored.
- The exact options, thresholds, paths, and output depend on each script's implementation.
