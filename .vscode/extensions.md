# VS Code Extensions

The `extensions.json` file tracks the VS Code extensions shared across my workstations.

## Updating the Extension List

After installing or uninstalling extensions, run the appropriate command from the root of the dotfiles repository.

**Windows (PowerShell)**

```powershell
@{ recommendations = @(code --list-extensions | Sort-Object) } | ConvertTo-Json | Set-Content .vscode/extensions.json
```

**Pop!_OS (Zsh, requires jq)**

```zsh
code --list-extensions | sort | jq -R . | jq -s '{recommendations: .}' > .vscode/extensions.json
```

Both commands regenerate `extensions.json` from the currently installed extensions. Review the changes, commit, and push.

## Installing Extensions

1. Pull the latest changes to the dotfiles repository.
2. Open the repository in VS Code.
3. Open the Extensions panel (`Ctrl+Shift+X`).
4. Enter `@recommended` in the search bar to display the recommended extensions.
5. Install all extensions under **Workspace Recommendations**.

VS Code may also display a notification offering to install all extensions recommended by this workspace.

Once installed, extensions are available across all workspaces within the current VS Code profile, not just the dotfiles repository.

## Limitations

- Removing an extension from the recommendations does not automatically uninstall it on other workstations.
- Both enabled and disabled extensions are included in the generated list, but their enabled or disabled states are not tracked.