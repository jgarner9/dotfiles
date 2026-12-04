# Permission cookbook

Ordered rules; the last match wins. Deny broad first, allow narrow after.

## Tier: read-only (reviewer-style)
- `edit *` → deny
- `shell *` → deny
- `subagent *` → deny
- add `webfetch *` / `websearch *` → allow for research roles

## Tier: docs-scoped (docs-keeper-style)
- `edit *` → deny
- `edit docs/**` → allow
- `shell *` → deny
- `shell git status` → allow
- `shell git log*` → allow

## Tier: gated runner (tester-style)
- `edit *` → allow
- `shell *` → deny
- `shell go test*` → allow
- `shell go vet*` → allow
- `shell go build*` → allow
- `shell go bench*` → allow

## Tier: gated builder (toolsmith-style)
- `edit *` → allow
- `shell *` → deny
- `shell go build*` / `go vet*` / `go test*` / `go fmt*` → allow
- `shell sh -n*` / `bash -n*` / `shellcheck*` → allow

## Tier: gated release (shipper-style)
- `edit *` → ask
- `shell *` → deny
- `shell git status` / `git diff*` / `git log*` / `git tag*` → allow
- `shell git push*` → ask

## Notes
- Shell resources are raw command text; `~` and env vars are not expanded.
- `steps` bounds the run and forces a text summary on the final step.
- `hidden: true` controls visibility, not security. Permissions are the
  security.
