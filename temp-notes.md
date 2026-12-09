# Pop!\_OS + Zsh

# Windows + PowerShell

## Starred Repos

```
https://github.com/imbushuo/mac-precision-touchpad

https://github.com/uutils/coreutils

https://github.com/fastfetch-cli/fastfetch

https://github.com/lsd-rs/lsd

https://github.com/tldr-pages/tlrc

https://github.com/sharkdp/bat

https://github.com/wezterm/wezterm

https://github.com/starship/starship

https://github.com/1j01/window-switcher
https://github.com/Nico-Andruzzi-Chaos/window-switcher

https://github.com/aristocratos/btop4win
```

==============================GPT conversation on DOT==============================
The overarching philosophy of DOT
There is an interesting distinction between what DOT contains and what DOT accomplishes.

DOT contains:

- Configurations that define your preferred software behavior.
- External resources that supply particular capabilities or materials.
- Subprojects that implement custom functionality.
- Documentation that coordinates everything.
  But what DOT accomplishes is much broader: the reproducibility of your personal computing environment.

In that sense, I agree that the workstation setup guide is really the central purpose of the repository. The other directories are supporting materials and implementations necessary to accomplish that purpose.

And that is particularly appropriate for the name Dotfiles of Theseus. You're preserving the identity of your working environment even as you replace computers, operating systems, software versions, configurations, and individual implementations.

My recommendation is therefore to settle on:
dotfiles-of-theseus/
├── environments/
├── external-resources/
├── subprojects/
├── workstation-setup-guide/
└── README.md

With the guiding definitions:
Directory Concept
environments What I configure
external-resources What I acquire
subprojects What I develop
workstation-setup-guide How I reproduce

I think this is the most cohesive architecture we've considered, particularly now that you've distinguished your workstation setup workflow from your ordinary software development workflow.

The setup guide is where you assemble the workstation. The other directories are where you maintain its constituent parts.
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^GPT conversation on DOT^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
