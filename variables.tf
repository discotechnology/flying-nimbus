variable "proxmox_endpoint" {
  description = "Proxmox VE API endpoint."
  type        = string
  default     = "https://192.168.255.2:8006/"
}

variable "proxmox_api_token" {
  description = "Proxmox API token in the form user@realm!tokenid=secret."
  type        = string
  sensitive   = true
}

variable "proxmox_insecure" {
  description = "Skip TLS certificate verification for the initial self-signed Proxmox certificate."
  type        = bool
  default     = true
}

variable "proxmox_node_name" {
  description = "Target Proxmox node name."
  type        = string
  default     = "P-FN-ONESTAR"
}

variable "template_vm_id" {
  description = "VM ID of the Ubuntu cloud-image template."
  type        = number
  default     = 9000
}

variable "vm_disk_datastore" {
  description = "Datastore for cloned VM disks and cloud-init drives."
  type        = string
  default     = "local-lvm"
}

variable "vm_bridge" {
  description = "VLAN-aware Proxmox bridge for the Kubernetes VMs."
  type        = string
  default     = "vmbr0"
}

variable "vm_vlan_id" {
  description = "VLAN tag assigned to the Kubernetes VM network interface."
  type        = number
  default     = 420
}

variable "vm_dns_server" {
  description = "DNS server supplied to the VMs through cloud-init."
  type        = string
  default     = "192.168.100.10"
}

variable "vm_dns_domain" {
  description = "DNS search domain supplied to the VMs."
  type        = string
  default     = "nimbus.discotechnology.net"
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key on the machine running OpenTofu."
  type        = string
  default     = "~/.ssh/flying-nimbus.pub"
}

variable "cloud_init_username" {
  description = "Cloud-init user that receives the SSH public key."
  type        = string
  default     = "ubuntu"
}
