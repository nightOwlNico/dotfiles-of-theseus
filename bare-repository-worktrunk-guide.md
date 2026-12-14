# Clone a repository as a bare repository with Worktrunk

## Bare repository layout

A bare repository has no working tree of its own. Git data lives in `<project>/.git`, and Worktrunk creates linked worktrees beside that directory. The default branch is a worktree like any other branch.

Cloning a bare repository into `<project>/.git` puts the repository data in the hidden `.git` directory:

```sh
git clone --bare --single-branch <url> <project>/.git
cd <project>
git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git fetch origin
git remote set-head origin --auto
git branch --set-upstream-to=origin/<default-branch> <default-branch>
```

Replace `<url>` with the repository URL, `<project>` with the destination directory, and `<default-branch>` with the remote's default branch (for example, `main`). The example commands below assume the default branch is `main`.

### Why use `--single-branch`?

The initial `--single-branch` clone fetches only the remote's default branch and creates its local branch.

By default, `git clone --bare` behaves differently from a normal clone: it creates local branches for all branches on the remote, rather than initially creating just the default local branch.

Using `--single-branch` avoids creating those unnecessary local branches. You can then create local feature branches individually as you need them.

The following commands deliberately broaden the fetch configuration to all remote branches:

```sh
git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git fetch origin
```

The fetch refspec establishes the mapping for remote-tracking branches such as `origin/main` and `origin/feature`. The subsequent fetch downloads the required Git objects and creates those remote-tracking references.

Because this sequence fetches all branches immediately after cloning, `--single-branch` does **not** leave the repository with only one remote branch available, nor does it avoid downloading the other branches' required histories.

Its practical benefit is controlling which **local branches** exist:

- With `--single-branch`, only the remote's default branch is initially created as a local branch.
- Without `--single-branch`, the bare clone initially creates local branches corresponding to all remote branches.
- After the wildcard fetch, both approaches have access to the remote-tracking branches, but the single-branch approach avoids unnecessary local branches.

Remote-tracking branches do not create worktrees or checked-out source directories.

`--single-branch` is also not a shallow clone. The initial clone still retrieves the full history reachable from the selected branch unless additional options are specified.

### Why configure `origin/HEAD`?

```sh
git remote set-head origin --auto
```

This records the remote's default branch as `origin/HEAD`.

For example, if the remote's default branch is `main`, `origin/HEAD` points to `origin/main`.

This does **not** configure the upstream relationship of your local `main` branch. That is handled separately.

### Why set the default branch's upstream?

```sh
git branch --set-upstream-to=origin/<default-branch> <default-branch>
```

Unlike a normal clone, a bare clone does not automatically establish the conventional upstream tracking relationship for its local default branch.

This additional command explicitly connects the local default branch to its corresponding remote-tracking branch.

For example:

```sh
git branch --set-upstream-to=origin/main main
```

This lets you use familiar Git commands such as:

```sh
git pull
git push
```

from the `main` worktree without specifying `origin main` each time.

It also allows `git status` to report whether the local branch is ahead of or behind its upstream.

Without this configuration, the worktree can still be created and used, but plain `git pull` may fail because Git doesn't know which upstream branch to pull from.

This command is optional for Worktrunk itself, but recommended for normal Git usage.

It assumes both the local default branch and its `origin/<default-branch>` reference already exist.

## Configure the worktree path

With:

```toml
worktree-path = "{{ repo_path }}/../{{ branch | sanitize }}"
```

worktrees become subdirectories of `<project>/`:

```text
<project>/
├── .git/       # Shared bare Git repository
├── main/       # Default branch worktree
├── feature/    # Feature branch worktree
└── bugfix/     # Bugfix branch worktree
```

On the first `wt switch` in a bare repository at a hidden path (`.git`, `.bare`), Worktrunk detects that its default template would produce paths like `<project>/.git.main` and offers a fix:

```text
▲ Bare repo at <project>/.git — worktrees will be at <project>/.git.main
❯ Configure worktree-path to place worktrees at <project>/main? [y/N/?]
```

**Accept this prompt (`y`).**

Worktrunk writes a project-scoped entry to your user configuration:

```toml
[projects."<repository-identifier>"]
worktree-path = "{{ repo_path }}/../{{ branch | sanitize }}"
```

The user configuration is located at:

- Windows: `%APPDATA%\worktrunk\config.toml`
- macOS/Linux: `~/.config/worktrunk/config.toml`

Run `wt config show` from inside a worktree to find the project's identifier (`Identifier: …` in the `PROJECT CONFIG` section).

Project-specific configuration allows different repositories to use different worktree naming conventions.

For example, if you want to use only the final portion of a branch name, you can configure:

```toml
worktree-path = "{{ repo_path }}/../{{ branch | basename | sanitize }}"
```

This converts a branch such as `5.4.1.0/NA/feature-name` into a worktree folder named `feature-name`.

These are Worktrunk settings, not Git per-worktree configuration settings. They do not require enabling `extensions.worktreeConfig`.

## Create the first worktree

After the initial cloning and Git configuration commands, create the worktree for the default branch:

```sh
wt switch <default-branch>
```

For example:

```sh
wt switch main
```

