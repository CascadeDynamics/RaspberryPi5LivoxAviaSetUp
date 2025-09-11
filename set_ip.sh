#!/usr/bin/env bash

set -euo pipefail

sudo bash -c 'cat >/etc/netplan/01-livox.yaml <<EOF
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      dhcp4: false
      addresses: [192.168.1.50/24]
      gateway4: 192.168.1.1
      nameservers:
        addresses: [1.1.1.1,8.8.8.8]
EOF'
sudo netplan generate && sudo netplan apply