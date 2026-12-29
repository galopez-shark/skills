# What the project uses (main, not the working branch)
git fetch origin main -q && git show origin/main:go.mod | grep 'gaborage/go-bricks'
# Latest stable release (pre-releases excluded)
GOPROXY=https://proxy.golang.org go list -m -versions github.com/gaborage/go-bricks 2>/dev/null \
  | tr ' ' '\n' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1
