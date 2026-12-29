package main

import (
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
	"time"
)

var (
	now    = time.Unix(1_800_000_000, 0)
	escape = regexp.MustCompile("\x1b\\[[0-9;]*m")
)

func plain(s string) string { return escape.ReplaceAllString(s, "") }

func sample(context float64) view {
	v := view{branch: "main", width: 76, now: now}
	v.in.Model.DisplayName = "Opus 5.6"
	v.in.ContextWindow.UsedPercentage = &context
	v.in.RateLimits.FiveHour = &window{37.4, now.Add(134 * time.Minute).Unix()}
	v.in.RateLimits.SevenDay = &window{21, now.Add(102 * time.Hour).Unix()}
	return v
}

func TestContextRow(t *testing.T) {
	for _, tt := range []struct {
		context float64
		face    string
	}{{42, "(•‿•)"}, {64.4, "(•‿•)"}, {65, "(－‿－)"}, {85, "(╯°□°)╯︵ ┻━┻"}, {100, "┻━┻"}} {
		got := plain(render(sample(tt.context)))
		for _, want := range []string{tt.face, "opus 5.6", "main", fmt.Sprintf(" %.0f%%\n", tt.context)} {
			if !strings.Contains(got, want) {
				t.Errorf("at %v%%: %q is missing %q", tt.context, got, want)
			}
		}
	}
}

func TestRainGrowsWithContext(t *testing.T) {
	count := func(context float64) int {
		n := 0
		for _, r := range plain(render(sample(context))) {
			if r >= 0xff71 && r <= 0xff9d {
				n++
			}
		}
		return n
	}
	if a, b, c := count(0), count(30), count(60); a != 0 || b <= a || c <= b {
		t.Errorf("rain at 0, 30 and 60%% = %d, %d, %d; want 0, then growing", a, b, c)
	}
}

func TestUnusedContextIsBlank(t *testing.T) {
	v := sample(0)
	v.branch = ""
	_, rest, _ := strings.Cut(plain(render(v)), "opus 5.6 "+arrow)
	if got := strings.TrimSpace(rest); got != "0%" {
		t.Errorf("after the blocks = %q, want only the percentage", got)
	}
}

func TestRainMovesEverySecond(t *testing.T) {
	v := sample(42)
	for range 60 {
		before := render(v)
		v.now = v.now.Add(time.Second)
		if render(v) == before {
			t.Fatalf("rain stood still at %v", v.now)
		}
	}
}

func TestLimitsRow(t *testing.T) {
	v := sample(42)
	if got := render(v); strings.Count(got, "\n") != 1 {
		t.Errorf("limits hidden, but got %q", plain(got))
	}
	v.limits = true
	got := plain(render(v))
	for _, want := range []string{"5h ", " 37% 2h 14m", "wk ", " 21% 4d 6h"} {
		if !strings.Contains(got, want) {
			t.Errorf("%q is missing %q", got, want)
		}
	}
	v.in.RateLimits.FiveHour = nil // Claude Code drops a window when it resets
	if got := plain(render(v)); strings.Contains(got, "5h") || !strings.Contains(got, "wk") {
		t.Errorf("want only the weekly limit, got %q", got)
	}
	v.in.RateLimits.SevenDay = nil
	if got := plain(render(v)); !strings.Contains(got, "first reply") {
		t.Errorf("want a hint when there is no data, got %q", got)
	}
}

func TestNeverWiderThanThePane(t *testing.T) {
	for width := 1; width <= 200; width++ {
		for _, context := range []float64{0, 42, 70, 100} {
			for _, branch := range []string{"", "main", strings.Repeat("feature/", 9), "日本語のブランチ名はとても長い"} {
				v := sample(context)
				v.width, v.branch, v.limits = width, branch, true
				for _, row := range strings.Split(plain(render(v)), "\n") {
					if cells(row) > width {
						t.Fatalf("width %d, context %v: %d cells in %q", width, context, cells(row), row)
					}
				}
			}
		}
	}
}

func TestMissingData(t *testing.T) {
	got := plain(render(view{width: 76, now: now}))
	if !strings.Contains(got, "(•‿•)") || !strings.HasSuffix(got, " --\n") {
		t.Errorf("empty input drew %q", got)
	}
}

func TestBranchCannotSendEscapeCodes(t *testing.T) {
	v := sample(42)
	v.branch = "a\x1b]0;hi\x07b"
	if got := plain(render(v)); strings.ContainsAny(got, "\x1b\x07") {
		t.Errorf("control characters got through: %q", got)
	}
}

func TestModelName(t *testing.T) {
	for in, want := range map[string]string{
		"Opus": "opus", "Claude Opus 5 (1M context)": "opus 5", "": "",
	} {
		if got := modelName(in); got != want {
			t.Errorf("modelName(%q) = %q, want %q", in, got, want)
		}
	}
}

func TestUntil(t *testing.T) {
	for left, want := range map[time.Duration]string{
		-time.Minute: "0m", 30 * time.Second: "1m", 41 * time.Minute: "41m",
		time.Hour: "1h 0m", 102 * time.Hour: "4d 6h",
	} {
		if got := until(now, now.Add(left).Unix()); got != want {
			t.Errorf("until(%v) = %q, want %q", left, got, want)
		}
	}
}

func TestGitBranch(t *testing.T) {
	root := t.TempDir()
	write := func(path, content string) {
		t.Helper()
		path = filepath.Join(root, path)
		if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(path, []byte(content), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	write("repo/.git/HEAD", "ref: refs/heads/feature/rain\n")
	write("repo/a/b/file", "")
	write("repo/.git/worktrees/wt/HEAD", "ref: refs/heads/side\n")
	write("wt/.git", "gitdir: "+filepath.Join(root, "repo/.git/worktrees/wt")+"\n")
	write("repo/sub/.git", "gitdir: ../.git/modules/sub\n")
	write("repo/.git/modules/sub/HEAD", "0123456789abcdef\n")
	write("reftable/.git/HEAD", "ref: refs/heads/.invalid\n")
	write("broken/.git/config", "")

	for dir, want := range map[string]string{
		"repo": "feature/rain", "repo/a/b": "feature/rain", "wt": "side",
		"repo/sub": "0123456", "reftable": "", "broken": "",
	} {
		if got := gitBranch(filepath.Join(root, dir)); got != want {
			t.Errorf("gitBranch(%s) = %q, want %q", dir, got, want)
		}
	}
	if got := gitBranch(""); got != "" {
		t.Errorf("gitBranch(\"\") = %q", got)
	}
}

func TestToggle(t *testing.T) {
	t.Setenv("XDG_STATE_HOME", t.TempDir())
	t.Setenv("COLUMNS", "80")
	rows := func() int {
		var out strings.Builder
		if err := run(nil, strings.NewReader(`{"context_window":{"used_percentage":null}}`), &out); err != nil {
			t.Fatal(err)
		}
		return strings.Count(out.String(), "\n")
	}
	for i, want := range []int{1, 2, 1} {
		if got := rows(); got != want {
			t.Fatalf("after %d toggles: %d rows, want %d", i, got, want)
		}
		if err := run([]string{"limits"}, nil, nil); err != nil {
			t.Fatal(err)
		}
	}
}

func BenchmarkRender(b *testing.B) {
	v := sample(60)
	v.limits = true
	for b.Loop() {
		render(v)
	}
}
