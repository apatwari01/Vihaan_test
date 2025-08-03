#!/usr/bin/env python3

import socket
import subprocess
import requests
import sys

def resolve_with_public_dns(domain):
    """Resolve domain using public DNS servers"""
    try:
        # Try to resolve using nslookup with Google DNS
        result = subprocess.run(['nslookup', domain, '8.8.8.8'], 
                              capture_output=True, text=True, timeout=5)
        
        if result.returncode == 0:
            # Parse the IP address from nslookup output
            lines = result.stdout.split('\n')
            for i, line in enumerate(lines):
                if 'Name:' in line and domain in line:
                    # Look for the Address line after Name
                    for j in range(i+1, len(lines)):
                        if 'Address:' in lines[j]:
                            ip = lines[j].split(':')[1].strip()
                            if ip and not ip.startswith('#'):
                                return ip
        return None
    except Exception as e:
        print(f"Error resolving DNS: {e}")
        return None

def test_ngrok_tunnel():
    """Test ngrok tunnel connectivity"""
    print("=" * 50)
    print("Testing Ngrok Tunnel Connectivity")
    print("=" * 50)
    
    # Check local app
    print("\n1. Testing local app...")
    try:
        response = requests.get('http://localhost:8080', timeout=5)
        print(f"✓ Local app is running (Status: {response.status_code})")
    except:
        print("✗ Local app is not accessible on port 8080")
        return
    
    # Get ngrok URL
    print("\n2. Getting ngrok tunnel URL...")
    try:
        response = requests.get('http://localhost:4040/api/tunnels', timeout=5)
        data = response.json()
        public_url = data['tunnels'][0]['public_url']
        print(f"✓ Ngrok URL: {public_url}")
        
        # Extract domain from URL
        domain = public_url.replace('https://', '').replace('http://', '')
        
        # Try to resolve the domain
        print(f"\n3. Resolving {domain}...")
        
        # First try normal resolution
        try:
            ip = socket.gethostbyname(domain)
            print(f"✓ Domain resolves to: {ip} (using system DNS)")
        except:
            print("✗ System DNS cannot resolve ngrok domain")
            print("   Trying public DNS servers...")
            
            # Try with public DNS
            ip = resolve_with_public_dns(domain)
            if ip:
                print(f"✓ Domain resolves to: {ip} (using Google DNS)")
                
                # Test connection using IP with Host header
                print(f"\n4. Testing connection to {ip}...")
                headers = {
                    'Host': domain,
                    'User-Agent': 'Mozilla/5.0'
                }
                
                try:
                    # Try HTTPS first
                    response = requests.get(f'https://{ip}/', 
                                          headers=headers, 
                                          verify=False,  # Skip SSL verification for IP
                                          timeout=10)
                    print(f"✓ Successfully connected via HTTPS (Status: {response.status_code})")
                except:
                    # Try HTTP
                    try:
                        response = requests.get(f'http://{ip}/', 
                                              headers=headers, 
                                              timeout=10)
                        print(f"✓ Successfully connected via HTTP (Status: {response.status_code})")
                    except Exception as e:
                        print(f"✗ Could not connect to ngrok server: {e}")
            else:
                print("✗ Could not resolve ngrok domain with any DNS server")
                
    except Exception as e:
        print(f"✗ Could not get ngrok information: {e}")
        print("   Make sure ngrok is running")

def add_hosts_entry():
    """Show how to add hosts file entry"""
    print("\n" + "=" * 50)
    print("Alternative Solution: Add to /etc/hosts")
    print("=" * 50)
    
    try:
        response = requests.get('http://localhost:4040/api/tunnels', timeout=5)
        data = response.json()
        public_url = data['tunnels'][0]['public_url']
        domain = public_url.replace('https://', '').replace('http://', '')
        
        # Try to get IP
        ip = resolve_with_public_dns(domain)
        if ip:
            print(f"\nAdd this line to /etc/hosts:")
            print(f"  {ip} {domain}")
            print(f"\nCommand:")
            print(f"  echo '{ip} {domain}' | sudo tee -a /etc/hosts")
            print(f"\nThen you can access: {public_url}")
        else:
            print("Could not determine IP address for hosts file")
            
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    test_ngrok_tunnel()
    add_hosts_entry()
    
    print("\n" + "=" * 50)
    print("Summary")
    print("=" * 50)
    print("\nThe DNS issue is caused by your corporate DNS server")
    print("not resolving ngrok domains.")
    print("\nSolutions:")
    print("1. Run: ./fix_dns.sh (modifies /etc/resolv.conf)")
    print("2. Add the hosts entry shown above")
    print("3. Access from Windows/another machine")
    print("4. Use a VPN that provides different DNS servers")