# Role: eza

Install [eza](https://github.com/eza-community/eza) and configure a Bash alias named `eza`.
The existing `ll` alias remains unchanged. The role needs privilege escalation for package
installation and for configuring `default_user`.

## Install Method

Ubuntu 24.04, 25.04, 25.10 and 26.04 provide `eza` in universe; Arch Linux provides it
in the official extra repository. No upstream apt repository is needed for these releases.
Ubuntu 22.04 is not a test target and is not supported by this role.

## Optional Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `eza_alias_name` | Bash alias name (`ll` is reserved) | `eza` |
| `eza_alias_options` | Options supplied to eza by the alias | `-aa -l --header --classify=always -g --binary --total-size --group-directories-first --git-repos-no-status --color=auto` |

The role appends a marked block to `/home/{{ default_user }}/.bashrc`, creating it with mode
`0600` if necessary. It does not modify `.bash_aliases` or remove existing definitions.
The alias displays white metadata, blue directories, grey column headers, sizes and
modification dates, orange Git branches, and green executables without text decorations. It ignores `LS_COLORS` for eza so that inherited
styles cannot add underlines; the shell's `LS_COLORS` and the `ll` alias are unchanged.
The alias includes `.` and `..`, shows long format with owner and group,
human-readable binary sizes, type suffixes, directories first, and Git repository branches.
Long branch names may be truncated by eza. `--git-repos-no-status` shows branches without
the cost of checking repository status.

## Differences from `ls`

- Directory sizes are the total size of their contents (`--total-size`), rather than `4.0K`.
- There is no `total` line.
- Date formatting and size prefixes (such as `Ki` instead of `K`) can differ.
