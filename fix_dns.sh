#!/bin/bash

echo "Fixing DNS resolution for ngrok domains..."

# Create a backup of current resolv.conf
sudo cp /etc/resolv.conf /etc/resolv.conf.backup.$(date +%Y%m%d_%H%M%S)

# Create new resolv.conf with public DNS servers
sudo tee /etc/resolv.conf > /dev/null << EOF
# Public DNS servers for ngrok resolution
nameserver 8.8.8.8
nameserver 1.1.1.1
# Corporate DNS as fallback
nameserver 10.255.255.254
search corp.amdocs.com
EOF

echo "DNS configuration updated!"
echo ""
echo "Testing DNS resolution..."

# Test the resolution
python3 -c "
import socket
try:
    ip = socket.gethostbyname('e02efee2c7d9.ngrok-free.app')
    print(f'✓ SUCCESS: e02efee2c7d9.ngrok-free.app resolves to {ip}')
except:
    print('✗ FAILED: Still cannot resolve ngrok domain')
"

echo ""
echo "To restore original DNS configuration, run:"
echo "  sudo cp /etc/resolv.conf.backup.* /etc/resolv.conf"