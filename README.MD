# Create OpenVPN server on Azure with terraform

## Usage
1. Azure login on terminal
2. Get subscription ID and configure it in `terraform.tfvars` file.
3. Run `terraform init` and `terraform apply` to create the server.
4. Grab the public IP address from the output `vpn_server_ip_address` and run `ssh openvpn@${vpn_server_ip_address}` to login the VPN server 
  (1) accept the license
  (2) accept the default configurations
  (3) create password for the admin user `openvpn`
  It will eventually start the OpenVPN Access Server services.
5. Login the Admin portal at `https://vpn_server_ip_address:943/admin` with user `openvpn` and password set in the last step.
6. Under network configuration, replace the private IP address with the public IP address that is hosting this service. Save the configuration and restart the service. 
7. Go to `https://vpn_server_ip_address` to access the client portal. Use the same user/password to login. 
8. Download the user-locked profile.
9. On your OpenVPN client, import the downloaded user-locked profile. 
10. Connect to the VPN service.