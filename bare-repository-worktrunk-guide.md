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

The initial `--single-branch` clone fetches only the remote's default branch and creates its local branch. The next commands deliberately broaden the fetch configuration to all branches: the refspec creates remote-tracking branches such as `origin/main` and `origin/feature`, and `git fetch origin` retrieves them. `git remote set-head origin --auto` records the remote's default branch as `origin/HEAD`.

Because this sequence fetches all branches immediately after cloning, `--single-branch` does **not** leave the repository with only one branch available, and it does not avoid downloading the other branches' histories. Its practical effect is that the initial bare clone creates a local branch only for the default branch; other branches are present as remote-tracking branches until you switch to them and create local branches as needed. Without `--single-branch`, a bare clone initially copies all remote branch heads directly into local branch refs. Use the single-branch form when you want the default branch to be the only local branch created by the clone; omit it if you want the initial clone to create local branch refs for every remote branch.

The explicit `git branch --set-upstream-to` command makes the default local branch track its matching remote-tracking branch. Without it, the worktree can still be created and used, but Git may not know which remote branch to use for default `git pull` and `git push` behavior; those commands can require an explicit remote and branch or fail because no upstream is configured. This command assumes both the local default branch and `origin/<default-branch>` exist.

With `worktree-path = "{{ repo_path }}/../{{ branch | sanitize }}"`, worktrees become subdirectories of `<project>/`:

```text
<project>/
├── .git/       # bare repository
├── main/       # default branch worktree
├── feature/    # feature branch worktree
└── bugfix/     # bugfix branch worktree
```

## Configure the worktree path

On the first `wt switch` in a bare repository at a hidden path (`.git`, `.bare`), Worktrunk detects that its default template would produce paths like `<project>/.git.main` and offers a fix:

```text
▲ Bare repo at <project>/.git — worktrees will be at <project>/.git.main
◎ Configure worktree-path to place worktrees at <project>/main? [y/N/?]
```

Accepting writes a project-scoped entry to user config:

```toml
[projects."<repository-identifier>"]
worktree-path = "{{ repo_path }}/../{{ branch | sanitize }}"
```

Run `wt config show` from inside a worktree to find the project identifier (`Identifier: …` in the `PROJECT CONFIG` section). Set `worktree-path = "{{ repo_path }}/../{{ branch | sanitize }}"` globally at the top level if you prefer this layout for all bare repositories.

## Create the first worktree

```sh
wt switch <default-branch>
```

For a freshly cloned repository, the default branch already exists locally, so `wt switch <default-branch>` (without `--create`) is enough. If the default branch is `main`, run `wt switch main`. Use `wt switch --create <branch>` for a new branch.

For example, `wt switch --create feature` creates `<project>/feature/`.

## How this differs from the generic Worktrunk bare-clone directions

The generic directions use `git clone --bare <url> <project>/.git`, then set the wildcard fetch refspec, fetch, and record the remote's default branch. This guide uses the same layout and remote-tracking setup, with two additional choices:

- `--single-branch` initially creates a local branch only for the remote default branch. Since the later fetch gets all branches, it is a choice about which local branch refs exist after setup, not a way to keep the clone limited to one branch or its history.
- `git branch --set-upstream-to=origin/<default-branch> <default-branch>` explicitly connects the local default branch to its remote-tracking branch for Git's pull/push defaults. The generic directions do not set that branch-level upstream.

With the generic `--bare` clone and no `--single-branch`, Git initially copies all remote branch heads into local branch refs. The wildcard refspec and fetch then create/update the `origin/*` remote-tracking refs. With the single-branch form here, the default branch starts as a local branch, while the other branches are fetched as remote-tracking refs. The worktree path configuration and `wt switch` layout are the same in both approaches.
