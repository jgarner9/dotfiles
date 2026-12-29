package main

import (
	"fmt"
	"math"
	"strings"
	"time"
	"unicode"
)

// Colors are the Matrix theme's, shared with kitty, herdr and Claude Code's
// own theme (dot_claude/themes/matrix.json).
type color uint32

const (
	black     color = 0x0a0e0a
	darkGreen color = 0x1e2a1b
	green     color = 0x2eff6a
	midGreen  color = 0x1cc24b
	paleGreen color = 0x62ff94
	yellow    color = 0xe6ff57
	red       color = 0xff4b4b
	grey      color = 0x8ca391
	dimGrey   color = 0x4a5f4c
)

const (
	arrow      = "\ue0b0" // Powerline separator
	branchIcon = "\ue0a0"
	maxBranch  = 24
	minRain    = 8 // drop blocks before the rain gets shorter than this
)

// mood is what the row looks like at one level of context use. The faces are
// the shell prompt's (dot_config/zsh/prompt.zsh).
type mood struct {
	face  string
	color color
	rain  [4]color // brightest to darkest
}

var (
	calm  = mood{"(•‿•)", green, [4]color{green, midGreen, 0x0f7a30, 0x0b5522}}
	tired = mood{"(－‿－)", yellow, [4]color{yellow, 0xa8bb3e, 0x6b7727, 0x3f4717}}
	upset = mood{"(╯°□°)╯︵ ┻━┻", red, [4]color{red, 0xa32c2c, 0x6b1f1f, 0x3a1212}}
)

func moodFor(percent int) mood {
	switch {
	case percent >= 85:
		return upset
	case percent >= 65:
		return tired
	default:
		return calm
	}
}

type view struct {
	in     input
	branch string
	limits bool
	width  int
	now    time.Time
}

func render(v view) string {
	var b strings.Builder
	contextRow(&b, v)
	if v.limits {
		limitsRow(&b, v)
	}
	return b.String()
}

type block struct {
	text   string
	fg, bg color
}

func contextRow(b *strings.Builder, v view) {
	percent, label := 0, " --"
	if p := v.in.ContextWindow.UsedPercentage; p != nil {
		percent = whole(*p)
		label = fmt.Sprintf(" %d%%", percent)
	}
	m := moodFor(percent)

	blocks := []block{{" " + m.face + " ", black, m.color}}
	if name := modelName(v.in.Model.DisplayName); name != "" {
		blocks = append(blocks, block{" " + name + " ", paleGreen, darkGreen})
	}
	if name := shorten(clean(v.branch), maxBranch); name != "" {
		blocks = append(blocks, block{" " + branchIcon + " " + name + " ", black, midGreen})
	}
	// In a narrow pane, give up the branch first, then the model.
	room := v.width - cells(label) - blocksWidth(blocks)
	for room < minRain && len(blocks) > 1 {
		blocks = blocks[:len(blocks)-1]
		room = v.width - cells(label) - blocksWidth(blocks)
	}
	if room < 0 {
		paint(b, m.color, shorten(m.face, v.width))
		b.WriteString(reset + "\n")
		return
	}

	for i, bl := range blocks {
		b.WriteString(reset + "\x1b[1m" + fg(bl.fg) + bg(bl.bg) + bl.text + reset + fg(bl.bg))
		if i+1 < len(blocks) {
			b.WriteString(bg(blocks[i+1].bg))
		}
		b.WriteString(arrow)
	}
	b.WriteString(reset)
	rain(b, m.rain, room, int(math.Round(float64(percent*room)/100)), v.now.Unix())
	b.WriteString("\x1b[1m")
	paint(b, m.color, label)
	b.WriteString(reset + "\n")
}

func blocksWidth(blocks []block) int {
	n := 0
	for _, bl := range blocks {
		n += cells(bl.text) + 1 // the arrow
	}
	return n
}

// Half-width katakana, so every glyph is one cell.
var glyphs = []rune("ｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾖﾗﾘﾙﾚﾛﾜ0123456789")

// rain draws `filled` cells of rain that fade out to the right, then blanks
// up to `room` cells. Everything is computed from the clock, so the rain moves
// without keeping state between runs: each glyph changes every two to six
// seconds, and a bright drop runs along the row.
func rain(b *strings.Builder, shades [4]color, room, filled int, now int64) {
	const speed, gap = 3, 6 // cells per second; pause between drops
	head := int(now * speed % int64(filled+gap))
	for i := range filled {
		h := hash(uint64(i), 0)
		period := int64(h%5) + 2
		glyph := glyphs[hash(uint64(i), uint64((now+int64(i))/period))%uint64(len(glyphs))]

		shade := i * 3 / filled // 0, 1, 2 along the row
		if h>>8%3 == 0 {
			shade++
		}
		if behind := head - i; behind >= 0 && behind < speed {
			shade = 0
		}
		paint(b, shades[shade], string(glyph))
	}
	b.WriteString(strings.Repeat(" ", room-filled))
}

