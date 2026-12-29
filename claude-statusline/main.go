// Command claude-statusline draws the status line under Claude Code's prompt
// box: Bud's face, the model and the git branch as Powerline blocks that
// dissolve into Matrix rain. The rain fills the row as the context window
// fills up. An optional second row shows the 5-hour and weekly limits.
//
//	claude-statusline           read Claude Code's JSON on stdin, print the rows
//	claude-statusline limits    show or hide the limits row, in every session
//
// Claude Code starts this once a second in every open session, so it only
// reads stdin and a few small files. It never starts git.
package main

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"os"
	"path/filepath"
	"strconv"
	"time"
)

// input is the part of Claude Code's status line JSON that we use. Pointers
// mark fields that can be null or absent.
type input struct {
	Model struct {
		DisplayName string `json:"display_name"`
	} `json:"model"`
	Workspace struct {
		CurrentDir string `json:"current_dir"`
	} `json:"workspace"`
	ContextWindow struct {
		UsedPercentage *float64 `json:"used_percentage"`
	} `json:"context_window"`
	RateLimits struct {
		FiveHour *window `json:"five_hour"`
		SevenDay *window `json:"seven_day"`
	} `json:"rate_limits"`
}

type window struct {
	UsedPercentage float64 `json:"used_percentage"`
	ResetsAt       int64   `json:"resets_at"`
}

func main() {
	if err := run(os.Args[1:], os.Stdin, os.Stdout); err != nil {
		fmt.Fprintln(os.Stderr, "claude-statusline:", err)
		os.Exit(1)
	}
}

func run(args []string, stdin io.Reader, stdout io.Writer) error {
	flag, err := limitsFlag()
	if err != nil {
		return err
	}
	switch {
	case len(args) == 0:
	case len(args) == 1 && args[0] == "limits":
		return toggle(flag)
	default:
		return errors.New("usage: claude-statusline [limits]")
	}

	var in input
	if err := json.NewDecoder(stdin).Decode(&in); err != nil {
		return fmt.Errorf("read Claude Code's JSON: %w", err)
	}
	_, statErr := os.Stat(flag)
	_, err = io.WriteString(stdout, render(view{
		in:     in,
		branch: gitBranch(in.Workspace.CurrentDir),
		limits: statErr == nil,
		width:  width(os.Getenv("COLUMNS")),
		now:    time.Now(),
	}))
	return err
}

// width is the room for one row. Claude Code cuts off rows that come within
// four columns of the terminal's edge.
func width(columns string) int {
	n, err := strconv.Atoi(columns)
	if err != nil || n <= 0 {
		n = 80
	}
	return max(n-4, 1)
}

// limitsFlag is the file whose existence means "show the limits row".
func limitsFlag() (string, error) {
	dir := os.Getenv("XDG_STATE_HOME")
	if !filepath.IsAbs(dir) {
		home, err := os.UserHomeDir()
		if err != nil {
			return "", err
		}
		dir = filepath.Join(home, ".local", "state")
	}
	return filepath.Join(dir, "claude-statusline", "limits-on"), nil
}

func toggle(flag string) error {
	err := os.Remove(flag)
	if !errors.Is(err, fs.ErrNotExist) {
		return err // hidden now, or a real failure
	}
	if err := os.MkdirAll(filepath.Dir(flag), 0o755); err != nil {
		return err
	}
	return os.WriteFile(flag, nil, 0o644)
}
