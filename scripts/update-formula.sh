#!/bin/bash
# Updates the Homebrew formula with the correct SHA256
# Run this after pushing a new tag to GitHub

set -e

VERSION="${1:-}"
REPO="${2:-vinaygode/pls}"

if [[ -z "$VERSION" ]]; then
    echo "Usage: ./scripts/update-formula.sh <version> [repo]"
    echo "Example: ./scripts/update-formula.sh 0.1.0 myuser/pls"
    exit 1
fi

FORMULA_FILE="Formula/pls.rb"
TARBALL_URL="https://github.com/${REPO}/archive/refs/tags/v${VERSION}.tar.gz"

echo "Downloading tarball from: $TARBALL_URL"
SHA256=$(curl -sL "$TARBALL_URL" | shasum -a 256 | awk '{print $1}')

if [[ -z "$SHA256" || "$SHA256" == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855" ]]; then
    echo "Error: Could not download tarball or tag doesn't exist yet"
    echo "Make sure you've pushed the tag: git push origin v${VERSION}"
    exit 1
fi

echo "SHA256: $SHA256"

# Update the formula
sed -i '' "s|url \".*\"|url \"https://github.com/${REPO}/archive/refs/tags/v${VERSION}.tar.gz\"|" "$FORMULA_FILE"
sed -i '' "s|sha256 \".*\"|sha256 \"${SHA256}\"|" "$FORMULA_FILE"
sed -i '' "s|homepage \".*\"|homepage \"https://github.com/${REPO}\"|" "$FORMULA_FILE"

echo "Updated $FORMULA_FILE:"
echo "  - URL: $TARBALL_URL"
echo "  - SHA256: $SHA256"
echo
echo "Formula is ready! To test locally:"
echo "  brew install --build-from-source ./Formula/pls.rb"
