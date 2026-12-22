#!/bin/bash

AWS_DIR="/voc/work/.aws"
CONFIG_FILE="$AWS_DIR/config"
CREDENTIALS_FILE="$AWS_DIR/credentials"

# Ensure directory exists
mkdir -p "$AWS_DIR"

# Ensure files exist
touch "$CONFIG_FILE"
touch "$CREDENTIALS_FILE"

echo "Opening AWS config and credentials in a new tab..."

# Open both files
code-server -r "$CONFIG_FILE" "$CREDENTIALS_FILE"

echo ""
echo "👉 Update the files with your AWS configuration."