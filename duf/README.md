# Role: duf

Install [duf](https://github.com/muesli/duf), a disk usage utility, on Ubuntu and Arch Linux.

The role installs the system package and configures `df` as a Bash alias for `duf` in
`/home/{{ default_user }}/.bashrc`. It requires privilege escalation.
