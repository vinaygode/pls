#!/bin/bash
# Release script for pls
# Creates a new release and generates SHA256 for Homebrew formula

set -e

VERSION="${1:-}"
if [[ -z "$VERSION" ]]; then
    echo "Usage: ./scripts/release.sh <version>"
    echo "Example: ./scripts/release.sh 0.1.0"
    exit 1
fi

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Creating release v${VERSION}...${NC}"

# Update version in Cargo.toml
sed -i '' "s/^version = \".*\"/version = \"${VERSION}\"/" Cargo.toml
echo -e "${GREEN}✓ Updated Cargo.toml version to ${VERSION}${NC}"

# Build to verify it works
echo -e "${YELLOW}Building...${NC}"
cargo build --release
echo -e "${GREEN}✓ Build successful${NC}"

# Create git tag
echo -e "${YELLOW}Creating git tag v${VERSION}...${NC}"
git add Cargo.toml
git commit -m "Release v${VERSION}" || true
git tag -a "v${VERSION}" -m "Release v${VERSION}"
echo -e "${GREEN}✓ Created tag v${VERSION}${NC}"

echo
echo -e "${BLUE}Next steps:${NC}"
echo "1. Push the tag:"
echo -e "   ${YELLOW}git push origin main --tags${NC}"
echo
echo "2. After pushing, get the SHA256 for the formula:"
echo -e "   ${YELLOW}curl -sL https://github.com/vinaygode/pls/archive/refs/tags/v${VERSION}.tar.gz | shasum -a 256${NC}"
echo
echo "3. Update Formula/pls.rb with:"
echo "   - The new version: v${VERSION}"
echo "   - The SHA256 hash"
echo
echo "4. If you have a tap, push the formula update there"
