# Role: claude

Installs [Claude Code](https://code.claude.com/docs/en/overview) and the [Claude desktop app](https://code.claude.com/docs/en/desktop-linux), and deploys a set of custom [skills](https://code.claude.com/docs/en/skills) to the user's global Claude skills directory (`~/.claude/skills/`).

## Installation

Every run installs or updates to the latest version. Nothing is only ensured to be present.

- **Claude Code**: runs the official setup script with the `latest` channel (`curl -fsSL https://claude.ai/install.sh | bash -s latest`).
- **Claude Desktop on Ubuntu/Debian**: installs `claude-desktop` from Anthropic's official apt repository (beta, needs Ubuntu 22.04+ or Debian 12+, amd64/arm64). The repository is managed as a deb822 source with its key in `/etc/apt/keyrings/`. `/etc/default/claude-desktop` sets `CLAUDE_DESKTOP_ADD_REPO="false"`, so the package does not register a second, conflicting apt source of its own.
- **Claude Desktop on Arch**: Anthropic ships no Arch package. The role installs the AUR package `claude-desktop`, a repackaging of the official Linux build, via `yay` as `{{ default_user }}`. This is a deliberate AUR exception, the same as for `vscode` and `virtualization` (Vagrant). `yay -S --needed` runs on every play and only rebuilds when a newer version is available. Passwordless sudo for `pacman` is granted only for the duration of the install. Skipped when `is_test` is set, since `yay` is not available in the test containers.

The `omarchy-customizations` role binds `SUPER+SHIFT+C` to the desktop app if it is installed.

## Skills Deployment

Skills are copied from `files/skills/`, a git submodule of the [skills](https://github.com/sommerfeld-io/skills) repository (one directory per skill, each with a `SKILL.md`), and are available in any Claude Code session, either automatically when Claude decides a skill fits the request, or explicitly as `/skill-name`. Skills are only added: everything else in `~/.claude/skills/` (other skills, symlinks, `synced/`) is neither changed nor removed, and existing directories keep their owner and permissions.

The submodule must be checked out, otherwise the role fails. `task cleanup:update` pulls its latest changes. In a repository that uses this collection as a submodule itself, run `git submodule update --init --recursive --remote`.

## Expected Variables

The following variables are expected to be set globally or passed to the role:

| Variable             | Description                                                                      |
|----------------------|----------------------------------------------------------------------------------|
| `{{ default_user }}` | The user to install and configure Claude Code for (typically the logged-in user) |

## Skills

| Skill                           | Description                                                                                                                                        |
|---------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------|
| `create-or-update-pull-request` | Writes title and description from the changes on the current branch and creates or updates the GitHub pull request.                                |
| `github-actions-troubleshoot`   | Reads the GitHub Actions workflow runs of the current repository (runs, jobs, steps, annotations, logs) to find and fix pipeline failures.         |
| `grafana-cloud-read-only`       | Reads alerts, logs, metrics, traces and Assistant investigations from Grafana Cloud with the `gcx` CLI (see the `gcx` role).                       |
| `sonarcloud-for-this-project`   | Reads the SonarCloud results of the current repository. Needs `SONARCLOUD_TOKEN`, `SONARQUBE_URL` and `SONARQUBE_ORGANIZATION` in the environment. |
| `transcript-to-markdown`        | Turns a transcript into meeting minutes or an ADR, in English or German.                                                                           |

### Guardrails for `github-actions-troubleshoot`

- Every GitHub access goes through the pre-generated scripts that ship with the skill. They call the GitHub REST API through the `gh` CLI (`gh api`), so `gh` must be installed (see the `github-cli` role).
- The skill uses no MCP server, and Claude is instructed never to query the GitHub API on its own.
- The skill is read-only. It never re-runs, cancels or changes workflow runs.
- If `gh` is not authenticated, the scripts abort with exit code `4` and Claude stops and asks you to run `gh auth login`.
