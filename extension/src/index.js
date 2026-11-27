const vscode = require('vscode');
const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

class AgentDocsProvider {
  constructor(workspaceRoot) {
    this.workspaceRoot = workspaceRoot;
    this.agentDocsRoot = undefined; // undefined = unresolved, null = no store
    this._onDidChangeTreeData = new vscode.EventEmitter();
    this.onDidChangeTreeData = this._onDidChangeTreeData.event;
  }

  refresh() {
    this.agentDocsRoot = undefined;
    this._onDidChangeTreeData.fire();
  }

  // Resolve through the main gitdir so every linked worktree sees the one
  // shared store, the same way the skills do (`git rev-parse --git-common-dir`).
  // Null means no store to show: git is absent, the folder is not a repo,
  // or the worktree was never created.
  getAgentDocsRoot() {
    if (this.agentDocsRoot !== undefined) return this.agentDocsRoot;
    this.agentDocsRoot = null;
    if (!this.workspaceRoot) return null;
    try {
      const commonDir = execSync('git rev-parse --git-common-dir', {
        cwd: this.workspaceRoot,
        stdio: ['ignore', 'pipe', 'ignore'],
        windowsHide: true,
      }).toString('utf8').trim();
      if (commonDir) {
        const base = path.isAbsolute(commonDir)
          ? commonDir
          : path.join(this.workspaceRoot, commonDir);
        const docsPath = path.join(base, 'agent-docs');
        if (fs.existsSync(docsPath)) this.agentDocsRoot = docsPath;
      }
    } catch {
      // git absent or not a repository: degrade to the empty state
    }
    return this.agentDocsRoot;
  }

  getTreeItem(element) {
    return element;
  }

  getChildren(element) {
    const root = this.getAgentDocsRoot();
    if (!root) return []; // Triggers viewsWelcome empty state

    const dirPath = element ? element.resourceUri.fsPath : root;
    let entries;
    try {
      entries = fs.readdirSync(dirPath, { withFileTypes: true });
    } catch {
      return [];
    }

    // Sort folders above files, alphabetically
    entries.sort((a, b) => {
      if (a.isDirectory() && !b.isDirectory()) return -1;
      if (!a.isDirectory() && b.isDirectory()) return 1;
      return a.name.localeCompare(b.name);
    });

    return entries
      .filter((entry) => entry.name !== '.git')
      .map((entry) => {
        const fullPath = path.join(dirPath, entry.name);
        const uri = vscode.Uri.file(fullPath);
        const isDir = entry.isDirectory();

        const item = new vscode.TreeItem(
          uri,
          isDir
            ? vscode.TreeItemCollapsibleState.Collapsed
            : vscode.TreeItemCollapsibleState.None
        );

        if (!isDir) {
          item.command = {
            command: 'vscode.open',
            title: 'Open File',
            arguments: [uri]
          };
        }
        return item;
      });
  }
}

function activate(context) {
  const rootPath = vscode.workspace.workspaceFolders?.[0]?.uri.fsPath;
  const provider = new AgentDocsProvider(rootPath);

  vscode.window.registerTreeDataProvider('agentDocsExplorer', provider);

  context.subscriptions.push(
    vscode.commands.registerCommand('agentDocs.refresh', () => provider.refresh())
  );

  // Auto-refresh when files are created, modified, or deleted in .git/agent-docs
  if (rootPath) {
    const pattern = new vscode.RelativePattern(
      path.join(rootPath, '.git'),
      'agent-docs/**'
    );
    const watcher = vscode.workspace.createFileSystemWatcher(pattern);
    watcher.onDidCreate(() => provider.refresh());
    watcher.onDidChange(() => provider.refresh());
    watcher.onDidDelete(() => provider.refresh());
    context.subscriptions.push(watcher);
  }
}

function deactivate() {}

module.exports = { activate, deactivate };