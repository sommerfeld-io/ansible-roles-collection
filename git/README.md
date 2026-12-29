# Role: Git

Install Git, a distributed version control system.

The role also installs [lazygit](https://github.com/jesseduffield/lazygit), a terminal UI for Git, on Arch Linux (Omarchy) and on Ubuntu 25.10 or newer. Older Ubuntu releases do not provide the package, so lazygit is skipped there. It is also skipped on Debian-based RasPi systems.

The role is intended to be used on all machines (RasPi and workstation).

## Expected Variables

| Variable             | Description                                                          |
|----------------------|----------------------------------------------------------------------|
| `{{ default_user }}` | The user to install and configure for (typically the logged-in user) |
