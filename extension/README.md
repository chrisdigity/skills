# Agent Docs VS Code extension

Adds an Agent Docs sidebar to VS Code that shows the `.git/agent-docs` checkout for the open repository without unhiding `.git` in the main Explorer. Files open on click, and the view refreshes itself as skills write state.

## Install

Inside `extension/`, one command packages the extension, installs it into VS Code, and removes the built vsix:

```bash
cd /path/to/chrisdigity/skills/extension
npm install
```

Then reload VS Code (`Developer: Reload Window`).

### Symlink (local development)

Edits take effect on window reload:

```bash
# Linux / macOS
ln -s /path/to/chrisdigity/skills/extension ~/.vscode/extensions/agent-docs-view

# Windows (PowerShell)
New-Item -ItemType SymbolicLink -Path "$env:USERPROFILE\.vscode\extensions\agent-docs-view" -Target "C:\path\to\chrisdigity\skills\extension"
```
