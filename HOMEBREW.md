# Homebrew Distribution Guide

This guide explains how to distribute `pls` via Homebrew.

## Quick Start

### For Users

```bash
brew tap vinaygode/pls
brew install pls
```

### For Maintainers

## Setting Up Your Homebrew Tap

A "tap" is a GitHub repository that contains Homebrew formulae. Create one to distribute `pls`.

### 1. Create the Tap Repository

Create a new GitHub repository named `homebrew-pls` (the `homebrew-` prefix is required).

```bash
# Create the tap repo structure
mkdir homebrew-pls
cd homebrew-pls
mkdir Formula
git init
```

### 2. Copy the Formula

```bash
cp /path/to/pls/Formula/pls.rb Formula/
```

### 3. Create a README for the Tap

Create `README.md`:

```markdown
# homebrew-pls

Homebrew tap for [pls](https://github.com/vinaygode/pls) - Natural language to shell command translator.

## Installation

```bash
brew tap vinaygode/pls
brew install pls
```

## Updating

```bash
brew update
brew upgrade pls
```
```

### 4. Push to GitHub

```bash
git add .
git commit -m "Initial tap with pls formula"
git remote add origin https://github.com/vinaygode/homebrew-pls.git
git push -u origin main
```

## Creating a Release

### 1. Tag Your Release

```bash
# In the pls repo
git tag -a v0.1.0 -m "Release v0.1.0"
git push origin v0.1.0
```

### 2. Get the SHA256

After pushing the tag, GitHub creates a tarball. Get its SHA256:

```bash
curl -sL https://github.com/vinaygode/pls/archive/refs/tags/v0.1.0.tar.gz | shasum -a 256
```

### 3. Update the Formula

Edit `Formula/pls.rb` with the correct:
- `url` pointing to your release tag
- `sha256` from step 2

Or use the helper script:
```bash
./scripts/update-formula.sh 0.1.0 vinaygode/pls
```

### 4. Push Formula Update

```bash
# In homebrew-pls repo
git add Formula/pls.rb
git commit -m "Update pls to v0.1.0"
git push
```

## Testing Locally

### Test the Formula

```bash
# From the pls repo
brew install --build-from-source ./Formula/pls.rb

# Or from the tap repo
brew install --build-from-source ./Formula/pls.rb
```

### Audit the Formula

```bash
brew audit --strict --online Formula/pls.rb
```

## Pre-built Binaries (Optional, Faster Installs)

For faster installs, you can provide pre-built binaries instead of building from source.

### 1. Build Release Binaries

```bash
# macOS Intel
cargo build --release --target x86_64-apple-darwin

# macOS Apple Silicon
cargo build --release --target aarch64-apple-darwin

# Linux x86_64
cargo build --release --target x86_64-unknown-linux-gnu
```

### 2. Create GitHub Release

Upload binaries to a GitHub release.

### 3. Update Formula for Binaries

```ruby
class Pls < Formula
  desc "Natural language to shell command translator"
  homepage "https://github.com/vinaygode/pls"
  license "MIT"
  version "0.1.0"

  on_macos do
    on_intel do
      url "https://github.com/vinaygode/pls/releases/download/v0.1.0/pls-x86_64-apple-darwin.tar.gz"
      sha256 "INTEL_SHA256"
    end
    on_arm do
      url "https://github.com/vinaygode/pls/releases/download/v0.1.0/pls-aarch64-apple-darwin.tar.gz"
      sha256 "ARM_SHA256"
    end
  end

  on_linux do
    url "https://github.com/vinaygode/pls/releases/download/v0.1.0/pls-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "LINUX_SHA256"
  end

  def install
    bin.install "pls"
  end

  # ... caveats and test blocks
end
```

## Submitting to Homebrew Core (Optional)

For wider distribution, you can submit to the official `homebrew-core` repository.

### Requirements

- Project must have 75+ GitHub stars (or significant usage)
- Must pass `brew audit --strict --online`
- Formula must build on macOS and Linux
- Must have a stable release

### Process

1. Fork `homebrew-core`
2. Add your formula to `Formula/p/pls.rb`
3. Submit a pull request

See: https://docs.brew.sh/How-To-Open-a-Homebrew-Pull-Request

## Directory Structure

After setup, your repositories should look like:

```
# Main repo (vinaygode/pls)
pls/
├── Cargo.toml
├── src/
├── Formula/
│   └── pls.rb        # Source of truth for formula
├── scripts/
│   ├── release.sh
│   └── update-formula.sh
└── ...

# Tap repo (vinaygode/homebrew-pls)
homebrew-pls/
├── Formula/
│   └── pls.rb        # Copy of formula
└── README.md
```

## Troubleshooting

### "sha256 mismatch"
The tarball content changed. Re-download and recalculate the SHA256.

### "Error: pls: no bottle available!"
This is normal for tap formulae. It will build from source.

### Formula doesn't build
Run `brew install --verbose --debug ./Formula/pls.rb` for detailed output.
