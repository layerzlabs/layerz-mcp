# Contributing

## `main` is what users install

Anthropic's plugin directory publishes the Layerz plugin from the `main` branch of this repository, folder `plugins/layerz/`. Auto-publication is on: a commit on `main` that passes the directory's scan goes live within minutes, with no further click. Claude Code and Cursor read `main` too.

So `main` is protected:

- No direct push, for anyone, administrators included. Every change goes through a pull request.
- The `version check` workflow must pass before a merge.
- No force push, no deletion.

## Before opening a pull request

- **Any change under `plugins/layerz/` is a new public version of the Claude plugin.** Read the diff as a release: a skill reworded there reaches every user who installed the plugin.
- `skills/` at the root and `plugins/layerz/skills/` are two copies of the same files. Change both; the workflow fails when they differ.
- One version, the server's (see [README § Versioning](README.md#versioning)). At a release, set `plugin.json`, `plugins/layerz/.claude-plugin/plugin.json`, `.cursor-plugin/plugin.json`, `lhm.plugin.json`, the `X-Layerz-Client` header of `.cursor-plugin/mcp.json` and the `layerz_version` of every skill to the same number. Never bump one alone. One exception: `microsoft/manifest.json` keeps the server's major and minor and may run ahead on the patch, since Microsoft asks for a new version at every resubmission of the package.
- The MCP entries read by OpenAI and by Anthropic (`mcp.json`, `plugins/layerz/.mcp.json`) carry no header.
- Only Markdown, text, JSON, YAML and images: the directories refuse a plugin repository that ships scripts.

## Questions

[contact@layerz.cc](mailto:contact@layerz.cc), or an issue in this repository.
