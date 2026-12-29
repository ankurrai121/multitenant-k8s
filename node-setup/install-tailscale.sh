#!/bin/bash

echo "Downloading Tailscale"

if curl -fsSL https://tailscale.com/install.sh -o install.sh; then
	echo "Downloaded successfully"
	chmod +x install.sh
	sh install.sh
else
	echo "Error: Failed to download Tailscale install script" >&2
	exit 1
fi

