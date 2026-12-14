# VS Code Extensions

The `extensions.json` file tracks the VS Code extensions shared across my workstations.

## Updating the Extension List

After installing or uninstalling extensions, run the appropriate command from the root of the dotfiles repository.

**Windows (PowerShell)**

```powershell
@{ recommendations = @(code --list-extensions | Sort-Object) } | ConvertTo-Json | Set-Content .vscode/extensions.json
```

**Pop!\_OS (Zsh, requires jq)**

```zsh
code --list-extensions | sort | jq -R . | jq -s '{recommendations: .}' > .vscode/extensions.json
```

Both commands regenerate `extensions.json` from the currently installed extensions. Review the changes, commit, and push.

## Installing Extensions

When this repository is opened in VS Code, the tracked extensions appear under **Workspace Recommendations** and can be installed in bulk.

Once installed, extensions are available across all workspaces within the current VS Code profile.

Removing an extension from the recommendations does not automatically uninstall it. Disabled states are not tracked.
