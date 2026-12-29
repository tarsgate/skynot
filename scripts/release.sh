#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

if [[ $# != 1 || ${1:-} != [0-9]* ]]; then
    echo "Usage: $0 <version> (e.g. $0 0.0.756)" >&2
    exit 1
fi

# Make sure we are on master branch and up to date
CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" != "master" ]; then
    echo "ERROR: You must be on the 'master' branch to release (current: '$CURRENT_BRANCH')." >&2
    exit 1
fi

if [ -n "$(git status --porcelain)" ]; then
    echo "ERROR: Working directory is not clean. Commit or stash your changes first." >&2
    exit 1
fi

# Dry-run generation of the release notes for the next version
echo "Generating preview of conventional changelog for next release..."

NEXT_TAG="v$1"

if git rev-parse "$NEXT_TAG" >/dev/null 2>&1; then
    echo "ERROR: Tag $NEXT_TAG already exists in git!" >&2
    exit 1
fi

# Restore npm's changes if the preview fails or the maintainer cancels it.
BACKUP=$(mktemp -d)
backup_files=("$BACKUP/package.json")
cp package.json "$BACKUP/"
if [ -f package-lock.json ]; then
    cp package-lock.json "$BACKUP/"
    backup_files+=("$BACKUP/package-lock.json")
fi
trap 'mv "${backup_files[@]}" . && rmdir "$BACKUP"' EXIT
npm version --no-git-tag-version "$1"
if [ "$(node --print "require('./package.json').version")" != "$1" ]; then
    echo "ERROR: Specify the exact version to record in package.json." >&2
    exit 1
fi

# Generate releasing changelog
TEMP_CHANGELOG=$(mktemp)
# Since conventional-changelog automatically resolves the previous tag and generates the release notes
# from that last tag up to HEAD under the name/version declared in package.json, we don't need any
# temporary tagging or complex parsing hacks. It just works natively!
NODE_OPTIONS="--import tsx" npx --no-install conventional-changelog --config changelog.config.ts --release-count 1 > "$TEMP_CHANGELOG"
if [ ! -s "$TEMP_CHANGELOG" ]; then
    echo "ERROR: No release notes were generated for $NEXT_TAG." >&2
    exit 1
fi

echo "--------------------------------------------------"
cat "$TEMP_CHANGELOG"
echo "--------------------------------------------------"

echo "Press any key to approve these release notes, write them to CHANGELOG.md, and commit/tag/push... (or Ctrl+C to abort)"
read -r -n 1 -s
trap - EXIT
rm "${backup_files[@]}"
rmdir "$BACKUP"

# Create CHANGELOG.md if it doesn't exist
if [ ! -f CHANGELOG.md ]; then
    touch CHANGELOG.md
fi

# Prepend the new release notes to CHANGELOG.md
TEMP_FILE=$(mktemp)
printf '\n' >> "$TEMP_CHANGELOG"
cat "$TEMP_CHANGELOG" CHANGELOG.md > "$TEMP_FILE"
mv "$TEMP_FILE" CHANGELOG.md

# Clean up temp changelog file
rm "$TEMP_CHANGELOG"

# Format CHANGELOG.md if needed
if [ -f node_modules/.bin/prettier ] || [ -f package.json ]; then
    npm run format || true
fi

# Commit CHANGELOG.md and package.json version bump
git add CHANGELOG.md package.json
git commit --message "chore: release $NEXT_TAG"

# Tag the release commit
git tag "$NEXT_TAG"

# Push to origin
echo "Pushing commits and tags to origin..."
git push origin master
git push origin "$NEXT_TAG"

echo "Success! Release $NEXT_TAG pushed successfully."
