locals {
  web_hosts = [
    for idx, vm in libvirt_domain.web : {
      hostname = vm.name
      ip       = try(vm.network_interface[0].addresses[0], "")
    }
  ]
}

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.ini.tpl", {
    web_hosts    = local.web_hosts
    ssh_key_path = pathexpand(var.ssh_private_key_path)
  })
  filename = "${path.module}/../ansible/inventory.ini"
}

output "web_ips" {
  value       = local.web_hosts
  description = "IP-адреса поднятых VM"
}

output "inventory_path" {
  value = local_file.ansible_inventory.filename
}