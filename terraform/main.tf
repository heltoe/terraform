terraform {
  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "0.7.6" # или "0.8.3", если 0.7.6 нет на зеркале
    }
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}

# Базовый образ Ubuntu 22.04 (должен быть загружен в пул заранее)
resource "libvirt_volume" "ubuntu_base" {
  name   = "ubuntu-22.04-base.qcow2"
  pool   = "default"
  source = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
  format = "qcow2"
}

# Диск для каждой VM (копия базового)
resource "libvirt_volume" "vm_disk" {
  name           = "web-${count.index}-disk.qcow2"
  base_volume_id = libvirt_volume.ubuntu_base.id
  pool           = "default"
  count          = var.vm_count
  size           = 21474836480  # 20 GB в байтах
}

# Cloud-init ISO для каждой VM (настройка SSH, hostname)
resource "libvirt_cloudinit_disk" "cloudinit" {
  count = var.vm_count
  name  = "web-${count.index}-cloudinit.iso"
  pool  = "default"
  user_data = templatefile("${path.module}/templates/cloudinit.yaml", {
    hostname = "web-${count.index}"
    ssh_key  = file(var.ssh_public_key_path)
  })
}

# Сама виртуальная машина
resource "libvirt_domain" "web" {
  name   = "web-${count.index}"
  memory = var.vm_memory
  vcpu   = var.vm_vcpu
  count  = var.vm_count
  type   = "kvm"

  cloudinit = libvirt_cloudinit_disk.cloudinit[count.index].id

  timeouts {
    create = "15m"
  }

  graphics {
    type        = "vnc"
    listen_type = "address"
  }

  network_interface {
    network_name   = "default"
    wait_for_lease = true  # ВАЖНО: ждем получения IP от DHCP
  }

  disk {
    volume_id = libvirt_volume.vm_disk[count.index].id
  }

  console {
    type        = "pty"
    target_type = "serial"
    target_port = "0"
  }
}