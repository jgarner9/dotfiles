# 0006. Claude Code's status line is a Go program, built on apply

Status: Accepted 2026-12-22

Claude Code draws its status line by running a command. Mine has rain that
moves every second, so that command starts once a second in every open session.
It's a small Go program whose source lives in this repo, and `chezmoi apply`
builds it.

- **Go, not a shell script.** A script would need `jq` and several more
  processes per second. One binary parses the JSON and draws the row.
- **Built on each machine, not committed.** The repo stays free of binaries,
  and one source covers the Mac and Arch. Go is already in both package lists.
- **The limits toggle is a file**, so herdr can flip it without a model call
  and nothing enters the chat.

**Dependencies**: none beyond Go's standard library.

**Performance**: one run takes about 3 ms, or 4 ms through `sh`. An idle Claude
Code session used 10 to 14 ms of CPU per second with the one-second refresh and
1 to 2 ms without it, so moving rain costs about 1% of a core per session.
Measured in a Linux container, in a new session with no conversation.

## Consequences

- A machine without Go has no status line. The apply says so and carries on,
  and tries again once Go is on `PATH`.
- The first build also compiles the parts of the standard library it uses: about
  9 s here. Later builds reuse the cache.
- `chezmoi apply` compiles code from this repo, so a pulled change to it runs
  in every Claude Code session.
