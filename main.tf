terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.123"
    }
  }
}

provider "proxmox" {
  endpoint  = "https://192.168.224.84:8006/"
  api_token = "terraform@pve!provider=63684e2d-afb0-4fe2-bb14-80dc4a5ff750"
  insecure  = true
}

resource "proxmox_virtual_environment_vm" "k8s_node" {
  count     = 3
  name      = "k8s-node-${count.index + 1}"
  node_name = "pve"
  vm_id     = 200 + count.index

  started	 = true
  stop_on_destroy = true


  clone {
    vm_id = 9000   # твой cloud-init шаблон
  }

  cpu {
    cores = 4
  }
  memory {
    dedicated = 8192
  }


# datastore_id = "sdc-storage"   # или твой sdb/sdc storage
  scsi_hardware = "virtio-scsi-single"
  disk {
    interface    = "scsi0"
    datastore_id = "sdc-storage"
    size         = 50
    #iothread     = true
    discard      = "on"
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
    user_account {
      username = "root"
      keys     = [file("~/.ssh/id_ed25519.pub")]
    }
  }

  agent {
    enabled = true
  }
}

output "k8s_nodes" {
  value = {
    for vm in proxmox_virtual_environment_vm.k8s_node :
    vm.name => {
      id = vm.vm_id
      ip = length(vm.ipv4_addresses) > 1 ? vm.ipv4_addresses[1][0] : "pending"
    }
  }
}

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/inventory.tpl", {
    nodes = proxmox_virtual_environment_vm.k8s_node
  })
  filename = "${path.module}/../ansible/inventory/hosts.ini"
}
