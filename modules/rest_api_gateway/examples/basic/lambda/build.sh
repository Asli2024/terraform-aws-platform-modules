#!/bin/bash
# Script to create Lambda deployment package

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "📦 Creating Lambda deployment package..."

# Create hello.zip
if command -v zip &> /dev/null; then
    zip -j hello.zip index.py
    echo "✅ Created hello.zip"
else
    # Fallback: create a basic zip without zip command
    # Note: zip is typically available on Linux/Mac
    echo "❌ zip command not found. Please install zip:"
    echo "  On macOS: brew install zip"
    echo "  On Ubuntu: sudo apt-get install zip"
    exit 1
fi
