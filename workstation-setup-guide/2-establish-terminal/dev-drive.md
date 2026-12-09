# Dev Drive

https://learn.microsoft.com/en-us/windows/dev-drive/

## Setup

### Pop!\_OS - Zsh

```zsh
mkdir "$HOME/dev"
```

<!--
Development Storage Configuration

All Git repositories and their associated worktrees are stored in:
    ~/dev/

Unlike Windows, Pop!_OS does not require a dedicated Dev Drive.
The development directory is intentionally created on the existing
EXT4 filesystem rather than on a separate Btrfs or XFS filesystem.

Btrfs and reflink-enabled XFS were considered because both support
copy-on-write file cloning, which can accelerate Worktrunk's copying
of ignored files, including installed dependencies and build caches.
EXT4 does not support these reflinks, but remains fully suitable for
ordinary development and Git worktree operations.

A separate development partition was not selected for the following
reasons:

    - The existing filesystem is sufficient for general development.
    - Temporary worktrees are regularly removed after use.
    - Copy-on-write cloning is not currently essential to the workflow.
    - Filesystem snapshots and transparent compression are not required.
    - Repartitioning would add storage management complexity and divide
      the available capacity of the existing Linux SSD.
    - Keeping projects and package caches on the existing filesystem
      avoids introducing additional filesystem boundaries for tools
      that use hard links or reflinks.

Package caches remain in their native locations. Moving them is not
required for normal dependency installation, even if a separate
filesystem is introduced in the future.

This decision may be revisited if copy-on-write cloning becomes a
significant part of the development workflow.

System76 filesystem documentation:
https://www.system76.com/support/fixing-drives/

Worktrunk copy-on-write documentation:
https://worktrunk.dev/step/#copy-on-write
-->

### Windows - PowerShell

Create a dedicated Windows Dev Drive (ReFS) for Git repositories
and their associated worktrees using the official Microsoft guide:
https://learn.microsoft.com/en-us/windows/dev-drive/

<!--
Windows Dev Drive was selected because it provides developer-specific
filesystem and Microsoft Defender performance optimizations, as well
as ReFS block cloning support for Worktrunk.

Microsoft also recommends storing package caches on the Dev Drive.
This is an optional optimization and is not required for normal
package installation or Worktrunk's copying of ignored files.

Package cache relocation is intentionally deferred.

Official package cache configuration documentation:
https://learn.microsoft.com/en-us/windows/dev-drive/#storing-package-cache-on-dev-drive
-->