func limitsRow(b *strings.Builder, v view) {
	type limit struct {
		name    string
		percent int
		left    string
	}
	var limits []limit
	add := func(name string, w *window) {
		if w != nil {
			limits = append(limits, limit{name, whole(w.UsedPercentage), until(v.now, w.ResetsAt)})
		}
	}
	add("5h", v.in.RateLimits.FiveHour)
	add("wk", v.in.RateLimits.SevenDay)
	if len(limits) == 0 {
		paint(b, dimGrey, shorten("limits show up after Claude's first reply", v.width))
		b.WriteString(reset + "\n")
		return
	}

	const between = 3
	text, times := between*(len(limits)-1), 0
	for _, l := range limits {
		text += cells(fmt.Sprintf("%s %d%%", l.name, l.percent))
		times += cells(l.left) + 1
	}
	if text > v.width { // under 20 columns nothing useful fits
		return
	}
	// In a narrow pane, give up the bars first, then the reset times.
	showTimes := text+times <= v.width
	if showTimes {
		text += times
	}
	bar := min((v.width-text)/len(limits)-1, 20)
	for i, l := range limits {
		c := moodFor(l.percent).color
		if i > 0 {
			b.WriteString(strings.Repeat(" ", between))
		}
		paint(b, grey, l.name+" ")
		if bar >= 4 {
			full := int(math.Round(float64(l.percent*bar) / 100))
			paint(b, c, strings.Repeat("━", full))
			paint(b, dimGrey, strings.Repeat("─", bar-full)+" ")
		}
		b.WriteString("\x1b[1m")
		paint(b, c, fmt.Sprintf("%d%%", l.percent))
		b.WriteString(reset)
		if showTimes {
			paint(b, dimGrey, " "+l.left)
		}
	}
	b.WriteString(reset + "\n")
}

// until formats the time left as its two largest units: 4d 6h, 2h 14m, 41m.
func until(now time.Time, epoch int64) string {
	minutes := max(int(math.Ceil(time.Unix(epoch, 0).Sub(now).Minutes())), 0)
	switch days, hours := minutes/(24*60), minutes/60%24; {
	case days > 0:
		return fmt.Sprintf("%dd %dh", days, hours)
	case hours > 0:
		return fmt.Sprintf("%dh %dm", hours, minutes%60)
	default:
		return fmt.Sprintf("%dm", minutes)
	}
}

// modelName turns "Claude Opus 5 (1M context)" into "opus 5".
func modelName(s string) string {
	s, _, _ = strings.Cut(clean(s), " (")
	return shorten(strings.ToLower(strings.TrimPrefix(s, "Claude ")), 20)
}

func whole(percent float64) int {
	return int(math.Round(min(max(percent, 0), 100)))
}

// clean drops control characters. A branch name comes from whatever
// repository is open, and must not be able to send escape codes.
func clean(s string) string {
	return strings.Map(func(r rune) rune {
		if !unicode.IsPrint(r) {
			return -1
		}
		return r
	}, s)
}

func shorten(s string, limit int) string {
	if cells(s) <= limit {
		return s
	}
	n := 1 // the ellipsis
	for i, r := range s {
		if n += runeCells(r); n > limit {
			return s[:i] + "…"
		}
	}
	return s
}

func cells(s string) int {
	n := 0
	for _, r := range s {
		n += runeCells(r)
	}
	return n
}

// runeCells covers the double-width ranges that can turn up in a face or a
// branch name. It isn't the full Unicode table, which the standard library
// doesn't have.
func runeCells(r rune) int {
	switch {
	case r < 0x1100:
		return 1
	case r <= 0x115f, r >= 0x2e80 && r <= 0xa4cf, r >= 0xac00 && r <= 0xd7a3,
		r >= 0xf900 && r <= 0xfaff, r >= 0xfe30 && r <= 0xfe6f,
		r >= 0xff01 && r <= 0xff60, r >= 0xffe0 && r <= 0xffe6,
		r >= 0x1f300 && r <= 0x1faff, r >= 0x20000 && r <= 0x3fffd:
		return 2
	}
	return 1
}

// hash mixes two numbers (splitmix64), so the rain looks random but every
// cell can be worked out from its position and the time alone.
func hash(a, b uint64) uint64 {
	x := a*0x9e3779b97f4a7c15 + b*0xd1b54a32d192ed03 + 0x9e3779b97f4a7c15
	x = (x ^ x>>30) * 0xbf58476d1ce4e5b9
	x = (x ^ x>>27) * 0x94d049bb133111eb
	return x ^ x>>31
}

const reset = "\x1b[0m"

func fg(c color) string { return fmt.Sprintf("\x1b[38;2;%d;%d;%dm", c>>16, c>>8&0xff, c&0xff) }
func bg(c color) string { return fmt.Sprintf("\x1b[48;2;%d;%d;%dm", c>>16, c>>8&0xff, c&0xff) }

func paint(b *strings.Builder, c color, s string) {
	b.WriteString(fg(c))
	b.WriteString(s)
}
