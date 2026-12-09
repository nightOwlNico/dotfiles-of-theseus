# Post Pop!\_OS 26.04 LTS Upgrade

Temporary reminder: after upgrading from Pop!\_OS 24.04 LTS to Pop!\_OS
26.04 LTS, migrate Fastfetch and Starship to the native APT repositories
so that both utilities receive updates through normal system updates.

## Fastfetch

<!--
Fastfetch was temporarily installed on Pop!_OS 24.04 LTS using the
official upstream AMD64 .deb package. It is already tracked by APT
and dpkg, but may be newer than the version in the native repositories.
Purge the temporary package before installing the repository version.
-->

Confirm the native repository package is available:

```zsh
sudo apt update
apt-cache policy fastfetch
```

Once a version is listed from the distribution repositories:

```zsh
sudo apt purge fastfetch
sudo apt install fastfetch
```

Verify the installation:

```zsh
fastfetch --version
apt-cache policy fastfetch
```

## Starship

<!--
Starship was temporarily installed on Pop!_OS 24.04 LTS using:

    curl -sS https://starship.rs/install.sh | sh

The default installer places the executable at /usr/local/bin/starship.
It is not managed by APT, so remove the executable directly before
installing the repository version. This prevents the manually installed
binary from taking precedence over the APT-managed binary.
-->

Confirm the current executable location and repository availability:

```zsh
type -a starship
apt-cache policy starship
```

Once a native repository version is available and the current executable
has been confirmed to be /usr/local/bin/starship:

```zsh
sudo rm /usr/local/bin/starship
sudo apt install starship
```

Verify the installation:

```zsh
rehash
starship --version
type -a starship
apt-cache policy starship
```

The expected executable location is `/usr/bin/starship`.

## Configuration and Symlinks

<!--
The existing shared configuration files, symbolic links, and Zsh
initialization commands should be retained. There is no need to
recreate them or delete the user configuration or cache directories.
-->

Open a new WezTerm window and confirm that Fastfetch runs on startup
and that the Starship prompt works as expected. Check for configuration
compatibility issues if the repository versions are older than the
previously installed upstream versions.

## Update Repository Documentation

- [ ] Update `fastfetch.md` to remove the temporary installation and
      migration instructions. Use `sudo apt install fastfetch` as the
      standard Pop!\_OS installation method.
- [ ] Update `starship.md` to remove the temporary installation and
      migration instructions. Use `sudo apt install starship` as the
      standard Pop!\_OS installation method.
- [ ] Preserve the Windows installation instructions and existing
      symlinking instructions in both files.
- [ ] Verify both applications are installed from the native APT
      repositories and eligible for normal system updates.
- [ ] Delete this temporary reminder from the root of the repository
      once everything above is complete.

<!--
No PPAs or additional APT repositories are required.
-->
