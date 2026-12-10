# Dotfiles of Theseus

My workstation has changed almost completely over time.

The editor changed. The terminal changed. The shell prompt changed. The font changed. The operating systems changed. Utilities came and went. Some tools were replaced because something better appeared; others disappeared because the way I work changed around them.

And yet, when I sit down at a newly configured machine, I still expect it to feel like _my_ computer.

That is the idea behind **Dotfiles of Theseus**, or **DOT**.

The name comes from the "Ship of Theseus": if every part of a ship is gradually replaced, is it still the same ship? "Dotfiles of Theseus" asks the same question about a workstation.

If Atom becomes VS Code, iTerm2 becomes WezTerm, Fira Code becomes MonoLisa, Powerlevel10k becomes Starship, and Neofetch becomes Fastfetch, at what point is it no longer the same development environment?

And, more importantly:

**Am I even the same developer?**

Probably not.

That is the point.

DOT is not an attempt to preserve a frozen snapshot of an old setup. It is an attempt to preserve the _identity_ of my working environment while allowing every individual piece of it to change.

A dotfile is usually just one small piece of configuration. DOT is the larger idea those pieces participate in.

## The workstation, not the parts

What I want from a dotfiles repository is not a museum.

I do not care whether a machine uses exactly the same programs, exactly the same commands, or exactly the same implementation details as the machine that came before it. I care whether I can sit down, start working, and recognize the environment immediately.

The individual components are replaceable.

The behavior is what matters.

A tool can disappear and another can take its place without changing the purpose it served. When I replaced Neofetch with Fastfetch, the workstation did not become a different workstation. One implementation of a capability was replaced by another. The setup instructions changed. The configuration changed. The role remained.

That is how I want DOT to evolve.

The repository should be able to survive changes in operating systems, shells, terminals, editors, fonts, utilities, workflows, and my own preferences without needing to reinvent its architecture every time one component changes.

The guiding principle is:

> **Organize by how I maintain. Document by how I assemble. Preserve the identity rather than the individual components.**

That principle is the reason this repository is split the way it is.

The files I edit as configuration belong together because I maintain them the same way. External resources belong together because I consume rather than develop them. Subprojects remain self-contained because I may spend hours, days, or weeks working inside one of them as a project in its own right. And the workstation setup guide sits above all of that as the procedure that turns those pieces back into a working environment.

DOT is therefore less a collection of files than a reconstruction process.

The ship can change plank by plank.

The workstation can change tool by tool.

The identity survives because the way I work survives.

## Repository architecture

The root of DOT is organized around four different kinds of interaction.

### [`environments/`](./environments/) — what I define

This is where I change the behavior of my environments.

Configurations are grouped by distinct operating environment rather than by individual machine. Multiple machines can use the same environment, and [`shared/`](./environments/shared/) contains configuration used across environments.

That distinction is intentional: when I edit something shared, I am responsible for keeping it compatible everywhere it is used. When I edit something environment-specific, I can make assumptions that belong only to that environment.

Everything here is configuration I expect to open, read, and change.

### [`external-resources/`](./external-resources/) — what I acquire

This is where externally supplied resources live when I use them as delivered rather than treating them as development workspaces.

I replace these resources; I do not develop them.

When an upstream resource has a version, the retained version is represented directly in the directory structure:

```text
external-resources/
└── resource-name/
    └── version/
        └── files
```

That makes it immediately obvious which release I currently use and whether an upstream update actually requires any action.

Resources without meaningful versions belong here too.

Not every payload needs to be committed to Git. Some resources are intentionally downloaded only on the local machine. DOT records the structure and the intent without pretending every external file belongs in the public repository.

### [`subprojects/`](./subprojects/) — what I develop

These are independent, self-contained development workspaces that happen to belong inside DOT.

Any one of them could reasonably have been its own repository. They live here because my configurations or workstation behavior rely on them closely enough that keeping them beside the rest of DOT makes more sense.

A subproject does not have to be entirely my original work. What matters is that I treat it as a project: I may open it independently, develop it, modify it, test it, run an agent inside it, and spend meaningful time working on it as a coherent unit.

Its generated outputs stay with the project when that is where they naturally belong, whether or not those outputs are tracked by Git.

### [`workstation-setup-guide/`](./workstation-setup-guide/) — how I reproduce

This is the primary entry point when I am setting up a new computer.

Rather than hiding the process inside one monolithic bootstrap script, DOT keeps the setup as a sequence of small Markdown documents. Each document handles one tool, capability, or piece of the workstation, which makes individual parts easy to replace as the environment evolves.

The guide is organized into four phases.

## Rebuilding the ship

Start in [`workstation-setup-guide/`](./workstation-setup-guide/) and complete the phases in order.

### [`1-acquire-DOT/`](./workstation-setup-guide/1-acquire-DOT/)

Follow the numbered Markdown files in order.

The goal of this phase is simple: get **Dotfiles of Theseus** cloned into the home directory of the machine being configured.

This is the one phase where the documents themselves have a required sequence.

### [`2-establish-terminal/`](./workstation-setup-guide/2-establish-terminal/)

Use the machine's temporary or default terminal to prepare everything required for the first successful launch of my preferred terminal environment.

The documents inside this phase can be completed in any order, but all applicable work should be finished before moving on.

Only after this phase is complete do I open the preferred terminal for the first time. From that point forward, setup continues there.

### [`3-provision-software/`](./workstation-setup-guide/3-provision-software/)

Install and configure everything else I want available on the workstation: command-line tools, graphical applications, and other software that was not required merely to establish the terminal.

Documents within the phase can be completed in any order.

Some instructions may require action only on one environment; others may already be satisfied elsewhere. The guide describes the desired capability, while each environment uses whatever implementation makes sense.

### [`4-integrate-subprojects/`](./workstation-setup-guide/4-integrate-subprojects/)

Bring the self-contained projects in [`subprojects/`](./subprojects/) into actual use.

Depending on the project and environment, integration may mean generating an asset, enabling startup behavior, registering a script, or performing some other project-specific step.

Again, the documents within the phase can be completed in any order. Only the instructions relevant to the current environment need action.

## Why the guide is made of small pieces

The setup guide is deliberately modular because the tools are not permanent.

If one utility is replaced by another, I should be able to remove one guide, add another, change the relevant configuration, and keep moving.

The purpose of the phase does not change just because one implementation does.

That is the practical side of the Theseus idea.

The setup process preserves continuity while allowing its parts to evolve independently. A terminal can change without changing the role of the terminal phase. A utility can change without changing the role of software provisioning. A subproject can grow, shrink, or be replaced without changing the role of integration.

DOT should be able to change as quickly as my preferences do without losing the structure that makes a new machine recognizable.

## DOT

**Dotfiles of Theseus** became **DOT** by accident, which is almost suspiciously convenient for a dotfiles repository.

I like that the acronym works at both scales.

A dot is tiny: one file, one setting, one path, one preference.

DOT is the system those tiny decisions accumulate into.

No individual setting is the workstation. No individual tool is the workstation. No individual computer is the workstation.

The identity lives in the relationships between them, in the habits they support, and in the process that can rebuild them somewhere new.

So when every piece has eventually been replaced—editor, terminal, shell, font, utilities, operating system, hardware—and I clone DOT onto another machine and it still immediately feels like mine, I think I have my answer.

It is still the same workstation.

More or less.

I am less certain about the developer.
