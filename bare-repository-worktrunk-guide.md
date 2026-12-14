# Clone a repository as a bare repository with Worktrunk

## Clone and set up the repository

Use this guide when you want to clone a repository **as a bare repository** so that Worktrunk can manage its linked worktrees. This is a one-time setup for each repository, not a guide to everyday worktree or feature-branch commands.

**Prerequisites:** Git and Worktrunk are installed, and Worktrunk's shell integration is enabled (see `worktrunk.md`). The remote repository's default branch must be **`main`**.

Replace `<url>` with the repository URL and `<project>` with the new local directory name, then run these commands from the directory where you want the project created:

```sh
git clone --bare --single-branch <url> <project>/.git
cd <project>
git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git fetch origin
git remote set-head origin --auto
git branch --set-upstream-to=origin/main main
```

Create the initial `main` worktree:

```sh
wt switch main
```

**If Worktrunk asks whether to place worktrees at `<project>/main`, answer `y`.** With shell integration enabled, `wt switch` changes your terminal's directory to the new `main` worktree.

Finally, from **inside `<project>/main`**, run:

```sh
git pull
```

If your shell did not automatically switch into `main`, change into `<project>/main` manually before running `git pull`.

**That's the complete setup.** You now have a bare repository with one checked-out `main` worktree. Your usual Git commands work inside that worktree, while Worktrunk manages additional worktrees when you need them.

## Resulting directory layout

```text
<project>/
├── .git/       # Shared bare Git repository (Git data, not source files)
└── main/       # Linked worktree with the checked-out source files
```

The bare `.git/` directory stores commits, branches, and other shared Git data. The `main/` folder contains your editable source files and a small `.git` pointer file connecting it to the shared repository. Future worktrees can sit alongside `main/`.

Storing the bare repository at `<project>/.git` keeps Git's internal files out of the parent directory without needing a separate `.bare/` folder and `.git` forwarding file.

## Why the setup uses these commands

### `git clone --bare --single-branch`

A bare repository has no checked-out files of its own. All editable copies are linked worktrees, including `main`.

A regular clone typically creates one local branch and remote-tracking references for the remote branches. A **bare** clone behaves differently: without `--single-branch`, it initially copies remote branch heads directly into local branch names.

Adding `--single-branch` means the initial bare clone creates only the remote's default branch (`main`) as a local branch. You can create other local branches later when you actually need them.

This is **not** a shallow clone: it still retrieves the full history reachable from the selected branch. Also, the subsequent `git fetch origin` deliberately fetches all configured remote branches, so `--single-branch` is primarily about avoiding unwanted **local branch names**, not permanently limiting downloaded history.

### Configure the fetch refspec and fetch

```sh
git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git fetch origin
```

Bare cloning doesn't automatically configure the conventional remote-tracking branch mapping. The refspec tells Git to keep remote branches under names such as `origin/main` and `origin/feature-name`. The fetch populates those references and retrieves their necessary objects.

These **remote-tracking references are not local branches or worktree folders**. They let you see the team's remote branches without creating editable copies of each one.

The initial setup fetches all branches, matching Worktrunk's documented instructions. You can choose narrower fetches later if your workflow only needs updates to `main`; that is outside the scope of this cloning guide.

### Record the remote's default branch

```sh
git remote set-head origin --auto
```

This asks the server which branch is its default and records it as `origin/HEAD` (pointing to `origin/main` for repositories covered by this guide).

This **does not** set the upstream of your local `main` branch.

### Set local `main` to track `origin/main`

```sh
git branch --set-upstream-to=origin/main main
```

Unlike a conventional clone, the bare clone doesn't automatically provide the usual upstream tracking relationship for local `main`.

This one-time addition tells Git that local `main` tracks `origin/main`. As a result, ordinary `git pull` knows which branch to fetch and integrate, and `git status` can report ahead/behind information. It also establishes the tracking relationship used by normal push behavior.

This setting isn't required to create worktrees, but it restores the familiar behavior of `main` in a conventional clone.

### Create the `main` worktree

```sh
wt switch main
```

The clone already created a **local branch** named `main`, but a bare repository doesn't check out source files. `wt switch main` gives that existing branch its own worktree; `--create` isn't needed.

When Worktrunk detects that the bare repository lives at `<project>/.git`, it can offer to configure the worktree path so that worktrees appear inside `<project>/` instead of beside it. Accept the prompt.

The Worktrunk setting it creates is project-specific and typically looks like:

```toml
[projects."<repository-identifier>"]
worktree-path = "{{ repo_path }}/../{{ branch | sanitize }}"
```

Worktrunk saves this in its user configuration. You can inspect the effective settings with `wt config show` from a worktree. Different repositories can use different naming rules; those rules belong in Worktrunk configuration, not in this generic Git cloning procedure.

### Update the newly checked-out `main`

```sh
git pull
```

Run this **inside the `main` worktree**. The upstream relationship you configured makes a plain `git pull` work as expected.

The earlier `git fetch origin` updated the remote-tracking reference `origin/main`, but didn't move your local `main` branch. If new commits arrived on the server between cloning and fetching, this pull incorporates them into the local `main` worktree. Immediately after cloning, it will often say `Already up to date.`

`--ff-only` is an optional safety preference, not a requirement of this setup.

## What is different from Worktrunk's official bare-clone instructions?

Worktrunk documents this core sequence:

```sh
git clone --bare <url> <project>/.git
cd <project>
git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git fetch origin
git remote set-head origin --auto
```

This guide keeps that design and makes three intentional additions:

1. **`--single-branch` on the clone:** avoids initially creating local branches for every teammate's remote branch. The later wildcard fetch still creates normal `origin/*` references.
2. **`git branch --set-upstream-to=origin/main main`:** restores the normal upstream relationship so plain `git pull` works in the `main` worktree.
3. **`wt switch main`, then `git pull`:** creates the editable main worktree and brings it up to date.

No additional remotes, `.bare/` forwarding file, or `extensions.worktreeConfig` setting is needed.

## References

- [Worktrunk — Bare repository layout and setup](https://worktrunk.dev/tips-patterns/)
- [Worktrunk — Configuration](https://worktrunk.dev/config/)
- [Worktrunk — Shell integration](https://worktrunk.dev/shell-integration/)
- [Git — git-clone](https://git-scm.com/docs/git-clone)
- [Git — git-remote](https://git-scm.com/docs/git-remote)
- [Git — git-fetch](https://git-scm.com/docs/git-fetch)
- [Git — git-pull](https://git-scm.com/docs/git-pull)
