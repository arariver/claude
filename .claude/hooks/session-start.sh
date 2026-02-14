#!/bin/bash
set -euo pipefail

# Only run in remote (Claude Code on the web) environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

echo "=== TodoApp - Swift/iOS Project Setup ==="

# Verify essential project files are present
PROJECT_DIR="${CLAUDE_PROJECT_DIR:-.}"

if [ ! -d "$PROJECT_DIR/TodoApp/TodoApp.xcodeproj" ]; then
  echo "WARNING: Xcode project not found at expected path."
fi

if [ ! -f "$PROJECT_DIR/TodoApp/TodoApp/TodoApp.swift" ]; then
  echo "WARNING: App entry point not found."
fi

# Note: This is a Swift/iOS project.
# Building and running tests requires macOS + Xcode 15+.
# No external package dependencies to install.

echo "Project structure verified."
echo ""
echo "Notes:"
echo "  - Build/Test: Requires macOS + Xcode 15 (not available in this environment)"
echo "  - Swift linting: Install 'swiftlint' locally via 'brew install swiftlint'"
echo "  - To open: double-click TodoApp/TodoApp.xcodeproj in Finder"
