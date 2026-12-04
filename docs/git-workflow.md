# Git collaboration workflow

The official brief requires adding the health-check script on a feature branch and opening a pull request for mentor review. This source bundle includes the finished health script for convenience, but do not add it to the initial/main commit.

From the existing project repository, on main, after copying source and documentation:

```bash
git status --short
git add -- . ':!src/health.sh'
git diff --cached --name-only
# Confirm src/health.sh is not listed; then commit the core files.
git commit -m "feat: implement Linux service setup and lifecycle toolkit"
git push -u origin main
```

During the health-check phase:

```bash
git switch -c feature/health-check
git add src/health.sh
git diff --cached
git commit -m "feat: add local service health check"
git push -u origin feature/health-check
```

Open a pull request on GitHub from feature/health-check into main. Include purpose, changes, actual testing evidence when available, and request mentor review. Record the PR URL and actual review outcome in README. Merge only after review if appropriate; do not fabricate approval. If the branch already exists, switch to it instead of creating a duplicate. Keep final documentation/evidence synchronized with the submission branch. Review all source and comply with the originality policy; do not submit work you cannot explain.
