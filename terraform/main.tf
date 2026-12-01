locals {
  kubernetes_vms = {
    controlplane = {
      vm_id     = 1001
      name      = "v-fn-controlplane"
      address   = "10.1.1.1/24"
      memory_mb = 4096
    }
    worker1 = {
      vm_id     = 1002
      name      = "v-fn-worker1"
      address   = "10.1.1.2/24"
      memory_mb = 3072
    }
    worker2 = {
      vm_id     = 1003
      name      = "v-fn-worker2"
      address   = "10.1.1.3/24"
      memory_mb = 3072
    }
  }

  ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
}

resource "proxmox_virtual_environment_vm" "kubernetes" {
  for_each = local.kubernetes_vms

  vm_id           = each.value.vm_id
  name            = each.value.name
  node_name       = var.proxmox_node_name
  description     = "Flying Nimbus Kubernetes ${each.key} node"
  started         = true
  stop_on_destroy = true

  clone {
    vm_id        = var.template_vm_id
    full         = true
    datastore_id = var.vm_disk_datastore
  }

  cpu {
    cores = 2
    type  = "x86-64-v2-AES"
  }

  memory {
    dedicated = each.value.memory_mb
  }

  # The template's scsi0 disk is resized to the agreed 32 GB target.
  disk {
    interface    = "scsi0"
    datastore_id = var.vm_disk_datastore
    size         = 32
  }

  # Do not wait for QEMU guest-agent reporting during this provisioning test.
  # Static addresses are supplied through cloud-init and can be verified directly.
  agent {
    enabled = false
  }

  initialization {
    datastore_id = var.vm_disk_datastore

    dns {
      servers = [var.vm_dns_server]
      domain  = var.vm_dns_domain
    }

    ip_config {
      ipv4 {
        address = each.value.address
        gateway = "10.1.1.254"
      }
    }

    user_account {
      username = var.cloud_init_username
      keys     = [local.ssh_public_key]
    }
  }

  network_device {
    bridge  = var.vm_bridge
    model   = "virtio"
    vlan_id = var.vm_vlan_id
  }
}
