#!/bin/bash

read -rp "Enter K3s controlplane IP: " IP
read -rsp "Enter K3s token: " token

if [ -z "$IP" ] || [ -z "$token" ]; then
	echo "IP and token cannot be empty" >&2
	exit 1
fi

octet='(25[0-5]|2[0-4][0-9]|1[0-9]{2})|[1-9]?[0-9])'
ipv4_regex="^(${octet}\\.){3}${octet}$"

if ! [[ "$IP" =~ $ipv4_regex ]];then
	echo "Error, Not a valid IPv4 address" >&2
	exit 1
fi

TAILSCALE_IP=(tailscale ip -4)

if [[ -z "$TAILSCALE_IP" ]]; then
	echo "Failed to retrieve tailscale ip address" >&2
	exit 1
fi


curl -fsSL https://get.k3s.io | \
K3S_URL="https://${IP}:6443" \
K3S_TOKEN="$token" \
INSTALL_K3S_EXEC="agent --node-ip=${TAILSCALE_IP} --flannel-iface=tailscale0" \
sh -
