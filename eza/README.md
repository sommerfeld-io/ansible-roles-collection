# Role: eza

Install [eza](https://github.com/eza-community/eza) and configure a Bash alias named `eza`.
The existing `ll` alias remains unchanged. The role needs privilege escalation for package
installation and for configuring other users.

## Install Method

Ubuntu 24.04, 25.04, 25.10 and 26.04 provide `eza` in universe; Arch Linux provides it
in the official extra repository. No upstream apt repository is needed for these releases.
Ubuntu 22.04 is not a test target and is not supported by this role.

## Optional Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `eza_alias_name` | Bash alias name (`ll` is reserved) | `eza` |
| `eza_alias_options` | Options supplied to eza by the alias | `-aa -l --classify=always -g -H --binary --group-directories-first --git-repos-no-status --color=auto` |
| `eza_alias_users` | Accounts whose `.bashrc` is managed | `[ansible_user_id]` |

The role appends a marked block to each user's `.bashrc`, creating it with mode `0600`
if necessary. It uses the account database to find home directories and does not modify
`.bash_aliases` or remove existing definitions. `EZA_COLORS=ex=1;32` makes executables green.
The alias includes `.` and `..`, shows long format with link counts, owner and group,
binary sizes, type suffixes, directories first, and Git repository branches. Long branch
names may be truncated by eza. `--git-repos-no-status` shows branches without the cost
of checking repository status.

## Differences from `ls`

- Directory sizes are shown as `-`, rather than `4.0K`.
- There is no `total` line.
- Date formatting and size prefixes (such as `Ki` instead of `K`) can differ.
