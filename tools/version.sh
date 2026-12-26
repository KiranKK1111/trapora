#!/usr/bin/env bash
# Works out and sets the version of a release. The pipeline uses it; see docs/RELEASE_GUIDE.md.
#
#   tools/version.sh next            prints the version that follows the newest tag
#   tools/version.sh apply 1.2.3     writes the version into the project files
set -euo pipefail
cd "$(dirname "$0")/.."

next_version() {
	local last
	last=$(git tag --list 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname | head -n 1)
	if [ -z "$last" ]; then
		sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot
		return
	fi
	local major minor patch messages
	IFS=. read -r major minor patch <<< "${last#v}"
	messages=$(git log --format=%B "$last..HEAD")
	if grep -qE '^([a-z]+(\([^)]*\))?!:|BREAKING CHANGE:)' <<< "$messages"; then
		echo "$((major + 1)).0.0"
	elif grep -qE '^feat(\([^)]*\))?:' <<< "$messages"; then
		echo "$major.$((minor + 1)).0"
	else
		echo "$major.$minor.$((patch + 1))"
	fi
}

apply_version() {
	local major minor patch code
	[[ "$1" =~ ^[0-9]+\.[0-9]{1,3}\.[0-9]{1,3}$ ]] || { echo "Not a version: $1" >&2; exit 1; }
	IFS=. read -r major minor patch <<< "$1"
	# Android compares only this number, so it has to grow with every version.
	code=$((major * 1000000 + minor * 1000 + patch))
	sed -i "s/^config\/version=.*/config\/version=\"$1\"/" project.godot
	sed -i "s/^version\/name=.*/version\/name=\"$1\"/; s/^version\/code=.*/version\/code=$code/" export_presets.cfg
	echo "Version $1, code $code"
}

case "${1:-}" in
	next) next_version ;;
	apply) apply_version "${2:?version missing}" ;;
	*) echo "Usage: $0 next | apply <version>" >&2; exit 1 ;;
esac
