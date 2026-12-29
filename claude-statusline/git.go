package main

import (
	"os"
	"path/filepath"
	"strings"
)

// gitBranch returns the branch checked out in dir, a short commit hash when
// HEAD is detached, or "" outside a repository. It reads .git/HEAD instead of
// starting git, which would cost a process every second.
func gitBranch(dir string) string {
	if !filepath.IsAbs(dir) {
		return ""
	}
	for {
		dotGit := filepath.Join(dir, ".git")
		if info, err := os.Stat(dotGit); err == nil {
			if !info.IsDir() {
				dotGit = linkedGitDir(dir, dotGit)
			}
			return readHead(filepath.Join(dotGit, "HEAD"))
		}
		parent := filepath.Dir(dir)
		if parent == dir {
			return ""
		}
		dir = parent
	}
}

// linkedGitDir follows the .git file that worktrees and submodules have in
// place of a directory: "gitdir: <path>", absolute or relative to dir.
func linkedGitDir(dir, file string) string {
	data, err := os.ReadFile(file)
	if err != nil {
		return ""
	}
	path := strings.TrimSpace(strings.TrimPrefix(string(data), "gitdir:"))
	if !filepath.IsAbs(path) {
		path = filepath.Join(dir, path)
	}
	return path
}

func readHead(file string) string {
	data, err := os.ReadFile(file)
	if err != nil {
		return ""
	}
	head := strings.TrimSpace(string(data))
	if ref, ok := strings.CutPrefix(head, "ref: "); ok {
		branch := strings.TrimPrefix(ref, "refs/heads/")
		if branch == ".invalid" { // reftable repositories keep the branch elsewhere
			return ""
		}
		return branch
	}
	return head[:min(len(head), 7)]
}
