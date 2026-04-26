# Deep Focus Plugin

Deep Focus is a Codex bundle for explicit, high-effort reasoning on narrow
high-stakes tasks. It packages the `$deep-focus` skill, local plugin metadata,
and the `deep_solver`, `deep_critic`, and `deep_verifier` custom-agent profiles.

## Install

From this repository:

```bash
chmod +x scripts/install.sh
scripts/install.sh
```

The installer registers the whole bundle by:

- installing `deep-focus` for Codex with the Skills CLI;
- staging the local plugin at `~/plugins/deep-focus-plugin`;
- adding the local plugin entry to `~/.agents/plugins/marketplace.json`;
- copying the `deep-*` custom-agent profiles to `~/.codex/agents`.

Restart Codex, or start a new session, so the active skill and custom-agent
lists are rebuilt.

Verify the skill installation with:

```bash
npx skills list -g -a codex --json
```

`deep-focus` should appear with a global path.

Codex owns its generated lock/cache files. Do not edit `skills.lock`,
`plugin.lock.json`, or generated cache files by hand.
