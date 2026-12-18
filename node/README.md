# Role: Node

Use `tasks_from: main` to install NodeJS. Run with `become: true`!

Use `tasks_from: modules-ai` to install node modules related to AI (CLIs and other tools). Run **not** with `become: true`!

> **:zap: NOTE:** With the tasks from `modules-ai`, Gemini CLI and Copilot CLI are installed but not fully configured by Ansible. Most likely, there is still some manual config to be done when running the tools for the first time.

The role is intended to be used on all machines (RasPi and workstation).

On Ubuntu/Debian, the role determines the latest stable Node.js major from nodejs.org at runtime and upgrades Node.js from NodeSource on every run. The latest stable release may not be an LTS release; the role fails if NodeSource has not yet published that major.

On Arch Linux, `nodejs` and `npm` are upgraded from the official Arch repos via `pacman`. Major versions can be upgraded automatically on both platforms. The former `node_version` setting no longer controls the installed version.

## Expected Variables

| Variable             | Description                                                          |
|----------------------|----------------------------------------------------------------------|
| `{{ default_user }}` | The user to install and configure for (typically the logged-in user) |
