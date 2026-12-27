# Role: eza

Install [eza](https://github.com/eza-community/eza), configure a Bash alias named `eza`, and
replace the traditional `ll` alias with the same eza command. The role needs privilege
escalation for package installation and for configuring `default_user`.

## Install Method

Ubuntu 24.04, 25.04, 25.10 and 26.04 provide `eza` in universe; Arch Linux provides it
in the official extra repository. No upstream apt repository is needed for these releases.
Ubuntu 22.04 is not a test target and is not supported by this role.

## Optional Variables

| Variable            | Description                          | Default                                                                                         |
|---------------------|--------------------------------------|-------------------------------------------------------------------------------------------------|
| `eza_alias_name`    | Additional Bash alias name for eza   | `eza`                                                                                           |
| `eza_alias_options` | Options supplied to eza by the alias | `-aa -l --header --classify=always -g --binary --total-size --git-repos-no-status --color=auto` |

The aliases are added in a marked block in `/home/{{ default_user }}/.bashrc`, creating it
with mode `0600` if necessary. The role removes the legacy `ll` alias line from that file;
the Bash role's fallback stays before the eza block so that `ll` uses eza when installed.
It does not modify `.bash_aliases`.
The alias displays white metadata, bold blue directories matching the Bash prompt, light grey (`38;5;246`) column headers, sizes,
modification dates and punctuation (such as the `-` in permissions), orange Git branches, cyan (turquoise) symlink names, and green executables without text decorations.
For symlinks, the `->` arrow, the directory part of the link target and broken link targets are light grey; the target's file name keeps
the color of its file type. Broken link targets and mount points are not underlined. It ignores `LS_COLORS` for eza so that inherited
styles cannot add underlines; the shell's `LS_COLORS` is unchanged.
The alias includes `.` and `..`, shows long format with owner and group,
human-readable binary sizes, type suffixes, alphabetical sorting (directories are not grouped first), and Git repository branches.
Long branch names may be truncated by eza. `--git-repos-no-status` shows branches without
the cost of checking repository status.

## Differences from `ls`

- Directory sizes are the total size of their contents (`--total-size`), rather than `4.0K`.
- There is no `total` line.
- Date formatting and size prefixes (such as `Ki` instead of `K`) can differ.
