# Deep Focus Plugin

This package bundles:

- `skills/deep-focus`: the explicit-only `$deep-focus` skill.
- `agents/deep-solver.toml`: solver subagent profile.
- `agents/deep-critic.toml`: critic subagent profile.
- `agents/deep-verifier.toml`: verifier subagent profile.

## Install the plugin

Do not install this by copying `skills/deep-focus` into `~/.agents/skills`.
That is a legacy skill copy, not a Codex plugin install, and it will not create
Codex's plugin lock/cache entries.

Codex plugin discovery is marketplace-based. The plugin itself lives in a
folder with a `.codex-plugin/plugin.json`, and Codex discovers it through a
`marketplace.json` file.

Install it as a local Codex plugin by symlinking or copying this directory into
`~/plugins`:

```bash
mkdir -p ~/plugins ~/.agents/plugins
ln -sfn /absolute/path/to/deep-focus-plugin ~/plugins/deep-focus-plugin
```

Then add this entry to `~/.agents/plugins/marketplace.json`:

```json
{
  "name": "deep-focus-plugin",
  "source": {
    "source": "local",
    "path": "./plugins/deep-focus-plugin"
  },
  "policy": {
    "installation": "AVAILABLE",
    "authentication": "ON_INSTALL"
  },
  "category": "Research"
}
```

If `~/.agents/plugins/marketplace.json` does not exist, create it with:

```json
{
  "name": "local",
  "interface": {
    "displayName": "Local Plugins"
  },
  "plugins": []
}
```

and place the entry inside the `plugins` array.

Restart Codex, open the plugin/settings UI, and install **Deep Focus** from the
local marketplace. After installing, start a new session so the skill list is
rebuilt. Codex owns its generated lock/cache files; users should not edit
`skills.lock`, `plugin.lock.json`, or any generated cache by hand.

## Install companion subagents

The plugin manifest registers the skill. The `deep_solver`, `deep_critic`, and
`deep_verifier` TOML files are local Codex custom-agent profiles, so install
them separately:

```bash
mkdir -p ~/.codex/agents
cp ~/plugins/deep-focus-plugin/agents/deep-*.toml ~/.codex/agents/
```

Then restart Codex or start a new session before using the custom agent types.

## Helper script

From this directory, `scripts/install.sh` copies the plugin to
`~/plugins/deep-focus-plugin`, updates `~/.agents/plugins/marketplace.json`, and
copies the companion custom-agent profiles to `~/.codex/agents`.

It still does not edit Codex's generated lock/cache files. Install the plugin
from the Codex UI after running it.