For a freshly cloned bare repository, the default branch already exists locally. Therefore, `wt switch main` (without `--create`) creates its worktree using the existing local branch.

Accept Worktrunk's worktree-path configuration prompt if it appears.

With Worktrunk's shell integration installed, your terminal automatically switches into the newly created worktree. Otherwise, manually change into `<project>/main`.

### Update the local default branch

Once inside the default branch's worktree, run:

```sh
git pull
```

Because the upstream relationship was established during initial setup, Git knows which remote branch to pull from.

This ensures the local default branch incorporates the latest remote changes.

**Why this matters:** The earlier `git fetch origin` updated the remote-tracking reference `origin/main`, but fetching alone does not update the local `main` branch.

If someone pushed commits between the initial clone and the subsequent fetch, the local branch could be slightly behind.

Running `git pull` from the `main` worktree brings it up to date.

For a fresh clone, Git will typically report `Already up to date.`

No `--ff-only` flag is required for this setup. It is an optional Git safety preference.

## Create new feature worktrees from the latest remote main

When creating a new feature, you generally want to start from the latest remote `main`, regardless of whether your local `main` worktree has been updated recently.

From any existing worktree in the repository:

```sh
git fetch origin main
wt switch --create <feature-branch> --base=origin/main
```

For example:

```sh
git fetch origin main
wt switch --create feature-my-task --base=origin/main
```

The first command fetches only the remote `main` branch and updates `origin/main`.

The second command creates a new local feature branch and worktree directly from the latest fetched `origin/main`.

**This avoids needing to switch to local `main` and pull before creating every feature branch.**

Worktrunk's default `wt switch --create <branch>` behavior normally starts a new branch from the local default branch. If local `main` is behind `origin/main`, the new feature could start behind too.

Explicitly specifying `--base=origin/main` prevents that.

Because the new feature branch has a different name from `origin/main`, Worktrunk does not make `origin/main` its upstream.

You can publish the feature branch using your normal Git workflow:

```sh
git push
```

With standard Git push configuration, Git will suggest a command such as:

```sh
git push --set-upstream origin <feature-branch>
```

After establishing that upstream relationship, subsequent `git push` commands work normally.

### Why use `git fetch origin main` instead of `git fetch origin`?

Both commands work with the configured wildcard fetch refspec:

- `git fetch origin` fetches all configured remote branches.
- `git fetch origin main` fetches only the remote `main` branch.

Both update `origin/main`.

For a large team with many remote branches, the targeted fetch is useful during everyday development because you typically only need the latest `main` when creating a new feature.

The initial setup deliberately uses `git fetch origin`, matching Worktrunk's documented configuration and establishing all remote-tracking branches.

Future targeted fetches do not change that configuration.

## Verify the setup

After creating the first worktree, you can inspect the repository:

```sh
git branch
git branch -vv
git branch -r
git worktree list
```

These commands show:

- `git branch` — Local branches. Initially, this should contain only the default branch.
- `git branch -vv` — Local branches and their upstream tracking information.
- `git branch -r` — Remote-tracking branches such as `origin/main`.
- `git worktree list` — The bare repository and its linked worktrees.

After creating feature worktrees, each feature adds its own local branch and worktree, while all worktrees continue sharing the same underlying Git repository.

## How this differs from the generic Worktrunk bare-clone directions

Worktrunk's generic directions use:

```sh
git clone --bare <url> <project>/.git
cd <project>
git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git fetch origin
git remote set-head origin --auto
```

This guide preserves Worktrunk's recommended bare-repository layout and remote-tracking setup, with the following additions:

1. **`--single-branch` during cloning**

   Prevents the bare clone from initially creating local branches for every remote branch. Only the remote's default branch is initially created locally.

   The subsequent wildcard fetch still retrieves all remote branches as remote-tracking references.

2. **Explicit upstream configuration for the default branch**

   ```sh
   git branch --set-upstream-to=origin/<default-branch> <default-branch>
   ```

   Restores the familiar upstream tracking behavior normally provided by a conventional clone, allowing plain `git pull` and `git push` from the default branch.

3. **Pulling after creating the default worktree**

   ```sh
   git pull
   ```

   Ensures the local default branch is updated after the initial fetch. This is usually a no-op immediately after cloning, but ensures the worktree is current.

4. **Explicitly basing new features on `origin/main`**

   ```sh
   git fetch origin main
   wt switch --create <feature-branch> --base=origin/main
   ```

   Ensures every new feature starts from the latest fetched remote main without requiring local `main` to be updated first.

The first two additions change the initial Git setup. The last two document the recommended workflow once Worktrunk is configured.

None of these changes requires Git's optional `extensions.worktreeConfig` extension, additional remotes, or special per-worktree Git configuration.

## References

- [Worktrunk — Bare repository layout and setup](https://worktrunk.dev/tips-patterns/)
- [Worktrunk — Configuration and worktree paths](https://worktrunk.dev/config/)
- [Worktrunk — Creating and switching worktrees](https://worktrunk.dev/switch/)
- [Git — git-clone documentation](https://git-scm.com/docs/git-clone)
- [Git — git-fetch documentation](https://git-scm.com/docs/git-fetch)
- [Git — git-pull documentation](https://git-scm.com/docs/git-pull)
