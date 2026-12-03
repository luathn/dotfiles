# Yarn
if command -v yarn 1>/dev/null 2>&1; then
  export PATH="$PATH:$(yarn global bin)"
fi

# Cargo
export PATH="$PATH:$HOME/.cargo/bin"

# Go
if command -v go 1>/dev/null 2>&1; then
  export GOPATH="$(go env GOPATH)"
  export PATH="${GOPATH}/bin:$PATH"
fi

# Added by Antigravity
export PATH="$PATH:$HOME/.antigravity/antigravity/bin"

export PATH="/Applications/Emacs.app/Contents/MacOS:$PATH"
