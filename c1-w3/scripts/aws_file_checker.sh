#!/bin/bash

AWS_DIR="/voc/work/.aws"
CREDENTIALS_FILE="$AWS_DIR/credentials"
CONFIG_FILE="$AWS_DIR/config"

# ---------------------------------------------------------
# ENSURE AWS DIRECTORY EXISTS AND IS WRITABLE
# ---------------------------------------------------------

if [ ! -d "$AWS_DIR" ]; then
    echo "AWS directory does not exist. Creating it..."

    mkdir -p "$AWS_DIR" || {
        echo "❌ Failed to create $AWS_DIR"
        exit 1
    }

    echo "✅ Created $AWS_DIR"
fi

# Make the directory owned by the current user
sudo chown "$USER:$USER" "$AWS_DIR"

if [ $? -ne 0 ]; then
    echo "❌ Failed to change ownership of $AWS_DIR"
    exit 1
fi

# AWS recommends private permissions for .aws
chmod 700 "$AWS_DIR"

# Verify it is writable
if [ ! -w "$AWS_DIR" ]; then
    echo "❌ ERROR: $AWS_DIR is not writable."
    ls -ld "$AWS_DIR"
    exit 1
fi


# ---------------------------------------------------------
# CONFIG FILE
# ---------------------------------------------------------

if [ -f "$CONFIG_FILE" ]; then

    echo "Config file exists: $CONFIG_FILE"

    # Make sure current user owns it
    sudo chown "$USER:$USER" "$CONFIG_FILE"
    chmod 600 "$CONFIG_FILE"

else

    echo "Config file does NOT exist. Creating it..."

    cat > "$CONFIG_FILE" <<EOF
[default]
region = us-east-1
EOF

    chmod 600 "$CONFIG_FILE"

    echo "Created config file with default region."
fi


# ---------------------------------------------------------
# VALIDATE CREDENTIALS FILE
# ---------------------------------------------------------

validate_credentials() {
    local file="$1"

    # Must contain [default]
    grep -q "^\[default\]" "$file" || return 1

    local access_key
    local secret_key
    local session_token

    access_key=$(grep -E "^aws_access_key_id[[:space:]]*=" "$file" \
        | sed -E 's/^aws_access_key_id[[:space:]]*=[[:space:]]*//' \
        | xargs)

    secret_key=$(grep -E "^aws_secret_access_key[[:space:]]*=" "$file" \
        | sed -E 's/^aws_secret_access_key[[:space:]]*=[[:space:]]*//' \
        | xargs)

    session_token=$(grep -E "^aws_session_token[[:space:]]*=" "$file" \
        | sed -E 's/^aws_session_token[[:space:]]*=[[:space:]]*//' \
        | xargs)

    # Reject empty values
    [[ -n "$access_key" ]] || return 1
    [[ -n "$secret_key" ]] || return 1

    # Reject placeholders
    [[ "$access_key" != "YOUR_KEY" ]] || return 1
    [[ "$secret_key" != "YOUR_SECRET" ]] || return 1
    [[ "$session_token" != "YOUR_SESSION_TOKEN" ]] || return 1

    return 0
}


# ---------------------------------------------------------
# CREDENTIALS FILE
# ---------------------------------------------------------

if [ -f "$CREDENTIALS_FILE" ]; then

    echo "Credentials file exists: $CREDENTIALS_FILE"

    # Vocareum may have created the file as root.
    # Give the current user ownership so VS Code can save it.
    sudo chown "$USER:$USER" "$CREDENTIALS_FILE"
    chmod 600 "$CREDENTIALS_FILE"

    if validate_credentials "$CREDENTIALS_FILE"; then

        echo "Credentials file format looks valid ✅"

    else

        echo "❌ Credentials file is invalid, empty, or contains placeholders."

        echo ""
        echo "Opening file for correction..."

        code-server -r "$CREDENTIALS_FILE"

        echo ""
        echo "👉 Make sure it looks like this (with REAL values):"
        echo ""
        echo "[default]"
        echo "aws_access_key_id=ACTUAL_KEY"
        echo "aws_secret_access_key=ACTUAL_SECRET"
        echo "aws_session_token=ACTUAL_TOKEN"
    fi

else

    echo "Credentials file does NOT exist."

    # Create the file as the current user.
    touch "$CREDENTIALS_FILE"
    chmod 600 "$CREDENTIALS_FILE"

    echo "Created: $CREDENTIALS_FILE"

    echo ""
    echo "Opening credentials file..."

    code-server -r "$CREDENTIALS_FILE"

    echo ""
    echo "👉 Please paste your AWS CLI credentials into the file:"
    echo ""
    echo "[default]"
    echo "aws_access_key_id=ACTUAL_KEY"
    echo "aws_secret_access_key=ACTUAL_SECRET"
    echo "aws_session_token=ACTUAL_TOKEN"
fi