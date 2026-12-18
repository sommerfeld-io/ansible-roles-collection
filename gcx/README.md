# Role: gcx

Install [`gcx`](https://github.com/grafana/gcx), the Grafana Cloud CLI, on Ubuntu/Debian and Arch Linux (`x86_64` and `aarch64`). The role fails with a clear message on any other OS family or CPU architecture.

The role installs the binary and its bash completion. `gcx login`, tokens and other credentials are out of scope.

## Install Method

The role downloads the official release archive `gcx_<version>_linux_<arch>.tar.gz` from GitHub Releases. It verifies the archive's SHA-256 against the release's `gcx_<version>_checksums.txt` and puts the `gcx` binary into the install directory.

- There is no official apt repository or `.deb` package.
- Arch Linux has no package in the official repositories. The AUR packages (`gcx`, `gcx-bin`, `gcx-git`) are community-maintained, and this collection only uses official Arch repositories (see [docs/omarchy-workstation-role-matrix.md](../docs/omarchy-workstation-role-matrix.md)).
- The upstream `curl ... | sh` install script does the same steps. This role does them with native Ansible modules, so it can report changes accurately and supports check mode.

The checksum file comes from the same release as the archive. It protects against corrupted downloads, but not against a compromised release. Releases after v1.6.0 also publish a Sigstore bundle for the checksum file. To verify it manually, see [the upstream installation docs](https://github.com/grafana/gcx/blob/main/docs/sources/installation.md).

## Behavior

- The installed version is read from `gcx --version` and compared to the target version. The role downloads and replaces the binary only when the versions differ, so a second run reports no changes, and both upgrades and downgrades work.
- `gcx_version: latest` resolves the newest release from the redirect of `https://github.com/grafana/gcx/releases/latest`, which is not subject to the GitHub API rate limit. A run after a new upstream release therefore reports `changed` and upgrades `gcx`.
- In check mode, the role reports `changed` if it would install or replace the binary, and skips download and verification.
- With user scope and `gcx_manage_path: true`, the role adds the install directory to `.bashrc` and the first existing Bash login profile (`.bash_profile`, `.bash_login`, or `.profile`), creating `.profile` if none exists. Uninstalling removes the managed PATH lines.
- With `gcx_manage_completion: true`, the role installs the `bash-completion` package and writes the output of `gcx completion bash` to `gcx_completion_dir`. bash-completion loads it on the first <kbd>TAB</kbd> after `gcx`, so no `.bashrc` change is needed. The script is regenerated on every run and only reports `changed` when its content changes, e.g. after an upgrade. Uninstalling removes the script but keeps the `bash-completion` package.
- After installation, the role runs `gcx --version`, asserts the version, and asserts that the install directory is on the `PATH` of a login shell for `default_user`. It also loads the bash completion as `default_user` and asserts that it is registered for `gcx`.

## Expected Variables

The following variables are expected to be set globally or passed to the role:

| Variable             | Description                                                                        |
|----------------------|------------------------------------------------------------------------------------|
| `{{ default_user }}` | The user to install for in `user` scope, and whose `PATH` is checked after install |

## Optional Variables

The following variables are optional and have default values:

| Variable                      | Description                                                                                | Default                                                                                                    |
|-------------------------------|--------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------|
| `{{ gcx_version }}`           | Version without `v` prefix (e.g. `1.10.0`), or `latest`                                    | `latest`                                                                                                   |
| `{{ gcx_install_scope }}`     | `system` (owned by root) or `user` (owned by `default_user`)                               | `system`                                                                                                   |
| `{{ gcx_install_dir }}`       | Directory for the `gcx` binary                                                             | `/usr/local/bin` (`system`), `~/.local/bin` (`user`)                                                       |
| `{{ gcx_manage_path }}`       | `user` scope only: add `gcx_install_dir` to `PATH` in `.bashrc` and the Bash login profile | `true`                                                                                                     |
| `{{ gcx_manage_completion }}` | Install `bash-completion` and the gcx bash completion script                               | `true`                                                                                                     |
| `{{ gcx_completion_dir }}`    | Directory for the completion script                                                        | `/usr/share/bash-completion/completions` (`system`), `~/.local/share/bash-completion/completions` (`user`) |
| `{{ gcx_state }}`             | `present` installs, `absent` removes the binary, the completion script and the `PATH` line | `present`                                                                                                  |
| `{{ gcx_arch_map }}`          | Maps `ansible_facts['architecture']` to the release asset architecture                     | `{x86_64: amd64, aarch64: arm64}`                                                                          |
| `{{ gcx_release_base_url }}`  | Base URL of the GitHub releases                                                            | `https://github.com/grafana/gcx/releases`                                                                  |

## Example Playbook

```yaml
---
- name: Install gcx
  hosts: all
  vars:
    default_user: jdoe
  tasks:
    - name: Install the latest gcx system-wide to /usr/local/bin
      ansible.builtin.include_role:
        name: gcx

    - name: Install a pinned gcx version for default_user to ~/.local/bin
      ansible.builtin.include_role:
        name: gcx
      vars:
        gcx_version: "1.9.1"
        gcx_install_scope: user
```

The role uses `become` on its own, so it works in plays with and without `become: true`. The connecting user needs `sudo` rights.
